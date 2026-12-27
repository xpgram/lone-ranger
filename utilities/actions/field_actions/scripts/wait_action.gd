## The "non-action" action. Do nothing.
class_name Wait_FieldAction
extends FieldAction


func _can_perform(_playbill: FieldActionPlaybill) -> bool:
  return true;


func _perform_async(_playbill: FieldActionPlaybill) -> bool:
  return true;
