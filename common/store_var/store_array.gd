## An extension of [StoreVariant] specific to arrays. [br]
##
## This class offers a number of methods that wrap common Array methods, either to notify
## Store listeners or just for convenience, but anything not covered here can be accessed
## directly with the [member value] property. Just note that any changes made that do not
## involve assigning [member value] should probably be followed by a call to
## [method notify_listeners]. [br]
##
## Also, any method whose purpose is to add elements to the array is written to first
## assign the array if it hasn't been already. This means you can do in one call (and
## signal emission) what you might otherwise have done in two. [br]
##
## [codeblock]
##  store.value = [];     # emits a signal
##  store.append(bullet); # emits a signal
##
##  store.append(bullet); # emits only 1 signal
## [/codeblock]
##
## However, this does not mean you have no responsibility to check against the list you
## are manipulating. Methods like [method pop_back] will still raise an error if you try
## to use them before assignment.
class_name StoreArray
extends StoreVariant


func get_value_async() -> Array:
  return await super.get_value_async();


## Emits the value changed signal for this Store.
func notify_listeners() -> void:
  _value_changed.emit(self.value);


## Self-assigns a list to append to if one doesn't exist.
@warning_ignore("shadowed_variable_base_class")
func append(value: Variant) -> void:
  push_back(value);


## Self-assigns a list to append to if one doesn't exist.
func append_array(array: Array) -> void:
  if not super.is_assigned():
    self.value = array;
  else:
    self.value.append_array(array);
    notify_listeners();


@warning_ignore("shadowed_variable_base_class")
func erase(value: Variant) -> void:
  self.value.erase(value);
  notify_listeners();


func find(what: Variant, from: int = 0) -> int:
  return self.value.find(what, from);


func rfind(what: Variant, from: int = -1) -> int:
  return self.value.rfind(what, from);


func find_custom(method: Callable, from: int = 0) -> int:
  return self.value.find_custom(method, from);


func rfind_custom(method: Callable, from: int = -1) -> int:
  return self.value.rfind_custom(method, from);


@warning_ignore("shadowed_variable_base_class")
func has(value: Variant) -> bool:
  return self.value.has(value);


## Self-assigns a list to insert into if one doesn't exist.
@warning_ignore("shadowed_variable_base_class")
func insert(position: int, value: Variant) -> int:
  var was_assigned := self.is_assigned();

  var self_array: Array = (
    self.value if was_assigned
    else []
  );

  var err = self_array.insert(position, value);
  self.value = self_array;

  if was_assigned:
    notify_listeners();

  return err;


func is_empty() -> bool:
  return self.value.is_empty();


func pop_at(position: int) -> Variant:
  var element = self.value.pop_at(position);
  notify_listeners();
  return element;


func pop_back() -> Variant:
  var element = self.value.pop_back();
  notify_listeners();
  return element;


func pop_front() -> Variant:
  var element = self.value.pop_front();
  notify_listeners();
  return element;


## Self-assigns a list to push_back into if one doesn't exist.
@warning_ignore("shadowed_variable_base_class")
func push_back(value: Variant) -> void:
  if not super.is_assigned():
    self.value = [value];
  else:
    self.value.push_back(value);
    notify_listeners();


## Self-assigns a list to push_front into if one doesn't exist.
@warning_ignore("shadowed_variable_base_class")
func push_front(value: Variant) -> void:
  if not super.is_assigned():
    self.value = [value];
  else:
    self.value.push_front(value);
    notify_listeners();


func remove_at(position: int) -> void:
  self.value.remove_at(position);
  notify_listeners();


@warning_ignore("shadowed_variable")
func resize(size: int) -> int:
  var err = self.value.resize(size);
  notify_listeners();
  return err;


func reverse() -> void:
  self.value.reverse();
  notify_listeners();


func shuffle() -> void:
  self.value.shuffle();
  notify_listeners();


func size() -> int:
  return self.value.size();


func sort() -> void:
  self.value.sort();
  notify_listeners();


## For tips on usage, see Array.sort_custom(). [br]
##
## The callable signature should match the one below, where the method returns true if the
## current order (a, then b) is already correct.
##
## [codeblock] func sort_ascending(a, b) -> bool; [/codeblock]
func sort_custom(callable: Callable) -> void:
  self.value.sort_custom(callable);
  notify_listeners();
