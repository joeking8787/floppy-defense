class_name FurnitureData
extends Resource
## A piece of furniture for Floppy's room.

enum Place { STANDS, LIES, HANGS }

@export var id: StringName
@export var display_name := ""
## What shows when she walks up to it.
@export var about := ""
## Only where it is, so it takes no picture memory while she is outside.
@export_file("*.webp") var picture := ""
## How many squares it takes: of the floor, or of the wall when it hangs.
@export var size := Vector2i.ONE
@export var place := Place.STANDS
## In Bricks, for each one. 0 is for what was hers from the start: there is only that one.
@export var cost := 0
## Where its card is among the others.
@export var number := 0
