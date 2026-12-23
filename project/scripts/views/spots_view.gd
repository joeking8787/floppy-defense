class_name SpotsView
extends Node2D
## Marks the squares where something can go, and how far a Familiar would reach from there.

const OPEN := preload("res://assets/sprites/spot-open.png")
const CLOSED := preload("res://assets/sprites/spot-closed.png")
const DOT := 8.0

var _open: Array[Vector2] = []
var _closed: Array[Vector2] = []
var _reach_center := Vector2.ZERO
var _reach := 0.0


func show_spots(open: Array[Vector2], closed: Array[Vector2]) -> void:
	_open = open
	_closed = closed
	queue_redraw()


## Draws a dotted circle. A radius of 0 takes it away.
func show_reach(center: Vector2, radius: float) -> void:
	_reach_center = center
	_reach = radius
	queue_redraw()


func _draw() -> void:
	for spots: Array in [[_open, OPEN], [_closed, CLOSED]]:
		var texture: Texture2D = spots[1]
		var size := texture.get_size() * Art.PIXEL
		for middle: Vector2 in spots[0]:
			draw_texture_rect(texture, Rect2(middle - size / 2, size), false)
	if _reach <= 0:
		return
	var dots := roundi(_reach * TAU / 30)
	for i in dots:
		var point := _reach_center + Vector2.from_angle(i * TAU / dots) * _reach
		draw_rect(Rect2(point.snappedf(Art.PIXEL), Vector2.ONE * DOT), Color("fff6c0"))
