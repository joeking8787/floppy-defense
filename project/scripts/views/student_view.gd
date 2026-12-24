class_name StudentView
extends Node2D
## A student who strolls between the dorm, the Hall, the café and the library, and has something on their mind.

const FUR := preload("res://scenes/fur.gdshader")
const SHADOW := preload("res://assets/painted/battle/shadow.webp")
const STOPS: Array[StringName] = [&"hall", &"cafe", &"library"]
const THOUGHTS: Array[Texture2D] = [
	preload("res://assets/painted/ui/bubble-heart.webp"),
	preload("res://assets/painted/ui/bubble-moss-muffin.webp"),
	preload("res://assets/painted/ui/bubble-star-sap.webp"),
	preload("res://assets/painted/ui/bubble-talk.webp"),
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
var _picture: Person
var _bubble := Art.sprite(THOUGHTS[0])
var _greeting_left := 0.0


static func make(texture: Texture2D, home: Vector2, number: int, fur := Color.WHITE) -> StudentView:
	var view := StudentView.new()
	view._home = home
	view._next = number
	view._rest_left = 3 + number * 2.5
	view.walker.position = home + Vector2(-2.2 + 4.2 * number, 0.7)
	view._picture = Person.make(texture)
	if fur != Color.WHITE:
		var painted := ShaderMaterial.new()
		painted.shader = FUR
		painted.set_shader_parameter("fur", fur)
		view._picture.material = painted
	return view


func _ready() -> void:
	var shadow := Art.sprite(SHADOW)
	shadow.modulate = Art.SHADE
	shadow.scale *= 1.2
	add_child(shadow)
	add_child(_picture)
	_bubble.scale *= AcademyWorld.LARGER
	_bubble.position.y = -Art.size(_picture.texture).y - 126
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
	_picture.position.y = 0.0 if GameState.calm else -absf(sin(_hop / HOP_SEC * PI)) * HOP_HEIGHT
	var is_near := walker.position.distance_to(GameState.academy.walker.position) < NEAR
	if is_near and not _bubble.visible:
		_bubble.texture = THOUGHTS.pick_random()
		_picture.wave()
	_bubble.visible = is_near or _greeting_left > 0


## Waves hello from the new dorm.
func greet() -> void:
	_bubble.texture = THOUGHTS[0]
	_greeting_left = 5
	_picture.wave(3)


func _set_out() -> void:
	_rest_left = randf_range(4, 9)
	_next = (_next + 1) % (STOPS.size() + 1)
	var to := _home if _next == STOPS.size() else GameState.academy.spot(STOPS[_next]).data.door
	var aside := Vector2(randf_range(-2.2, 2.2), randf_range(0.6, 1.4))
	walker.go_to(to + aside if walker.is_open(to + aside) else to)
