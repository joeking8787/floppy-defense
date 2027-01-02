class_name AcademyHud
extends CanvasLayer
## What is always on screen at the Academy: Bricks, Academy stars, the basket, and the joystick when it is on.
## In Floppy's room only the gear, the Quest Book, the hints and what she walks with are left, and Move is Decorate. While she decorates,
## her Bricks show, and Undo and Done are in the DecorTray.

signal settings_pressed
signal act_pressed
signal debug_pressed
signal move_pressed
signal undo_pressed
signal done_pressed
signal quest_book_pressed

const BRICK := preload("res://assets/painted/ui/item-brick.webp")
const STAR := preload("res://assets/painted/ui/item-academy-star.webp")
const GEAR := preload("res://assets/painted/ui/icon-gear.webp")
const BOOK := preload("res://assets/painted/ui/icon-book.webp")
const HAND := preload("res://assets/painted/ui/bubble-talk.webp")
const TICK := preload("res://assets/painted/ui/icon-tick.webp")
const DESIGN_SIZE := PaperPopup.DESIGN_SIZE
const BAR_HEIGHT := 69.0
## With more kinds of things in the basket than this they get smaller, and then the x goes too, so they all fit.
const MANY_KINDS := 4
const ALMOST_ALL_KINDS := 7
const BASKET_AREA := Rect2(476, 8, 578, BAR_HEIGHT)
## The gear can be tapped a little below its picture, so it is no harder to hit than the bar was tall.
const GEAR_AREA := Rect2(1064, 8, 108, 92)
## Under the Bricks, or the name of her room.
const QUEST_BOOK_AREA := Rect2(8, 84, 72, 72)
## Move is in the corner. While she moves things, Undo and the tick are there instead.
const CORNER_BUTTON := Vector2(180, 104)
const CORNER := Vector2(8, 708)
## Where Bricks fly to when they are earned, in the design area.
const BRICKS_POINT := Vector2(50, 42)
## In her room they are beside the wall, so nothing of that is hidden.
const HOME_BRICKS_AREA := Rect2(6, 8, 130, 58)

## Set in the scene.
@export var is_indoors := false
## Off inside the other buildings, where everything stays where its keeper put it.
@export var can_move := true

var hints := HintBar.slim()
## Everything sits in here, centred on screens of any shape.
var page := Control.new()
## She is moving her buildings or decorating, so whatever is for walking about waits.
var is_moving := false
var can_undo := false

## What only the Academy needs.
var _outside := Control.new()
var _bricks: Label
var _stars: Label
var _shown_bricks := 0.0
var _items: Dictionary[StringName, Label] = {}
var _nothing: Label
var _basket_row := HBoxContainer.new()
var _joystick := VirtualJoystick.new()
var _act: Button
var _act_picture: TextureRect
var _taps: Array[int] = []
var _gear: Button
var _quest_book: Button
var _secret: Button
var _move: Button
var _undo: Button
var _done: Button


func _ready() -> void:
	page.size = DESIGN_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_joystick()
	add_child(page)
	_outside.size = DESIGN_SIZE
	_outside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outside.visible = not is_indoors
	page.add_child(_outside)
	_bricks = _home_counter() if is_indoors else _counter(Rect2(8, 8, 240, BAR_HEIGHT), BRICK)
	_stars = _counter(Rect2(256, 8, 212, BAR_HEIGHT), STAR)
	_stars.add_theme_font_size_override("font_size", 30)
	_shown_bricks = GameState.academy.bricks
	var secret := PaperPopup.button("", _count_taps, Vector2(240, 92))
	secret.position = Vector2(8, 8)
	secret.modulate.a = 0
	_outside.add_child(secret)
	_secret = secret

	var basket := PanelContainer.new()
	basket.theme_type_variation = &"SlimPaper"
	basket.position = BASKET_AREA.position
	basket.size = BASKET_AREA.size
	basket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outside.add_child(basket)
	var row := _basket_row
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	basket.add_child(row)
	_nothing = PaperPopup.line("Floppy's basket is empty", 26)
	row.add_child(_nothing)
	for item in Catalog.items():
		_items[item.id] = SidePanel.add_need(row, item)
		_items[item.id].custom_minimum_size.x = 64
		_items[item.id].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	var gear := PaperPopup.button("", _press_gear, GEAR_AREA.size)
	gear.position = GEAR_AREA.position
	page.add_child(gear)
	_gear = gear
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var box: PaintedBox = gear.get_theme_stylebox(state).duplicate()
		box.clear_below = GEAR_AREA.size.y - BAR_HEIGHT
		box.shown_corner = BAR_HEIGHT / 2
		gear.add_theme_stylebox_override(state, box)
	var picture := PaperPopup.picture(GEAR, 1, 2.2)
	picture.position = (Vector2(GEAR_AREA.size.x, BAR_HEIGHT) - picture.custom_minimum_size) / 2
	gear.add_child(picture)

	_quest_book = PaperPopup.button("", func() -> void: quest_book_pressed.emit(), QUEST_BOOK_AREA.size)
	_quest_book.position = QUEST_BOOK_AREA.position
	page.add_child(_quest_book)
	var book := PaperPopup.picture(BOOK, 1, 2.2)
	book.position = (QUEST_BOOK_AREA.size - book.custom_minimum_size) / 2
	_quest_book.add_child(book)

	_act = PaperPopup.button("", func() -> void: act_pressed.emit(), Vector2(156, 148))
	_act.position = Vector2(1004, 652)
	page.add_child(_act)
	_act_picture = PaperPopup.picture(HAND, 1, 3)
	_act_picture.position = Vector2(27, 16)
	_act.add_child(_act_picture)
	_move = _corner_button("Decorate" if is_indoors else "Move", move_pressed, 0)
	if is_indoors:
		_move.reparent(page)
	_undo = _corner_button("Undo", undo_pressed, 0)
	_done = _corner_button("", done_pressed, 1)
	var said := HBoxContainer.new()
	said.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	said.alignment = BoxContainer.ALIGNMENT_CENTER
	said.mouse_filter = Control.MOUSE_FILTER_IGNORE
	said.add_theme_constant_override("separation", 6)
	said.add_child(PaperPopup.picture(TICK, 1, 1.9))
	said.add_child(PaperPopup.line("Done", 30))
	_done.add_child(said)
	page.add_child(hints)
	get_viewport().size_changed.connect(_centre)
	_centre()


## A joystick that is hidden or gone doesn't notice when a finger leaves it, and Floppy would go on walking.
func _exit_tree() -> void:
	let_go_of_joystick()


func let_go_of_joystick() -> void:
	for way: StringName in [&"walk_left", &"walk_right", &"walk_up", &"walk_down"]:
		Input.action_release(way)


func _process(delta: float) -> void:
	var academy := GameState.academy
	_shown_bricks = move_toward(_shown_bricks, academy.bricks, maxf(24, absf(academy.bricks - _shown_bricks) * 4) * delta)
	_bricks.text = Hud.amount(roundi(_shown_bricks))
	_stars.text = "%d/%d" % [academy.stars, academy.next_level_at()] if academy.next_level_at() else str(academy.stars)
	var is_crowded := academy.basket.size() > MANY_KINDS
	var is_full := academy.basket.size() > ALMOST_ALL_KINDS
	_basket_row.add_theme_constant_override("separation", 2 if is_full else 4 if is_crowded else 8)
	for item in _items:
		var has := academy.count(item)
		_items[item].text = ("%d" if is_full else "x%d") % has
		_items[item].visible = has > 0
		var parent := _items[item].get_parent()
		var icon: Control = parent.get_child(_items[item].get_index() - 1)
		icon.visible = has > 0
		icon.custom_minimum_size = Vector2.ONE * (25 if is_full else 26 if is_crowded else 40)
		_items[item].custom_minimum_size.x = 24 if is_full else 28 if is_crowded else 64
		_items[item].add_theme_font_size_override("font_size", 20 if is_full else 21 if is_crowded else 26)
	_nothing.visible = academy.basket.is_empty()
	_joystick.visible = GameState.joystick and not is_moving
	_gear.visible = not is_moving
	_quest_book.visible = not is_moving
	_secret.visible = not is_moving
	_move.visible = can_move and not is_moving
	if is_indoors:
		_bricks.get_parent().visible = is_moving
	_undo.visible = is_moving
	_undo.disabled = not can_undo
	_done.visible = is_moving


## The button for her right thumb, with what it would do now. Null hides it.
func offer(shown: Texture2D) -> void:
	_act.visible = shown != null and GameState.joystick
	if shown:
		(_act_picture.texture as AtlasTexture).atlas = shown


## Is this point of the screen for the joystick?
func is_for_joystick(point: Vector2) -> bool:
	return GameState.joystick and _joystick.get_global_rect().has_point(point)


## Is there a button at this point of the screen while she moves things?
func is_on_button(point: Vector2) -> bool:
	return is_moving and (_undo.get_global_rect().has_point(point) or _done.get_global_rect().has_point(point))


func _corner_button(text: String, pressed: Signal, place: int) -> Button:
	var made := PaperPopup.button(text, func() -> void: pressed.emit(), CORNER_BUTTON)
	made.position = CORNER + Vector2((CORNER_BUTTON.x + 12) * place, 0)
	_outside.add_child(made)
	return made


func _centre() -> void:
	var screen := get_viewport().get_visible_rect().size
	page.position = ((screen - DESIGN_SIZE) / 2).round()
	_joystick.position = Vector2(0, page.position.y + 108)
	_joystick.size = Vector2(screen.x / 2, screen.y - _joystick.position.y)


func _add_joystick() -> void:
	_joystick.joystick_mode = VirtualJoystick.JOYSTICK_DYNAMIC
	_joystick.visibility_mode = VirtualJoystick.VISIBILITY_WHEN_TOUCHED
	_joystick.joystick_size = 200
	_joystick.tip_size = 88
	_joystick.action_left = &"walk_left"
	_joystick.action_right = &"walk_right"
	_joystick.action_up = &"walk_up"
	_joystick.action_down = &"walk_down"
	add_child(_joystick)


func _counter(area: Rect2, icon: Texture2D) -> Label:
	var panel := Panel.new()
	panel.theme_type_variation = &"SlimPanel"
	panel.position = area.position
	panel.size = area.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outside.add_child(panel)
	var picture := PaperPopup.picture(icon, 1, 3)
	picture.position = Vector2(18, (area.size.y - picture.custom_minimum_size.y) / 2)
	picture.size = picture.custom_minimum_size
	panel.add_child(picture)
	var words := PaperPopup.line("", 35)
	words.position = Vector2(72, 0)
	words.size = Vector2(area.size.x - 88, area.size.y)
	panel.add_child(words)
	return words


func _home_counter() -> Label:
	var words := _counter(HOME_BRICKS_AREA, BRICK)
	var panel: Panel = words.get_parent()
	panel.reparent(page)
	var picture: Control = panel.get_child(0)
	picture.custom_minimum_size *= 0.8
	picture.size = picture.custom_minimum_size
	picture.position = Vector2(12, (panel.size.y - picture.size.y) / 2)
	words.position.x = 48
	words.size.x = panel.size.x - 58
	words.add_theme_font_size_override("font_size", 27)
	return words


func _press_gear() -> void:
	if DebugPopup.record_settings_tap():
		debug_pressed.emit()
	else:
		settings_pressed.emit()


func _count_taps() -> void:
	var now := Time.get_ticks_msec()
	_taps.append(now)
	_taps = _taps.filter(func(at: int) -> bool: return now - at < Hud.TAPS_WITHIN_MSEC)
	if _taps.size() >= Hud.TAPS_FOR_DEBUG:
		_taps.clear()
		debug_pressed.emit()
