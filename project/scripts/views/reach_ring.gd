class_name ReachRing
extends Node2D
## A ring of dots that shows how far a tower reaches.

const DOTS := 48
const DOT := 10.0

var radius := 100.0


func _draw() -> void:
	for i in DOTS:
		var at := Vector2.from_angle(i * TAU / DOTS) * radius
		draw_rect(Rect2(at - Vector2.ONE * (DOT / 2 + 3), Vector2.ONE * (DOT + 6)), Color(0.23, 0.14, 0.22, 0.5))
		draw_rect(Rect2(at - Vector2.ONE * DOT / 2, Vector2.ONE * DOT), Color("fff3a0"))
