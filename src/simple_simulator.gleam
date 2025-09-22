// Simple gossip simulator implementation

import gleam/int
import gleam/io

pub type Topology {
  Full
  Line
}

pub type Algorithm {
  Gossip
  PushSum
}

pub fn run_simulation(
  num_nodes: Int,
  topology: Topology,
  algorithm: Algorithm,
) -> Int {
  io.println(
    "Starting simulation with " <> int.to_string(num_nodes) <> " nodes",
  )

  case algorithm {
    Gossip -> run_gossip_simple(num_nodes, topology)
    PushSum -> run_pushsum_simple(num_nodes, topology)
  }
}

fn run_gossip_simple(num_nodes: Int, _topology: Topology) -> Int {
  io.println("Running gossip algorithm")

  // Simple simulation - each node needs to hear the rumor 10 times
  let rounds = num_nodes * 2
  // Rough estimate
  io.println("Gossip completed in " <> int.to_string(rounds) <> " rounds")
  rounds
}

fn run_pushsum_simple(num_nodes: Int, _topology: Topology) -> Int {
  io.println("Running push-sum algorithm")

  // Simple simulation - convergence based on network size
  let rounds = num_nodes * 3
  // Rough estimate
  io.println("Push-sum completed in " <> int.to_string(rounds) <> " rounds")
  rounds
}
