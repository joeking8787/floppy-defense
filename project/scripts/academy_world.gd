class_name AcademyWorld
extends Node2D
## Garland Academy on screen: Floppy walks where she is sent and uses whatever she walks up to.
## The rules live in Academy. Points here are in the World node, where a tile is 64 wide.

signal grove_pressed

const TILE := 64.0
## Seconds a finger has to stay down before Floppy follows it.
const HOLD_SEC := 0.22
const FOLLOW_EVERY_SEC := 0.12
## The arrow stays this far from the edges of the screen.
const ARROW_MARGIN := Rect2(90, 220, 180, 330)
const NEARLY_SEEN := 110.0
const FOUNTAIN := Vector2(48, 33.4)
const FIRST_DORM := &"dorm_1"
const GOLD: Array[Color] = [Color("ffe27a"), Color.WHITE]
const LEAF: Array[Color] = [Color("9be08a"), Color("d8ffd0"), Color.WHITE]
const DORM_IDEAS: Array[String] = ["Acorn House", "Bunny Burrow", "Star Cottage", "Clover Lodge", "Maple House", "Moonbeam Inn", "Honey Den"]
const OLIVIA := preload("res://assets/painted/small/olivia.webp")
const PARCEL := preload("res://assets/painted/ui/item-parcel.webp")
const TWINKLE := preload("res://assets/painted/twinkle.webp")
## Letters of the map, and the pictures one of them can have.
const THINGS: Dictionary[String, Array] = {
	"t": [preload("res://assets/painted/small/tree-round.webp"), preload("res://assets/painted/small/tree-small.webp"),
		preload("res://assets/painted/small/tree-round.webp"), preload("res://assets/painted/small/tree-blossom.webp")],
	"p": [preload("res://assets/painted/small/tree-pine.webp")],
	"b": [preload("res://assets/painted/small/bush.webp")],
	"B": [preload("res://assets/painted/small/bush-flower.webp")],
	"l": [preload("res://assets/painted/small/lamp.webp")],
	"r": [preload("res://assets/painted/small/boulder.webp")],
	"m": [preload("res://assets/painted/small/glowcaps.webp")],
	"T": [preload("res://assets/painted/small/table.webp")],
	"n": [preload("res://assets/painted/small/banner-blue.webp"), preload("res://assets/painted/small/banner-purple.webp"),
		preload("res://assets/painted/small/banner-red.webp")],
	"F": [preload("res://assets/painted/academy/fountain.webp")],
	"Z": [preload("res://assets/painted/academy/benches.webp")],
	"1": [preload("res://assets/painted/small/stall-teal.webp")],
	"2": [preload("res://assets/painted/small/stall-purple.webp")],
	"3": [preload("res://assets/painted/small/stall-gold.webp")],
}
## These join up with their neighbours, and have a frame for each way they can.
const JOINED: Dictionary[String, Texture2D] = {
	"f": preload("res://assets/painted/small/fence.webp"),
	"w": preload("res://assets/painted/small/wall.webp"),
	"h": preload("res://assets/painted/small/hedge.webp"),
}
## An empty garden bed nobody plants yet.
const SPARE_BED := preload("res://assets/painted/small/bed.webp")
const SPARE_BED_LETTER := "P"
## Trees stand and grow a little differently from each other.
const TREES := "tp"

var _academy: Academy
var _floppy := FloppyView.new()
var _views: Array[SpotView] = []
var _panel: SidePanel
var _popup: PaperPopup
## The place she was sent to, to use it when she gets there.
var _wanted: Academy.Spot
var _is_held := false
var _held_at := Vector2.ZERO
var _held_sec := 0.0
var _next_teleport := 0

@onready var _world: Node2D = $World
@onready var _things: Node2D = $World/Things
@onready var _flat: Node2D = $World/Flat
@onready var _effects: Node2D = $World/Effects
@onready var _arrow: Sprite2D = $World/Arrow
@onready var _camera: FollowCamera = $World/Camera
@onready var _hud: AcademyHud = $Hud
@onready var _sounds: Sounds = $Sounds


func _ready() -> void:
	_academy = GameState.academy
	_world.add_child(GroundView.make(Catalog.map))
	_world.move_child(_world.get_child(-1), 0)
	_place_things()
	for spot in _academy.spots:
		var view := SpotView.make(spot)
		(_flat if spot.data.is_flat else _things).add_child(view)
		view.add_parts(_things, _effects)
		_views.append(view)
		if spot.data.job == BuildingData.Job.HOME and spot.stage == Academy.Stage.BUILT:
			_move_in(spot)
	_floppy.walker = _academy.walker
	_floppy.position = _academy.walker.position * TILE
	_floppy.carry(BackBasket.new())
	_things.add_child(_floppy)

	_camera.bounds = Rect2(Vector2.ZERO, Catalog.map.size() * TILE)
	_camera.target = _floppy.position
	_camera.make_current()
	_camera.jump()

	_hud.settings_pressed.connect(func() -> void: _open_popup(SettingsPopup.new()))
	_hud.act_pressed.connect(_act)
	_hud.debug_pressed.connect(_open_debug)
	_academy.planted.connect(_on_planted)
	_academy.ripened.connect(func(spot: Academy.Spot) -> void: _view(spot).hop())
	_academy.collected.connect(_on_collected)
	_academy.made.connect(_on_made)
	_academy.order_sent.connect(_on_order_sent)
	_academy.scaffolded.connect(_on_scaffolded)
	_academy.built.connect(_on_built)
	if "academy" not in GameState.asked:
		_greet.call_deferred()


func _process(delta: float) -> void:
	var walker := _academy.walker
	if _popup:
		walker.push(Vector2.ZERO, 0)
	else:
		_follow_finger(delta)
		var direction := Input.get_vector(&"walk_left", &"walk_right", &"walk_up", &"walk_down")
		var distance := Catalog.academy.walk_speed * minf(delta, Catalog.balance.max_step_sec)
		walker.push(direction, distance)
		if direction:
			_wanted = null
		else:
			walker.advance(distance)
	_floppy.position = walker.position * TILE
	_camera.target = _floppy.position + Vector2(0, -140)
	_arrive()
	_look_around()
	_teach()
	_name_new_homes()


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


## Seen before any button can take it, so a finger lifted over a panel counts too.
func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch and not touch.pressed and touch.index == 0:
		_is_held = false


# Walking and using things


func _tap(at: Vector2) -> void:
	var point := _to_world(at)
	for view in _views:
		if view.is_bubble_tapped(point):
			_send_to(view.spot)
			return
	if GameState.joystick:
		return
	var tapped := _view_at(point)
	if tapped:
		_send_to(tapped.spot)
	else:
		_wanted = null
		_academy.walker.go_to(point / TILE)
		_effects.add_child(Burst.make(point, GOLD, 5))
	_is_held = true
	_held_at = at
	_held_sec = 0


func _follow_finger(delta: float) -> void:
	if not _is_held:
		return
	var before := _held_sec
	_held_sec += delta
	if _held_sec < HOLD_SEC or int(before / FOLLOW_EVERY_SEC) == int(_held_sec / FOLLOW_EVERY_SEC):
		return
	var point := _to_world(_held_at) / TILE
	# Holding still on a building is only a slow tap.
	if _wanted and _view_at(point * TILE) == _view(_wanted):
		return
	_wanted = null
	if point.distance_to(_academy.walker.position) > 0.6:
		_academy.walker.go_to(point)


func _to_world(at: Vector2) -> Vector2:
	return _world.get_global_transform_with_canvas().affine_inverse() * at


## What is drawn at this point, the front one first.
func _view_at(point: Vector2) -> SpotView:
	var front: SpotView
	for view in _views:
		if view.area().has_point(point) and (not front or view.position.y > front.position.y):
			front = view
	return front


func _view(spot: Academy.Spot) -> SpotView:
	return _views[_academy.spots.find(spot)]


func _send_to(spot: Academy.Spot) -> void:
	_wanted = spot
	_academy.walker.go_to(spot.data.door)


## She has stopped: use the place she was sent to.
func _arrive() -> void:
	if not _wanted or _academy.walker.is_running():
		return
	var spot := _wanted
	_wanted = null
	if spot.data.job == BuildingData.Job.LATER:
		_tell_later(spot)
	elif _academy.walker.position.distance_to(spot.data.door) <= Catalog.academy.door_reach:
		_use(spot)


func _act() -> void:
	var spot := _academy.spot_at(_academy.walker.position)
	if spot and not _popup:
		_use(spot)


## Bubbles show at the door she stands at, and a panel closes once she walks off.
func _look_around() -> void:
	var near := _academy.spot_at(_academy.walker.position)
	for view in _views:
		view.is_near = view.spot == near and not _panel
	_hud.offer(_view(near).bubble.texture if near and not _panel and near.data.job != BuildingData.Job.LATER else null)
	if _panel and _academy.walker.position.distance_to(_panel.spot.data.door) > Catalog.academy.leave_reach:
		_panel.close()


func _use(spot: Academy.Spot) -> void:
	match spot.data.job:
		BuildingData.Job.LATER: _tell_later(spot)
		BuildingData.Job.GROW: _tend(spot)
		BuildingData.Job.ORDERS: _open_orders(spot)
		BuildingData.Job.MAKE: _open_make(spot)
		BuildingData.Job.HOME: _open_home(spot)
		BuildingData.Job.HALL: _open_hall(spot)
		BuildingData.Job.PORTAL: _open_portal(spot)


func _tell_later(spot: Academy.Spot) -> void:
	_sounds.play(&"place")
	_hud.hints.note("%s: %s" % [spot.data.display_name, spot.data.about])


func _tend(spot: Academy.Spot) -> void:
	if not _academy.collect(spot) and not _academy.plant(spot):
		_hud.hints.note("Growing! Ready in %d" % ceili(spot.left))


# Panels


func _open_panel(panel: SidePanel) -> void:
	if _panel:
		_panel.close()
	_panel = panel
	_sounds.play(&"place")
	_hud.page.add_child(panel)
	_camera.covered = SidePanel.AREA.size.x / _world.scale.x
	_hud.hints.is_quiet = true
	_hud.hints.middle = SidePanel.AREA.position.x / 2
	panel.closed.connect(
		func() -> void:
			if _panel != panel:
				return
			_panel = null
			_camera.covered = 0
			_hud.hints.is_quiet = false
			_hud.hints.middle = PaperPopup.DESIGN_SIZE.x / 2
	)


func _open_orders(spot: Academy.Spot) -> void:
	var panel := OrdersPanel.new(spot)
	panel.send_pressed.connect(
		func(slot: int) -> void:
			if _academy.send(slot):
				panel.fill()
	)
	panel.swap_pressed.connect(
		func(slot: int) -> void:
			_academy.swap(slot)
			_sounds.play(&"scoop")
			panel.fill()
			EventBus.progress_made.emit()
	)
	_open_panel(panel)


func _open_make(spot: Academy.Spot) -> void:
	_academy.collect(spot)
	var panel := MakePanel.new(spot)
	panel.make_pressed.connect(
		func(recipe: RecipeData) -> void:
			if _academy.make(spot, recipe):
				_sounds.play(&"scoop")
				_view(spot).hop()
				EventBus.progress_made.emit()
	)
	_open_panel(panel)


func _open_home(spot: Academy.Spot) -> void:
	var data := spot.data
	var shown := SidePanel.frame_of(data.sprite_texture, data.frames, Academy.Stage.BUILT, 2)
	if spot.stage == Academy.Stage.CRACKED:
		var ask := TalkPanel.new(spot, data.display_name, shown, data.about)
		ask.add_price(data.build_cost)
		ask.add_action("Rebuild it!", _rebuild.bind(spot), _academy.can_rebuild.bind(spot))
		_open_panel(ask)
	elif spot.stage == Academy.Stage.SCAFFOLD:
		_hud.hints.note("Cakey and Cakey are building! %d left" % ceili(spot.left))
	else:
		var home := TalkPanel.new(spot, GameState.place_name(data), shown, "%d students live here" % data.students.size())
		home.add_action("Change name", _name_home.bind(spot))
		_open_panel(home)


func _rebuild(spot: Academy.Spot) -> void:
	if _academy.rebuild(spot):
		_panel.close()


func _open_hall(spot: Academy.Spot) -> void:
	_open_panel(TalkPanel.new(spot, "Headmistress Olivia", PaperPopup.picture(OLIVIA, Person.FRAMES, 4), _advice()))


## What Olivia says when Floppy asks what to do.
func _advice() -> String:
	var dorm := _academy.spot(FIRST_DORM)
	if _academy.can_rebuild(dorm):
		return "You have enough Bricks to rebuild the dorm. It's past the Hall, by the trees!"
	if dorm.stage == Academy.Stage.CRACKED:
		return "Friends pay with Bricks. Send %s, and we can rebuild the dorm!" % ("one more order" if _academy.sent else "your first order")
	if _academy.count(GameState.PEBBLE) == 0:
		return "Dinosaurs sometimes drop a Dino Pebble. Step into the Portal Circle to look for some!"
	return "The Academy looks lovelier every day. You have sent %d orders!" % _academy.sent


func _open_portal(spot: Academy.Spot) -> void:
	var shown := PaperPopup.picture(TWINKLE, 1, 3)
	var battle := GameState.battle
	var panel := TalkPanel.new(spot, "Portal Circle", shown, "Defend %s and look for Dino Pebbles?" % battle.map.display_name)
	panel.add_action("Back to the battle!" if battle.wave else "Go!", func() -> void: grove_pressed.emit())
	_open_panel(panel)


# What the rules say happened


func _on_planted(spot: Academy.Spot) -> void:
	_sounds.play(&"place")
	_view(spot).hop()
	_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -60), LEAF, 12))
	EventBus.progress_made.emit()


func _on_collected(spot: Academy.Spot, item: ItemData, count: int) -> void:
	_sounds.play(&"egg")
	_floppy.cheer()
	_view(spot).hop()
	var from := _view(spot).position + Vector2(0, -80)
	if spot.data.job != BuildingData.Job.GROW:
		from = spot.data.door * TILE + Vector2(0, -260)
	_effects.add_child(Burst.make(from, GOLD, 16))
	for i in count:
		_pop_into_basket(item.icon, from + Vector2(40 * i, 0), i * 0.12)
	_rise("+%d %s" % [count, item.display_name], from + Vector2(0, -120))
	EventBus.progress_made.emit()


func _on_made(spot: Academy.Spot, item: ItemData) -> void:
	_sounds.play(&"welcome")
	_hud.hints.note("Your %s is ready!" % item.display_name)
	if _panel and _panel.spot == spot:
		_academy.collect(spot)


func _on_order_sent(order: Academy.Order, _slot: int) -> void:
	_sounds.play(&"sent")
	_floppy.cheer()
	_fly_parcel()
	for i in mini(12, ceili(order.bricks / 3.0)):
		_rain_brick(i)
	_hud.hints.note("Thank you from %s!" % OrdersPanel.FACES[order.from][0])
	EventBus.progress_made.emit()


func _on_scaffolded(spot: Academy.Spot) -> void:
	_sounds.play(&"place")
	_view(spot).hop()
	_hud.hints.note("Cakey and Cakey are on their way!")
	_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -120), SpotView.DUST, 24))
	EventBus.progress_made.emit()


func _on_built(spot: Academy.Spot) -> void:
	_sounds.play(&"built")
	_view(spot).hop()
	_floppy.cheer()
	_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -200), GOLD, 40))
	for student in _move_in(spot):
		student.greet()
	EventBus.progress_made.emit()


func _move_in(spot: Academy.Spot) -> Array[StudentView]:
	var moved: Array[StudentView] = []
	for i in spot.data.students.size():
		var student := StudentView.make(spot.data.students[i], spot.data.door, i)
		_things.add_child(student)
		moved.append(student)
	return moved


# Effects


func _pop_into_basket(icon: Texture2D, from: Vector2, wait: float) -> void:
	var item := Art.sprite(icon)
	item.position = from
	_effects.add_child(item)
	var fly := func(t: float) -> void:
		item.position = from.lerp(_floppy.position + Vector2(0, -120), t) + Vector2(0, -sin(t * PI) * 150)
	var tween := item.create_tween()
	tween.tween_interval(wait)
	tween.tween_method(fly, 0.0, 1.0, 0.5)
	tween.tween_callback(item.queue_free)


## Twinkle carries the parcel away over the fountain.
func _fly_parcel() -> void:
	var flight := Node2D.new()
	flight.add_child(Art.painting(TWINKLE, 100))
	var parcel := Art.sprite(PARCEL)
	parcel.position.y = 76
	flight.add_child(parcel)
	var from := FOUNTAIN * TILE + Vector2(0, -60)
	flight.position = from
	_effects.add_child(flight)
	var fly := func(t: float) -> void: flight.position = from + Vector2(sin(t * 7) * 120, -t * t * 1700)
	var tween := flight.create_tween()
	tween.tween_interval(0.15)
	tween.tween_method(fly, 0.0, 1.0, 1.7)
	tween.tween_callback(flight.queue_free)


func _rain_brick(number: int) -> void:
	var brick := Art.sprite(OrdersPanel.BRICK)
	var to := _floppy.position + Vector2(randf_range(-190, 190), randf_range(-60, 60))
	brick.position = to + Vector2(0, -620)
	brick.modulate.a = 0
	_effects.add_child(brick)
	var tween := brick.create_tween()
	tween.tween_interval(0.25 + number * 0.05)
	tween.tween_property(brick, "modulate:a", 1.0, 0.05)
	tween.tween_property(brick, "position", to, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.3)
	tween.tween_property(brick, "position", _to_world(_hud.page.position + AcademyHud.BRICKS_POINT), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(brick.queue_free)


func _rise(text: String, from: Vector2) -> void:
	var words := Art.label(56, 700)
	words.text = text
	words.position += from
	_effects.add_child(words)
	var tween := words.create_tween().set_parallel()
	tween.tween_property(words, "position:y", words.position.y - 70, 1.0)
	tween.tween_property(words, "modulate:a", 0.0, 0.3).set_delay(0.7)
	tween.chain().tween_callback(words.queue_free)


# Popups


func _open_popup(popup: PaperPopup) -> void:
	if _popup:
		return
	if _panel:
		_panel.close()
	_is_held = false
	_wanted = null
	_academy.walker.stop()
	_popup = popup
	popup.closed.connect(func() -> void: _popup = null)
	_hud.page.add_child(popup)


func _greet() -> void:
	var popup := ChoicePopup.new("Headmistress Olivia")
	popup.add_picture(OLIVIA, Person.FRAMES, 4)
	popup.add_text("The Dragon cracked our Academy.\nWill you help us rebuild it?", 40)
	popup.add_answer("Yes, I will!")
	popup.closed.connect(
		func() -> void:
			GameState.asked.append("academy")
			_floppy.cheer()
			_sounds.play(&"welcome")
			EventBus.progress_made.emit()
	)
	_open_popup(popup)


## A dorm may have been finished while she was in the grove, so this keeps an eye out.
func _name_new_homes() -> void:
	if _popup or "academy" not in GameState.asked:
		return
	for spot in _academy.spots:
		if spot.data.job == BuildingData.Job.HOME and spot.stage == Academy.Stage.BUILT and String(spot.data.id) not in GameState.asked:
			_name_home(spot)
			return


func _name_home(spot: Academy.Spot) -> void:
	var id := String(spot.data.id)
	var shown := SidePanel.frame_of(spot.data.sprite_texture, spot.data.frames, Academy.Stage.BUILT, 1)
	var popup := NamePopup.new("What is this dorm called?", GameState.place_name(spot.data), shown, DORM_IDEAS)
	popup.chosen.connect(
		func(given: String) -> void:
			if id not in GameState.asked:
				GameState.asked.append(id)
			GameState.names[id] = given
			_sounds.play(&"welcome")
			EventBus.progress_made.emit()
	)
	_open_popup(popup)


func _open_debug() -> void:
	var popup := DebugPopup.new("%d orders sent" % _academy.sent, DebugPopup.ACADEMY_CHOICES)
	popup.chosen.connect(_debug)
	_open_popup(popup)


func _debug(what: StringName) -> void:
	match what:
		&"bricks": _academy.bricks += 200
		&"pebbles": _academy.add(GameState.PEBBLE, 5)
		&"stars": _academy.stars += 5
		&"timers": _academy.finish_timers()
		&"teleport":
			# Only to where she could have walked.
			for i in _academy.spots.size():
				var spot := _academy.spots[_next_teleport % _academy.spots.size()]
				_next_teleport += 1
				if _academy.walker.can_reach(spot.data.door):
					_academy.walker.stop()
					_academy.walker.position = spot.data.door
					_hud.hints.note(GameState.place_name(spot.data))
					break
		&"names":
			for spot in _academy.spots:
				GameState.names.erase(String(spot.data.id))
				GameState.asked.erase(String(spot.data.id))
	EventBus.progress_made.emit()


# First steps


## Points a bouncing arrow at the next thing to do until the first dorm stands.
func _teach() -> void:
	var to: Academy.Spot
	var text := ""
	var dorm := _academy.spot(FIRST_DORM)
	if _academy.can_rebuild(dorm):
		to = dorm
		text = "You have enough Bricks! Tap the cracked dorm to rebuild it"
	elif _academy.sent == 0 and _academy.has_all(Catalog.academy.first_needs):
		to = _academy.spot(&"order_board")
		text = "Take the Glow Moss to the Order Board"
	elif _academy.sent == 0:
		text = "It's growing! Look around while you wait"
		for spot in _academy.spots:
			if spot.data.grows == &"glow_moss" and spot.is_ripe():
				to = spot
				text = "Your Glow Moss is ready! Tap it to pick it"
		if _academy.spots.all(func(spot: Academy.Spot) -> bool: return not spot.is_planted or spot.data.grows != &"glow_moss"):
			to = _academy.spot(&"moss_bed_2")
			text = "Mushy would like some Glow Moss. Tap the bed to plant it"
	_hud.hints.hint(text)
	# At the door its bubble says enough.
	_arrow.visible = to != null and not _popup and not _panel and _academy.spot_at(_academy.walker.position) != to
	if to and _arrow.visible:
		_point_at(_view(to).top() + Vector2(0, -160 if _view(to).bubble.visible else 0))


## At the edge of the screen the arrow turns towards what she can't see yet.
func _point_at(at: Vector2) -> void:
	var screen := get_viewport_rect().size
	var room := Rect2(ARROW_MARGIN.position, screen - ARROW_MARGIN.size)
	var seen := _world.get_global_transform_with_canvas() * at
	var held := seen.clamp(room.position, room.end)
	var off := seen - held
	var turn := 0.0
	if off.length() < NEARLY_SEEN:
		pass
	elif absf(off.x) > absf(off.y):
		turn = -PI / 2 if off.x > 0 else PI / 2
	elif off.y < 0:
		turn = PI
	_arrow.rotation = turn
	var bounce := 0.0 if GameState.calm else absf(sin(Time.get_ticks_msec() / 260.0)) * -28
	_arrow.position = _to_world(held) + Vector2(0, bounce).rotated(turn)


# The map


func _place_things() -> void:
	var map := Catalog.map
	for y in map.things.size():
		for x in map.things[y].length():
			var letter := map.things[y][x]
			# The same mix every time, but no rows of twins.
			var pick := x * 7 + y * 3
			var thing: Sprite2D
			if letter in THINGS:
				thing = Art.sprite(THINGS[letter][pick % THINGS[letter].size()])
			elif letter in JOINED:
				thing = Art.sprite(JOINED[letter], 8)
				thing.frame = _joined(map, x, y, letter)
			elif letter == SPARE_BED_LETTER:
				thing = Art.sprite(SPARE_BED, 4)
			else:
				continue
			if letter in TREES:
				thing.scale *= 0.9 + 0.06 * (pick % 4)
				thing.flip_h = pick % 5 < 2
			thing.offset.y = -thing.texture.get_height() / 2.0
			var width: int = MapData.COVERS.get(letter, Vector2i.ONE).x
			thing.position = Vector2(x + (1.0 if width % 2 == 0 else 0.5), y + 1) * TILE
			_things.add_child(thing)


## Fences and hedges join up: 1 for a neighbour on the left, 2 on the right, 4 below.
func _joined(map: MapData, x: int, y: int, letter: String) -> int:
	var sum := 0
	if x > 0 and map.things[y][x - 1] == letter:
		sum += 1
	if x + 1 < map.things[y].length() and map.things[y][x + 1] == letter:
		sum += 2
	if y + 1 < map.things.size() and map.things[y + 1][x] == letter:
		sum += 4
	return sum
