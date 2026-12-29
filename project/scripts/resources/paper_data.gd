class_name PaperData
extends Resource
## A wallpaper or a floor for Floppy's room. It is paid for once.

@export var id: StringName
@export var display_name := ""
## Only where they are, so they take no picture memory while they aren't on show.
@export_file("*.webp") var picture := ""
## A small piece of it, for its card.
@export_file("*.webp") var swatch := ""
@export var is_floor := false
## In Bricks.
@export var cost := 0
## Where its card is among the others.
@export var number := 0
