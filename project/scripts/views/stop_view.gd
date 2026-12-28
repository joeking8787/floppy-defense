class_name StopView
extends Node2D
## A Ward Pylon or a crate on an Expedition. Its position is where it stands. The rules call the pylons lanterns.

const CRATE := preload("res://assets/painted/small/crate.webp")
const RING := 46.0
const SMALLER := 0.62
## Next to the one in a battle.
const PYLON_SIZE := 0.8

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
	var shadow := Art.sprite(PylonView.SHADOW)
	shadow.modulate = Art.SHADE
	shadow.position.y = -4
	add_child(shadow)
	_picture = Art.sprite(CRATE, 2) if is_crate else Art.sprite(PylonView.PYLON, PylonView.FRAMES)
	_picture.scale *= SMALLER if is_crate else PYLON_SIZE
	_picture.offset.y = -_picture.texture.get_height() / 2.0
	add_child(_picture)
	if is_crate:
		shadow.scale *= 1.2
	else:
		_halo = Art.sprite(PylonView.GLOW)
		_halo.position = PylonView.CRYSTAL * PYLON_SIZE
		_halo.scale *= 2.2
		add_child(_halo)


func _process(_delta: float) -> void:
	if is_crate:
		_picture.frame = 1 if stop.done else 0
		return
	_picture.frame = 0 if stop.done else 1 if stop.progress > 0 else 2
	_picture.position.y = PylonView.height() * PYLON_SIZE
	var breath := 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 500.0) * 0.06
	_halo.modulate = Color(PylonView.LIGHT_COLOR, 0.75 + breath if stop.done else stop.progress * 0.4)
	queue_redraw()


## A ring round its foot that closes while someone lights it.
func _draw() -> void:
	if is_crate or stop.done or stop.progress <= 0:
		return
	draw_ring(self, stop.progress)


## Also for a pylon that is being built, see PortalView.
static func draw_ring(on: CanvasItem, share: float) -> void:
	on.draw_set_transform(Vector2(0, -4), 0, Vector2(1.6, 0.7))
	on.draw_arc(Vector2.ZERO, RING, 0, TAU, 40, Color("4a3426", 0.5), 14, true)
	on.draw_arc(Vector2.ZERO, RING, -PI / 2, -PI / 2 + TAU * share, 40, PylonView.LIGHT_COLOR, 9, true)


func hop() -> void:
	if GameState.calm:
		return
	var full := _picture.scale
	var tween := create_tween()
	tween.tween_property(_picture, "scale", full * Vector2(1.12, 0.9), 0.08)
	tween.tween_property(_picture, "scale", full * Vector2(0.95, 1.08), 0.1)
	tween.tween_property(_picture, "scale", full, 0.12)
