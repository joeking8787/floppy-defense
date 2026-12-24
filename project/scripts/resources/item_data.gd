class_name ItemData
extends Resource
## Something she carries in her basket.

@export var id: StringName
@export var display_name := ""
@export var icon: Texture2D
## How many of it an order asks for.
@export var least_wanted := 1
@export var most_wanted := 2
## Friends ask for it once she has sent this many orders.
@export var wanted_after := 0
## Bricks an order pays for each one.
@export var bricks := 5
@export var likelihood := 1.0
