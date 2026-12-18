## A wrapper-class for signals to give them the ability to catch new connections up to
## speed with the most recent emit of the signal. [br]
##
## You can use this to store information, like the current player object, or the currently
## in-focus UI element, or the player's last-known HP value. [br]
##
## You can also use this as an event gate that only opens after that event has occurred,
## such as when objects need to wait until a service has been created, but never need to
## wait afterward.
class_name InductionSignal
extends RefCounted


# [TODO] Test this class that it even works.
# [TODO] Give the signal method corrolaries appropriate names.


## The default signal to wrap by this class if one is not given.
signal _default_wrapped_signal();

## The wrapped signal to manage.
var _signal: Signal;

## Whether the wrapped signal has been emitted at least once before, in such a way as to suggest "job done".
var _was_emitted := false;

## A collection of the arguments given the last time this signal was emitted.
var _last_emitted_args := [];



func _init(wrapped_signal: Signal = _default_wrapped_signal) -> void:
  _signal = wrapped_signal;


## Reverts the SignalWrapper's properties to initial conditions.
func reset() -> void:
  _was_emitted = false;
  _last_emitted_args = [];


# [TODO] Give an appropriate name; write doc string
##
func connect_(callable: Callable, flags := 0) -> void:
  var connect_err_code := _signal.connect(callable, flags);

  if connect_err_code == OK and _was_emitted:
    # Newly connected listeners are call-deferred to allow them time to finish setting up
    # before being made to respond.
    FunctionUtils.callv_deferred(callable, _last_emitted_args);

    if flags & CONNECT_ONE_SHOT == CONNECT_ONE_SHOT:
      _signal.disconnect(callable);


# [TODO] Give an appropriate name; write doc string
##
func is_connected_(callable: Callable) -> bool:
  return _signal.is_connected(callable);


# [TODO] Give an appropriate name; write doc string
##
func disconnect_(callable: Callable) -> void:
  if _signal.is_connected(callable):
    _signal.disconnect(callable);


# [TODO] Give an appropriate name; write doc string
##
func emit_(args := []) -> void:
  _last_emitted_args = args;
  _was_emitted = true;
  _signal.emit.callv(args);


## Returns the last-emitted values through this signal channel. This async method returns
## only after the signal has been emitted at least once, or in other words, only after
## there are emitted values to return. [br]
##
## This is roughly equivalent to connecting a listener with [CONNECT_ONE_SHOT].
func get_values_async() -> Array:
  if not _was_emitted:
    await _signal;
  return _last_emitted_args;


## Returns only after this signal has been emitted at least once. Similar to
## [method get_values_async], but does not return any values.
func until_emitted() -> void:
  if not _was_emitted:
    await _signal;
