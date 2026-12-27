## A [FieldAction] that always refuses to assume behavior control.
class_name Null_FieldAction
extends FieldAction


func _can_perform(_playbill: FieldActionPlaybill) -> bool:
  return false;


func _perform_async(_playbill: FieldActionPlaybill) -> bool:
  return false;
