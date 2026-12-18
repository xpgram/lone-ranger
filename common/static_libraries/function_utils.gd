## A static library for common Function-related methods.
class_name FunctionUtils


# [TODO] Test that .throttle() actually works.


## A reference anonymous lambda.
static var _anonymous_lambda := func ():
  pass;

## A mutex to help threads manage the throttle queue safely.
static var _throttle_mutex := Mutex.new();

## A dictionary of throttled [Callable]s keyed by their class::method identifier.
static var _throttled_calls := {} as Dictionary[String, Callable];


## Call a function [param callable] in deferred mode (i.e., at the end of the current
## frame) with all its arguments contained as an array [param args].
static func callv_deferred(callable: Callable, args := []) -> void:
  var defer_wrapper := func ():
    callable.callv(args);
  defer_wrapper.call_deferred();


## Returns the [param callable] wrapped in a throttle-callable that triggers the throttle
## queue every time it's invoked. This has the effect of condensing multiple calls to the
## same function into one call made, using the most recent argument bindings, after
## [param time_sec] seconds have elapsed. [br]
##
## For example, if 200 components all over a program emit an Event called "queue_draw"
## because they have updated the screen and want to see those changes reflected, but we
## do not want to call the listener `draw()` 200 times, you might throttle the draw
## requests over an interval of 1/60th a second and then draw once at the end of that
## interval. [br]
##
## [codeblock]FunctionUtils.throttle(draw, 0.0166);[/codeblock]
static func throttle(callable: Callable, time_sec: float) -> Callable:
  if str(callable) == str(FunctionUtils._anonymous_lambda):
    push_error("Cannot throttle an anonymous function.");

  var throttle_call := func ():
    var call_key := str(callable);
    var already_in_queue := FunctionUtils._throttled_calls.has(call_key);

    # Update the dictionary listing with the most current Callable (and its most current
    # argument bindings).
    _throttle_mutex.lock();
    FunctionUtils._throttled_calls.set(call_key, callable);
    _throttle_mutex.unlock();

    if not already_in_queue:
      FunctionUtils._resolve_throttled_call_async(call_key, time_sec);

  return throttle_call;


## Waits for [param time_sec] seconds to pass, then calls and erases the [Callable] found
## under [param key] in the [member _throttled_calls] dictionary.
static func _resolve_throttled_call_async(key: String, time_sec: float) -> void:
  await Engine.get_main_loop().create_timer(time_sec).timeout;

  FunctionUtils._throttle_mutex.lock();

  var callable := FunctionUtils._throttled_calls[key];
  callable.call();
  FunctionUtils._throttled_calls.erase(key);

  FunctionUtils._throttle_mutex.unlock();
