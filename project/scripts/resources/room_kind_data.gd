class_name RoomKindData
extends Resource
## What a room of Floppy's Cottage can be. It is only a name for the room: changing it moves and costs nothing.

@export var id: StringName
@export var display_name := ""
@export var about := ""
## What suits it. Nothing is put up by itself.
@export var default_wall: StringName
@export var default_floor: StringName
## She can choose it now.
@export var is_open := true
## Where it comes in the list.
@export var number := 1
