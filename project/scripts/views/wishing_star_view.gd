class_name WishingStarView
extends Node2D
## A wishing star: its shadow shows where it will land, then it falls, bounces and twinkles until it fades.

const STAR := preload("res://assets/painted/battle/wishing-star.webp")
const SHADOW := preload("res://assets/painted/battle/shadow.webp")
const GLOW := preload("res://assets/painted/battle/glow.webp")
const FALL_FROM := Vector2(210, -640)
const REST := Vector2(0, -54)
const LEAVING_SOON_SEC := 2.0

var star: Weather.Star

var _shadow := Art.sprite(SHADOW)
var _glow := Art.sprite(GLOW)
var _picture := Art.sprite(STAR)
var _landed := false
var _time := 0.0


static func make(for_star: Weather.Star) -> WishingStarView:
	var view := WishingStarView.new()
	view.star = for_star
	return view


func _ready() -> void:
	add_child(_shadow)
	_glow.modulate = Color(star.kind.rim_colors[0], 0.55)
	add_child(_glow)
	_glow.scale *= 1.5
	_picture.material = Shimmer.material(star.kind, 1)
	add_child(_picture)
	_process(0)


func _process(delta: float) -> void:
	_time += delta
	var falling := clampf(star.fall_left / Catalog.balance.star_fall_sec, 0, 1)
	_shadow.modulate = Color(Art.SHADE, 0.5 - 0.3 * falling)
	_shadow.scale = Vector2.ONE * Art.unit(SHADOW) * (1 - 0.5 * falling)
	_picture.position = REST + FALL_FROM * falling
	if star.has_landed():
		if not _landed:
			_landed = true
			_time = 0
			add_child(Burst.make(REST, star.kind.rim_colors, 10))
		if not GameState.calm:
			_picture.position.y -= absf(sin(_time * 3.2)) * 14
			_picture.rotation = sin(_time * 1.6) * 0.15
		if star.left < LEAVING_SOON_SEC:
			modulate.a = 0.6 + 0.4 * cos(_time * 9)
	_glow.position = _picture.position
