## A static library for common Function-related methods.
class_name FunctionUtils


## A reference anonymous lambda.
static var _anonymous_lambda := func ():
  pass;

## A mutex to help threads manage the throttle queue safely.
static var _throttle_mutex := Mutex.new();

## A dictionary of throttled [Callable]s keyed by their class::method identifier.
static var _throttled_calls := {} as Dictionary[String, _ThrottleCallRecord];


## Call a function [param callable] in deferred mode (i.e., at the end of the current
## frame) with all its arguments contained as an array [param args].
static func callv_deferred(callable: Callable, args := []) -> void:
  var defer_wrapper := func ():
    callable.callv(args);
  defer_wrapper.call_deferred();


## Returns a wrapper function for the [param callable] that, when called, invokes the
## [param callable] in a throttled context over an interval of [param time_sec] seconds. [br]
##
## "Throttled" means that successive calls within the throttle interval are ignored, and
## thus condensed into a single call at the end of the interval. Successive calls can
## update the list of received parameters, though, as the final call will use the ones
## most recently given. [br]
##
## [note]This means all throttle functions are async.[/note] [br]
##
## [note] At most 6 parameters can be accomodated. A function that receives 7
## will likely result in errors.[/note] [br]
##
## [warning]Parameter defaults are not supported. If a function can take 4 arguments, it
## must be given all 4 or it will break.[/warning] [br]
##
## [codeblock] Events.request_draw.connect(FunctionUtils.throttle(draw, 1 / 60.0)); [/codeblock]
##
## [tip]A throttle function can be used to condense requests to redraw the screen from all over
## the program into one call that happens 1/60th of a second later. This pattern is
## functionally similar to the "dirty" flag strategy for optimizing work requests.[/tip]
static func throttle(callable: Callable, time_sec: float) -> Callable:
  if str(callable) == str(_anonymous_lambda):
    push_error("Cannot throttle an anonymous function.");

  var throttle_call := func (a = null, b = null, c = null, d = null, e = null, f = null):
    var call_key := str(callable);
    var already_in_queue := FunctionUtils._throttled_calls.has(call_key);

    var call_record := _ThrottleCallRecord.new();
    call_record.callable = callable;
    call_record.args = [a, b, c, d, e, f];

    # Update the dictionary listing with the most recent Callable (and its most recent
    # argument values).
    _throttle_mutex.lock();
    _throttled_calls.set(call_key, call_record);
    _throttle_mutex.unlock();

    if not already_in_queue:
      _resolve_throttled_call_async(call_key, time_sec);

  return throttle_call;


## Waits for [param time_sec] seconds to pass, then calls and erases the [Callable] found
## under [param key] in the [member _throttled_calls] dictionary.
static func _resolve_throttled_call_async(key: String, time_sec: float) -> void:
  await Engine.get_main_loop().create_timer(time_sec).timeout;

  _throttle_mutex.lock();

  var call_record := _throttled_calls[key];
  _throttled_calls.erase(key);

  var arg_count := call_record.callable.get_argument_count();
  var args := call_record.args.slice(0, arg_count);
  call_record.callable.callv(args);

  _throttle_mutex.unlock();


## A struct to bind callables to a list of arguments.
class _ThrottleCallRecord extends RefCounted:
  var callable: Callable;
  var args := [];
