class_name InteriorWorld
extends MapWorld
## The inside of one building on screen. It is a map like the Academy's: she walks about in it, talks to whoever is there,
## and goes out over the doormat. What the building is for happens here, at its keeper.
##
## Its pictures are loaded as it opens and let go with it. Preload none of them, here or anywhere.

signal academy_pressed

const TALK := preload("res://assets/painted/ui/bubble-talk.webp")
const OUT := preload("res://assets/painted/ui/bubble-gate.webp")
const ORDER := preload("res://assets/painted/ui/bubble-parcel.webp")
## The view is closer than the Academy's, so bubbles needn't be so much larger than life. Never less than 64 on the screen.
const LARGER_INSIDE := 1.1
## In `asked`, with the building's id, once its keeper has said hello.
const HELLO := "inside:%s"
## Twinkle takes a parcel from this far above the friend who asked for it.
const HANDS := Vector2(0, -120)
## Black above the walls, in tiles, so the top of the screen doesn't lie over them.
const HEADROOM := 1.0

## The building she is in. Set it before it joins the scene.
var building := &"cafe"

var _spot: Academy.Spot
var _inside: InteriorData
var _ground: AcademyGround
var _people: Array[IndoorPersonView] = []
## Who sits at each table now, or null.
var _guests: Array[IndoorPersonView] = []
## Whom she was sent to, to talk to them when she gets there.
var _wanted: IndoorPersonView
## She tapped the doormat while she stood on it.
var _wants_out := false
## She comes in on the doormat, so it only takes her out once she has been off it.
var _has_been_off := false
var _is_going := false
var _parcel_at := Vector2.ZERO


func _ready() -> void:
	_larger = LARGER_INSIDE
	_shadow_tint = IndoorPersonView.SHADE
	_spot = GameState.academy.spot(building)
	_inside = load(_spot.data.interior)
	_ground = AcademyGround.new(_inside)
	_ground.lay(_inside.taken())
	var walker := AcademyWalker.new(_ground.grid)
	walker.position = _inside.start
	_come_to(_inside, walker)
	_camera.bounds = _camera.bounds.grow_individual(0, HEADROOM * TILE, 0, 0)
	for view: Node2D in [WallsView.make(_inside), _doormat(), InteriorFloorView.make(_inside)]:
		_world.add_child(view)
		_world.move_child(view, 0)
	# The mat lies on the floor, beside the ledges of the doorway.
	for region in _inside.regions:
		_shown[region] = Shown.new()
		_stand_scenery(region.area(), _shown[region])
	for person in _inside.people:
		_add(IndoorPersonView.make(person))
	_guests.resize(_inside.seats.size())
	_seat_friends(false)
	_put_floppy()
	_look_at_floppy()

	_hud.settings_pressed.connect(_open_settings)
	_hud.debug_pressed.connect(_open_debug)
	_hud.quest_book_pressed.connect(_open_quest_book)
	_hud.act_pressed.connect(_act)
	_academy.collected.connect(_on_collected)
	_academy.made.connect(_on_made)
	_academy.order_sent.connect(_on_order_sent)
	if _inside.hello and HELLO % building not in GameState.asked:
		_say_hello.call_deferred()
	Music.play(&"peaceful")


func _process(delta: float) -> void:
	_walk(delta)
	_camera.target = _floppy.position + ABOVE_FEET
	_hide_what_is_far()
	_seat_friends()
	_arrive()
	_look_around()
	_step_out()


func _unhandled_input(event: InputEvent) -> void:
	if not _popup and not _is_going:
		_touch(event)


## Seen before any button can take it, so a finger lifted over a panel counts too.
func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch and not touch.pressed and touch.index == 0:
		_is_held = false


# Who is here


func _add(view: IndoorPersonView) -> void:
	_people.append(view)
	_things.add_child(view)
	_effects.add_child(view.bubble)


## A friend with an open order sits at the table of that order. Mushy is behind his counter, so his stays on the Order Board.
func _seat_friends(slowly := true) -> void:
	for slot in _guests.size():
		var order := _academy.orders[slot] if slot < _academy.orders.size() else null
		if _guests[slot] and _guests[slot].order == order:
			continue
		var was_taken := _guests[slot] != null
		if was_taken:
			if _wanted == _guests[slot]:
				_wanted = null
			_people.erase(_guests[slot])
			_guests[slot].leave()
			_guests[slot] = null
		if not order or _is_always_here(order.from):
			continue
		_guests[slot] = IndoorPersonView.at_table(order, slot, _inside)
		_add(_guests[slot])
		if slowly:
			_guests[slot].arrive()


func _is_always_here(who: StringName) -> bool:
	return _inside.people.any(func(person: InteriorPersonData) -> bool: return person.who == who)


## Whom she is close enough to talk to, or null.
func _person_near() -> IndoorPersonView:
	var closest: IndoorPersonView
	var least := Catalog.academy.door_reach
	for view in _people:
		var far := view.from.distance_to(_walker.position)
		if far <= least:
			closest = view
			least = far
	return closest


## What a person's bubble shows, or null when there is nothing to see from here.
func _bubble_of(view: IndoorPersonView, is_near: bool) -> Texture2D:
	if view.order:
		return ORDER
	if not view.person.is_keeper:
		return TALK if is_near else null
	if _spot.ready:
		return SpotView.READY[_spot.ready[0]]
	return _spot.data.bubble if is_near else null


func _keeper() -> IndoorPersonView:
	for view in _people:
		if view.person and view.person.is_keeper:
			return view
	return null


# Walking and talking


func _tap(at: Vector2) -> void:
	var point := _to_world(at)
	for view in _people:
		if view.is_bubble_tapped(point):
			_send_to(view)
			return
	if GameState.joystick:
		return
	_wants_out = _is_on_mat(point / TILE)
	var tapped := null if _wants_out else _person_at(point)
	if tapped:
		_send_to(tapped)
	else:
		_wanted = null
		_walker.go_to(point / TILE)
		_effects.add_child(Burst.make(point, GOLD, 5))
	_hold(at)


func _forget_wanted() -> void:
	_wanted = null
	_wants_out = false


func _is_still_on_wanted(point: Vector2) -> bool:
	return _wanted != null and _person_at(point) == _wanted or _wants_out and _is_on_mat(point / TILE)


## Who is drawn at this point, the front one first.
func _person_at(point: Vector2) -> IndoorPersonView:
	var front: IndoorPersonView
	for view in _people:
		if view.area().has_point(point) and (not front or view.position.y > front.position.y):
			front = view
	return front


func _send_to(view: IndoorPersonView) -> void:
	_wants_out = false
	_wanted = view
	_walker.go_to(view.from)


## She has stopped: talk to whom she was sent to.
func _arrive() -> void:
	if not _wanted or _walker.is_running():
		return
	var view := _wanted
	_wanted = null
	if _walker.position.distance_to(view.from) <= Catalog.academy.door_reach:
		_talk_to(view)


func _act() -> void:
	if _popup:
		return
	if _is_on_mat(_walker.position):
		_go_out()
		return
	var near := _person_near()
	if near:
		_talk_to(near)


func _look_around() -> void:
	var near := _person_near()
	for view in _people:
		view.look_for(_floppy.position)
		view.show_bubble(null if _panel else _bubble_of(view, view == near), _larger)
	_hud.offer(null if _panel else OUT if _is_on_mat(_walker.position) else _bubble_of(near, true) if near else null)
	if _panel and _walker.position.distance_to(_panel_at) > Catalog.academy.leave_reach:
		_panel.close()


func _talk_to(view: IndoorPersonView) -> void:
	if view.order:
		_open_order(view)
	elif view.person.is_keeper:
		_open_job()
	else:
		view.hop()
		_sounds.play(&"place")
		_speak(view.person.lines, "Thank you!", Callable())


## What the building is for.
func _open_job() -> void:
	match _spot.data.job:
		BuildingData.Job.MAKE: _open_make(_spot)
	_panel_at = _walker.position


func _open_order(view: IndoorPersonView) -> void:
	var panel := OrdersPanel.new(_spot, view.slot)
	panel.send_pressed.connect(
		func(slot: int) -> void:
			_parcel_at = view.position
			if _academy.send(slot):
				panel.close()
	)
	_open_panel(panel)
	_panel_at = _walker.position


# The doormat


func _is_on_mat(tile: Vector2) -> bool:
	return Rect2(_inside.doormat).has_point(tile)


## Walking onto it takes her out. So does a tap on it while she still stands there.
func _step_out() -> void:
	if not _is_on_mat(_walker.position):
		_has_been_off = true
	elif not _popup and (_has_been_off or _wants_out and not _walker.is_running()):
		_go_out()


func _go_out() -> void:
	if _is_going:
		return
	_is_going = true
	_is_held = false
	_walker.stop()
	academy_pressed.emit()


func _is_busy() -> bool:
	return super() or _is_going


func _doormat() -> Sprite2D:
	var mat := Art.sprite(load(_inside.doormat_picture))
	mat.position = Rect2(_inside.doormat).get_center() * TILE
	return mat


# Panels and popups


func _say_hello() -> void:
	_speak([_inside.hello], "Thank you!", _remember.bind(HELLO % building))


func _open_quest_book() -> void:
	if not _popup:
		_open_popup(QuestBookPopup.new())


func _open_debug() -> void:
	if _popup:
		return
	var popup := DebugPopup.away()
	popup.chosen.connect(GameState.debug)
	_open_popup(popup)


# What the rules say happened


func _hop(_from: Academy.Spot) -> void:
	_keeper().hop()


func _comes_from(_from: Academy.Spot) -> Vector2:
	return _keeper().position + HANDS


func _parcel_from() -> Vector2:
	return _parcel_at + HANDS
