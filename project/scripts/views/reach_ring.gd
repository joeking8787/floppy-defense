class_name ReachRing
extends Node2D
## A ring of dots that shows how far a tower reaches.

const DOTS := 48
const DOT := 6.0

var radius := 100.0


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(1, 0.95, 0.65, 0.14))
	for i in DOTS:
		var at := Vector2.from_angle(i * TAU / DOTS) * radius
		draw_circle(at, DOT + 3, Color(0.29, 0.2, 0.15, 0.55), true, -1, true)
		draw_circle(at, DOT, Color("fff3a0"), true, -1, true)
