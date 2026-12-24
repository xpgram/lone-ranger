## An extension of [Store] specific to Object values. [br]
##
## 'Object' is naturally inspecific, so calls to get the value of this [Store] should
## always be accompanied by a type-hint.
##
## [codeblock] var player := await player_store.get_value_async() as Player; [/codeblock]
class_name StoreObject
extends Store


func get_value_async() -> Object:
  return await super.get_value_async();
