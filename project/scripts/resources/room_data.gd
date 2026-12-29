class_name RoomData
extends Resource
## A room of Floppy's Cottage. Points and sizes are in squares, from the top left corner of its floor.

@export var size := Vector2i(14, 6)
## Where something can hang. The wall is above the floor, so up there is below zero.
@export var wall_space := Rect2i(0, -4, 14, 4)
## Squares each second.
@export var walk_speed := 3.0
## She comes in and goes out here, and waits here while she decorates.
@export var doormat: Rect2i
## Doorways of later rooms. Nothing may stand there.
@export var kept_free: Array[Rect2i] = []

@export_group("From the start")
## The top left square of each piece of furniture that is there already.
@export var pieces: Dictionary[StringName, Vector2i] = {}
## What waits in the tray.
@export var gifts: Dictionary[StringName, int] = {}
@export var wall: StringName
@export var floor: StringName

@export_group("Walking")
## How far her feet stay from the walls.
@export var from_walls := Vector2(0.5, 0.25)
## How far they stay from the furniture.
@export var from_pieces := Vector2(0.25, 0.1)
## How far beside a piece she stops to look at it.
@export var beside := 0.7
## How close to a piece counts as standing at it.
@export var reach := 0.9

@export_group("Look")
## Only where they are, so they take no picture memory while she is outside.
@export_file("*.webp") var shell := ""
@export_file("*.webp") var doormat_picture := ""
