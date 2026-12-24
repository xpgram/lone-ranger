## An extension of [Store] specific to boolean values.
class_name StoreBool
extends Store


func get_value_async() -> bool:
  return await super.get_value_async();
