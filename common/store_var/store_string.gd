## An extension of [Store] specific to String values.
class_name StoreString
extends Store


func get_value_async() -> String:
  return await super.get_value_async();
