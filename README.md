# Dependency Resolver

A ZeroCourse project for Course 3.1: Graph Algorithms and Topological Ordering (Week 1-3).

## What You'll Build

Implement a `DependencyResolver` class that reads a dependency graph (like a Gemfile) and outputs the correct installation order using topological sort. Detect circular dependencies and report them.

| Method | Description |
|--------|-------------|
| `initialize` | Create an empty dependency graph |
| `add_dependency(package, deps)` | Add a package with its dependencies |
| `dependencies_for(package)` | Get direct dependencies of a package |
| `dependents_of(package)` | Get packages that depend on this one |
| `build_graph_from_yaml(yaml_string)` | Load a dependency graph from YAML |
| `topological_sort` | Return valid installation order (Kahn's algorithm) |
| `cycle?` | Check if graph has circular dependencies |
| `find_cycle` | Find and return one cycle path |
| `leaf_packages` | Packages with no dependencies |
| `root_packages` | Packages nothing depends on |
| `size` | Total number of packages |

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/dependency_resolver.rb` and implement each method.

4. Run the tests again to check your progress.

## Tips

- Start with `initialize`, `add_dependency`, and `dependencies_for` — they set up the graph.
- `build_graph_from_yaml` just parses YAML and calls `add_dependency` for each entry.
- For `topological_sort`, use **Kahn's algorithm**: find all nodes with in-degree 0, add them to the result, remove their edges, repeat.
- `cycle?` can reuse topological sort logic — if the sort can't process all nodes, there's a cycle.
- `find_cycle` needs DFS with coloring (white/gray/black) to trace back the cycle path.

## Running Tests

```bash
bundle exec rspec                        # Run all tests
bundle exec rspec --format doc           # Verbose output
bundle exec rspec spec/ -e "topological" # Run only specific tests
```
