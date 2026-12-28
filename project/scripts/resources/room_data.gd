class_name RoomData
extends Resource
## A room of Floppy's Cottage. Points and sizes are in squares, from the top left corner of its floor.

@export var size := Vector2i(14, 6)
## Squares each second.
@export var walk_speed := 3.0
## Where she stands when she comes in.
@export var start: Vector2
## She goes out here.
@export var doormat: Rect2i
## Doorways of later rooms. Nothing may stand there.
@export var kept_free: Array[Rect2i] = []
## The top left square of each piece of furniture.
@export var pieces: Dictionary[StringName, Vector2i] = {}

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
@export_file("*.webp") var wall := ""
@export_file("*.webp") var floor := ""
@export_file("*.webp") var window := ""
@export_file("*.webp") var doormat_picture := ""
## The middle of the window's bottom edge. The wall is above the floor, so up there is below zero.
@export var window_at: Vector2
