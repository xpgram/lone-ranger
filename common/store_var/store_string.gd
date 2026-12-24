## An extension of [StoreVariant] specific to String values.
class_name StoreString
extends StoreVariant


func get_value_async() -> String:
  return await super.get_value_async();
