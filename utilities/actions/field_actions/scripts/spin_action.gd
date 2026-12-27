class_name Spin_FieldAction
extends FieldAction


func _can_perform(playbill: FieldActionPlaybill) -> bool:
  return (playbill.performer.faced_direction != playbill.orientation);


func _perform_async(playbill: FieldActionPlaybill) -> bool:
  var actor := playbill.performer;

  actor.faced_direction = playbill.orientation;

  if actor is Player2D:
    actor.trigger_idle_animation_state();

  return true;
