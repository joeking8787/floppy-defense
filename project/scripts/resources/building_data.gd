class_name BuildingData
extends Resource
## A place at the Academy she can walk up to: a building, a garden bed, the Order Board or the Portal Circle.
## Points and sizes are in tiles of the map.

## What happens there.
enum Job { LATER, HALL, ORDERS, PORTAL, GROW, MAKE, HOME }

@export var id: StringName
@export var display_name := ""
@export var job := Job.LATER
## A few words for her: what it does, or what will happen here one day.
@export var about := ""

@export_group("On the map")
## The middle of its bottom edge.
@export var foot: Vector2
## What nobody can walk through.
@export var footprint: Rect2i
## Where she stands to use it.
@export var door: Vector2
## Lies on the ground, so nobody walks behind it.
@export var is_flat := false

@export_group("Look")
## Side by side: cracked, scaffold and built. A place that grows things has its growth instead, and others one picture.
@export var sprite_texture: Texture2D
@export var frames := 3
@export var bubble: Texture2D
@export var keeper_texture: Texture2D
@export var keeper_at: Vector2

@export_group("Building it")
@export var starts_built := false
@export var build_cost := 0
## Students who move in.
@export var students: Array[Texture2D] = []

@export_group("Growing")
@export var grows: StringName
@export var grow_sec := 30.0
@export var harvest := 1
