## A static sub-library to [FunctionUtils] dedicated to the throttle method.
class_name _FunctionUtils_Throttle


## A mutex to help threads manage the throttle queue safely.
static var _throttle_mutex := Mutex.new();

## A dictionary of throttled [Callable]s keyed by their class::method identifier.
static var _throttled_calls := {} as Dictionary[String, _ThrottleCallRecord];


## This is the implementation method for [method FunctionUtils.throttle]. Documentation
## about usage should be recorded there. [br]
##
## Returns a wrapper function to rate limit calls to the specified [param callable] over
## a period of [param time_sec] seconds. The actual call occurs at the end of the time
## interval, and so all [Callable]s returned by this method must be considered async.
static func throttle(callable: Callable, time_sec: float) -> Callable:
  if str(callable) == str(FunctionUtils.anonymous_lambda):
    push_error("Cannot throttle an anonymous function.");

  var throttle_call := func (a = null, b = null, c = null, d = null, e = null, f = null):
    var call_key := str(callable);
    var already_in_queue := _throttled_calls.has(call_key);

    var call_record := _ThrottleCallRecord.new();
    call_record.callable = callable;
    call_record.args = FunctionUtils.reduce_params([a, b, c, d, e, f]);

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
