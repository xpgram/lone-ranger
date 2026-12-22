## A class to wrap a pure [Callable] to cache its call results and retrieve them when the
## same parameters are given later. [br]
##
## This class maintains a limit on the number of cache entries, and tries to prioritize
## preserving values more frequently requested.
class_name MemoizedCallable
extends RefCounted


const DEFAULT_SIZE_LIMIT := 500;


## The [Callable] that wraps the callable this object was initialized with. Calling this
## method will call the original callable as needed while invoking the output-caching
## system.
var _memoized_callable: Callable;

## A reference to the class that manages the output-value cache for function calls.
var _call_memo: _CallMemo;

## The maximum number of output values that may be cached by the call memo.
var _size_limit: int;



func _init(callable: Callable, size_limit := DEFAULT_SIZE_LIMIT) -> void:
  self._memoized_callable = _memoize(callable);
  self._call_memo = _CallMemo.new();
  self._size_limit = size_limit;


func _notification(what: int) -> void:
  # [FIXME] This is meant to be a destructor, but _notification is never actually called
  #   by Godot.
  prints('MemoizedCallable: _notification called');
  if what == NOTIFICATION_PREDELETE:
    _call_memo.break_linked_list();


## Returns the memozied version of the [Callable] that this [MemoizedCallable] wraps. [br]
##
## This [Callable] may accept up to 6 arguments that match the call signature of the
## wrapped callable. [br]
##
## Ex:
## [codeblock]
## var get_path := memoized_callable.get_callable();
## var path: GridPath = get_path.call(pointA, pointB);
## [/codeblock]
func get_callable() -> Callable:
  return _memoized_callable;


## Returns a [Callable] that wraps a pure [param callable] to maintain a record of its
## input parameters to output values. This [Callable] may accept up to 6 parameters
## that match the call signature of [param callable] when called with `.call(...)` or
## `.callv([lb]...[rb])`.
func _memoize(callable: Callable) -> Callable:
  return func (a = null, b = null, c = null, d = null, e = null, f = null):
    var params := FunctionUtils.reduce_params([a, b, c, d, e, f]);
    var params_key := str(params);

    var output_record: _Output;
    if _call_memo.has_record(params_key):
      output_record = _call_memo.pop_record(params_key);
    else:
      var output: Variant = await callable.callv(params);
      output_record = _Output.new(params_key, output);

    if not _call_memo.empty():
      _call_memo.insert_record_after(output_record, _call_memo.head);
    else:
      _call_memo.insert_first_record(output_record);

    _call_memo.reduce_to_size(_size_limit);

    return output_record.value;


## A class to maintain a dictionary matching function inputs to function outputs. [br]
##
## To keep track of the results most recently accessed, also maintains a linked list of
## those same values.
class _CallMemo:
  ## A dictionary of all the output records in the linked list, keyed by a serialization
  ## of the parameters used to produce them.
  var records := {} as Dictionary[String, _Output];
  ## The first, or newest element in the linked list.
  var head: _Output;
  ## The last, or oldest element in the linked list.
  var tail: _Output;


  ## Returns true if this [_CallMemo] has no output records.
  func empty() -> bool:
    return records.size() == 0;


  ## Returns true if there is a record known by the key [param params_key] in the
  ## dictionary reference for the linked list.
  func has_record(params_key: String) -> bool:
    return records.has(params_key);


  ## Removes the record at [param params_key] from the linked list and returns it.
  ## Pushes an error if there is no record known by the key [param params_key].
  func pop_record(params_key: String) -> _Output:
    if not records.has(params_key):
      push_error("No record with key '%s' exists in this memo." % params_key);

    var record := records[params_key];
    remove_record(record);
    return record;


  ## Removes a [param record] from the linked list.
  func remove_record(record: _Output) -> void:
    # This shifts head and tail, and implicitly sets each to `null` if `record` is the
    # last entry in the linked list.
    if head == record:
      head = record.previous;
    if tail == record:
      tail = record.next;

    records.erase(record.params_key);
    record.join_neighbors();
    record.unlink();


  ## Inserts an element [param to_insert] into the linked list such that it is the only
  ## element of the list. Head and tail will both point to [param to_insert].
  func insert_first_record(to_insert: _Output) -> void:
    if head or tail:
      push_error("This Callable Memo is not empty.");

    records[to_insert.params_key] = to_insert;
    head = to_insert;
    tail = to_insert;


  ## Inserts an element [param to_insert] into the linked list coming after [param target].
  func insert_record_after(to_insert: _Output, target: _Output) -> void:
    records[to_insert.params_key] = to_insert;

    if target.next:
      to_insert.connect_next(target.next);
    to_insert.connect_previous(target);

    if target == head:
      head = to_insert;


  ## Removes elements from the linked list, oldest first, until the list is of a length
  ## less than or equal to the size limit.
  func reduce_to_size(limit: int) -> void:
    limit = limit if limit >= 0 else 0;

    while records.size() > limit:
      drop_oldest();


  ## Disposes the tail element of the linked list, moving the tail reference one element
  ## forward.
  func drop_oldest() -> void:
    if not tail:
      return;
    remove_record(tail);


  ## Dereferences from each other all elements of the function output linked list, freeing
  ## them up for disposal by the [RefCounted] memory system.
  func break_linked_list() -> void:
    prints('hello');
    for record in records.values():
      record.unlink();


## A class to record an output value for some specific set of parameters to a pure (or
## reasonably predictable) function. [br]
##
## Also acts as an element in a linked list, so has methods to manage its neighbors.
class _Output:
  ## The dictionary key this element is held under in the [_CallMemo] it belongs to. [br]
  ## If printing to console, this property is usually the serialized function parameters
  ## that produced the output recorded here.
  var params_key: String;
  ## The recorded value of the function call this object represents.
  var value: Variant;
  ## The next element (towards the head element) of the linked list this is a member of.
  var next: _Output;
  ## The previous element (towards the tail element) of the linked list this is a member of.
  var previous: _Output;


  @warning_ignore("shadowed_variable")
  func _init(params_key: String, value: Variant) -> void:
    self.params_key = params_key;
    self.value = value;


  ## Links this element with [param next_link] such that [param next_link] comes after
  ## this one.
  func connect_next(next_link: _Output) -> void:
    next = next_link;
    if next_link:
      next_link.previous = self;


  ## Links this element with [param previous_link] such that [param previous_link] comes
  ## before this one.
  func connect_previous(previous_link: _Output) -> void:
    self.previous = previous_link;
    if previous_link:
      previous_link.next = self;


  ## Links this element's previous and next links together, thus omitting this one from
  ## the linked list. [br]
  ##
  ## If this element is the head or tail, this method will appropriately set its
  ## neighbor's previous or next property to `null`.
  func join_neighbors() -> void:
    if next:
      next.previous = previous;
    if previous:
      previous.next = next;


  ## Unlinks this element's previous and next properties. [br]
  ##
  ## [note] This element will cease to refer to any neighbors, but its old neighbors will
  ## still refer to this element and must be disconnected separately. [/note]
  func unlink() -> void:
    next = null;
    previous = null;
