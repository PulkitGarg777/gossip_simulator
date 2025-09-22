import gleam/erlang/atom
import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/list
import gleam/otp/actor
import gleam/result
import worker

pub type BossMsg {
  Start(
    n: Int,
    k: Int,
    work_unit: Int,
    print: Bool,
    reply: process.Subject(Nil),
  )
}

pub fn start() -> actor.StartResult(process.Subject(BossMsg)) {
  actor.new(Nil)
  |> actor.on_message(handle)
  |> actor.start
}

fn handle(state: Nil, msg: BossMsg) -> actor.Next(Nil, BossMsg) {
  case msg {
    Start(n, k, work_unit, print, reply) -> {
      // Early exit when n < k: nothing to print
      case n < k {
        True -> {
          process.send(reply, Nil)
          actor.continue(state)
        }
        False -> {
          let worker_count = int.max(1, erlang_scheduler_count())
          let workers =
            list.range(1, worker_count)
            |> list.map(fn(_) {
              let assert Ok(actor.Started(data: wsub, ..)) = worker.start()
              wsub
            })

          let reply_subject = process.new_subject()

          // Partition start indices [1..n] into chunks of size work_unit
          let starts = list.range(1, n)
          let chunks = chunk(starts, work_unit)

          // Round-robin assign chunks to workers
          chunks
          |> list.index_map(fn(chunk, idx) {
            let w = nth_or_default(workers, idx % worker_count)
            process.send(
              w,
              worker.Work(
                list.first(chunk) |> result.unwrap(0),
                list.length(chunk),
                k,
                reply_subject,
              ),
            )
          })

          // Collect all chunk results and print in order of starts
          let results =
            list.range(1, list.length(chunks))
            |> list.map(fn(_) { process.receive_forever(reply_subject) })
            |> list.flatten
            |> list.sort(int.compare)

          case print {
            True -> results |> list.each(fn(s) { io.println(int.to_string(s)) })
            False -> Nil
          }

          process.send(reply, Nil)
          actor.continue(state)
        }
      }
    }
  }
}

fn nth_or_default(xs: List(a), index: Int) -> a {
  nth_or_default_loop(xs, index, 0)
}

fn nth_or_default_loop(xs: List(a), index: Int, i: Int) -> a {
  case xs {
    [h, ..t] ->
      case i == index {
        True -> h
        False -> nth_or_default_loop(t, index, i + 1)
      }
    [] -> panic as "index out of bounds"
  }
}

fn chunk(xs: List(Int), size: Int) -> List(List(Int)) {
  case size <= 0 {
    True -> [xs]
    False -> list.reverse(chunk_loop(xs, size, []))
  }
}

fn chunk_loop(xs: List(Int), size: Int, acc: List(List(Int))) -> List(List(Int)) {
  case xs {
    [] -> acc
    _ -> {
      let part = take(xs, size)
      let rest = drop(xs, size)
      chunk_loop(rest, size, [part, ..acc])
    }
  }
}

fn take(xs: List(Int), n: Int) -> List(Int) {
  case n <= 0 {
    True -> []
    False ->
      case xs {
        [] -> []
        [h, ..t] -> [h, ..take(t, n - 1)]
      }
  }
}

fn drop(xs: List(Int), n: Int) -> List(Int) {
  case n <= 0 {
    True -> xs
    False ->
      case xs {
        [] -> []
        [_h, ..t] -> drop(t, n - 1)
      }
  }
}

@external(erlang, "erlang", "system_info")
fn erlang_system_info(a: atom.Atom) -> Int

fn erlang_scheduler_count() -> Int {
  erlang_system_info(atom.create("schedulers_online"))
}
