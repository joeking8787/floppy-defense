class_name BalanceData
extends Resource
## Numbers that shape the pace of the whole game. Times are in seconds.

@export var spawn_interval_start := 3.0
## Time for a sparkle to fly from a Familiar to its target.
@export var sparkle_flight_sec := 0.28
## Longest slice of time the game moves in one frame, so a stutter can't skip things.
@export var max_step_sec := 0.1
@export var autosave_sec := 10.0

@export_group("Until the Familiar House and waves exist")
## Familiars waiting in the tray in a new game, by id.
@export var starter_tray: Array[StringName] = []
## Corrupted Familiars come through the portal in this order, over and over.
@export var arrival_order: Array[StringName] = []
