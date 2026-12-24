class_name PuffBar
extends Node2D
## How much puff someone who holds dinosaurs has left. Only there when some is gone.

const SIZE := Vector2(96, 12)

var grip: Grip

var _fill := ColorRect.new()


func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color("241a35")
	back.position = Vector2(-SIZE.x / 2 - 4, -4)
	back.size = SIZE + Vector2(8, 8)
	add_child(back)
	_fill.position = Vector2(-SIZE.x / 2, 0)
	add_child(_fill)
	for part: Control in [back, _fill]:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	visible = grip != null and grip.dizzy_left <= 0 and grip.puff < grip.most_puff
	if visible:
		var share := grip.puff / grip.most_puff
		_fill.size = Vector2(Art.snap(SIZE.x * share), SIZE.y)
		_fill.color = Color("8fe07a") if share > 0.35 else Color("ffb84a")
