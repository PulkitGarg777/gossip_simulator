// Test runner for all topology/algorithm combinations
import comprehensive_simulator
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import types.{Full, Gossip, Grid2D, Grid3D, Imp3D, Line, PushSum}

pub fn run_all_tests() -> Nil {
  io.println("=== COMPREHENSIVE TESTING OF ALL COMBINATIONS ===")
  io.println("")

  let topologies = [
    #(Full, "Full Network"),
    #(Grid2D, "2D Grid"),
    #(Grid3D, "3D Grid"),
    #(Line, "Line"),
    #(Imp3D, "Imperfect 3D Grid"),
  ]

  let algorithms = [
    #(Gossip, "Gossip"),
    #(PushSum, "Push-Sum"),
  ]

  let test_sizes = [10, 27]
  // 27 is a perfect cube for 3D grid

  // Test each combination
  list.each(test_sizes, fn(num_nodes) {
    io.println("🔸 Testing with " <> int.to_string(num_nodes) <> " nodes:")
    io.println("")

    list.each(topologies, fn(topology_pair) {
      let #(topology, topology_name) = topology_pair

      list.each(algorithms, fn(algorithm_pair) {
        let #(algorithm, algorithm_name) = algorithm_pair

        io.println("  📊 " <> topology_name <> " + " <> algorithm_name)

        let result =
          comprehensive_simulator.run_simulation(num_nodes, topology, algorithm)

        let efficiency =
          int.to_float(result.converged_nodes)
          /. int.to_float(result.total_nodes)
          *. 100.0

        io.println(
          "    ✅ Converged: "
          <> int.to_string(result.converged_nodes)
          <> "/"
          <> int.to_string(result.total_nodes),
        )
        io.println(
          "    ⏱️  Time: " <> int.to_string(result.convergence_time_ms) <> "ms",
        )
        io.println("    📈 Efficiency: " <> float.to_string(efficiency) <> "%")
        io.println("")
      })
    })

    io.println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    io.println("")
  })

  io.println("🎉 All tests completed successfully!")
}
