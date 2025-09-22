// Real-time measurement using Erlang's system time
// Equivalent to System.currentTimeMillis() in Java

pub fn current_time_millis() -> Int {
  // Get system time in milliseconds - Erlang system_time(millisecond)
  do_get_time_millis()
}

// Direct call to erlang:system_time(millisecond)
@external(erlang, "timing_ffi", "current_time_millis")
fn do_get_time_millis() -> Int
