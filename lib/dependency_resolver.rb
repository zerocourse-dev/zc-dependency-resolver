# frozen_string_literal: true

require "yaml"

# Dependency Resolver
#
# Build a tool that reads a dependency graph and outputs the correct
# installation order using topological sort. Detect circular dependencies
# and report them.
#
# Hint: Start with add_dependency/dependencies_for, then build_graph_from_yaml,
# then topological_sort (Kahn's algorithm), then detect_cycle.

class DependencyResolver
  # Initialize an empty dependency graph.
  # The graph is a Hash mapping each package (String) to an Array of its
  # dependencies (Strings).
  #
  # Example:
  #   resolver = DependencyResolver.new
  #   resolver.graph  # => {}
  def initialize
    raise NotImplementedError, "Implement initialize"
  end

  # Return the internal graph (Hash of package => [dependencies]).
  # @return [Hash]
  attr_reader :graph

  # Add a package with its dependencies.
  # If the package already exists, replace its dependencies.
  #
  # @param package [String] the package name
  # @param dependencies [Array<String>] list of dependency names
  # @return [self]
  #
  # Example:
  #   resolver.add_dependency("rails", ["activerecord", "actionpack"])
  def add_dependency(package, dependencies)
    raise NotImplementedError, "Implement add_dependency"
  end

  # Return the direct dependencies of a package.
  #
  # @param package [String]
  # @return [Array<String>] dependencies, or empty array if package has none
  def dependencies_for(package)
    raise NotImplementedError, "Implement dependencies_for"
  end

  # Return all packages that depend on the given package (reverse lookup).
  #
  # @param package [String]
  # @return [Array<String>] packages that list this package as a dependency
  #
  # Example:
  #   resolver.add_dependency("rails", ["activerecord"])
  #   resolver.dependents_of("activerecord")  # => ["rails"]
  def dependents_of(package)
    raise NotImplementedError, "Implement dependents_of"
  end

  # Build the graph from a YAML string.
  # YAML format: a Hash where keys are package names and values are arrays
  # of dependency names (or nil for no dependencies).
  #
  # @param yaml_string [String] valid YAML content
  # @return [self]
  #
  # Example YAML:
  #   rails:
  #     - activerecord
  #     - actionpack
  #   activerecord: []
  #   actionpack: []
  def build_graph_from_yaml(yaml_string)
    raise NotImplementedError, "Implement build_graph_from_yaml"
  end

  # Return a valid installation order using topological sort (Kahn's algorithm).
  # Dependencies come before the packages that depend on them.
  #
  # @return [Array<String>] packages in installation order
  # @raise [RuntimeError] if a cycle is detected
  #
  # Example:
  #   resolver.add_dependency("rails", ["activerecord"])
  #   resolver.add_dependency("activerecord", [])
  #   resolver.topological_sort  # => ["activerecord", "rails"]
  def topological_sort
    raise NotImplementedError, "Implement topological_sort"
  end

  # Detect if the graph contains a cycle.
  #
  # @return [Boolean] true if a cycle exists, false otherwise
  def cycle?
    raise NotImplementedError, "Implement cycle?"
  end

  # Find and return one cycle in the graph (if any).
  # Returns an Array of package names forming the cycle, or an empty array.
  #
  # @return [Array<String>] cycle path (e.g., ["a", "b", "c", "a"]) or []
  def find_cycle
    raise NotImplementedError, "Implement find_cycle"
  end

  # Return all packages that have no dependencies (leaf nodes).
  #
  # @return [Array<String>]
  def leaf_packages
    raise NotImplementedError, "Implement leaf_packages"
  end

  # Return all packages that nothing depends on (root nodes).
  #
  # @return [Array<String>]
  def root_packages
    raise NotImplementedError, "Implement root_packages"
  end

  # Return the total number of packages in the graph.
  # @return [Integer]
  def size
    raise NotImplementedError, "Implement size"
  end
end
