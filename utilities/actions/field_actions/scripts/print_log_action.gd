class_name PrintLog_FieldAction
extends FieldAction


func _can_perform(_playbill: FieldActionPlaybill) -> bool:
  return true;


func _perform_async(playbill: FieldActionPlaybill) -> bool:
  print('%s: Using %s at %s...' % [playbill.performer.name, action_name, playbill.target_position]);

  return true;
