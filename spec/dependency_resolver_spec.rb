# frozen_string_literal: true

RSpec.describe DependencyResolver do
  subject(:resolver) { described_class.new }

  describe "#initialize" do
    it "creates an empty graph" do
      expect(resolver.graph).to eq({})
    end

    it "starts with size 0" do
      expect(resolver.size).to eq(0)
    end
  end

  describe "#add_dependency" do
    it "adds a package with dependencies" do
      resolver.add_dependency("rails", ["activerecord", "actionpack"])
      expect(resolver.graph["rails"]).to eq(["activerecord", "actionpack"])
    end

    it "adds a package with no dependencies" do
      resolver.add_dependency("json", [])
      expect(resolver.graph["json"]).to eq([])
    end

    it "replaces dependencies if package already exists" do
      resolver.add_dependency("rails", ["activerecord"])
      resolver.add_dependency("rails", ["actionpack"])
      expect(resolver.graph["rails"]).to eq(["actionpack"])
    end

    it "returns self for chaining" do
      result = resolver.add_dependency("rails", [])
      expect(result).to be(resolver)
    end
  end

  describe "#dependencies_for" do
    it "returns dependencies for a known package" do
      resolver.add_dependency("rails", ["activerecord", "actionpack"])
      expect(resolver.dependencies_for("rails")).to eq(["activerecord", "actionpack"])
    end

    it "returns empty array for a package with no dependencies" do
      resolver.add_dependency("json", [])
      expect(resolver.dependencies_for("json")).to eq([])
    end

    it "returns empty array for an unknown package" do
      expect(resolver.dependencies_for("unknown")).to eq([])
    end
  end

  describe "#dependents_of" do
    before do
      resolver.add_dependency("rails", ["activerecord", "actionpack"])
      resolver.add_dependency("activemodel", ["activesupport"])
      resolver.add_dependency("activerecord", ["activesupport"])
      resolver.add_dependency("actionpack", ["activesupport"])
      resolver.add_dependency("activesupport", [])
    end

    it "returns packages that depend on the given package" do
      dependents = resolver.dependents_of("activesupport")
      expect(dependents).to contain_exactly("activemodel", "activerecord", "actionpack")
    end

    it "returns empty array for a package nothing depends on" do
      expect(resolver.dependents_of("rails")).to eq([])
    end

    it "returns empty array for an unknown package" do
      expect(resolver.dependents_of("unknown")).to eq([])
    end
  end

  describe "#build_graph_from_yaml" do
    let(:yaml_string) do
      <<~YAML
        rails:
          - activerecord
          - actionpack
        activerecord:
          - activesupport
        actionpack:
          - activesupport
        activesupport: []
      YAML
    end

    it "builds the graph from YAML string" do
      resolver.build_graph_from_yaml(yaml_string)
      expect(resolver.graph["rails"]).to eq(["activerecord", "actionpack"])
      expect(resolver.graph["activesupport"]).to eq([])
    end

    it "handles nil dependencies as empty arrays" do
      yaml = <<~YAML
        json:
        csv:
      YAML
      resolver.build_graph_from_yaml(yaml)
      expect(resolver.graph["json"]).to eq([])
      expect(resolver.graph["csv"]).to eq([])
    end

    it "returns self for chaining" do
      result = resolver.build_graph_from_yaml(yaml_string)
      expect(result).to be(resolver)
    end

    it "clears existing graph before loading" do
      resolver.add_dependency("old_package", ["dep"])
      resolver.build_graph_from_yaml("new_package: []")
      expect(resolver.graph.key?("old_package")).to be false
      expect(resolver.graph.key?("new_package")).to be true
    end
  end

  describe "#topological_sort" do
    it "returns correct order for a linear chain" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["c"])
      resolver.add_dependency("c", [])
      result = resolver.topological_sort
      expect(result.index("c")).to be < result.index("b")
      expect(result.index("b")).to be < result.index("a")
    end

    it "returns correct order for a diamond dependency" do
      resolver.add_dependency("app", ["lib_a", "lib_b"])
      resolver.add_dependency("lib_a", ["core"])
      resolver.add_dependency("lib_b", ["core"])
      resolver.add_dependency("core", [])
      result = resolver.topological_sort
      expect(result.index("core")).to be < result.index("lib_a")
      expect(result.index("core")).to be < result.index("lib_b")
      expect(result.index("lib_a")).to be < result.index("app")
      expect(result.index("lib_b")).to be < result.index("app")
    end

    it "returns all packages" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", [])
      resolver.add_dependency("c", [])
      expect(resolver.topological_sort.sort).to eq(["a", "b", "c"])
    end

    it "handles independent packages (no dependencies)" do
      resolver.add_dependency("a", [])
      resolver.add_dependency("b", [])
      resolver.add_dependency("c", [])
      result = resolver.topological_sort
      expect(result.length).to eq(3)
      expect(result.sort).to eq(["a", "b", "c"])
    end

    it "raises on circular dependency" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["a"])
      expect { resolver.topological_sort }.to raise_error(RuntimeError, /cycle/i)
    end

    it "handles a complex graph from YAML" do
      yaml = <<~YAML
        rails:
          - activerecord
          - actionpack
          - activesupport
        activerecord:
          - activesupport
        actionpack:
          - activesupport
        activesupport: []
      YAML
      resolver.build_graph_from_yaml(yaml)
      result = resolver.topological_sort
      expect(result.index("activesupport")).to be < result.index("activerecord")
      expect(result.index("activesupport")).to be < result.index("actionpack")
      expect(result.index("activerecord")).to be < result.index("rails")
      expect(result.index("actionpack")).to be < result.index("rails")
    end

    it "returns empty array for empty graph" do
      expect(resolver.topological_sort).to eq([])
    end
  end

  describe "#cycle?" do
    it "returns false for an acyclic graph" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["c"])
      resolver.add_dependency("c", [])
      expect(resolver.cycle?).to be false
    end

    it "returns true for a direct cycle" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["a"])
      expect(resolver.cycle?).to be true
    end

    it "returns true for an indirect cycle" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["c"])
      resolver.add_dependency("c", ["a"])
      expect(resolver.cycle?).to be true
    end

    it "returns false for an empty graph" do
      expect(resolver.cycle?).to be false
    end

    it "returns true for a self-dependency" do
      resolver.add_dependency("a", ["a"])
      expect(resolver.cycle?).to be true
    end
  end

  describe "#find_cycle" do
    it "returns empty array for acyclic graph" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", [])
      expect(resolver.find_cycle).to eq([])
    end

    it "returns the cycle path for a direct cycle" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["a"])
      cycle = resolver.find_cycle
      expect(cycle.length).to be >= 3
      expect(cycle.first).to eq(cycle.last)
    end

    it "returns the cycle path for a three-node cycle" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["c"])
      resolver.add_dependency("c", ["a"])
      cycle = resolver.find_cycle
      expect(cycle.first).to eq(cycle.last)
      # The cycle contains all three nodes
      cycle_nodes = cycle[0..-2]
      expect(cycle_nodes).to contain_exactly("a", "b", "c")
    end

    it "returns a cycle for self-dependency" do
      resolver.add_dependency("a", ["a"])
      cycle = resolver.find_cycle
      expect(cycle).to eq(["a", "a"])
    end
  end

  describe "#leaf_packages" do
    before do
      resolver.add_dependency("app", ["lib"])
      resolver.add_dependency("lib", ["core"])
      resolver.add_dependency("core", [])
    end

    it "returns packages with no dependencies" do
      expect(resolver.leaf_packages).to eq(["core"])
    end

    it "returns multiple leaf packages" do
      resolver.add_dependency("utils", [])
      expect(resolver.leaf_packages).to contain_exactly("core", "utils")
    end

    it "returns empty array when all packages have dependencies" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", ["a"])
      fresh = described_class.new
      fresh.add_dependency("x", ["y"])
      fresh.add_dependency("y", ["x"])
      expect(fresh.leaf_packages).to eq([])
    end
  end

  describe "#root_packages" do
    before do
      resolver.add_dependency("app", ["lib"])
      resolver.add_dependency("lib", ["core"])
      resolver.add_dependency("core", [])
    end

    it "returns packages that nothing depends on" do
      expect(resolver.root_packages).to eq(["app"])
    end

    it "returns multiple root packages" do
      resolver.add_dependency("cli", ["core"])
      expect(resolver.root_packages).to contain_exactly("app", "cli")
    end
  end

  describe "#size" do
    it "returns the number of packages" do
      resolver.add_dependency("a", ["b"])
      resolver.add_dependency("b", [])
      expect(resolver.size).to eq(2)
    end

    it "returns 0 for empty graph" do
      expect(resolver.size).to eq(0)
    end
  end
end
