// Command line argument parsing using Erlang's init:get_plain_arguments
import gleam/list

pub fn args() -> List(String) {
  get_plain_arguments()
  |> list.map(charlist_to_string)
}

@external(erlang, "init", "get_plain_arguments")
fn get_plain_arguments() -> List(Charlist)

// Convert charlist to string
@external(erlang, "unicode", "characters_to_binary")
fn charlist_to_string(charlist: Charlist) -> String

pub type Charlist
