class_name LanternView
extends Node2D
## The Glow Lantern, with one small light for each it has left.

const LANTERN := preload("res://assets/sprites/lantern.png")
const GLOW := preload("res://assets/sprites/glow.png")
const ROWS := 2
const LIGHT := 8.0
const GAP := 12.0

var _picture := Art.sprite(LANTERN, 3)
var _halo := Art.sprite(GLOW)
var _shown := -1


func _ready() -> void:
	_halo.position.y = 8
	_halo.scale *= 1.8
	add_child(_halo)
	add_child(_picture)


func _process(_delta: float) -> void:
	var lights := GameState.battle.lights
	var most := GameState.battle.most_lights
	_picture.frame = 2 if lights == 0 else 1 if lights <= most * 0.4 else 0
	var breath := 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 500.0) * 0.06
	_halo.modulate = Color(1, 0.88, 0.45, 0.0 if lights == 0 else 0.15 + 0.35 * lights / most + breath)
	if lights != _shown:
		_shown = lights
		queue_redraw()


func shake() -> void:
	var tween := create_tween()
	for side: float in [12, -12, 8, -8, 0]:
		tween.tween_property(_picture, "position:x", side, 0.05)


func _draw() -> void:
	var most := GameState.battle.most_lights
	var per_row := ceili(float(most) / ROWS)
	var corner := Vector2(-per_row * GAP / 2 - 4, -156)
	draw_rect(Rect2(corner - Vector2(4, 4), Vector2(per_row * GAP + 12, ROWS * GAP + 12)), Color("3a2438"))
	for i in most:
		var at := corner + Vector2(i % per_row, i / per_row) * GAP + Vector2(4, 4)
		draw_rect(Rect2(at, Vector2(LIGHT, LIGHT)), Color("ffe27a") if i < _shown else Color("6a5570"))
