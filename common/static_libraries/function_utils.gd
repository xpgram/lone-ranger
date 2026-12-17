## A static library for common Function-related methods.
class_name FunctionUtils


## Call a function [param callable] in deferred mode (i.e., at the end of the current
## frame) with all its arguments contained as an array [param args].
static func callv_deferred(callable: Callable, args := []) -> void:
  var defer_wrapper := func ():
    callable.callv(args);
  defer_wrapper.call_deferred();
