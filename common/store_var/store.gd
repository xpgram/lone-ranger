## A class to allow reactive access to a value. [br]
##
## Listeners can connect to a [Store] value and be immediately (but asynchronously)
## updated with its current value, in addition to any changes made to that value later. [br]
##
## Store values can also be "unassigned", and will withhold value updates and retrievals
## until a value has been assigned. Assignment is awaitable simply by awaiting the
## [method get_value_async] method. This is useful for creating process gates that wait
## until a value exists before proceeding. [br]
##
## An example of this gate usage: Some Nodes may depend on access to a globally accessible
## Player object, but may not know at their time of creation whether a player object
## exists. A [Store] value (in a global Store bus) makes it easy to wait for that player
## object to be created before trying to reference any of its properties.
class_name Store
extends RefCounted


const NO_VALUE := {};


## Emitted when this [Store]'s value changes.
signal _value_changed(value: Variant);

## The held value of this [Store]. [br]
##
## This property is not reactive and may be in its unassigned state. It is recommended
## to use [method get_value_async] to retrieve this value instead. [br]
##
## This property is made public, however, for easier set behaviors, such as with the
## add-assignment operator '+='. [br]
##
## [codeblock]
##  store_int.value += 1;
##  var new_value := await store_int.get_value_async();
## [/codeblock]
var value: Variant:
  set(new_value):
    if is_same(value, new_value):
      return;

    value = new_value;
    _value_changed.emit(self.value);


func _init(initial_value: Variant = NO_VALUE) -> void:
  value = initial_value;


## Returns true if this [Store] has been assigned a value.
func is_assigned() -> bool:
  return not is_same(value, NO_VALUE);


## Returns only after this [Store] has been assigned.
func until_assigned_async() -> void:
  if not is_assigned():
    await _value_changed;


## Returns the value of this [Store], but only after one has been assigned.
func get_value_async() -> Variant:
  await until_assigned_async();
  return value;


## Connects the specified [param callable] to a signal emitted when this [Store]'s value
## changes. Optional [param flags] may be added to configure the connection's behavior (see
## `Object.ConnectFlags` constants). [br]
##
## [param callable] should have the following function signature, where the type of the
## value accepted corrosponds with the type of value being stored:
## [codeblock] func listener(value: Variant); [/codeblock]
##
## If this store's value has been set at least once before this method was called, the
## specified [param callable] will be called immediately.
func connect_to_value(callable: Callable, flags := 0) -> void:
  var connect_err_code: int = self._value_changed.connect(callable, flags);

  if connect_err_code == OK and is_assigned():
    # Newly connected listeners are call_deferred to allow them time to finish setting up
    # before being made to respond.
    callable.call_deferred(value);

    if flags & CONNECT_ONE_SHOT:
      _value_changed.disconnect(callable);


## Returns `true` if the specified [param callable] is connect to this [Store].
func is_connected_to_value(callable: Callable) -> bool:
  return _value_changed.is_connected(callable);


## Disconnects the specified [param callable] from this [Store]. Does [b]not[/b]
## generate an error if the connection did not exist.
func disconnect_from_value(callable: Callable) -> void:
  if _value_changed.is_connected(callable):
    _value_changed.disconnect(callable);
