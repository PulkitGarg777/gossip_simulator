// Core types for the gossip simulator

pub type Topology {
  Full
  Grid2D
  Grid3D
  Line
  Imp3D
}

pub type Algorithm {
  Gossip
  PushSum
}

// Simulation configuration
pub type SimulationConfig {
  SimulationConfig(num_nodes: Int, topology: Topology, algorithm: Algorithm)
}

// Simulation results
pub type SimulationResult {
  SimulationResult(
    convergence_time_ms: Int,
    converged_nodes: Int,
    total_nodes: Int,
    algorithm: Algorithm,
    topology: Topology,
  )
}

// Network topology data
pub type NetworkTopology {
  NetworkTopology(connections: List(List(Int)), num_nodes: Int)
}

// Actor states for simulation
pub type GossipActor {
  GossipActor(id: Int, rumor_count: Int, neighbors: List(Int), converged: Bool)
}

pub type PushSumActor {
  PushSumActor(
    id: Int,
    s: Float,
    w: Float,
    neighbors: List(Int),
    last_ratio: Float,
    converged: Bool,
  )
}
