extends Node2D
## Switches between the title and the game. Its camera keeps the 1180 x 820 design area centred.

const GAME_WORLD := preload("res://scenes/game_world.tscn")

@onready var _title: Node2D = $TitleScreen


func _ready() -> void:
	_title.play_pressed.connect(
		func() -> void:
			var world := GAME_WORLD.instantiate()
			add_child(world)
			move_child(world, _title.get_index())
	)
