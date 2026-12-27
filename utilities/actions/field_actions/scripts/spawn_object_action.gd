## A dev-only spell to spawn some object at some location. [br]
##
## An implementing script must assign [member object_scene] during resource
## duplication or the casting of this [FieldAction] will fail.
class_name SpawnObject_FieldAction
extends FieldAction


const _scene_cast_audio := preload('uid://dje6ncwpv7kxg');


var object_scene: PackedScene;


func _can_perform(playbill: FieldActionPlaybill) -> bool:
  return (
    not ActionUtils.place_is_obstructed(playbill.target_position)
  );


func _perform_async(playbill: FieldActionPlaybill) -> bool:
  ActionUtils.play_cast_animation(playbill.performer, playbill.orientation);
  AudioBus.play_audio_scene(_scene_cast_audio);

  if not object_scene:
    return true;

  var object := object_scene.instantiate() as GridObject;

  # [FIXME] This adds the object to the PlayerModule instead of the entities node.
  playbill.performer.add_sibling(object);
  playbill.performer.get_parent().move_child(object, 0);

  object.grid_position = playbill.target_position;

  return true;
