## A static library for common Function-related methods.
class_name FunctionUtils


## A reference anonymous lambda.
static var anonymous_lambda := func ():
  pass;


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
  return _FunctionUtils_Throttle.throttle(callable, time_sec);
