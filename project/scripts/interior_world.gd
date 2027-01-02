class_name InteriorWorld
extends MapWorld
## The inside of one building on screen. It is a map like the Academy's: she walks about in it, talks to whoever is there,
## and goes out over the doormat. What the building is for happens here, at its keeper or at its growing tables.
##
## Its pictures are loaded as it opens and let go with it. Preload none of them, here or anywhere.

signal academy_pressed

const TALK := preload("res://assets/painted/ui/bubble-talk.webp")
const OUT := preload("res://assets/painted/ui/bubble-gate.webp")
const ORDER := preload("res://assets/painted/ui/bubble-parcel.webp")
const WISH := preload("res://assets/painted/ui/bubble-heart.webp")
## The view is closer than the Academy's, so bubbles needn't be so much larger than life. Never less than 64 on the screen.
const LARGER_INSIDE := 1.1
## In `asked`, with the building's id, once its keeper has said hello.
const HELLO := "inside:%s"
## Twinkle takes a parcel from this far above the friend who asked for it.
const HANDS := Vector2(0, -120)
## What comes out of a table starts at its first pot, this far left of its middle.
const FIRST_POT := Vector2(-90, 0)
## The bubble moves to another table once that is this much nearer, in tiles, so it never flickers halfway.
const NEARER := 0.5
## Black above the walls, in tiles, so the top of the screen doesn't lie over them.
const HEADROOM := 1.0
## Daylight falls through these.
const WINDOW := &"window_arched"
## The light of a fire on the floor in front of it: how wide for the tiles it stands on, and how deep for that.
const FIRELIGHT := 2.4
const FIRELIGHT_DEEP := 0.5
const FIRELIGHT_STRONG := 1.7
## She sees what has come true this long before its keeper says something about it.
const WISH_SEC := 1.4


## Faint daylight that slants from each window down over the floor. It stays still.
class Daylight:
	extends Node2D

	const COLOR := Color("fff0c2", 0.3)
	## From the sill to where it has faded, and how far it leans to the right.
	const REACH := Vector2(190, 400)
	## It gets a little wider on its way, and both its sides are this soft, for its width.
	const WIDER := 1.35
	const SOFT := 0.25
	## It is as bright as at the window for this much of the way.
	const HOLDS := 0.35

	## The middle of each window's sill, and how wide the window is.
	var sills: Array[Vector3] = []

	func _draw() -> void:
		var clear := Color(COLOR, 0)
		for sill in sills:
			var from := Vector2(sill.x, sill.y)
			for strip: Array in [[-0.5, -0.5 + SOFT, clear, COLOR], [-0.5 + SOFT, 0.5 - SOFT, COLOR, COLOR], [0.5 - SOFT, 0.5, COLOR, clear]]:
				var left: float = strip[0] * sill.z
				var right: float = strip[1] * sill.z
				var on_way := from + REACH * HOLDS
				var wider := lerpf(1, WIDER, HOLDS)
				var end := from + REACH
				draw_polygon([from + Vector2(left, 0), from + Vector2(right, 0), on_way + Vector2(right * wider, 0), on_way + Vector2(left * wider, 0)], [strip[2], strip[3], strip[3], strip[2]])
				draw_polygon([on_way + Vector2(left * wider, 0), on_way + Vector2(right * wider, 0), end + Vector2(right * WIDER, 0), end + Vector2(left * WIDER, 0)], [strip[2], strip[3], clear, clear])


## The corners and edges of the screen are a little darker, in the walnut of the frames there. Nothing in the middle is,
## and black stays black.
class Vignette:
	extends Node2D

	const COLOR := Color("2c1a0e")
	const STRONGEST := 0.24
	## Where it begins and where it is strongest: 1 is the middle of an edge of the screen, and 1.41 a corner.
	const FROM := 0.72
	const TO := 1.3
	const END := 1.5
	const RINGS := 8
	const STEPS := 48

	func _init() -> void:
		var darkens := CanvasItemMaterial.new()
		darkens.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
		material = darkens

	func _ready() -> void:
		get_viewport().size_changed.connect(queue_redraw)

	func _draw() -> void:
		var half := get_viewport_rect().size / get_global_transform().get_scale() / 2
		var points := PackedVector2Array()
		var colors := PackedColorArray()
		var indices := PackedInt32Array()
		for ring in RINGS + 1:
			var far := lerpf(FROM, END, ring / float(RINGS))
			for step in STEPS:
				points.append(Vector2.from_angle(TAU * step / STEPS) * far * half)
				colors.append(Color.WHITE.lerp(COLOR, STRONGEST * smoothstep(FROM, TO, far)))
				if ring:
					var here := ring * STEPS + step
					var next := ring * STEPS + (step + 1) % STEPS
					indices.append_array([here - STEPS, here, next, here - STEPS, next, next - STEPS])
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)

## The building she is in. Set it before it joins the scene.
var building := &"cafe"

var _spot: Academy.Spot
var _inside: InteriorData
var _ground: AcademyGround
var _people: Array[IndoorPersonView] = []
## The floor, the walls and the light, which are made anew when a wish comes true.
var _shell: Array[Node2D] = []
## What its keeper wishes for now, or null.
var _wish: WishData
## What she hears about a wish that came true, and in how many seconds.
var _news: PackedStringArray = []
var _news_in := 0.0
## Who sits at each table now, or null.
var _guests: Array[IndoorPersonView] = []
var _tables: Array[GrowingTableView] = []
var _doors: Array[GlassDoorView] = []
## The table nearest to her, with the one bubble of them all over it.
var _nearest: GrowingTableView
var _table_bubble := Sprite2D.new()
## Seconds it stays away, while words about a harvest rise there.
var _bubble_rests := 0.0
## The one she used last. All of them are the same planting, but only this one hops.
var _used: GrowingTableView
## The person or the table she was sent to, to talk to them or tend it when she gets there.
var _wanted: Node2D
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
	_inside = _as_it_is()
	_come_to(_inside, _make_walker(_inside.start))
	_camera.bounds = _camera.bounds.grow_individual(0, HEADROOM * TILE, 0, 0)
	_furnish()
	for person: InteriorPersonData in _who_is_here():
		_add(IndoorPersonView.make(person))
	_camera.add_child(Vignette.new())
	_table_bubble.hide()
	_effects.add_child(_table_bubble)
	_guests.resize(_inside.seats.size())
	_seat_friends(false)
	_put_floppy()
	_look_at_floppy()

	_hud.settings_pressed.connect(_open_settings)
	_hud.debug_pressed.connect(_open_debug)
	_hud.quest_book_pressed.connect(_open_quest_book)
	_hud.act_pressed.connect(_act)
	_academy.planted.connect(_on_planted)
	_academy.ripened.connect(_on_ripened)
	_academy.collected.connect(_on_collected)
	_academy.made.connect(_on_made)
	_academy.order_sent.connect(_on_order_sent)
	_academy.wish_gave.connect(_on_wish_gave)
	_academy.wish_completed.connect(_on_wish_completed)
	if _inside.hello and HELLO % building not in GameState.asked:
		_say_hello.call_deferred()
	Music.play(&"peaceful")


func _process(delta: float) -> void:
	_walk(delta)
	_camera.target = _floppy.position + ABOVE_FEET
	_hide_what_is_far()
	_seat_friends()
	_arrive()
	_bubble_rests -= delta
	_look_around()
	_step_out()
	_show_the_way_out()
	_tell_news(delta)


func _unhandled_input(event: InputEvent) -> void:
	if not _popup and not _is_going:
		_touch(event)


## Seen before any button can take it, so a finger lifted over a panel counts too.
func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch and not touch.pressed and touch.index == 0:
		_is_held = false


# The room itself


## The map of this building, as good as the building is now.
func _as_it_is() -> InteriorData:
	return (load(_spot.data.interior) as InteriorData).at_tier(_spot.tier)


func _who_is_here() -> Array[InteriorPersonData]:
	return _inside.people.filter(func(person: InteriorPersonData) -> bool: return person.has_come(GameState.academy, GameState.rescued))


## Someone who can walk anywhere in here that is free, from this tile or the nearest one she can stand on.
func _make_walker(at: Vector2) -> Walker:
	_ground = AcademyGround.new(_inside)
	_ground.lay(_inside.taken(_who_is_here()))
	var walker := AcademyWalker.new(_ground.grid)
	walker.position = at if walker.is_open(at) else _ground.nearest(_ground.reach(_inside.start, _inside.taken(_who_is_here())), at)
	return walker


func _furnish() -> void:
	# The mat lies on the floor, beside the ledges of the doorway.
	for view: Node2D in [WallsView.make(_inside), _doormat(), InteriorFloorView.make(_inside)]:
		_world.add_child(view)
		_world.move_child(view, 0)
		_shell.append(view)
	for region in _inside.regions:
		_shown[region] = Shown.new()
		_stand_scenery(region.area(), _shown[region])
		_find_tables_and_doors(_shown[region])
		_light_up(_shown[region])


## The building is better than when she came in. Everybody stays where they are.
func _furnish_again() -> void:
	var before := _inside
	_inside = _as_it_is()
	_map = _inside
	_forget_wanted()
	_is_held = false
	_walker = _make_walker(_walker.position)
	_floppy.walker = _walker
	_nearest = null
	_used = null
	_tables.clear()
	_doors.clear()
	for shown: Shown in _shown.values():
		for node in shown.nodes:
			node.free()
	_shown.clear()
	for view in _shell:
		view.free()
	_shell.clear()
	_furnish()
	_seen = Rect2i()
	_hide_what_is_far()
	for y in _inside.things.size():
		for x in _inside.things[y].length():
			var letter := _inside.things[y][x]
			if _inside.piece(letter) != before.piece(letter):
				_effects.add_child(Burst.make((Vector2(x, y) + Vector2(0.5, -0.5)) * TILE, GOLD, 30))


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
	if view.person.is_keeper and _spot.ready:
		return SpotView.READY[_spot.ready[0]]
	if view.person.is_keeper and is_near:
		return _spot.data.bubble
	if _is_wishing(view):
		return WISH
	return TALK if is_near and not view.person.is_keeper else null


func _is_wishing(view: IndoorPersonView) -> bool:
	return _wish != null and view.person != null and view.person.who == _wish.keeper


## Null where nobody keeps the building.
func _keeper() -> IndoorPersonView:
	for view in _people:
		if view.person and view.person.is_keeper:
			return view
	return null


# Its light


## Daylight under the windows and firelight in front of a hearth, over the floor and under everyone.
func _light_up(shown: Shown) -> void:
	var daylight := Daylight.new()
	var fires := WarmLight.on_ground(FIRELIGHT_STRONG, WarmLight.AMBER)
	for id: StringName in _inside.pieces.values():
		var piece := Catalog.interior_piece(id)
		for thing in shown.nodes:
			var sprite := thing as Sprite2D
			if not sprite or sprite.texture.resource_path != piece.picture:
				continue
			if id == WINDOW:
				daylight.sills.append(Vector3(sprite.position.x, sprite.position.y, Art.size(sprite.texture).x))
			elif piece.stands() and piece.lights:
				var wide := piece.size.x * TILE * FIRELIGHT
				fires.add_pool(sprite.position, Vector2(wide, wide * FIRELIGHT_DEEP))
	for light: Node2D in [fires, daylight]:
		_world.add_child(light)
		_world.move_child(light, _flat.get_index() + 1)
		_shell.append(light)


# The growing tables


func _find_tables_and_doors(shown: Shown) -> void:
	for node in shown.nodes:
		if node is GrowingTableView:
			node.spot = _spot
			_tables.append(node)
		elif node is GlassDoorView:
			_doors.append(node)


func _find_nearest_table() -> void:
	for table in _tables:
		if not _nearest or table.far_from(_walker.position) < _nearest.far_from(_walker.position) - NEARER:
			_nearest = table


func _is_by(table: GrowingTableView) -> bool:
	return table.far_from(_walker.position) <= Catalog.academy.door_reach


## The one she stands beside, or null.
func _table_near() -> GrowingTableView:
	var closest: GrowingTableView
	for table in _tables:
		if _is_by(table) and (not closest or table.far_from(_walker.position) < closest.far_from(_walker.position)):
			closest = table
	return closest


func _bubble_of_tables() -> Texture2D:
	if _spot.is_ripe():
		return SpotView.READY[_spot.data.grows]
	return SpotView.SLEEP if _spot.is_planted else SpotView.SEED


func _show_table_bubble() -> void:
	if not _tables:
		return
	_find_nearest_table()
	_table_bubble.visible = not _panel and _bubble_rests <= 0
	Art.dress(_table_bubble, _bubble_of_tables())
	_table_bubble.scale *= _larger
	var bounce := 0.0 if GameState.calm else absf(sin(Time.get_ticks_msec() / 1000.0 * 3)) * -8
	_table_bubble.position = Vector2(_nearest.position.x, _nearest.area().position.y - IndoorPersonView.BUBBLE * _table_bubble.scale.y / 2 + bounce)


func _is_table_bubble_tapped(point: Vector2) -> bool:
	return _nearest != null and _table_bubble.visible and _table_bubble.position.distance_to(point) < IndoorPersonView.BUBBLE * _table_bubble.scale.x


## Any table plants or picks everything.
func _tend(table: GrowingTableView) -> void:
	_used = table
	# A slow tap is no reason to walk on.
	_is_held = false
	if not _academy.collect(_spot) and not _academy.plant(_spot):
		_sounds.play(&"place")
		table.hop()
		_hud.hints.note("Growing! Ready in %d" % ceili(_spot.left))


# Walking and talking


func _tap(at: Vector2) -> void:
	var point := _to_world(at)
	for view in _people:
		if view.is_bubble_tapped(point):
			_send_to(view)
			return
	if _is_table_bubble_tapped(point):
		_send_to(_nearest)
		return
	if GameState.joystick:
		return
	_wants_out = _is_on_mat(point / TILE)
	var tapped := null if _wants_out else _thing_at(point)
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
	return _wanted != null and _thing_at(point) == _wanted or _wants_out and _is_on_mat(point / TILE)


## The person or the table that is drawn at this point, the front one first.
func _thing_at(point: Vector2) -> Node2D:
	var front: Node2D
	for view: Node2D in _people + _tables:
		if view.area().has_point(point) and (not front or view.position.y > front.position.y):
			front = view
	return front


func _send_to(view: Node2D) -> void:
	_wants_out = false
	_wanted = view
	var table := view as GrowingTableView
	if not table:
		_walker.go_to(view.from)
	elif _is_by(table):
		_walker.stop()
	else:
		_walker.go_to(table.stand_near(_walker.position))


## She has stopped: talk to whom she was sent to, or tend the table.
func _arrive() -> void:
	if not _wanted or _walker.is_running():
		return
	var view := _wanted
	_wanted = null
	if view is GrowingTableView:
		if _is_by(view):
			_tend(view)
	elif _walker.position.distance_to(view.from) <= Catalog.academy.door_reach:
		_talk_to(view)


func _act() -> void:
	if _popup:
		return
	if _is_on_mat(_walker.position):
		_go_out()
		return
	var near := _person_near()
	var table := _table_near()
	if near:
		_talk_to(near)
	elif table:
		_tend(table)


func _look_around() -> void:
	_wish = _academy.active_wish(_spot)
	var near := _person_near()
	for view in _people:
		view.look_for(_floppy.position)
		view.show_bubble(null if _panel else _bubble_of(view, view == near), _larger)
	_show_table_bubble()
	for door in _doors:
		door.look_for(_floppy.position)
	_hud.offer(null if _panel else OUT if _is_on_mat(_walker.position) else _bubble_of(near, true) if near else _bubble_of_tables() if _table_near() else null)
	if _panel and _walker.position.distance_to(_panel_at) > Catalog.academy.leave_reach:
		_panel.close()


func _talk_to(view: IndoorPersonView) -> void:
	if view.order:
		_open_order(view)
	elif view.person.is_keeper:
		_open_job()
	elif _is_wishing(view):
		_open_wish()
	else:
		view.hop()
		_sounds.play(&"place")
		_speak(view.person.lines, "Thank you!", Callable())


## What the building is for.
func _open_job() -> void:
	match _spot.data.job:
		BuildingData.Job.MAKE: _open_make(_spot)
		BuildingData.Job.HALL: _open_hall(_spot)
	var panel := _panel as MakePanel
	if panel and _wish:
		panel.offer_wish()
		panel.wish_pressed.connect(_open_wish)


func _open_wish() -> void:
	var wish := _wish
	var panel := GivePanel.new(_spot, wish)
	panel.give_pressed.connect(
		func(what: StringName) -> void:
			if _academy.give_wish(wish, what) and not _academy.is_wish_done(wish):
				panel.thank()
	)
	_open_panel(panel)


func _open_order(view: IndoorPersonView) -> void:
	var panel := OrdersPanel.new(_spot, view.slot)
	panel.send_pressed.connect(
		func(slot: int) -> void:
			_parcel_at = view.position
			if _academy.send(slot):
				panel.close()
	)
	_open_panel(panel)


# The doormat


func _is_on_mat(tile: Vector2) -> bool:
	return Rect2(_inside.doormat).has_point(tile)


## Walking onto it takes her out. So does a tap on it while she still stands there.
func _step_out() -> void:
	if not _is_on_mat(_walker.position):
		_has_been_off = true
	elif not _popup and not _news and (_has_been_off or _wants_out and not _walker.is_running()):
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


## Its door is on another map, so it closes once she walks away from where she opened it.
func _open_panel(panel: SidePanel) -> void:
	super(panel)
	_panel_at = _walker.position


## What the Quest Book shows her is outside, where the arrow takes over.
func _show_the_way_out() -> void:
	_hud.hints.hint("Step outside, then follow the arrow to the %s" % _short_name(guide.data) if guide else "")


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


func _on_planted(_at: Academy.Spot) -> void:
	_sounds.play(&"place")
	_hop(_spot)
	_effects.add_child(Burst.make(_used.middle(), AcademyWorld.LEAF, 12))
	EventBus.progress_made.emit()


func _on_collected(at: Academy.Spot, item: ItemData, count: int, is_golden: bool) -> void:
	super(at, item, count, is_golden)
	_bubble_rests = GOLDEN_RISE_SEC if is_golden else RISE_SEC


func _on_wish_gave(wish: WishData, _what: StringName, _count: int) -> void:
	_sounds.play(&"scoop")
	for view in _people:
		if view.person and view.person.who == wish.keeper:
			view.hop()
			_effects.add_child(Burst.make(view.position + HANDS, GOLD, 12))
	EventBus.progress_made.emit()


func _on_wish_completed(wish: WishData) -> void:
	if _panel:
		_panel.close()
	_furnish_again()
	_wish = _academy.active_wish(_spot)
	_sounds.play(&"built")
	_floppy.cheer()
	_effects.add_child(Burst.make(_floppy.position + HANDS, GOLD, 30))
	_news = wish.complete_lines
	_news_in = WISH_SEC
	EventBus.progress_made.emit()


func _tell_news(delta: float) -> void:
	_news_in -= delta
	if _news and _news_in <= 0 and not _popup:
		var lines := _news
		_news = []
		_speak(lines, "Thank you!", Callable())


## The beds outside go on growing too, and nobody sees them from in here.
func _on_ripened(at: Academy.Spot) -> void:
	if at == _spot:
		for table in _tables:
			table.hop()


func _hop(_from: Academy.Spot) -> void:
	if _used:
		_used.hop()
	else:
		_keeper().hop()


func _comes_from(_from: Academy.Spot) -> Vector2:
	return _used.middle() + FIRST_POT if _used else _keeper().position + HANDS


func _parcel_from() -> Vector2:
	return _parcel_at + HANDS
