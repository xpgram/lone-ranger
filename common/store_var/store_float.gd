## An extension of [StoreVariant] specific to float values.
class_name StoreFloat
extends StoreVariant


func get_value_async() -> float:
  return await super.get_value_async();
