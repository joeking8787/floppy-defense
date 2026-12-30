class_name HomeWorld
extends Node2D
## Floppy's cottage on screen, all her rooms side by side: she walks where she is sent, through the doorways too, looks at
## her furniture, decorates, and goes out over the doormat. The view glides along with her.
## The rules live in Room and Cottage. Points here are in the World node, where a square is 96 wide and 64 on the screen,
## and the top left corner of the middle room's floor is zero.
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
## How much garden shows beside the house, and the height the view keeps. In the world.
const SIDE_MARGIN := 213.0
const TOP := -609.0
const TALL := 1230.0
const SLIDE_SEC := 0.3
## Squares each second, to be on the doormat before anything can land on her.
const HURRY := 14.0
const INVITE := "Make it your own! Tap Decorate"
const HOW := "Pull things up into your room"
const NEW_ROOM := "+ Room"
## The sign with what this room is, where her Bricks are while she decorates.
const KIND_SIGN := Rect2(8, 8, 180, 69)
## While she decorates a house with wings it is smaller, below her Bricks, and has the way to the next rooms under it.
## All of that is beside the room, so it hides nothing.
const SMALL_KIND_SIGN := Rect2(6, 72, 130, 80)
const STEP_BACK := Rect2(4, 158, 66, 66)
const STEP_ON := Rect2(72, 158, 66, 66)
## The signs beside the side doors, on the screen. They stay off the floor, and clear of the buttons in the corners.
const DOOR_SIGN := Vector2(130, 80)
const DOOR_SIGN_FONT := 23
const DOOR_SIGN_GAP := 4.0

var _cottage := GameState.cottage
## The room she is in, or decorates.
var _room: Room:
	get:
		return _cottage.room
var _floppy := FloppyView.new()
var _views: Dictionary[Room.Place, FurnitureView] = {}
var _shadows: Dictionary[Room.Place, ContactShadow] = {}
## Which room each piece is in.
var _place_to_room: Dictionary[Room.Place, String] = {}
var _walls: Dictionary[String, Sprite2D] = {}
var _floors: Dictionary[String, Sprite2D] = {}
## The house itself: walls, floors, shell, doormat and signs. All of it is drawn anew when she builds a room.
var _static_nodes: Array[Node] = []
var _shell_tex: Texture2D
var _doormat_tex: Texture2D
var _kind_sign: Button
var _step_back: Button
var _step_on: Button
## Where there is no room yet.
var _side_doors: Dictionary[Room.Place, String] = {}
var _door_signs: Dictionary[String, Button] = {}
var _decorate := DecorateMode.new()
var _tray: DecorTray
## How far the view has gone down, which lifts the house on the screen.
var _tray_lift := 0.0
var _lift_tween: Tween
## What she reads about the thing she looks at.
var _about := ""
var _popup: PaperPopup
## What she was sent to, to use it when she gets there.
var _wanted: Room.Place
var _is_held := false
var _held_at := Vector2.ZERO
var _held_sec := 0.0

@onready var _world: Node2D = $World
@onready var _camera: FollowCamera = $World/Camera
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
	_cottage.come_in_house()
	_shell_tex = load(_room.data.shell)
	_doormat_tex = load(_room.data.doormat_picture)
	_kind_sign = PaperPopup.button("", _tap_kind_sign, KIND_SIGN.size)
	_hud.page.add_child(_kind_sign)
	_step_back = _add_step("<", STEP_BACK, -1)
	_step_on = _add_step(">", STEP_ON, 1)
	_floppy.walker = _cottage.house_walker
	_paint_house()
	_lay_out()
	_place_kind_sign()
	_floppy.shadow = ContactShadow.make(Person.SHADOW)
	_floppy.shadow.tint = SHADE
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
	_floppy.position = _cottage.house_walker.position * SQUARE
	_aim_camera()
	_camera.make_current()
	_camera.jump()


func _process(delta: float) -> void:
	var walker := _cottage.house_walker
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
	if not _decorate.is_on:
		var now_room := _cottage.room_id_at_x(walker.position.x)
		if now_room != _cottage.active_id:
			_cottage.enter(now_room)
			_place_kind_sign()
	_aim_camera()
	for side in _door_signs:
		_door_signs[side].visible = not _decorate.is_on
	if _decorate.is_on:
		_hud.offer(null)
		return
	if walker.is_running():
		_about = ""
	_arrive()
	_hud.hints.hint(_about if _about or walker.is_running() or not _cottage.has_all_gifts() else INVITE)
	_hud.offer(OUT if _doorway_at(walker.position) else LOOK if _cottage.place_at_house(walker.position) else null)


func _aim_camera() -> void:
	var house := _cottage.house_area()
	_camera.bounds = Rect2(house.position.x * SQUARE - SIDE_MARGIN, TOP + _tray_lift, house.size.x * SQUARE + 2 * SIDE_MARGIN, TALL)
	var across := _floppy.position.x
	if _decorate.is_on:
		across = (Cottage.room_offset(_cottage.active_id).x + _room.data.size.x / 2.0) * SQUARE
	_camera.target = Vector2(across, _camera.bounds.get_center().y)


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
	_cottage.park_for_decorating()
	_tray = DecorTray.new(_cottage)
	_tray.undo_pressed.connect(_decorate.undo)
	_tray.done_pressed.connect(_stop_decorating)
	_hud.page.add_child(_tray)
	_decorate.start(_tray)
	_place_kind_sign()
	_lift(UP / SCALE)


func _stop_decorating() -> void:
	_decorate.finish()
	# Its pictures go with it.
	_tray.queue_free()
	_tray = null
	_hud.is_moving = false
	_hud.hints.hush()
	_hud.hints.move_up(false)
	_hud.let_go_of_joystick()
	_place_kind_sign()
	_lift(0)


func _lift(to: float) -> void:
	if _lift_tween:
		_lift_tween.kill()
	if GameState.calm:
		_tray_lift = to
		_aim_camera()
		_camera.jump()
		return
	_lift_tween = create_tween()
	_lift_tween.tween_property(self, "_tray_lift", to, SLIDE_SEC).set_trans(Tween.TRANS_SINE)


func _take(at: Vector2) -> void:
	_decorate.settle()
	_cottage.finish_parking()
	var place: Room.Place
	if not _tray.is_over(at):
		var point := _to_world(at)
		place = _piece_under(point, true)
		# What she can see of the next room she can decorate too.
		_decorate_room(_place_to_room[place] if place else _floor_at(point / SQUARE))
	_decorate.take(at, _views.get(place), place)


## The room whose floor or wall is here. In a wall between two rooms it is still the one she decorates.
func _floor_at(square: Vector2) -> String:
	for room_id in _cottage.rooms_in_order():
		var from := Cottage.room_offset(room_id).x
		if square.x >= from and square.x < from + _room.data.size.x:
			return room_id
	return _cottage.active_id


func _decorate_room(room_id: String) -> void:
	if room_id == _cottage.active_id:
		return
	_decorate.go_to_room(room_id)
	_cottage.park_for_decorating()
	_place_kind_sign()


## To the next room on this side, if there is one.
func _step_room(by: int) -> void:
	var there := _cottage.rooms_in_order()
	var to := there.find(_cottage.active_id) + by
	if _decorate.is_on and to >= 0 and to < there.size():
		_decorate_room(there[to])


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
		_effects.add_child(Burst.make(_views[place].area().get_center() if place else Vector2(Cottage.room_offset(_cottage.active_id).x + _room.data.size.x / 2.0, 0) * SQUARE, GOLD, 16))
	EventBus.progress_made.emit()


# Walking and using things


func _tap(at: Vector2) -> void:
	var point := _to_world(at)
	var tapped := _place_under(point)
	if tapped:
		_wanted = tapped
		_walk_to(tapped)
	elif GameState.joystick:
		return
	else:
		_wanted = null
		_cottage.house_walker.go_to(point / SQUARE)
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
	if (point / SQUARE).distance_to(_cottage.house_walker.position) > 0.4:
		_cottage.house_walker.go_to(point / SQUARE)


func _walk_to(place: Room.Place) -> void:
	_cottage.house_walker.go_to(_cottage.beside_in_house(_place_to_room.get(place, Cottage.CENTER), place))


func _to_world(at: Vector2) -> Vector2:
	return _world.get_global_transform_with_canvas().affine_inverse() * at


## What she can walk up to at this point. The doormat, and the places for new rooms, lie under everything.
func _place_under(point: Vector2) -> Room.Place:
	var front := _piece_under(point, false)
	return front if front else _doorway_at(point / SQUARE)


func _doorway_at(square: Vector2) -> Room.Place:
	if _cottage.is_on_front_doormat(square):
		return _cottage.rooms[Cottage.CENTER].room.doormat
	for door in _side_doors:
		if Rect2(door.area).has_point(square):
			return door
	return null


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
	var mat := _cottage.rooms[Cottage.CENTER].room.doormat.area
	return Rect2(Vector2(mat.position) * SQUARE, Vector2(mat.size) * SQUARE)


## She has stopped: use what she was sent to.
func _arrive() -> void:
	if not _wanted or _cottage.house_walker.is_running():
		return
	var place := _wanted
	_wanted = null
	_use(place)


func _act() -> void:
	if _popup:
		return
	var at := _cottage.house_walker.position
	var doorway := _doorway_at(at)
	var place: Room.Place = doorway if doorway else _cottage.place_at_house(at).get("place")
	if place:
		_use(place)


func _use(place: Room.Place) -> void:
	_sounds.play(&"place")
	if place == _cottage.rooms[Cottage.CENTER].room.doormat:
		academy_pressed.emit()
		return
	if place in _side_doors:
		_open_build_wing_popup(_side_doors[place])
		return
	_views[place].hop()
	_about = place.data.about
	_hud.hints.hint(_about)


func _open_settings() -> void:
	if _popup or _decorate.is_on:
		return
	var settings := SettingsPopup.new()
	settings.title_pressed.connect(title_pressed.emit)
	_show_popup(settings)


func _show_popup(popup: PaperPopup) -> void:
	_is_held = false
	_wanted = null
	_cottage.house_walker.stop()
	_hud.let_go_of_joystick()
	popup.closed.connect(func() -> void: _popup = null)
	_popup = popup
	_hud.page.add_child(popup)


# The other rooms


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
	_paint_house()
	_lay_out()
	# In she goes, through the new doorway.
	_cottage.house_walker.go_to(_cottage.safe_spot(side))
	_sounds.play(&"sparkle")
	_effects.add_child(Burst.make((Vector2(Cottage.room_offset(side)) + Vector2(_room.data.size) / 2) * SQUARE, GOLD, 16))


## What the room is, for changing that. While she decorates it goes on to the next room instead.
func _tap_kind_sign() -> void:
	if _decorate.is_on:
		var there := _cottage.rooms_in_order()
		_decorate_room(there[(there.find(_cottage.active_id) + 1) % there.size()])
	else:
		_open_kind_popup()


func _place_kind_sign() -> void:
	var there := _cottage.rooms_in_order()
	var has_steps := _decorate.is_on and there.size() > 1
	var area := SMALL_KIND_SIGN if has_steps else KIND_SIGN
	var words := _cottage.room_kind_of(_cottage.active_id).display_name
	_kind_sign.visible = has_steps or not _decorate.is_on
	_kind_sign.text = words.replace(" ", "\n") if has_steps else words
	if has_steps:
		_kind_sign.add_theme_font_size_override("font_size", DOOR_SIGN_FONT)
		_kind_sign.add_theme_constant_override("line_spacing", -7)
		_narrow(_kind_sign)
	else:
		for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
			_kind_sign.remove_theme_stylebox_override(state)
		_kind_sign.remove_theme_font_size_override("font_size")
		_kind_sign.remove_theme_constant_override("line_spacing")
	_kind_sign.custom_minimum_size = area.size
	_kind_sign.position = area.position
	_kind_sign.update_minimum_size()
	_kind_sign.size = area.size
	_step_back.visible = has_steps
	_step_on.visible = has_steps
	_step_back.disabled = _cottage.active_id == there[0]
	_step_on.disabled = _cottage.active_id == there[-1]


func _add_step(words: String, area: Rect2, by: int) -> Button:
	var made := PaperPopup.button(words, _step_room.bind(by), area.size)
	_narrow(made)
	made.position = area.position
	_hud.page.add_child(made)
	made.size = area.size
	return made


## Words may come close to the edge, so the button can be small.
func _narrow(button: Button) -> void:
	var theme_of := ThemeDB.get_project_theme()
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var box: PaintedBox = theme_of.get_stylebox(state, &"Button").duplicate()
		box.content_margin_left = 6
		box.content_margin_right = 6
		button.add_theme_stylebox_override(state, box)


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
	_place_kind_sign()
	EventBus.progress_made.emit()


## Where a new room could begin, and the sign beside it. A tap on either sends her there.
func _add_side_door(side: String, door: Rect2i) -> void:
	var place := Room.Place.new(door)
	_side_doors[place] = side
	var made := PaperPopup.button(NEW_ROOM, _go_to_door.bind(place), DOOR_SIGN)
	made.add_theme_font_size_override("font_size", DOOR_SIGN_FONT)
	# As large as the other buttons, whatever the size of the room.
	made.scale = Vector2.ONE / SCALE
	var size_here := DOOR_SIGN / SCALE
	var across := -size_here.x - DOOR_SIGN_GAP if side == Cottage.WEST else _room.data.size.x * SQUARE + DOOR_SIGN_GAP
	made.position = Vector2(across, door.position.y * SQUARE - size_here.y / 2)
	_front.add_child(made)
	_static_nodes.append(made)
	_door_signs[side] = made


func _go_to_door(place: Room.Place) -> void:
	if _popup or _decorate.is_on:
		return
	_wanted = place
	_walk_to(place)


# The pictures


## The walls and the floors are pictures of their own behind the shell, which has a hole for each room.
func _paint_house() -> void:
	for old in _static_nodes:
		old.queue_free()
	_static_nodes.clear()
	_walls.clear()
	_floors.clear()
	_side_doors.clear()
	_door_signs.clear()
	var data := _cottage.rooms[Cottage.CENTER].room.data
	var there := _cottage.rooms_in_order()
	for room_id in there:
		var corner := Vector2(Cottage.room_offset(room_id)) * SQUARE
		for sheets: Dictionary[String, Sprite2D] in [_walls, _floors]:
			sheets[room_id] = _lay_flat(null)
			sheets[room_id].position = corner
		var edge := Line2D.new()
		edge.position = corner
		edge.points = [Vector2.ZERO, Vector2(data.size.x * SQUARE, 0)]
		edge.width = EDGE_WIDTH
		edge.default_color = EDGE
		_keep(edge, _flat)
	_hang_papers()
	for room_id in there.slice(1):
		_add_doorway(Vector2(Cottage.room_offset(room_id) - Vector2i(Cottage.ROOM_GAP, 0)) * SQUARE)
	var mat := _lay_flat(_doormat_tex)
	mat.centered = true
	mat.position = _mat_area().get_center()
	var shell := ShellView.make(_shell_tex, there.size())
	shell.position = SHELL_AT + Vector2(_cottage.house_area().position) * SQUARE
	_keep(shell, _front)
	if Cottage.WEST not in there:
		_add_side_door(Cottage.WEST, Room.WEST_DOOR)
	if Cottage.EAST not in there:
		_add_side_door(Cottage.EAST, Room.EAST_DOOR)


## The wall between two rooms, from its top left corner on the floor, and the planks where she goes through it.
func _add_doorway(corner: Vector2) -> void:
	var way := Rect2(0, Room.WEST_DOOR.position.y, Cottage.ROOM_GAP, Room.WEST_DOOR.size.y)
	var planks := ShellView.Threshold.make(_shell_tex, way.size * SQUARE)
	planks.position = corner + way.position * SQUARE
	_keep(planks, _flat)
	var front := way.position.y * SQUARE
	var divider := ShellView.Divider.make(_shell_tex, way.size.x * SQUARE, front - SHELL_AT.y - (ShellView.HOLE.position.y - ShellView.RAGGED) * Art.unit(_shell_tex))
	divider.position = corner + Vector2(0, front)
	_keep(divider, _things)


func _keep(node: Node, layer: Node2D) -> void:
	layer.add_child(node)
	_static_nodes.append(node)


func _lay_flat(picture: Texture2D) -> Sprite2D:
	var made := Art.sprite(picture) if picture else Sprite2D.new()
	made.centered = false
	_keep(made, _flat)
	return made


## Only the wallpapers and the floors on show are held. The old ones go as soon as nothing shows them.
func _hang_papers() -> void:
	for room_id in _walls:
		var state := _cottage.rooms[room_id]
		_dress(_walls[room_id], state.wall)
		_dress(_floors[room_id], state.floor)
		_walls[room_id].position.y = -Art.size(_walls[room_id].texture).y


func _dress(sheet: Sprite2D, paper_id: StringName) -> void:
	var paper := Catalog.paper(paper_id)
	if not sheet.texture or sheet.texture.resource_path != paper.picture:
		sheet.texture = null
		Art.dress(sheet, load(paper.picture))


## Every piece is where its room has it now, and only those.
func _lay_out() -> void:
	_place_to_room.clear()
	for room_id in _cottage.rooms:
		for place in _cottage.rooms[room_id].room.places:
			_place_to_room[place] = room_id
	for place: Room.Place in _views.keys():
		if place not in _place_to_room:
			_views[place].queue_free()
			_views.erase(place)
			if place in _shadows:
				_shadows[place].queue_free()
				_shadows.erase(place)
	for place in _place_to_room:
		var square := Cottage.to_house_square(_place_to_room[place], place.area.position)
		if place not in _views:
			_views[place] = FurnitureView.make(place.data, square)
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
		view.put(square)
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
