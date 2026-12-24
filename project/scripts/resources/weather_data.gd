class_name WeatherData
extends Resource
## A Glow Weather: how it looks, and the shimmer its wishing stars give a Lumari. Times are in seconds.

@export var id: StringName
@export var display_name := ""
## How often it is this one, compared with the others.
@export var likelihood := 1.0

@export_group("Shimmer")
@export var shimmer_id: StringName
@export var shimmer_name := ""
## Times its power, and its cheering. A shimmer only gives way to one with a bigger number.
@export var shimmer_power := 1.5
## Its sparkles also slow dinosaurs this much.
@export_range(0.0, 1.0) var slow_percent := 0.0
@export var slow_duration := 0.0
## What it does, in her words.
@export var shimmer_about := ""

@export_group("Look")
## Up to 6 colours laid over the grove as bands. The picture is multiplied by them.
@export var sky_tints: Array[Color] = [Color.WHITE]
## What drifts down all over the grove.
@export var mote_texture: Texture2D
@export var mote_frames := 1
@export var mote_colors: Array[Color] = [Color.WHITE]
@export var mote_speed := 60.0
## Up to 6 colours that run around the edge of a shimmering Lumari.
@export var rim_colors: Array[Color] = [Color.WHITE]
## Laid over the Lumari itself. Alpha is how strongly.
@export var body_tint := Color(1, 1, 1, 0)
