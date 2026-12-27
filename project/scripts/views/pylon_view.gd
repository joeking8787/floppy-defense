class_name PylonView
extends Node2D
## The Ward Pylon, and under it one small light for each it has left. It floats just above its position.

const PYLON := preload("res://assets/painted/battle/ward-pylon.webp")
const GLOW := preload("res://assets/painted/battle/glow.webp")
const SHADOW := preload("res://assets/painted/battle/shadow.webp")
const FRAMES := 3
## Where its crystal is, seen from where it stands.
const CRYSTAL := Vector2(0, -196)
## How far off the ground its point is, and how far it bobs.
const LIFT := 26.0
const BOB := 5.0
## Seal-Light.
const LIGHT_COLOR := Color("8fdcff")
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
	_picture.wear(PYLON, FRAMES)
	add_child(_picture)
	_halo.position = CRYSTAL
	_halo.scale *= 2.4
	add_child(_halo)


func _process(_delta: float) -> void:
	var lights := GameState.battle.lights
	var most := GameState.battle.most_lights
	_picture.loop[0] = 2 if lights == 0 else 1 if lights <= most * 0.4 else 0
	_picture.position.y = height()
	var breath := 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 500.0) * 0.06
	_halo.modulate = Color(LIGHT_COLOR, 0.0 if lights == 0 else 0.3 + 0.45 * lights / most + breath)
	if lights != _shown:
		_shown = lights
		queue_redraw()


## Where its point is now, up and down.
static func height() -> float:
	return -LIFT + (0.0 if GameState.calm else sin(Time.get_ticks_msec() / 900.0) * BOB)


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
		draw_circle(at, LIGHT, LIGHT_COLOR if i < _shown else Color("7d6555"), true, -1, true)
