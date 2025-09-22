import argv
import boss
import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/option
import gleam/otp/actor
import gleam/result
import stats

const default_work_unit: Int = 5000

pub fn main() -> Nil {
  let args = argv.args()
  case args {
    [n_str, k_str] -> run(n_str, k_str, option.None)
    [n_str, k_str, wu_str] -> run(n_str, k_str, option.Some(wu_str))
    _ -> Nil
  }
}

fn run(
  n_str: String,
  k_str: String,
  work_unit_override: option.Option(String),
) -> Nil {
  let n_res = int.parse(n_str)
  let k_res = int.parse(k_str)
  case n_res, k_res {
    Ok(n_ok), Ok(k_ok) -> {
      let work_unit = case work_unit_override {
        option.Some(s) -> result.unwrap(int.parse(s), default_work_unit)
        option.None -> default_work_unit
      }
      stats.start_counters()
      let assert Ok(actor.Started(data: ctrl, ..)) = boss.start()
      let done = process.new_subject()
      process.send(ctrl, boss.Start(n_ok, k_ok, work_unit, False, done))
      let _ = process.receive_forever(done)
      let times = stats.read_times()
      let wall_ms = case times.wall_ms {
        0 -> 1
        _ -> times.wall_ms
      }
      let ratio_times_1000 =
        result.unwrap(int.divide(times.cpu_ms * 1000, wall_ms), 0)
      io.println("REAL TIME (ms): " <> int.to_string(times.wall_ms))
      io.println("CPU TIME (ms):  " <> int.to_string(times.cpu_ms))
      io.println("CPU/REAL ratio (x1000): " <> int.to_string(ratio_times_1000))
      Nil
    }
    _, _ -> Nil
  }
}
