import gleeunit
import simple_simulator

pub fn main() {
  gleeunit.main()
}

pub fn test_gossip_simulation() {
  let result =
    simple_simulator.run_simulation(
      10,
      simple_simulator.Full,
      simple_simulator.Gossip,
    )
  assert result > 0
}

pub fn test_pushsum_simulation() {
  let result =
    simple_simulator.run_simulation(
      10,
      simple_simulator.Line,
      simple_simulator.PushSum,
    )
  assert result > 0
}

pub fn test_full_topology() {
  let result =
    simple_simulator.run_simulation(
      5,
      simple_simulator.Full,
      simple_simulator.Gossip,
    )
  assert result > 0
}

pub fn test_line_topology() {
  let result =
    simple_simulator.run_simulation(
      5,
      simple_simulator.Line,
      simple_simulator.PushSum,
    )
  assert result > 0
}
