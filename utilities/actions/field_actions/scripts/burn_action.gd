class_name Burn_FieldAction
extends FieldAction


const _burn_audio_scene := preload('uid://x6flo6meb5s1');


func _can_perform(_playbill: FieldActionPlaybill) -> bool:
  return true;


func _perform_async(playbill: FieldActionPlaybill) -> bool:
  ActionUtils.play_cast_animation(playbill.performer, playbill.orientation);
  Events.one_shot_sound_emitted.emit(_burn_audio_scene);

  var entities := Grid.get_entities(playbill.target_position);
  var health_components := Component.get_all(entities, HealthComponent);

  for health: HealthComponent in health_components:
    health.value -= 1;

  return true;
