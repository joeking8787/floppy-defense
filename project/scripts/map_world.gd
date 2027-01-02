class_name MapWorld
extends Node2D
## A map on screen with Floppy walking about in it: the Academy, or the inside of one of its buildings. This is what they
## share. Each says for itself what stands there and what a tap on it does. Points here are in the World node, where a tile
## is 64 wide.

signal title_pressed

const TILE := 64.0
## The Academy's view is zoomed out, so bubbles, the arrow and what flies about are drawn larger than life.
const LARGER := 1.7
## Seconds a finger has to stay down before Floppy follows it.
const HOLD_SEC := 0.22
const FOLLOW_EVERY_SEC := 0.12
## The camera looks at her middle.
const ABOVE_FEET := Vector2(0, -140)
const GOLD: Array[Color] = [Color("ffe27a"), Color.WHITE]
## What flies to her basket lies this far apart, and never wider than this all together.
const APART := 70.0
const ALL_APART := 280.0
## Moss is dark, so gold on it needs more light.
const GOLDEN_SHINE := Color(1.6, 1.45, 1.1)
## Seconds that words take to rise. She needs longer to read about a golden harvest.
const RISE_SEC := 1.0
const GOLDEN_RISE_SEC := 2.2
## Words about something else from the same harvest stand this far below the first.
const NEXT_WORDS := 96.0
const PARCEL := preload("res://assets/painted/ui/item-parcel.webp")
const TWINKLE := preload("res://assets/painted/twinkle.webp")
## Scenery is drawn this far outside the screen, in tiles, so nothing pops up when the camera hurries.
const BEYOND_SCREEN := 8.0

## The place the Quest Book is showing her, until she gets there.
var guide: Academy.Spot

var _academy: Academy
var _map: MapData
var _walker: Walker
var _floppy := FloppyView.new()
var _shown: Dictionary[RegionData, Shown] = {}
## The tiles around the screen that were drawn last.
var _seen := Rect2i()
var _panel: SidePanel
## The panel closes once she walks away from here: its door, or where she opened it.
var _panel_at := Vector2.ZERO
var _popup: PaperPopup
var _is_held := false
var _held_at := Vector2.ZERO
var _held_sec := 0.0
## How large bubbles and what flies about are here.
var _larger := LARGER
var _shadow_tint := ContactShadow.OLIVE
## What was collected last, and in which frame, so a harvest of two things says both.
var _collected_last: ItemData
var _collected_in := -1
var _collected_rows := 0

@onready var _world: Node2D = $World
@onready var _things: Node2D = $World/Things
@onready var _flat: Node2D = $World/Flat
@onready var _effects: Node2D = $World/Effects
@onready var _camera: FollowCamera = $World/Camera
@onready var _hud: AcademyHud = $Hud
@onready var _sounds: Sounds = $Sounds


# What each map says for itself


## Something else has her attention, so she doesn't walk.
func _is_busy() -> bool:
	return _popup != null


## She is going somewhere else than to what she was sent to.
func _forget_wanted() -> void:
	pass


## Whether what she was sent to is what is drawn at this point.
func _is_still_on_wanted(_point: Vector2) -> bool:
	return false


func _tap(_at: Vector2) -> void:
	pass


func _act() -> void:
	pass


func _open_debug() -> void:
	pass


## The place gives a little jump.
func _hop(_spot: Academy.Spot) -> void:
	pass


## Where what this place made comes from.
func _comes_from(_spot: Academy.Spot) -> Vector2:
	return _floppy.position


## Where Twinkle picks up what she sends.
func _parcel_from() -> Vector2:
	return _floppy.position


# Coming in


func _come_to(map: MapData, walker: Walker) -> void:
	_academy = GameState.academy
	_map = map
	_walker = walker
	_camera.bounds = Rect2(Vector2.ZERO, map.size() * TILE)


func _put_floppy() -> void:
	_floppy.walker = _walker
	_floppy.shadow = ContactShadow.make(Person.SHADOW)
	_floppy.shadow.tint = _shadow_tint
	_floppy.position = _walker.position * TILE
	_floppy.carry(BackBasket.new())
	_things.add_child(_floppy)


func _look_at_floppy() -> void:
	_camera.target = _floppy.position
	_camera.make_current()
	_camera.jump()
	_hide_what_is_far()


# Walking


func _walk(delta: float) -> void:
	if _is_busy():
		_walker.push(Vector2.ZERO, 0)
	else:
		_follow_finger(delta)
		var direction := Input.get_vector(&"walk_left", &"walk_right", &"walk_up", &"walk_down")
		var distance := Catalog.academy.walk_speed * minf(delta, Catalog.balance.max_step_sec)
		_walker.push(direction, distance)
		if direction:
			_forget_wanted()
		else:
			_walker.advance(distance)
	_floppy.position = _walker.position * TILE


func _touch(event: InputEvent) -> void:
	if event.is_action_pressed(&"act"):
		_act()
		return
	var touch := event as InputEventScreenTouch
	if touch and touch.pressed and touch.index == 0:
		_tap(touch.position)
	var drag := event as InputEventScreenDrag
	if drag and drag.index == 0:
		_held_at = drag.position


## The finger that tapped is still down, so she may follow it.
func _hold(at: Vector2) -> void:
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
	# Holding still on what she tapped is only a slow tap.
	if _is_still_on_wanted(point * TILE):
		return
	_forget_wanted()
	if point.distance_to(_walker.position) > 0.6:
		_walker.go_to(point)


func _to_world(at: Vector2) -> Vector2:
	return _world.get_global_transform_with_canvas().affine_inverse() * at


# Panels and popups


func _open_settings() -> void:
	var settings := SettingsPopup.new()
	settings.title_pressed.connect(title_pressed.emit)
	settings.debug_pressed.connect(_open_debug)
	_open_popup(settings)


func _open_panel(panel: SidePanel) -> void:
	if _panel:
		_panel.close()
	_panel = panel
	_panel_at = panel.spot.data.door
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


func _open_make(spot: Academy.Spot) -> void:
	_academy.collect(spot)
	var panel := MakePanel.new(spot)
	panel.make_pressed.connect(
		func(recipe: RecipeData) -> void:
			if _academy.make(spot, recipe):
				_sounds.play(&"scoop")
				_hop(spot)
				EventBus.progress_made.emit()
	)
	_open_panel(panel)


## Olivia's Quest Book, with what she says about what to do next.
func _open_hall(spot: Academy.Spot, chosen: QuestData = null) -> void:
	var panel := QuestPanel.new(spot, _advice(), chosen)
	panel.show_pressed.connect(
		func(quest: QuestData) -> void:
			guide = GameState.quest_place(quest)
			panel.close()
	)
	panel.read_pressed.connect(
		func(quest: QuestData) -> void:
			var lines: PackedStringArray = quest.before + quest.after
			_speak(_quest_lines(quest, lines), "Next", _open_hall.bind(spot, quest))
	)
	_open_panel(panel)


func _quest_lines(quest: QuestData, lines: PackedStringArray) -> PackedStringArray:
	var named := PackedStringArray()
	for line in lines:
		named.append(GameState.quest_words(quest, line))
	return named


## What Olivia says about what to do next, once the Quest Book is done.
func _advice() -> String:
	var next := _academy.next_to_rebuild()
	if next and _academy.can_rebuild(next):
		return "You have enough Bricks to rebuild the %s!" % _short_name(next.data)
	if next:
		return "Next we could rebuild the %s. That takes %d Bricks." % [_short_name(next.data), next.data.build_cost]
	if _academy.next_level_at():
		return "Every order you send brings Academy stars. More of them open more buildings!"
	return "The Academy looks lovelier every day. You have sent %d orders!" % _academy.sent


## Without whose it is, so it reads well after "the".
func _short_name(data: BuildingData) -> String:
	return data.display_name.trim_prefix("Sydney's ").trim_prefix("Floppy's ")


func _open_popup(popup: PaperPopup) -> void:
	if _popup:
		return
	if _panel:
		_panel.close()
	_is_held = false
	_forget_wanted()
	_walker.stop()
	_popup = popup
	popup.closed.connect(func() -> void: _popup = null)
	_hud.page.add_child(popup)


## One speech bubble after another. `then` comes after the last one, so closing the game before that tells them again.
func _speak(lines: PackedStringArray, last_answer: String, then: Callable, at := 0) -> void:
	var popup := ChoicePopup.speech(QuestData.speaker(lines[at]), QuestData.words(lines[at]))
	if at == lines.size() - 1:
		popup.add_answer(last_answer, then)
	else:
		popup.add_answer("Next", _speak.bind(lines, last_answer, then, at + 1))
	_open_popup(popup)


func _remember(told: String) -> void:
	GameState.asked.append(told)
	EventBus.progress_made.emit()


# What the rules say happened


func _on_collected(spot: Academy.Spot, item: ItemData, count: int, is_golden: bool) -> void:
	_sounds.play(&"welcome" if is_golden else &"egg")
	_floppy.cheer()
	_hop(spot)
	var from := _comes_from(spot)
	_effects.add_child(Burst.make(from, GOLD, 48 if is_golden else 16))
	for i in count:
		_pop_into_basket(item.icon, from + Vector2(minf(APART, ALL_APART / count) * i, 0), i * 0.12, is_golden)
	var words := "+%d %s" % [count, item.in_words(count)]
	var is_same_harvest := _collected_in == Engine.get_process_frames() and _collected_last != item
	_collected_rows = _collected_rows + 1 if is_same_harvest else 0
	_collected_in = Engine.get_process_frames()
	_collected_last = item
	var above := from + Vector2(0, -120 + NEXT_WORDS * _larger / LARGER * _collected_rows)
	if is_golden:
		_rise(words if _collected_rows else "Golden harvest! " + words, above, GOLDEN_RISE_SEC)
	else:
		_rise(words, above)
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
	_hud.hints.note("Thank you from %s!" % OrdersPanel.name_of(order.from).replace("The ", "the "))
	EventBus.progress_made.emit()


# Effects


func _pop_into_basket(icon: Texture2D, from: Vector2, wait: float, is_golden := false) -> void:
	var item := Art.sprite(icon)
	if is_golden:
		item.material = Shimmer.golden()
		item.modulate = GOLDEN_SHINE
	item.scale *= _larger
	item.position = from
	_effects.add_child(item)
	var fly := func(t: float) -> void:
		item.position = from.lerp(_floppy.position + Vector2(0, -120), t) + Vector2(0, -sin(t * PI) * 150)
	var tween := item.create_tween()
	tween.tween_interval(wait)
	tween.tween_method(fly, 0.0, 1.0, 0.5)
	tween.tween_callback(item.queue_free)


## Twinkle carries the parcel away over everything.
func _fly_parcel() -> void:
	var flight := Node2D.new()
	flight.add_child(Art.painting(TWINKLE, 109))
	var parcel := Art.sprite(PARCEL)
	parcel.position.y = 76
	flight.add_child(parcel)
	var from := _parcel_from()
	flight.position = from
	_effects.add_child(flight)
	var fly := func(t: float) -> void: flight.position = from + Vector2(sin(t * 7) * 120, -t * t * 1700)
	var tween := flight.create_tween()
	tween.tween_interval(0.15)
	tween.tween_method(fly, 0.0, 1.0, 1.7)
	tween.tween_callback(flight.queue_free)


func _rain_brick(number: int) -> void:
	var brick := Art.sprite(OrdersPanel.BRICK)
	brick.scale *= _larger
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


func _rise(text: String, from: Vector2, seconds := RISE_SEC) -> void:
	var words := Art.label(roundi(84 * _larger / LARGER), 1800)
	words.text = text
	words.position += from
	_effects.add_child(words)
	var tween := words.create_tween().set_parallel()
	tween.tween_property(words, "position:y", words.position.y - 70, seconds)
	tween.tween_property(words, "modulate:a", 0.0, 0.3).set_delay(seconds - 0.3)
	tween.chain().tween_callback(words.queue_free)


# The scenery


## What stands in one region while she is near it.
class Shown:
	var nodes: Array[Node] = []
	## Null where nothing small grows.
	var details: DetailsView
	var shadows: ShadowsView
	## What never moves, and the room each takes up in the world. It is only drawn near the screen.
	var still: Array[CanvasItem] = []
	var rooms: Array[Rect2] = []

	func add_still(node: Node2D, room: Rect2) -> void:
		nodes.append(node)
		still.append(node)
		rooms.append(room)

	## From now on it is always drawn. She has it in her hand, or it is going away.
	func drop_still(node: Node2D) -> void:
		var i := still.find(node)
		if i >= 0:
			still.remove_at(i)
			rooms.remove_at(i)
			node.show()


## What the letters of this part of the map say.
func _stand_scenery(area: Rect2i, shown: Shown) -> void:
	var shadows := ShadowsView.new()
	shadows.tint = _shadow_tint
	_flat.add_child(shadows)
	shown.nodes.append(shadows)
	shown.shadows = shadows
	var pools := WarmLight.on_ground()
	_flat.add_child(pools)
	shown.nodes.append(pools)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var letter := _map.things[y][x]
			var thing := Scenery.make(_map, x, y)
			if thing:
				(_flat if Scenery.is_flat(_map, letter) else _things).add_child(thing)
				shown.add_still(thing, thing.transform * thing.get_rect())
				if Scenery.casts_shadow(_map, letter):
					shadows.add(thing, thing.position)
				if letter == Scenery.LAMP:
					pools.add_pool(thing.position)
			if letter == MapData.BRIDGE:
				var wall := Scenery.near_wall(x, y)
				_things.add_child(wall)
				shown.add_still(wall, wall.transform * wall.get_rect())


## Hides the scenery that is nowhere near the screen, whenever the camera has moved a tile.
func _hide_what_is_far() -> void:
	var size := get_viewport_rect().size / _world.scale
	var around := Rect2(_camera.position - size / 2, size).grow(BEYOND_SCREEN * TILE)
	var seen := Rect2i(around.position / TILE, around.size / TILE)
	if seen == _seen:
		return
	_seen = seen
	for shown: Shown in _shown.values():
		for i in shown.still.size():
			shown.still[i].visible = around.intersects(shown.rooms[i])
