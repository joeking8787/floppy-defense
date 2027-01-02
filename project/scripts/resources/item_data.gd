class_name ItemData
extends Resource
## Something she carries in her basket.

@export var id: StringName
@export var display_name := ""
## More than one of them, when that sounds different.
@export var many_name := ""
@export var icon: Texture2D
## How many of it an order asks for.
@export var least_wanted := 1
@export var most_wanted := 2
## Friends ask for it once she has sent this many orders.
@export var wanted_after := 0
## Friends only ask for it once this building stands.
@export var made_at: StringName
## And only once that building is this good.
@export var min_tier := 1
## Friends only ask for it once a family has come home from an Expedition.
@export var from_expeditions := false
## Bricks an order pays for each one.
@export var bricks := 5
@export var likelihood := 1.0
## Why each friend needs it, for their card on the Order Board.
@export var reasons: Dictionary[StringName, String] = {}


func in_words(count: int) -> String:
	return many_name if many_name and count != 1 else display_name
