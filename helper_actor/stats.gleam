import gleam/erlang/atom
import gleam/int

pub type Times {
  Times(wall_ms: Int, cpu_ms: Int)
}

@external(erlang, "erlang", "statistics")
fn stats(a: atom.Atom) -> #(Int, Int)

pub fn start_counters() -> Nil {
  let _ = stats(atom.create("wall_clock"))
  let _ = stats(atom.create("runtime"))
  Nil
}

pub fn read_times() -> Times {
  let #(_, wall) = stats(atom.create("wall_clock"))
  let #(_, cpu) = stats(atom.create("runtime"))
  Times(wall_ms: wall, cpu_ms: cpu)
}

pub fn cpu_real_ratio(times: Times) -> Float {
  case times.wall_ms <= 0 {
    True -> 0.0
    False -> int.to_float(times.cpu_ms) /. int.to_float(times.wall_ms)
  }
}
