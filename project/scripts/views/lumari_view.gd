class_name LumariView
extends Node2D
## A Lumari in its rarity glow. It gets bigger and brighter as it levels up. Its position is where it stands.

const AURA := preload("res://assets/sprites/aura.png")
const GLOW := preload("res://assets/sprites/glow.png")
const SLEEPY := preload("res://assets/sprites/sleepy.png")
const TWINKLES := preload("res://assets/sprites/star.png")
const ASLEEP := Color(0.55, 0.5, 0.72)
## From this level it is drawn with 4 screen pixels for each of its own, instead of 3.
const GROWN_LEVEL := 3
const GROWN := 4.0 / 3

var lumari: Lumari

var _halo := Art.sprite(GLOW)
var _body := Node2D.new()
var _picture := PixelSprite.new()
var _sleepy := Art.sprite(SLEEPY)
var _level := 0
var _bounce: Tween


static func make(for_lumari: Lumari) -> LumariView:
	var view := LumariView.new()
	view.lumari = for_lumari
	return view


func _ready() -> void:
	var aura := Art.sprite(AURA)
	aura.modulate = Color(lumari.color(), 0.95)
	aura.position.y = 4
	add_child(aura)
	add_child(_halo)
	add_child(_body)
	_picture.texture = lumari.kind.sprite_texture
	_picture.hframes = 4
	_body.add_child(_picture)
	_sleepy.position = Vector2(44, -130)
	add_child(_sleepy)
	_grow()


func _process(_delta: float) -> void:
	if lumari.level != _level:
		_grow()
	var asleep := lumari.asleep_left > 0
	_sleepy.visible = asleep
	_body.modulate = ASLEEP if asleep else Color.WHITE
	if asleep and not GameState.calm:
		_sleepy.position.y = -130 + Art.snap(sin(Time.get_ticks_msec() / 400.0) * 8)


func bounce() -> void:
	if _bounce:
		_bounce.kill()
	_body.scale = Vector2.ONE
	_bounce = create_tween()
	_bounce.tween_property(_body, "scale", Vector2(1.12, 1.12), 0.08)
	_bounce.tween_property(_body, "scale", Vector2.ONE, 0.1)


func _grow() -> void:
	_level = lumari.level
	var size := GROWN if _level >= GROWN_LEVEL else 1.0
	_picture.scale = Art.PIXEL_SCALE * size
	_picture.position.y = -lumari.kind.sprite_texture.get_height() * Art.PIXEL * size / 2 + 12
	_halo.position.y = _picture.position.y
	_halo.scale = Art.PIXEL_SCALE * (1 + 0.12 * (_level - 1))
	_halo.modulate = Color(lumari.color(), 0.12 + 0.13 * (_level - 1))
	bounce()
