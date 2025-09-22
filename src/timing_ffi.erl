-module(timing_ffi).
-export([current_time_millis/0]).

% Get current system time in milliseconds
% Equivalent to System.currentTimeMillis() in Java
current_time_millis() ->
    erlang:system_time(millisecond).
