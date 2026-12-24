class_name StopView
extends Node2D
## A lantern or a crate on an Expedition. Its position is where it stands.

const CRATE := preload("res://assets/painted/small/crate.webp")
const RING := 46.0
const SMALLER := 0.62

var stop: Expedition.Stop
var is_crate := false

var _picture: Sprite2D
var _halo: Sprite2D


static func make(for_stop: Expedition.Stop, crate := false) -> StopView:
	var view := StopView.new()
	view.stop = for_stop
	view.is_crate = crate
	return view


func _ready() -> void:
	var shadow := Art.sprite(LanternView.SHADOW)
	shadow.modulate = Art.SHADE
	shadow.position.y = -4
	add_child(shadow)
	_picture = Art.sprite(CRATE, 2) if is_crate else Art.sprite(LanternView.LANTERN, LanternView.FRAMES)
	_picture.scale *= SMALLER if is_crate else 0.8
	_picture.offset.y = -_picture.texture.get_height() / 2.0
	add_child(_picture)
	if is_crate:
		shadow.scale *= 1.2
	else:
		_halo = Art.sprite(LanternView.GLOW)
		_halo.position = LanternView.FLAME * 0.8
		_halo.scale *= 2.2
		add_child(_halo)


func _process(_delta: float) -> void:
	if is_crate:
		_picture.frame = 1 if stop.done else 0
		return
	_picture.frame = 0 if stop.done else 1 if stop.progress > 0 else 2
	var breath := 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 500.0) * 0.06
	_halo.modulate = Color(1, 0.88, 0.45, 0.55 + breath if stop.done else stop.progress * 0.4)
	queue_redraw()


## A ring round its foot that closes while someone lights it.
func _draw() -> void:
	if is_crate or stop.done or stop.progress <= 0:
		return
	draw_set_transform(Vector2(0, -4), 0, Vector2(1.6, 0.7))
	draw_arc(Vector2.ZERO, RING, 0, TAU, 40, Color("4a3426", 0.5), 14, true)
	draw_arc(Vector2.ZERO, RING, -PI / 2, -PI / 2 + TAU * stop.progress, 40, Color("ffe27a"), 9, true)


func hop() -> void:
	if GameState.calm:
		return
	var full := _picture.scale
	var tween := create_tween()
	tween.tween_property(_picture, "scale", full * Vector2(1.12, 0.9), 0.08)
	tween.tween_property(_picture, "scale", full * Vector2(0.95, 1.08), 0.1)
	tween.tween_property(_picture, "scale", full, 0.12)
