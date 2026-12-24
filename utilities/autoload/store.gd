## The global Store bus.
extends Node


## A value holding the current Player object controlled by this client.
var player_object := StoreObject.new();

## A list of all mirror-copy Player objects currently in play.
var player_copy_entities := StoreArray.new([]);
