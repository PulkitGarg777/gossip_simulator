//// Integer math helpers
//// This module intentionally not named `math` to avoid Erlang `math` collision.

pub const module_name_workaround: Nil = Nil

pub fn isqrt(n: Int) -> Int {
  case n <= 0 {
    True -> 0
    False -> isqrt_binary(n, 1, n)
  }
}

fn isqrt_binary(n: Int, low: Int, high: Int) -> Int {
  case low > high {
    True -> high
    False -> {
      let mid = { low + high } / 2
      let square = mid * mid
      case square == n {
        True -> mid
        False ->
          case square < n {
            True -> isqrt_binary(n, mid + 1, high)
            False -> isqrt_binary(n, low, mid - 1)
          }
      }
    }
  }
}

pub fn is_perfect_square(n: Int) -> Bool {
  case n < 0 {
    True -> False
    False -> {
      let r = isqrt(n)
      r * r == n
    }
  }
}

// Sum of consecutive squares from a to a+k-1
// Uses formula: sum_{i=0}^{k-1} (a+i)^2 = k*a^2 + a*k*(k-1) + (k-1)k(2k-1)/6
pub fn sum_consecutive_squares(start: Int, k: Int) -> Int {
  case k <= 0 {
    True -> 0
    False -> {
      let k_i = k
      let a = start
      let term1 = k_i * a * a
      let term2 = a * k_i * { k_i - 1 }
      let term3_div6 = { { k_i - 1 } * k_i * { 2 * k_i - 1 } } / 6
      term1 + term2 + term3_div6
    }
  }
}
