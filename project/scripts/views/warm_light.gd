class_name WarmLight
extends Node2D
## Soft gold light at lamps and windows. It is a picture of a glow, not a real light, so it costs next to nothing.
## Hung from the lamp or the building it shines from, so it sorts with it and never lies over whoever stands in front.

const GLOW := preload("res://assets/painted/battle/glow.webp")
const GOLD := Color("ffb850")
## Redder, for a fire or candles against a pale wall, where gold would only turn white.
const AMBER := Color("ffa940")
## How strong it is around a lantern or a window, and on the ground.
const SHINES := 0.42
const ON_GROUND := 0.26
## It drifts by this much, this slowly, and never flickers.
const DRIFT := 0.05
const DRIFT_SEC := 7.0
## The pool of light under a lamp, in the world.
const POOL := Vector2(400, 150)

## From 0 to 1, for windows that light up.
var lit := 1.0

var _strength := SHINES
var _color := GOLD
var _lights: Array[Rect2] = []

static var _adding: CanvasItemMaterial


func _init() -> void:
	if not _adding:
		_adding = CanvasItemMaterial.new()
		_adding.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = _adding


## Each of `lights` is the room one takes up, in pixels of the picture, or of one frame of it.
static func hang(sprite: Sprite2D, lights: Array[Rect2], strength := 1.0, color := GOLD) -> WarmLight:
	var made := WarmLight.new()
	made._color = color
	made._lights = lights
	made._strength = SHINES * strength
	made.position = sprite.offset - sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes) / 2
	made._shine()
	sprite.add_child(made)
	return made


## For the ground under everyone. add_pool() puts light on it.
static func on_ground(strength := 1.0, color := GOLD) -> WarmLight:
	var made := WarmLight.new()
	made._color = color
	made._strength = ON_GROUND * strength
	made._shine()
	return made


func add_pool(at: Vector2, size := POOL) -> void:
	_lights.append(Rect2(at - size / 2, size))
	queue_redraw()


func _process(_delta: float) -> void:
	_shine()


func _shine() -> void:
	var drift := 0.0 if GameState.calm else DRIFT * sin(Time.get_ticks_msec() / 1000.0 / DRIFT_SEC * TAU)
	modulate = Color(_color, _strength * lit * (1 + drift))
	visible = lit > 0


func _draw() -> void:
	for light in _lights:
		draw_texture_rect(GLOW, light, false)
