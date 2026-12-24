## An extension of [Store] specific to integer values.
class_name StoreInt
extends Store


func get_value_async() -> int:
  return await super.get_value_async();
