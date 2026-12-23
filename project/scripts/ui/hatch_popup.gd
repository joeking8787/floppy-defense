class_name HatchPopup
extends Control
## An egg wobbles, starts to glow in a colour, and opens. Nobody knows the rarity until the glow comes.

signal opened

const EGG := preload("res://assets/sprites/egg.png")
const GLOW := preload("res://assets/sprites/glow.png")
const EGGS: Array[Texture2D] = [
	preload("res://assets/sprites/egg-common.png"),
	preload("res://assets/sprites/egg-rare.png"),
	preload("res://assets/sprites/egg-epic.png"),
	preload("res://assets/sprites/egg-legendary.png"),
]
const PIXEL := Vector2(8, 8)
const MIDDLE := Vector2(590, 420)

var _lumari: Lumari


func _init(lumari: Lumari) -> void:
	_lumari = lumari
	z_index = 100
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.1, 0.18, 0.7)
	shade.position = PaperPopup.EVERYWHERE.position
	shade.size = PaperPopup.EVERYWHERE.size
	add_child(shade)
	var glow := Art.sprite(GLOW)
	glow.position = MIDDLE
	glow.scale = PIXEL
	glow.modulate = Color(1, 1, 1, 0.3)
	add_child(glow)
	var egg := PixelSprite.new()
	egg.texture = EGG
	egg.hframes = 4
	egg.loop = [0, 1, 2, 3]
	egg.blinks = false
	egg.scale = PIXEL
	egg.position = MIDDLE
	add_child(egg)

	var tween := create_tween()
	for strength: float in [16, 24]:
		_wobble(tween, egg, strength)
		tween.tween_interval(0.18)
	tween.tween_callback(
		func() -> void:
			egg.texture = EGGS[_lumari.rarity]
			glow.modulate = Color(_lumari.color(), 0.8)
			add_child(Burst.make(MIDDLE, [_lumari.color(), Color.WHITE] as Array[Color], 14))
	)
	tween.tween_property(glow, "scale", PIXEL * (1.3 + 0.5 * _lumari.rarity), 0.35)
	_wobble(tween, egg, 32)
	tween.tween_property(egg, "scale", PIXEL * Vector2(1.25, 1.25), 0.12)
	tween.tween_callback(
		func() -> void:
			opened.emit()
			queue_free()
	)


func _wobble(tween: Tween, egg: Node2D, strength: float) -> void:
	for side: float in [-1, 1, -1, 1, 0]:
		tween.tween_property(egg, "position:x", MIDDLE.x + side * strength, 0.06)
