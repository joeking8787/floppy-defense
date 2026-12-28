class_name FurnitureData
extends Resource
## A piece of furniture for Floppy's room.

@export var id: StringName
@export var display_name := ""
## What shows when she walks up to it.
@export var about := ""
## Only where it is, so it takes no picture memory while she is outside.
@export_file("*.webp") var picture := ""
## How many squares of the floor it stands on.
@export var size := Vector2i.ONE
