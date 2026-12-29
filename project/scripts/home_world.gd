class_name HomeWorld
extends Node2D
## Floppy's room on screen: she walks where she is sent, looks at her furniture, decorates, and goes out over the doormat.
## The rules live in Room and Cottage. Points here are in the World node, where a square is 96 wide and 64 on the screen.
##
## Its pictures are loaded as it opens and let go with it. Preload none of them, here or anywhere.

signal academy_pressed
signal title_pressed

const SQUARE := 96.0
## How large the World node is drawn. Keep in step with the scene.
const SCALE := 2 / 3.0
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
## While she decorates the room is this much higher on the screen, so the tray fits below it.
const UP := 100.0
const SLIDE_SEC := 0.3
## Squares each second, to be on the doormat before anything can land on her.
const HURRY := 14.0
const INVITE := "Make it your own! Tap Decorate"
const HOW := "Pull things up into your room"

var _cottage := GameState.cottage
var _room := _cottage.room
var _floppy := FloppyView.new()
var _views: Dictionary[Room.Place, FurnitureView] = {}
var _shadows: Dictionary[Room.Place, ContactShadow] = {}
var _wall: Sprite2D
var _floor: Sprite2D
var _decorate := DecorateMode.new()
var _tray: DecorTray
var _sliding: Tween
## What she reads about the thing she looks at.
var _about := ""
var _popup: PaperPopup
## What she was sent to, to use it when she gets there.
var _wanted: Room.Place
var _is_held := false
var _held_at := Vector2.ZERO
var _held_sec := 0.0

@onready var _world: Node2D = $World
@onready var _low_y := _world.position.y
@onready var _flat: Node2D = $World/Flat
@onready var _hung: Node2D = $World/Hung
@onready var _rugs: Node2D = $World/Rugs
@onready var _shade: Node2D = $World/Shade
@onready var _things: Node2D = $World/Things
@onready var _front: Node2D = $World/Front
@onready var _effects: Node2D = $World/Effects
@onready var _hud: AcademyHud = $Hud
@onready var _sounds: Sounds = $Sounds


func _ready() -> void:
	_room.come_in()
	_paint_room()
	_lay_out()
	_floppy.walker = _room.walker
	_floppy.shadow = ContactShadow.make(Person.SHADOW)
	_floppy.shadow.tint = SHADE
	_floppy.position = _room.walker.position * SQUARE
	_things.add_child(_floppy)
	_hud.settings_pressed.connect(_open_settings)
	_hud.act_pressed.connect(_act)
	_hud.move_pressed.connect(_start_decorating)
	_decorate.cottage = _cottage
	_world.add_child(_decorate)
	_world.move_child(_decorate, _things.get_index())
	_decorate.lifted.connect(_on_lifted)
	_decorate.changed.connect(_on_changed)
	_decorate.said.connect(_hud.hints.note)
	EventBus.page_hidden.connect(_decorate.give_back)


func _process(delta: float) -> void:
	var walker := _room.walker
	if _popup:
		walker.push(Vector2.ZERO, 0)
	elif _decorate.is_on:
		walker.push(Vector2.ZERO, 0)
		walker.advance(HURRY * delta)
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
	if _decorate.is_on:
		_hud.offer(null)
		return
	if walker.is_running():
		_about = ""
	_arrive()
	_hud.hints.hint(_about if _about or walker.is_running() or not _cottage.has_all_gifts() else INVITE)
	_hud.offer(OUT if _room.is_on_doormat(walker.position) else LOOK if _room.place_at(walker.position) else null)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_decorate.give_back()


func _unhandled_input(event: InputEvent) -> void:
	if _popup:
		return
	var touch := event as InputEventScreenTouch
	if _decorate.is_on:
		if touch and touch.pressed and touch.index == 0:
			_take(touch.position)
		return
	if event.is_action_pressed(&"act"):
		_act()
		return
	if touch and touch.pressed and touch.index == 0:
		_tap(touch.position)
	var drag := event as InputEventScreenDrag
	if drag and drag.index == 0:
		_held_at = drag.position


## Seen before any button can take it, so a finger lifted over one counts too.
func _input(event: InputEvent) -> void:
	var drag := event as InputEventScreenDrag
	if drag and drag.index == 0:
		_decorate.drag(drag.position)
	var touch := event as InputEventScreenTouch
	if touch and not touch.pressed and touch.index == 0:
		_is_held = false
		if touch.canceled:
			_decorate.give_back()
		else:
			_decorate.drag(touch.position)
			_decorate.let_go()


# Decorating


func _start_decorating() -> void:
	if _popup or _decorate.is_on:
		return
	_is_held = false
	_wanted = null
	_about = ""
	_hud.let_go_of_joystick()
	_hud.is_moving = true
	_hud.hints.move_up(true)
	_hud.hints.hint(HOW)
	_room.walker.go_to(_room.doormat_middle())
	_tray = DecorTray.new(_cottage)
	_tray.undo_pressed.connect(_decorate.undo)
	_tray.done_pressed.connect(_stop_decorating)
	_hud.page.add_child(_tray)
	_decorate.start(_tray)
	_slide(_low_y - UP)


func _stop_decorating() -> void:
	_decorate.finish()
	# Its pictures go with it.
	_tray.queue_free()
	_tray = null
	_hud.is_moving = false
	_hud.hints.hush()
	_hud.hints.move_up(false)
	_hud.let_go_of_joystick()
	_slide(_low_y)


func _slide(to: float) -> void:
	if _sliding:
		_sliding.kill()
	if GameState.calm:
		_world.position.y = to
		return
	_sliding = create_tween()
	_sliding.tween_property(_world, "position:y", to, SLIDE_SEC).set_trans(Tween.TRANS_SINE)


func _take(at: Vector2) -> void:
	_decorate.settle()
	# She may still be on her way to the doormat.
	_room.come_in()
	var place: Room.Place = null if _tray.is_over(at) else _piece_under(_to_world(at), true)
	_decorate.take(at, _views.get(place), place)


func _on_lifted(view: FurnitureView) -> void:
	_hud.hints.hush()
	_hud.hints.hint("")
	_sounds.play(&"place")
	var place: Room.Place = _views.find_key(view)
	if place in _shadows:
		_shadows[place].hide()
	if view.stands():
		if not view.get_parent():
			_things.add_child(view)
	elif view.get_parent():
		# Over the coloured squares.
		view.reparent(_decorate)
	else:
		_decorate.add_child(view)


func _on_changed(place: Room.Place, has_paid: bool) -> void:
	_lay_out()
	_hang_papers()
	_tray.refresh()
	if place:
		_hud.hints.hush()
		_hud.hints.hint("")
		_views[place].hop()
	if place or has_paid:
		_sounds.play(&"sparkle" if has_paid else &"place")
	if has_paid:
		_effects.add_child(Burst.make(_views[place].area().get_center() if place else Vector2(_room.data.size.x / 2.0, 0) * SQUARE, GOLD, 16))
	EventBus.progress_made.emit()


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


## What she can walk up to at this point. The doormat lies under everything.
func _place_under(point: Vector2) -> Room.Place:
	var front := _piece_under(point, false)
	return front if front else _room.doormat if _mat_area().has_point(point) else null


## The piece that is drawn at this point, the front one first: what stands, then what lies or hangs.
func _piece_under(point: Vector2, with_rugs: bool) -> Room.Place:
	var front: Room.Place
	for place in _views:
		var view := _views[place]
		if not view.area().has_point(point) or not with_rugs and place.data.place == FurnitureData.Place.LIES:
			continue
		if not front or view.stands() and (not _views[front].stands() or view.position.y > _views[front].position.y):
			front = place
	return front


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
	_about = place.data.about
	_hud.hints.hint(_about)


func _open_settings() -> void:
	if _popup or _decorate.is_on:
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
	_wall = _lay_flat("", Vector2.ZERO)
	_floor = _lay_flat("", Vector2.ZERO)
	_hang_papers()
	var edge := Line2D.new()
	edge.points = [Vector2.ZERO, Vector2(data.size.x * SQUARE, 0)]
	edge.width = EDGE_WIDTH
	edge.default_color = EDGE
	_flat.add_child(edge)
	var mat := _lay_flat(data.doormat_picture, _mat_area().get_center())
	mat.position -= Art.size(mat.texture) / 2
	var shell := ShellView.make(load(data.shell))
	shell.position = SHELL_AT
	_front.add_child(shell)


func _lay_flat(picture: String, at: Vector2) -> Sprite2D:
	var made := Art.sprite(load(picture)) if picture else Sprite2D.new()
	made.centered = false
	made.position = at
	_flat.add_child(made)
	return made


## Only the wallpaper and the floor on show are held. The old ones go as soon as nothing shows them.
func _hang_papers() -> void:
	for sheet: Sprite2D in [_wall, _floor]:
		var paper := Catalog.paper(_cottage.wall if sheet == _wall else _cottage.floor)
		if not sheet.texture or sheet.texture.resource_path != paper.picture:
			sheet.texture = null
			Art.dress(sheet, load(paper.picture))
	_wall.position.y = -Art.size(_wall.texture).y


## Every piece is where the room has it now, and only those.
func _lay_out() -> void:
	for place: Room.Place in _views.keys():
		if place not in _room.places:
			_views[place].queue_free()
			_views.erase(place)
			if place in _shadows:
				_shadows[place].queue_free()
				_shadows.erase(place)
	for place in _room.places:
		if place not in _views:
			_views[place] = FurnitureView.make(place.data, place.area.position)
			if _views[place].stands():
				_shadows[place] = _shadow_of(_views[place])
				_shade.add_child(_shadows[place])
		var view := _views[place]
		var layer: Node2D = {FurnitureData.Place.STANDS: _things, FurnitureData.Place.LIES: _rugs, FurnitureData.Place.HANGS: _hung}[place.data.place]
		if not view.get_parent():
			layer.add_child(view)
		elif view.get_parent() != layer:
			view.reparent(layer)
		view.show()
		view.put(place.area.position)
		if place in _shadows:
			_shadows[place].position = view.position + Vector2(0, -8)
			_shadows[place].show()


func _shadow_of(view: FurnitureView) -> ContactShadow:
	var shadow := ContactShadow.make(Art.size(view.picture()).x * 1.12)
	shadow.tint = SHADE
	shadow.opacity = PIECE_SHADE
	# Over the floor, not behind it.
	shadow.show_behind_parent = false
	return shadow
