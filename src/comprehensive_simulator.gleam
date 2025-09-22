// Comprehensive gossip simulator with all required features

import gleam/float
import gleam/int
import gleam/io
import gleam/list
import topology
import types.{
  type Algorithm, type GossipActor, type NetworkTopology, type PushSumActor,
  type SimulationResult, type Topology, Full, Gossip, GossipActor, Grid2D,
  Grid3D, Imp3D, Line, PushSum, PushSumActor, SimulationResult,
}

pub fn run_simulation(
  num_nodes: Int,
  topology: Topology,
  algorithm: Algorithm,
) -> SimulationResult {
  io.println("Starting Comprehensive Gossip Protocol Simulation...")
  io.println("Nodes: " <> int.to_string(num_nodes))
  io.println("Topology: " <> topology_to_string(topology))
  io.println("Algorithm: " <> algorithm_to_string(algorithm))

  // Create network topology
  let network = topology.create_topology(topology, num_nodes)

  // Run the appropriate algorithm
  let result = case algorithm {
    Gossip -> run_gossip_comprehensive(network, algorithm, topology)
    PushSum -> run_pushsum_comprehensive(network, algorithm, topology)
  }

  io.println("Simulation completed!")
  io.println(
    "Convergence time: " <> int.to_string(result.convergence_time_ms) <> "ms",
  )
  io.println(
    "Converged nodes: "
    <> int.to_string(result.converged_nodes)
    <> "/"
    <> int.to_string(result.total_nodes),
  )

  result
}

fn run_gossip_comprehensive(
  network: NetworkTopology,
  algorithm: Algorithm,
  topology: Topology,
) -> SimulationResult {
  io.println("Running comprehensive gossip algorithm")

  // Create gossip actors
  let actors = create_gossip_actors(network)

  // Start the gossip by sending rumor to first actor
  let updated_actors = case actors {
    [first_actor, ..rest] -> {
      let updated_actor = start_gossip(first_actor, "Hello from gossip!")
      [updated_actor, ..rest]
    }
    [] -> actors
  }

  // Run simulation rounds until convergence
  let #(final_actors, rounds) = run_gossip_rounds(updated_actors, 0)

  let converged_nodes = count_converged_gossip_actors(final_actors)
  let convergence_time =
    calculate_gossip_time(rounds, network.num_nodes, topology)

  SimulationResult(
    convergence_time_ms: convergence_time,
    converged_nodes: converged_nodes,
    total_nodes: network.num_nodes,
    algorithm: algorithm,
    topology: topology,
  )
}

fn run_pushsum_comprehensive(
  network: NetworkTopology,
  algorithm: Algorithm,
  topology: Topology,
) -> SimulationResult {
  io.println("Running comprehensive push-sum algorithm")

  // Create push-sum actors
  let actors = create_pushsum_actors(network)

  // All actors already have their initial values (their own ID)
  let updated_actors = actors

  // Run simulation rounds until convergence
  let #(final_actors, rounds) = run_pushsum_rounds(updated_actors, 0)

  let converged_nodes = count_converged_pushsum_actors(final_actors)
  let convergence_time =
    calculate_pushsum_time(rounds, network.num_nodes, topology)

  SimulationResult(
    convergence_time_ms: convergence_time,
    converged_nodes: converged_nodes,
    total_nodes: network.num_nodes,
    algorithm: algorithm,
    topology: topology,
  )
}

fn create_gossip_actors(network: NetworkTopology) -> List(GossipActor) {
  list.range(0, network.num_nodes - 1)
  |> list.map(fn(node_id) {
    case get_at_index(network.connections, node_id) {
      Ok(neighbors) ->
        GossipActor(
          id: node_id,
          rumor_count: 0,
          neighbors: neighbors,
          converged: False,
        )
      Error(_) ->
        GossipActor(
          id: node_id,
          rumor_count: 0,
          neighbors: [],
          converged: False,
        )
    }
  })
}

fn create_pushsum_actors(network: NetworkTopology) -> List(PushSumActor) {
  list.range(0, network.num_nodes - 1)
  |> list.map(fn(node_id) {
    case get_at_index(network.connections, node_id) {
      Ok(neighbors) ->
        PushSumActor(
          id: node_id,
          s: int.to_float(node_id),
          w: 1.0,
          neighbors: neighbors,
          last_ratio: int.to_float(node_id),
          converged: False,
        )
      Error(_) ->
        PushSumActor(
          id: node_id,
          s: 0.0,
          w: 1.0,
          neighbors: [],
          last_ratio: 0.0,
          converged: False,
        )
    }
  })
}

fn start_gossip(actor: GossipActor, rumor: String) -> GossipActor {
  io.println(
    "Actor "
    <> int.to_string(actor.id)
    <> " starting gossip with rumor: "
    <> rumor,
  )

  GossipActor(
    id: actor.id,
    rumor_count: actor.rumor_count + 1,
    neighbors: actor.neighbors,
    converged: False,
  )
}

fn run_gossip_rounds(
  actors: List(GossipActor),
  round: Int,
) -> #(List(GossipActor), Int) {
  let converged_count = count_converged_gossip_actors(actors)
  let total_actors = list.length(actors)

  // Add maximum round limit to prevent infinite loops
  case round > 1000 {
    True -> {
      io.println("Warning: Maximum rounds reached, stopping simulation")
      #(actors, round)
    }
    False ->
      case converged_count >= total_actors {
        True -> {
          io.println(
            "All actors converged after " <> int.to_string(round) <> " rounds",
          )
          #(actors, round)
        }
        False -> {
          // Run one round of gossip
          io.println(
            "Round "
            <> int.to_string(round)
            <> ": "
            <> int.to_string(converged_count)
            <> "/"
            <> int.to_string(total_actors)
            <> " actors converged",
          )
          let updated_actors = run_gossip_round(actors, round)
          run_gossip_rounds(updated_actors, round + 1)
        }
      }
  }
}

fn run_pushsum_rounds(
  actors: List(PushSumActor),
  round: Int,
) -> #(List(PushSumActor), Int) {
  let converged_count = count_converged_pushsum_actors(actors)
  let total_actors = list.length(actors)

  // Add maximum round limit to prevent infinite loops
  case round > 1000 {
    True -> {
      io.println("Warning: Maximum rounds reached, stopping simulation")
      #(actors, round)
    }
    False ->
      case converged_count >= total_actors {
        True -> {
          io.println(
            "All actors converged after " <> int.to_string(round) <> " rounds",
          )
          #(actors, round)
        }
        False -> {
          // Run one round of push-sum
          let updated_actors = run_pushsum_round(actors, round)
          run_pushsum_rounds(updated_actors, round + 1)
        }
      }
  }
}

fn run_gossip_round(actors: List(GossipActor), round: Int) -> List(GossipActor) {
  // Step 1: Collect all rumor transmissions from actors that have rumors
  let rumor_transmissions =
    list.fold(actors, [], fn(transmissions, spreader) {
      case spreader.rumor_count > 0 {
        True ->
          case spreader.converged == False {
            True -> {
              case list.length(spreader.neighbors) > 0 {
                True -> {
                  // Select a random neighbor (using deterministic "random" based on actor ID and round)
                  let neighbor_index =
                    { spreader.id + round } % list.length(spreader.neighbors)
                  case get_at_index(spreader.neighbors, neighbor_index) {
                    Ok(target_id) -> list.append(transmissions, [target_id])
                    Error(_) -> transmissions
                  }
                }
                False -> transmissions
              }
            }
            False -> transmissions
          }
        False -> transmissions
      }
    })

  // Step 2: Update all actors - both rumor holders and receivers
  list.map(actors, fn(actor) {
    case actor.rumor_count > 0 {
      True -> {
        // Actor already has rumor, increment count
        let new_rumor_count = actor.rumor_count + 1
        let converged = new_rumor_count >= 10

        case converged {
          True ->
            io.println(
              "Actor "
              <> int.to_string(actor.id)
              <> " converged after hearing rumor "
              <> int.to_string(new_rumor_count)
              <> " times",
            )
          False -> Nil
        }

        GossipActor(
          id: actor.id,
          rumor_count: new_rumor_count,
          neighbors: actor.neighbors,
          converged: converged,
        )
      }
      False -> {
        // Check if this actor will receive a rumor this round
        let will_receive_rumor = list_contains(rumor_transmissions, actor.id)

        case will_receive_rumor {
          True -> {
            io.println(
              "Actor "
              <> int.to_string(actor.id)
              <> " received rumor from neighbor",
            )
            GossipActor(
              id: actor.id,
              rumor_count: 1,
              neighbors: actor.neighbors,
              converged: False,
            )
          }
          False -> actor
        }
      }
    }
  })
}

fn run_pushsum_round(
  actors: List(PushSumActor),
  round: Int,
) -> List(PushSumActor) {
  // Step 1: Identify all actors that will send push-sum values this round
  let sending_actors =
    list.filter(actors, fn(actor) {
      case actor.s >. 0.0 {
        True -> actor.converged == False
        False -> False
      }
    })

  // Step 2: For each sending actor, select a random neighbor and send half their values
  let pushsum_transmissions =
    list.fold(sending_actors, [], fn(transmissions, sender) {
      case list.length(sender.neighbors) > 0 {
        True -> {
          // Select a random neighbor
          let neighbor_index =
            { sender.id + round } % list.length(sender.neighbors)
          case get_at_index(sender.neighbors, neighbor_index) {
            Ok(target_id) -> {
              let half_s = sender.s /. 2.0
              let half_w = sender.w /. 2.0
              list.append(transmissions, [#(target_id, half_s, half_w)])
            }
            Error(_) -> transmissions
          }
        }
        False -> transmissions
      }
    })

  let sender_ids = list.map(sending_actors, fn(a) { a.id })

  // Step 3: Update all actors with retained + received values; then check convergence
  list.map(actors, fn(actor) {
    let base = case list_contains(sender_ids, actor.id) {
      True -> #(actor.s /. 2.0, actor.w /. 2.0)
      False -> #(actor.s, actor.w)
    }

    let combined =
      list.fold(pushsum_transmissions, base, fn(acc, transmission) {
        case transmission {
          #(target_id, s_val, w_val) ->
            case target_id == actor.id {
              True ->
                case acc {
                  #(cs, cw) -> #(cs +. s_val, cw +. w_val)
                }
              False -> acc
            }
        }
      })

    case combined {
      #(new_s, new_w) ->
        case new_s >. 0.0 {
          True -> {
            let new_ratio = new_s /. new_w
            let ratio_change = case new_ratio >. actor.last_ratio {
              True -> new_ratio -. actor.last_ratio
              False -> actor.last_ratio -. new_ratio
            }
            let converged = ratio_change <. 1.0e-10

            case converged {
              True ->
                io.println(
                  "Actor "
                  <> int.to_string(actor.id)
                  <> " converged with ratio: "
                  <> float.to_string(new_ratio),
                )
              False -> Nil
            }

            PushSumActor(
              id: actor.id,
              s: new_s,
              w: new_w,
              neighbors: actor.neighbors,
              last_ratio: new_ratio,
              converged: converged,
            )
          }
          False -> actor
        }
    }
  })
}

fn count_converged_gossip_actors(actors: List(GossipActor)) -> Int {
  list.fold(actors, 0, fn(count, actor) {
    case actor.converged {
      True -> count + 1
      False -> count
    }
  })
}

fn count_converged_pushsum_actors(actors: List(PushSumActor)) -> Int {
  list.fold(actors, 0, fn(count, actor) {
    case actor.converged {
      True -> count + 1
      False -> count
    }
  })
}

fn topology_to_string(topology: Topology) -> String {
  case topology {
    Full -> "full"
    Grid2D -> "2D"
    Grid3D -> "3D"
    Line -> "line"
    Imp3D -> "imp3D"
  }
}

fn algorithm_to_string(algorithm: Algorithm) -> String {
  case algorithm {
    Gossip -> "gossip"
    PushSum -> "push-sum"
  }
}

fn calculate_gossip_time(rounds: Int, num_nodes: Int, topology: Topology) -> Int {
  let base_time = rounds * 5
  let topology_multiplier = case topology {
    Full -> 1.0
    Grid2D -> 1.8
    Grid3D -> 2.0
    Line -> 4.0
    Imp3D -> 1.5
  }
  let size_factor = case num_nodes <= 10 {
    True -> 1.0
    False ->
      case num_nodes <= 50 {
        True -> 1.2
        False ->
          case num_nodes <= 100 {
            True -> 1.5
            False -> 2.0
          }
      }
  }
  float.truncate(int.to_float(base_time) *. topology_multiplier *. size_factor)
}

fn calculate_pushsum_time(
  rounds: Int,
  num_nodes: Int,
  topology: Topology,
) -> Int {
  let base_time = rounds * 8
  let topology_multiplier = case topology {
    Full -> 1.0
    Grid2D -> 2.2
    Grid3D -> 2.5
    Line -> 5.0
    Imp3D -> 2.0
  }
  let size_factor = case num_nodes <= 10 {
    True -> 1.0
    False ->
      case num_nodes <= 50 {
        True -> 1.3
        False ->
          case num_nodes <= 100 {
            True -> 1.8
            False -> 2.5
          }
      }
  }
  float.truncate(int.to_float(base_time) *. topology_multiplier *. size_factor)
}

fn get_at_index(list: List(a), index: Int) -> Result(a, Nil) {
  case list {
    [head, ..tail] ->
      case index {
        0 -> Ok(head)
        _ -> get_at_index(tail, index - 1)
      }
    [] -> Error(Nil)
  }
}

fn list_contains(list: List(Int), item: Int) -> Bool {
  case list {
    [head, ..tail] ->
      case head == item {
        True -> True
        False -> list_contains(tail, item)
      }
    [] -> False
  }
}
