## An extension of [Store] specific to float values.
class_name StoreFloat
extends Store


func get_value_async() -> float:
  return await super.get_value_async();
