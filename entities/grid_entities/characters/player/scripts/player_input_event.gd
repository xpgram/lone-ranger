## A struct to consolidate the different kinds of player input into one instruction
## object.
class_name PlayerInputEvent
extends RefCounted


## The name of the input-action pressed.
var action: StringName;

## A 2-axis directional input.
var move_vector: Vector2i;

## The name of an active modifier-action that affects this input event.
var modifiers := [] as Array[StringName];


## Returns a [PlayerInputEvent] representing the [param pressed] button-action input
## given. The modifier property is automatically configured according to whatever
## modifier inputs are presently engaged.
static func create_button(pressed: StringName) -> PlayerInputEvent:
  return create(pressed, Vector2i.ZERO);


## Returns a [PlayerInputEvent] representing the movement input [param vector] given.
## The modifier property is automatically configured according to whatever modifer
## inputs are presently engaged.
static func create_move_vector(vector: Vector2i) -> PlayerInputEvent:
  return create(&'', vector);


## Returns a [PlayerInputEvent] representing the input given. The modifier property is
## automatically configured according to whatever modifer inputs are presently engaged.
static func create(pressed: StringName, dir: Vector2i) -> PlayerInputEvent:
  var event := PlayerInputEvent.new();

  event.action = pressed;
  event.move_vector = dir;

  if Input.is_action_pressed('brace'):
    event.modifiers.append(&'brace');

  return event;
