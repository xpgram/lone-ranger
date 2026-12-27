class_name HeartItem_FieldAction
extends FieldAction


func _can_perform(playbill: FieldActionPlaybill) -> bool:
  var actor: GridEntity = playbill.performer;
  var health := Component.getc(actor, HealthComponent) as HealthComponent;

  return (
    playbill.target_position == actor.grid_position
    and health
    and health.value < health.maximum
  );


func _perform_async(playbill: FieldActionPlaybill) -> bool:
  var actor := playbill.performer;
  var health := Component.getc(actor, HealthComponent) as HealthComponent;

  if health == null:
    return true;

  health.value += 2;

  return true;
