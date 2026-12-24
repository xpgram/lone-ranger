## The global Store bus.
extends Node


## A value holding the current Player object controlled by this client.
var player_object := StoreObject.new();

## A list of all mirror-copy Player objects currently in play.
var player_copy_entities := StoreArray.new([]);

## The last input event received from the player.
var last_player_input_event := StoreObject.new(PlayerInputEvent.new());
