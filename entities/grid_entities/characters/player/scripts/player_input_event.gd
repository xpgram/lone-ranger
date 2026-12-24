## A struct to consolidate the different kinds of player input into one instruction
## object.
class_name PlayerInputEvent
extends RefCounted


## The name of the input-action pressed.
var pressed_action: StringName;

## A 2-axis directional input.
var move_vector: Vector2i;
