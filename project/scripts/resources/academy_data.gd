class_name AcademyData
extends Resource
## Numbers that shape the Academy. Times are in seconds, distances in tiles.

@export_group("Walking")
@export var walk_speed := 7.0
@export var student_speed := 2.4
## How close to a door counts as standing at it.
@export var door_reach := 1.1
## She has walked away once she is this far from it.
@export var leave_reach := 2.2

@export_group("Moving places")
## How close to the edge of the screen a dragged place moves the view too, in the design's pixels, and how fast at most.
@export var edge_width := 120.0
@export var edge_speed := 30.0

@export_group("Growing")
## How often a harvest is golden, where one can be, and how many times as much it gives then.
@export_range(0.0, 1.0) var golden_chance := 0.1
@export var golden_times := 2

@export_group("Orders")
@export var order_slots := 3
## What an order pays on top of its items.
@export var order_bricks := 10
@export var order_stars := 1
## How often an order asks for two different things.
@export var two_things_chance := 0.35
@export var first_from: StringName
@export var first_needs: Dictionary[StringName, int] = {}

@export_group("Building")
## Academy stars that bring each level, starting with level 1.
@export var level_stars: Array[int] = [0, 5, 15]
@export var build_sec := 10.0
@export var queue_slots := 3
