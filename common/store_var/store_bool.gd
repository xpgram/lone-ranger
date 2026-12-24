## An extension of [StoreVariant] specific to boolean values.
class_name StoreBool
extends StoreVariant


func get_value_async() -> bool:
  return await super.get_value_async();
