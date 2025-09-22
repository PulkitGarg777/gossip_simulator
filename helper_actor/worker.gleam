import gleam/erlang/process
import gleam/list
import gleam/otp/actor
import int_math

pub type WorkerMsg {
  Work(range_start: Int, count: Int, k: Int, reply: process.Subject(List(Int)))
}

pub fn start() -> actor.StartResult(process.Subject(WorkerMsg)) {
  actor.new(Nil)
  |> actor.on_message(handle)
  |> actor.start
}

fn handle(state: Nil, msg: WorkerMsg) -> actor.Next(Nil, WorkerMsg) {
  case msg {
    Work(range_start, count, k, reply) -> {
      let ends_at = range_start + count - 1
      let results =
        list.range(range_start, ends_at)
        |> list.filter(fn(s) {
          let sum = int_math.sum_consecutive_squares(s, k)
          int_math.is_perfect_square(sum)
        })
      process.send(reply, results)
      actor.continue(state)
    }
  }
}
