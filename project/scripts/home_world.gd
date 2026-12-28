class_name HomeWorld
extends Node2D
## Floppy's room on screen: she walks where she is sent, looks at her furniture, and goes out over the doormat.
## The rules live in Room. Points here are in the World node, where a square is 96 wide and 64 on the screen.
##
## Its pictures are loaded as it opens and let go with it. Preload none of them, here or anywhere.

signal academy_pressed
signal title_pressed

const SQUARE := 96.0
## The painting reaches this far past the floor's top left corner.
const SHELL_AT := Vector2(-363, -759)
## Seconds a finger has to stay down before Floppy follows it.
const HOLD_SEC := 0.22
const FOLLOW_EVERY_SEC := 0.12
const GOLD: Array[Color] = [Color("ffe27a"), Color.WHITE]
const LOOK := preload("res://assets/painted/ui/bubble-talk.webp")
const OUT := preload("res://assets/painted/ui/bubble-gate.webp")
const EDGE := Color("5f412c", 0.8)
const EDGE_WIDTH := 4.0
## Warm brown, because nothing is green in here.
const SHADE := Color("3b2415")
const PIECE_SHADE := 0.55

var _room := Room.new(Catalog.room)
var _floppy := FloppyView.new()
var _views: Dictionary[Room.Place, FurnitureView] = {}
var _popup: PaperPopup
## What she was sent to, to use it when she gets there.
var _wanted: Room.Place
var _is_held := false
var _held_at := Vector2.ZERO
var _held_sec := 0.0

@onready var _world: Node2D = $World
@onready var _flat: Node2D = $World/Flat
@onready var _things: Node2D = $World/Things
@onready var _front: Node2D = $World/Front
@onready var _effects: Node2D = $World/Effects
@onready var _hud: AcademyHud = $Hud
@onready var _sounds: Sounds = $Sounds


func _ready() -> void:
	_paint_room()
	for place in _room.places:
		var view := FurnitureView.make(place)
		_views[place] = view
		_things.add_child(view)
		_flat.add_child(_shadow_of(place))
	_floppy.walker = _room.walker
	_floppy.shadow = ContactShadow.make(Person.SHADOW)
	_floppy.shadow.tint = SHADE
	_floppy.position = _room.walker.position * SQUARE
	_things.add_child(_floppy)
	_hud.settings_pressed.connect(_open_settings)
	_hud.act_pressed.connect(_act)


func _process(delta: float) -> void:
	var walker := _room.walker
	if _popup:
		walker.push(Vector2.ZERO, 0)
	else:
		_follow_finger(delta)
		var direction := Input.get_vector(&"walk_left", &"walk_right", &"walk_up", &"walk_down")
		var distance := _room.data.walk_speed * minf(delta, Catalog.balance.max_step_sec)
		walker.push(direction, distance)
		if direction:
			_wanted = null
		else:
			walker.advance(distance)
	_floppy.position = walker.position * SQUARE
	if walker.is_running():
		_hud.hints.hint("")
	_arrive()
	_hud.offer(OUT if _room.is_on_doormat(walker.position) else LOOK if _room.place_at(walker.position) else null)


func _unhandled_input(event: InputEvent) -> void:
	if _popup:
		return
	if event.is_action_pressed(&"act"):
		_act()
		return
	var touch := event as InputEventScreenTouch
	if touch and touch.pressed and touch.index == 0:
		_tap(touch.position)
	var drag := event as InputEventScreenDrag
	if drag and drag.index == 0:
		_held_at = drag.position


## Seen before any button can take it, so a finger lifted over one counts too.
func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch and not touch.pressed and touch.index == 0:
		_is_held = false


# Walking and using things


func _tap(at: Vector2) -> void:
	var point := _to_world(at)
	var tapped := _place_under(point)
	if tapped:
		_wanted = tapped
		_room.walker.go_to(_room.beside(tapped))
	elif GameState.joystick:
		return
	else:
		_wanted = null
		_room.walker.go_to(point / SQUARE)
		_effects.add_child(Burst.make(point, GOLD, 5))
	_is_held = not GameState.joystick
	_held_at = at
	_held_sec = 0


func _follow_finger(delta: float) -> void:
	if not _is_held:
		return
	var before := _held_sec
	_held_sec += delta
	if _held_sec < HOLD_SEC or int(before / FOLLOW_EVERY_SEC) == int(_held_sec / FOLLOW_EVERY_SEC):
		return
	var point := _to_world(_held_at)
	# Holding still on something is only a slow tap.
	if _wanted and _place_under(point) == _wanted:
		return
	_wanted = null
	if (point / SQUARE).distance_to(_room.walker.position) > 0.4:
		_room.walker.go_to(point / SQUARE)


func _to_world(at: Vector2) -> Vector2:
	return _world.get_global_transform_with_canvas().affine_inverse() * at


## What is drawn at this point, the front one first. The doormat lies under everything.
func _place_under(point: Vector2) -> Room.Place:
	var front: Room.Place
	for place in _views:
		if _views[place].area().has_point(point) and (not front or _views[place].position.y > _views[front].position.y):
			front = place
	return front if front else _room.doormat if _mat_area().has_point(point) else null


func _mat_area() -> Rect2:
	return Rect2(Vector2(_room.data.doormat.position) * SQUARE, Vector2(_room.data.doormat.size) * SQUARE)


## She has stopped: use what she was sent to.
func _arrive() -> void:
	if not _wanted or _room.walker.is_running():
		return
	var place := _wanted
	_wanted = null
	_use(place)


func _act() -> void:
	if _popup:
		return
	var at := _room.walker.position
	var place := _room.doormat if _room.is_on_doormat(at) else _room.place_at(at)
	if place:
		_use(place)


func _use(place: Room.Place) -> void:
	_sounds.play(&"place")
	if place == _room.doormat:
		academy_pressed.emit()
		return
	_views[place].hop()
	_hud.hints.hint(place.data.about)


func _open_settings() -> void:
	if _popup:
		return
	_is_held = false
	_wanted = null
	_room.walker.stop()
	var settings := SettingsPopup.new()
	settings.title_pressed.connect(title_pressed.emit)
	settings.closed.connect(func() -> void: _popup = null)
	_popup = settings
	_hud.page.add_child(settings)


# The pictures


## The wall and the floor are pictures of their own behind the shell, which has a hole for them.
func _paint_room() -> void:
	var data := _room.data
	var wall := _lay(data.wall, Vector2.ZERO)
	wall.position.y = -Art.size(wall.texture).y
	_lay(data.floor, Vector2.ZERO)
	var edge := Line2D.new()
	edge.points = [Vector2.ZERO, Vector2(data.size.x * SQUARE, 0)]
	edge.width = EDGE_WIDTH
	edge.default_color = EDGE
	_flat.add_child(edge)
	var window := _lay(data.window, data.window_at * SQUARE)
	window.position -= Art.size(window.texture) * Vector2(0.5, 1)
	var mat := _lay(data.doormat_picture, _mat_area().get_center())
	mat.position -= Art.size(mat.texture) / 2
	var shell := ShellView.make(load(data.shell))
	shell.position = SHELL_AT
	_front.add_child(shell)


func _lay(picture: String, at: Vector2) -> Sprite2D:
	var made := Art.sprite(load(picture))
	made.centered = false
	made.position = at
	_flat.add_child(made)
	return made


func _shadow_of(place: Room.Place) -> ContactShadow:
	var shadow := ContactShadow.make(place.area.size.x * SQUARE * 1.12)
	shadow.tint = SHADE
	shadow.opacity = PIECE_SHADE
	# Over the floor, not behind it.
	shadow.show_behind_parent = false
	shadow.position = _views[place].position + Vector2(0, -8)
	return shadow
