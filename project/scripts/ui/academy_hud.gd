class_name AcademyHud
extends CanvasLayer
## What is always on screen at the Academy: Bricks, Academy stars, the basket, and the joystick when it is on.

signal settings_pressed
signal act_pressed
signal debug_pressed

const BRICK := preload("res://assets/painted/ui/item-brick.webp")
const STAR := preload("res://assets/painted/ui/item-academy-star.webp")
const GEAR := preload("res://assets/painted/ui/icon-gear.webp")
const HAND := preload("res://assets/painted/ui/bubble-talk.webp")
const DESIGN_SIZE := PaperPopup.DESIGN_SIZE
const BASKET_AREA := Rect2(476, 8, 578, 92)
## Where Bricks fly to when they are earned, in the design area.
const BRICKS_POINT := Vector2(56, 54)

var hints := HintBar.new()
## Everything sits in here, centred on screens of any shape.
var page := Control.new()

var _bricks: Label
var _stars: Label
var _shown_bricks := 0.0
var _items: Dictionary[StringName, Label] = {}
var _nothing: Label
var _joystick := VirtualJoystick.new()
var _act: Button
var _act_picture: TextureRect
var _taps: Array[int] = []


func _ready() -> void:
	page.size = DESIGN_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_joystick()
	add_child(page)
	_bricks = _counter(Rect2(8, 8, 240, 92), BRICK)
	_stars = _counter(Rect2(256, 8, 212, 92), STAR)
	_stars.add_theme_font_size_override("font_size", 44)
	_shown_bricks = GameState.academy.bricks
	var secret := PaperPopup.button("", _count_taps, Vector2(240, 92))
	secret.position = Vector2(8, 8)
	secret.modulate.a = 0
	page.add_child(secret)

	var basket := PanelContainer.new()
	basket.position = BASKET_AREA.position
	basket.size = BASKET_AREA.size
	basket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(basket)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	basket.add_child(row)
	_nothing = PaperPopup.line("Floppy's basket is empty", 34)
	row.add_child(_nothing)
	for item in Catalog.items():
		_items[item.id] = SidePanel.add_need(row, item)
		_items[item.id].custom_minimum_size.x = 64
		_items[item.id].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	var gear := PaperPopup.button("", func() -> void: settings_pressed.emit(), Vector2(108, 92))
	gear.position = Vector2(1064, 8)
	page.add_child(gear)
	var picture := PaperPopup.picture(GEAR, 1, 3)
	picture.position = Vector2(18, 10)
	gear.add_child(picture)

	_act = PaperPopup.button("", func() -> void: act_pressed.emit(), Vector2(156, 148))
	_act.position = Vector2(1004, 652)
	page.add_child(_act)
	_act_picture = PaperPopup.picture(HAND, 1, 3)
	_act_picture.position = Vector2(27, 16)
	_act.add_child(_act_picture)
	page.add_child(hints)
	get_viewport().size_changed.connect(_centre)
	_centre()


func _process(delta: float) -> void:
	var academy := GameState.academy
	_shown_bricks = move_toward(_shown_bricks, academy.bricks, maxf(24, absf(academy.bricks - _shown_bricks) * 4) * delta)
	_bricks.text = Hud.amount(roundi(_shown_bricks))
	_stars.text = "%d/%d" % [academy.stars, academy.next_level_at()] if academy.next_level_at() else str(academy.stars)
	# Smaller when she carries many kinds, so they all fit.
	var is_crowded := academy.basket.size() > 4
	for item in _items:
		var has := academy.count(item)
		_items[item].text = "x%d" % has
		_items[item].visible = has > 0
		var parent := _items[item].get_parent()
		var icon: Control = parent.get_child(_items[item].get_index() - 1)
		icon.visible = has > 0
		icon.custom_minimum_size = Vector2.ONE * (30 if is_crowded else 48)
		_items[item].custom_minimum_size.x = 28 if is_crowded else 64
		_items[item].add_theme_font_size_override("font_size", 24 if is_crowded else 38)
	_nothing.visible = academy.basket.is_empty()
	_joystick.visible = GameState.joystick


## The button for her right thumb, with what it would do now. Null hides it.
func offer(shown: Texture2D) -> void:
	_act.visible = shown != null and GameState.joystick
	if shown:
		(_act_picture.texture as AtlasTexture).atlas = shown


## Is this point of the screen for the joystick?
func is_for_joystick(point: Vector2) -> bool:
	return GameState.joystick and _joystick.get_global_rect().has_point(point)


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
	panel.position = area.position
	panel.size = area.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(panel)
	var picture := PaperPopup.picture(icon, 1, 4)
	picture.position = Vector2(16, 14)
	picture.size = picture.custom_minimum_size
	panel.add_child(picture)
	var words := PaperPopup.line("", 52)
	words.position = Vector2(84, 0)
	words.size = Vector2(area.size.x - 100, area.size.y)
	panel.add_child(words)
	return words


func _count_taps() -> void:
	var now := Time.get_ticks_msec()
	_taps.append(now)
	_taps = _taps.filter(func(at: int) -> bool: return now - at < Hud.TAPS_WITHIN_MSEC)
	if _taps.size() >= Hud.TAPS_FOR_DEBUG:
		_taps.clear()
		debug_pressed.emit()
