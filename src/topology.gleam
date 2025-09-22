// Network topology implementations
import gleam/list
import types.{
  type NetworkTopology, type Topology, Full, Grid2D, Grid3D, Imp3D, Line,
  NetworkTopology,
}

pub fn create_topology(topology: Topology, num_nodes: Int) -> NetworkTopology {
  let connections = case topology {
    Full -> create_full_topology(num_nodes)
    Grid2D -> create_2d_grid_topology(num_nodes)
    Grid3D -> create_3d_grid_topology(num_nodes)
    Line -> create_line_topology(num_nodes)
    Imp3D -> create_imperfect_3d_topology(num_nodes)
  }

  NetworkTopology(connections: connections, num_nodes: num_nodes)
}

fn create_full_topology(num_nodes: Int) -> List(List(Int)) {
  list.range(0, num_nodes - 1)
  |> list.map(fn(node_id) {
    list.range(0, num_nodes - 1)
    |> list.filter(fn(n) { n != node_id })
  })
}

fn create_2d_grid_topology(num_nodes: Int) -> List(List(Int)) {
  // Calculate 2D grid dimensions (square root, rounded up)
  let grid_size = calculate_2d_grid_size(num_nodes)
  let total_grid_nodes = grid_size * grid_size

  list.range(0, total_grid_nodes - 1)
  |> list.map(fn(node_id) {
    let x = node_id % grid_size
    let y = node_id / grid_size

    let neighbors =
      []
      |> add_2d_neighbor_if_valid(x - 1, y, grid_size)
      |> add_2d_neighbor_if_valid(x + 1, y, grid_size)
      |> add_2d_neighbor_if_valid(x, y - 1, grid_size)
      |> add_2d_neighbor_if_valid(x, y + 1, grid_size)

    neighbors
  })
}

fn create_3d_grid_topology(num_nodes: Int) -> List(List(Int)) {
  // Calculate grid dimensions (cube root, rounded up)
  let grid_size = calculate_3d_grid_size(num_nodes)
  let total_grid_nodes = grid_size * grid_size * grid_size

  list.range(0, total_grid_nodes - 1)
  |> list.map(fn(node_id) {
    let x = node_id % grid_size
    let y = { node_id / grid_size } % grid_size
    let z = node_id / { grid_size * grid_size }

    let neighbors =
      []
      |> add_neighbor_if_valid(x - 1, y, z, grid_size)
      |> add_neighbor_if_valid(x + 1, y, z, grid_size)
      |> add_neighbor_if_valid(x, y - 1, z, grid_size)
      |> add_neighbor_if_valid(x, y + 1, z, grid_size)
      |> add_neighbor_if_valid(x, y, z - 1, grid_size)
      |> add_neighbor_if_valid(x, y, z + 1, grid_size)

    neighbors
  })
}

fn calculate_3d_grid_size(num_nodes: Int) -> Int {
  // Calculate cube root and round up - simplified approach
  case num_nodes {
    0 -> 0
    1 -> 1
    _ -> find_cube_root(num_nodes, 1)
  }
}

fn calculate_2d_grid_size(num_nodes: Int) -> Int {
  // Calculate square root and round up - simplified approach
  case num_nodes {
    0 -> 0
    1 -> 1
    _ -> find_square_root(num_nodes, 1)
  }
}

fn find_square_root(num_nodes: Int, size: Int) -> Int {
  case size * size >= num_nodes {
    True -> size
    False -> find_square_root(num_nodes, size + 1)
  }
}

fn find_cube_root(num_nodes: Int, size: Int) -> Int {
  case size * size * size >= num_nodes {
    True -> size
    False -> find_cube_root(num_nodes, size + 1)
  }
}

fn add_2d_neighbor_if_valid(
  neighbors: List(Int),
  x: Int,
  y: Int,
  grid_size: Int,
) -> List(Int) {
  case x >= 0 && x < grid_size && y >= 0 && y < grid_size {
    True -> list.append(neighbors, [x + { y * grid_size }])
    False -> neighbors
  }
}

fn add_neighbor_if_valid(
  neighbors: List(Int),
  x: Int,
  y: Int,
  z: Int,
  grid_size: Int,
) -> List(Int) {
  case
    x >= 0
    && x < grid_size
    && y >= 0
    && y < grid_size
    && z >= 0
    && z < grid_size
  {
    True ->
      list.append(neighbors, [
        x + { y * grid_size } + { z * { grid_size * grid_size } },
      ])
    False -> neighbors
  }
}

fn create_line_topology(num_nodes: Int) -> List(List(Int)) {
  list.range(0, num_nodes - 1)
  |> list.map(fn(node_id) {
    let neighbors =
      list.append(
        add_if_valid(node_id - 1, num_nodes),
        add_if_valid(node_id + 1, num_nodes),
      )

    neighbors
  })
}

fn create_imperfect_3d_topology(num_nodes: Int) -> List(List(Int)) {
  let grid_neighbors = create_3d_grid_topology(num_nodes)

  // Add one random neighbor to each node
  list.range(0, num_nodes - 1)
  |> list.map(fn(node_id) {
    let base = case get_at_index(grid_neighbors, node_id) {
      Ok(ns) -> ns
      Error(_) -> []
    }

    // Choose an extra neighbor deterministically but different per node
    let candidate = { node_id * 7 + 3 } % num_nodes
    let extra = case candidate == node_id {
      True -> { candidate + 1 } % num_nodes
      False -> candidate
    }

    // Avoid duplicates
    case contains(base, extra) {
      True -> base
      False -> list.append(base, [extra])
    }
  })
}

fn get_at_index(list_: List(a), index: Int) -> Result(a, Nil) {
  case list_ {
    [head, ..tail] ->
      case index {
        0 -> Ok(head)
        _ -> get_at_index(tail, index - 1)
      }
    [] -> Error(Nil)
  }
}

fn contains(list_: List(Int), item: Int) -> Bool {
  case list_ {
    [head, ..tail] ->
      case head == item {
        True -> True
        False -> contains(tail, item)
      }
    [] -> False
  }
}

fn add_if_valid(neighbor: Int, num_nodes: Int) -> List(Int) {
  case neighbor >= 0 && neighbor < num_nodes {
    True -> [neighbor]
    False -> []
  }
}
