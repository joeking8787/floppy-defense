class_name FootRing
extends Node2D
## A coloured ring under someone's feet, brighter for the one who goes alone.

var color := Color.WHITE
var is_chosen := false:
	set(value):
		if value != is_chosen:
			is_chosen = value
			queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(0, -4), 0, Vector2(1, 0.42))
	draw_arc(Vector2.ZERO, 46, 0, TAU, 40, Color("3a2a34", 0.45), 11, true)
	draw_arc(Vector2.ZERO, 46, 0, TAU, 40, Color(color, 1.0 if is_chosen else 0.8), 10 if is_chosen else 6, true)
