class_name HomeWorld
extends Node2D
## Floppy's cottage on screen, one room at a time: she walks where she is sent, looks at her furniture, decorates, goes
## to the rooms beside this one, and goes out over the doormat.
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
const NEW_ROOM := "+ Room"
## The sign with what this room is, where her Bricks are while she decorates.
const KIND_SIGN := Rect2(8, 8, 180, 69)
## The signs beside the side doors, on the screen. They stay off the floor, and clear of the buttons in the corners.
const DOOR_SIGN := Vector2(130, 80)
const DOOR_SIGN_FONT := 23
const DOOR_SIGN_GAP := 4.0

var _cottage := GameState.cottage
var _room := _cottage.room
var _floppy := FloppyView.new()
var _views: Dictionary[Room.Place, FurnitureView] = {}
var _shadows: Dictionary[Room.Place, ContactShadow] = {}
var _wall: Sprite2D
var _floor: Sprite2D
## The shell, the doormat and the signs of the room on show. They go when she does.
var _static_room_nodes: Array[Node] = []
var _shell_tex: Texture2D
var _doormat_tex: Texture2D
var _kind_sign: Button
## Which way each doorway leads.
var _side_doors: Dictionary[Room.Place, String] = {}
var _door_signs: Dictionary[String, Button] = {}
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
	_cottage.enter(Cottage.CENTER)
	_shell_tex = load(_room.data.shell)
	_doormat_tex = load(_room.data.doormat_picture)
	_kind_sign = PaperPopup.button("", _open_kind_popup, KIND_SIGN.size)
	_kind_sign.position = KIND_SIGN.position
	_hud.page.add_child(_kind_sign)
	_show_active_room()
	_floppy.shadow = ContactShadow.make(Person.SHADOW)
	_floppy.shadow.tint = SHADE
	_things.add_child(_floppy)
	_hud.settings_pressed.connect(_open_settings)
	_hud.debug_pressed.connect(_open_debug)
	_hud.quest_book_pressed.connect(_open_quest_book)
	_hud.act_pressed.connect(_act)
	_hud.move_pressed.connect(_start_decorating)
	_decorate.cottage = _cottage
	_world.add_child(_decorate)
	_world.move_child(_decorate, _things.get_index())
	_decorate.lifted.connect(_on_lifted)
	_decorate.changed.connect(_on_changed)
	_decorate.said.connect(_hud.hints.note)
	EventBus.page_hidden.connect(_decorate.give_back)
	Music.play(&"peaceful")


## Everything of the room before goes, and the one she is in now is drawn.
func _show_active_room() -> void:
	_wanted = null
	_about = ""
	_is_held = false
	_room = _cottage.room
	_floppy.walker = _room.walker
	_floppy.position = _room.walker.position * SQUARE
	for old: Node in _views.values() + _shadows.values() + _static_room_nodes:
		old.queue_free()
	_views.clear()
	_shadows.clear()
	_static_room_nodes.clear()
	_side_doors.clear()
	_door_signs.clear()
	_paint_room()
	_lay_out()
	if _cottage.active_id == Cottage.CENTER:
		_add_side_door(Cottage.WEST, Room.WEST_DOOR)
		_add_side_door(Cottage.EAST, Room.EAST_DOOR)
	_kind_sign.text = _cottage.room_kind_of(_cottage.active_id).display_name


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
	_kind_sign.visible = not _decorate.is_on
	for side in _door_signs:
		_door_signs[side].visible = not _decorate.is_on
	if _decorate.is_on:
		_hud.offer(null)
		return
	if walker.is_running():
		_about = ""
	_arrive()
	_hud.hints.hint(_about if _about or walker.is_running() or not _cottage.has_all_gifts() else INVITE)
	_hud.offer(OUT if _room.door_at(walker.position) else LOOK if _room.place_at(walker.position) else null)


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


## What she can walk up to at this point. The doormat and the doorways lie under everything.
func _place_under(point: Vector2) -> Room.Place:
	var front := _piece_under(point, false)
	return front if front else _doorway_at(point / SQUARE)


func _doorway_at(square: Vector2) -> Room.Place:
	var door := _room.door_at(square)
	return _room.doormat if door == "doormat" else _side_doors.find_key(door)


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
	var doorway := _doorway_at(at)
	var place := doorway if doorway else _room.place_at(at)
	if place:
		_use(place)


func _use(place: Room.Place) -> void:
	_sounds.play(&"place")
	if place == _room.doormat:
		if _cottage.active_id == Cottage.CENTER:
			academy_pressed.emit()
		else:
			_go_to_room(Cottage.CENTER, _cottage.active_id)
		return
	if place in _side_doors:
		_use_side_door(_side_doors[place])
		return
	_views[place].hop()
	_about = place.data.about
	_hud.hints.hint(_about)


func _open_settings() -> void:
	if _popup or _decorate.is_on:
		return
	var settings := SettingsPopup.new()
	settings.title_pressed.connect(title_pressed.emit)
	settings.debug_pressed.connect(_open_debug)
	_show_popup(settings)


func _open_quest_book() -> void:
	if not _popup and not _decorate.is_on:
		_show_popup(QuestBookPopup.new())


func _open_debug() -> void:
	if _popup or _decorate.is_on:
		return
	var popup := DebugPopup.away()
	popup.chosen.connect(GameState.debug)
	_show_popup(popup)


func _show_popup(popup: PaperPopup) -> void:
	_is_held = false
	_wanted = null
	_room.walker.stop()
	_hud.let_go_of_joystick()
	popup.closed.connect(func() -> void: _popup = null)
	_popup = popup
	_hud.page.add_child(popup)


# The other rooms


func _go_to_room(room_id: String, from_side := "") -> void:
	if _cottage.enter(room_id, from_side):
		_show_active_room()


func _use_side_door(side: String) -> void:
	if side in _cottage.wings:
		_go_to_room(side)
	else:
		_open_build_wing_popup(side)


func _open_build_wing_popup(side: String) -> void:
	var popup := ChoicePopup.new("Add a new room?")
	var cost := _cottage.wing_cost(side)
	var row := popup.add_row(20)
	for what in cost:
		if what == Academy.BRICKS:
			row.add_child(PaperPopup.picture(AcademyHud.BRICK, 1))
			row.add_child(PaperPopup.line("%d Bricks" % cost[what], 33))
		else:
			var item := Catalog.item(what)
			SidePanel.add_need(row, item).text = "%d %s" % [cost[what], item.in_words(cost[what])]
	var why_not := _why_no_wing(side)
	if why_not:
		popup.add_text(why_not)
	popup.add_answer("Build", _build_wing.bind(side), why_not.is_empty())
	popup.add_answer("Not now")
	_show_popup(popup)


## What she has to do first, or nothing when the wing can be built.
func _why_no_wing(side: String) -> String:
	var badgers_home := &"badgers" in GameState.rescued
	if _cottage.wings.is_empty() and not badgers_home:
		return "Rescue the Badgers first to build a wing."
	if GameState.academy.can_fit_cottage_wing(Cottage.wing_local_rect(side)) != Academy.Fit.FITS:
		return "Move buildings to make room."
	if not _cottage.can_buy_wing(side, badgers_home):
		return "Gather a few more materials first."
	return ""


func _build_wing(side: String) -> void:
	if GameState.add_cottage_wing(side) != Academy.Fit.FITS:
		return
	_go_to_room(side)
	_sounds.play(&"sparkle")
	_effects.add_child(Burst.make(Vector2(_room.data.size) / 2 * SQUARE, GOLD, 16))


func _open_kind_popup() -> void:
	if _popup or _decorate.is_on:
		return
	var popup := ChoicePopup.new("What is this room?")
	for kind in Catalog.room_kinds():
		if kind.is_open:
			popup.add_answer(kind.display_name, _choose_kind.bind(kind))
	_show_popup(popup)


func _choose_kind(kind: RoomKindData) -> void:
	_cottage.set_room_kind(_cottage.active_id, kind.id)
	_kind_sign.text = kind.display_name
	EventBus.progress_made.emit()


## A doorway, and the sign beside it. A tap on either sends her there.
func _add_side_door(side: String, door: Rect2i) -> void:
	var place := Room.Place.new(door)
	_side_doors[place] = side
	var words := _cottage.room_kind_of(side).display_name.replace(" ", "\n") if side in _cottage.wings else NEW_ROOM
	var made := PaperPopup.button(words, _go_to_door.bind(place), DOOR_SIGN)
	made.add_theme_font_size_override("font_size", DOOR_SIGN_FONT)
	made.add_theme_constant_override("line_spacing", -7)
	# As large as the other buttons, whatever the size of the room.
	made.scale = Vector2.ONE / SCALE
	var size_here := DOOR_SIGN / SCALE
	var across := -size_here.x - DOOR_SIGN_GAP if side == Cottage.WEST else _room.data.size.x * SQUARE + DOOR_SIGN_GAP
	made.position = Vector2(across, door.position.y * SQUARE - size_here.y / 2)
	_front.add_child(made)
	_static_room_nodes.append(made)
	_door_signs[side] = made


func _go_to_door(place: Room.Place) -> void:
	if _popup or _decorate.is_on:
		return
	_wanted = place
	_room.walker.go_to(_room.beside(place))


# The pictures


## The wall and the floor are pictures of their own behind the shell, which has a hole for them.
func _paint_room() -> void:
	var data := _room.data
	_wall = _lay_flat(null)
	_floor = _lay_flat(null)
	_hang_papers()
	var edge := Line2D.new()
	edge.points = [Vector2.ZERO, Vector2(data.size.x * SQUARE, 0)]
	edge.width = EDGE_WIDTH
	edge.default_color = EDGE
	_flat.add_child(edge)
	_static_room_nodes.append(edge)
	var mat := _lay_flat(_doormat_tex)
	mat.centered = true
	mat.position = _mat_area().get_center()
	if data.doormat.size.y > data.doormat.size.x:
		mat.rotation = PI / 2
	var shell := ShellView.make(_shell_tex)
	shell.position = SHELL_AT
	_front.add_child(shell)
	_static_room_nodes.append(shell)


func _lay_flat(picture: Texture2D) -> Sprite2D:
	var made := Art.sprite(picture) if picture else Sprite2D.new()
	made.centered = false
	_flat.add_child(made)
	_static_room_nodes.append(made)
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
