class_name LanternView
extends Node2D
## The Glow Lantern, and under it one small light for each it has left. Its position is where it stands.

const LANTERN := preload("res://assets/painted/battle/lantern.webp")
const GLOW := preload("res://assets/painted/battle/glow.webp")
const SHADOW := preload("res://assets/painted/battle/shadow.webp")
const FRAMES := 3
## Where its light is, seen from where it stands.
const FLAME := Vector2(0, -168)
const ROWS := 2
const LIGHT := 5.0
const GAP := 15.0
const TOP := 16.0

var _picture := PosedSprite.new()
var _halo := Art.sprite(GLOW)
var _shown := -1


func _ready() -> void:
	var shadow := Art.sprite(SHADOW)
	shadow.modulate = Art.SHADE
	shadow.position.y = -6
	add_child(shadow)
	_picture.wear(LANTERN, FRAMES)
	add_child(_picture)
	_halo.position = FLAME
	_halo.scale *= 2.4
	add_child(_halo)


func _process(_delta: float) -> void:
	var lights := GameState.battle.lights
	var most := GameState.battle.most_lights
	_picture.loop[0] = 2 if lights == 0 else 1 if lights <= most * 0.4 else 0
	var breath := 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 500.0) * 0.06
	_halo.modulate = Color(1, 0.88, 0.45, 0.0 if lights == 0 else 0.2 + 0.4 * lights / most + breath)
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
	var size := Vector2(per_row, ROWS) * GAP
	var area := Rect2(Vector2(-size.x / 2, TOP), size)
	LittleBar.draw_rounded(self, area.grow(5), Color("4a3426"), 14)
	for i in most:
		var at := area.position + (Vector2(i % per_row, i / per_row) + Vector2(0.5, 0.5)) * GAP
		draw_circle(at, LIGHT, Color("ffe27a") if i < _shown else Color("7d6555"), true, -1, true)
