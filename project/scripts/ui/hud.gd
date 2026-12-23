class_name Hud
extends Node2D
## What is always on screen: Stardust, the wave, what Floppy carries, and a hint.

signal hedge_pressed
signal egg_pressed(id: StringName)
signal wave_pressed

const STARDUST := preload("res://assets/sprites/stardust.png")
const HEDGE := preload("res://assets/sprites/hedge.png")
const TILE := Vector2(116, 116)
const CHOSEN := Color(1.0, 1.0, 1.0)
const NOT_CHOSEN := Color(0.86, 0.82, 0.8)

## The egg id or &"hedge" she is about to put down, or empty.
var chosen: StringName = &""

var _total := Label.new()
var _rate := Label.new()
var _wave := Label.new()
var _ready_button: Button
var _basket := HBoxContainer.new()
var _hint_panel := PanelContainer.new()
var _hint := Label.new()
var _hedge_tile: Button
var _egg_tiles: Dictionary[StringName, Button] = {}
var _shown_total := 0.0
var _basket_shown: Array[StringName] = [&"nothing yet"]
var _note_left := 0.0
var _hint_text := ""


## 1240 becomes "1,240", and 1.5 stays "1.5".
static func amount(number: float) -> String:
	var digits := str(int(number))
	var spaced := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			spaced += ","
		spaced += digits[i]
	return spaced if is_equal_approx(number, int(number)) else "%s.%d" % [spaced, int(number * 10) % 10]


static func clock(seconds: float) -> String:
	var left := ceili(maxf(0, seconds))
	return "%d:%02d" % [left / 60, left % 60]


func _ready() -> void:
	_shown_total = GameState.nook.stardust

	var purse := _panel(Rect2(420, 10, 340, 100))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", -12)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	purse.add_child(column)
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 10)
	column.add_child(line)
	line.add_child(PaperPopup.picture(STARDUST, 1))
	_total.add_theme_font_size_override("font_size", 54)
	line.add_child(_total)
	_rate.add_theme_font_size_override("font_size", 26)
	_rate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_rate)

	var wave_panel := _panel(Rect2(12, 10, 270, 64))
	_wave.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wave.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wave_panel.add_child(_wave)
	_ready_button = PaperPopup.button("I'm ready!", func() -> void: wave_pressed.emit(), Vector2(190, 64))
	_ready_button.position = Vector2(898, 10)
	add_child(_ready_button)

	_basket.position = Vector2(230, 698)
	_basket.size = Vector2(720, TILE.y)
	_basket.alignment = BoxContainer.ALIGNMENT_CENTER
	_basket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_basket.add_theme_constant_override("separation", 12)
	add_child(_basket)

	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_panel.add_child(_hint)
	add_child(_hint_panel)
	_hint_panel.hide()


func _process(delta: float) -> void:
	var nook := GameState.nook
	_shown_total = move_toward(_shown_total, nook.stardust, maxf(30, absf(nook.stardust - _shown_total) * 6) * delta)
	_total.text = amount(roundi(_shown_total))
	_rate.text = "%s  +%s a second" % [GameState.name_of("stardust"), amount(snappedf(nook.rate(), 0.1))]

	var field := GameState.field
	var waiting := field.is_waiting_for_a_familiar()
	_wave.text = "Wave %d" % field.wave
	if field.resting and not waiting:
		_wave.text += " in %d" % ceili(field.rest_left)
	_ready_button.visible = field.resting and not waiting

	if GameState.basket != _basket_shown:
		_fill_basket()
	_hedge_tile.modulate = CHOSEN if chosen == &"hedge" or not chosen else NOT_CHOSEN
	_hedge_tile.disabled = nook.stardust < Catalog.balance.hedge_price
	for id in _egg_tiles:
		_egg_tiles[id].modulate = CHOSEN if chosen == id or not chosen else NOT_CHOSEN
	for tile: Button in _basket.get_children():
		tile.position.y = -10 if chosen and tile.get_meta("holds") == chosen else 0

	_note_left -= delta
	if _note_left <= 0:
		_write(_hint_text)


## Stays until it changes. Empty takes it away.
func hint(text: String) -> void:
	_hint_text = text


## Shows for a moment, over the hint.
func note(text: String) -> void:
	_write(text)
	_note_left = 2.6


## Where the hedge button is, for the arrow that points at it.
func hedge_point() -> Vector2:
	return _hedge_tile.global_position + Vector2(TILE.x / 2, -10)


func _write(text: String) -> void:
	_hint_panel.visible = not text.is_empty()
	if _hint.text == text:
		return
	_hint.text = text
	_hint_panel.reset_size()
	_hint_panel.position = Vector2(590 - _hint_panel.size.x / 2, 116)


func _panel(area: Rect2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = area.position
	panel.size = area.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	return panel


func _fill_basket() -> void:
	_basket_shown = GameState.basket.duplicate()
	for tile in _basket.get_children():
		_basket.remove_child(tile)
		tile.queue_free()
	_egg_tiles.clear()
	for id in _basket_shown:
		if id not in _egg_tiles:
			var data := Catalog.familiar(id)
			var tile := _tile(id, PaperPopup.picture(data.egg_texture(), 4, 2), "x%d" % _basket_shown.count(id))
			tile.pressed.connect(func() -> void: egg_pressed.emit(id))
			_egg_tiles[id] = tile
	_hedge_tile = _tile(&"hedge", PaperPopup.picture(HEDGE, 1, 2), "Hedge %d" % Catalog.balance.hedge_price)
	_hedge_tile.pressed.connect(func() -> void: hedge_pressed.emit())


func _tile(holds: StringName, shown: TextureRect, text: String) -> Button:
	var tile := PaperPopup.button("", func() -> void: pass, TILE)
	tile.set_meta("holds", holds)
	var inside := VBoxContainer.new()
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inside.alignment = BoxContainer.ALIGNMENT_CENTER
	inside.add_theme_constant_override("separation", -2)
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(inside)
	inside.add_child(shown)
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 26)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inside.add_child(label)
	_basket.add_child(tile)
	return tile
