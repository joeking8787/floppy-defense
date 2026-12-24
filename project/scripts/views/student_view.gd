class_name StudentView
extends Node2D
## A student who strolls between the dorm, the Hall, the café and the library, and has something on their mind.

const SHADOW := preload("res://assets/sprites/shadow.png")
const STOPS: Array[StringName] = [&"hall", &"cafe", &"library"]
const THOUGHTS: Array[Texture2D] = [
	preload("res://assets/sprites/academy/bubble-heart.png"),
	preload("res://assets/sprites/academy/bubble-moss-muffin.png"),
	preload("res://assets/sprites/academy/bubble-star-sap.png"),
	preload("res://assets/sprites/academy/bubble-talk.png"),
]
const NEAR := 2.6
const HOP_SEC := 0.34
const HOP_HEIGHT := 12.0
const TILE := AcademyWorld.TILE

var walker := AcademyWalker.new()

var _home: Vector2
var _next := 0
var _rest_left := 0.0
var _hop := 0.0
var _picture := PixelSprite.new()
var _bubble := Art.sprite(THOUGHTS[0])
var _greeting_left := 0.0


static func make(texture: Texture2D, home: Vector2, number: int) -> StudentView:
	var view := StudentView.new()
	view._home = home
	view._next = number
	view._rest_left = 3 + number * 2.5
	view.walker.position = home + Vector2(-1.2 + 1.6 * number, 0.4)
	view._picture.texture = texture
	return view


func _ready() -> void:
	var shadow := Art.sprite(SHADOW)
	shadow.modulate = Color(0.17, 0.2, 0.25, 0.35)
	add_child(shadow)
	_picture.hframes = 4
	_picture.scale = Art.PIXEL_SCALE
	_picture.offset.y = -_picture.texture.get_height() / 2.0
	add_child(_picture)
	_bubble.position.y = -(_picture.texture.get_height() + 20) * Art.PIXEL
	_bubble.z_index = 6
	add_child(_bubble)
	position = walker.position * TILE


func _process(delta: float) -> void:
	_greeting_left -= delta
	if walker.is_running():
		walker.advance(Catalog.academy.student_speed * delta)
		_hop += delta
		if absf(walker.heading.x) > 0.05:
			_picture.flip_h = walker.heading.x < 0
	else:
		_hop = 0
		_rest_left -= delta
		if _rest_left <= 0:
			_set_out()
	position = walker.position * TILE
	_picture.position.y = 0.0 if GameState.calm else Art.snap(-absf(sin(_hop / HOP_SEC * PI)) * HOP_HEIGHT)
	var is_near := walker.position.distance_to(GameState.academy.walker.position) < NEAR
	if is_near and not _bubble.visible:
		_bubble.texture = THOUGHTS.pick_random()
	_bubble.visible = is_near or _greeting_left > 0


## Waves hello from the new dorm.
func greet() -> void:
	_bubble.texture = THOUGHTS[0]
	_greeting_left = 5


func _set_out() -> void:
	_rest_left = randf_range(4, 9)
	_next = (_next + 1) % (STOPS.size() + 1)
	var to := _home if _next == STOPS.size() else GameState.academy.spot(STOPS[_next]).data.door
	var aside := Vector2(randf_range(-2.2, 2.2), randf_range(0.6, 1.4))
	walker.go_to(to + aside if walker.is_open(to + aside) else to)
