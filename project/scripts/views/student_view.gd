class_name StudentView
extends Node2D
## A student who strolls between the dorm, the Hall, the café and the library, and has something on their mind.

const FUR := preload("res://scenes/fur.gdshader")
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
## Tiles a second when a building comes down where they are.
const STEP_ASIDE_SPEED := 9.0

var walker := GameState.academy.make_walker()

## Where they live, or null for a family.
var _dorm: Academy.Spot
var _home: Vector2
## How far they still are from where they step to, in tiles.
var _aside := Vector2.ZERO
var _next := 0
var _rest_left := 0.0
var _hop := 0.0
var _picture: Person
## As painted, to know whether they are at the bridge.
var _texture: Texture2D
var _bubble := Art.sprite(THOUGHTS[0])
var _greeting_left := 0.0


static func make(texture: Texture2D, home: Vector2, number: int, fur := Color.WHITE, dorm: Academy.Spot = null) -> StudentView:
	var view := StudentView.new()
	view._home = home
	view._texture = texture
	view.visible = not GameState.is_gathered(texture)
	view._dorm = dorm
	view._next = number
	view._rest_left = 3 + number * 2.5
	# Something may stand beside the door by now.
	view.walker.position = GameState.academy.way_near(home + Vector2(-2.2 + 4.2 * number, 0.7))
	view._picture = Person.make(texture)
	if fur != Color.WHITE:
		var painted := ShaderMaterial.new()
		painted.shader = FUR
		painted.set_shader_parameter("fur", fur)
		view._picture.material = painted
	return view


func _ready() -> void:
	add_child(ContactShadow.make(Person.SHADOW))
	add_child(_picture)
	_bubble.scale *= AcademyWorld.LARGER
	_bubble.position.y = -Art.size(_picture.texture).y - 126
	_bubble.z_index = 6
	add_child(_bubble)
	position = walker.position * TILE


func _process(delta: float) -> void:
	# Their stroll waits while they help at the bridge.
	visible = not GameState.is_gathered(_texture)
	if not visible:
		return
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
	_aside = _aside.move_toward(Vector2.ZERO, STEP_ASIDE_SPEED * delta)
	position = (walker.position + _aside) * TILE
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


## Something moved. They step out from under it, find another way to where they were going, and know their new door.
func make_way() -> void:
	if _dorm:
		_home = _dorm.data.door
	var goal := walker.goal()
	var was_running := walker.is_running()
	var open := GameState.academy.way_near(walker.position)
	_aside += walker.position - open
	walker.position = open
	if was_running:
		walker.go_to(goal)


func _set_out() -> void:
	_rest_left = randf_range(4, 9)
	_next = (_next + 1) % (STOPS.size() + 1)
	var to := _home if _next == STOPS.size() else GameState.academy.spot(STOPS[_next]).data.door
	var aside := Vector2(randf_range(-2.2, 2.2), randf_range(0.6, 1.4))
	walker.go_to(to + aside if walker.is_open(to + aside) else to)
