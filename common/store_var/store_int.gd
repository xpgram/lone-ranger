## An extension of [StoreVariant] specific to integer values.
class_name StoreInt
extends StoreVariant


func get_value_async() -> int:
  return await super.get_value_async();
