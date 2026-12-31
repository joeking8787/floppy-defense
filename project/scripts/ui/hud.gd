class_name Hud
extends Node2D
## What is always on screen in a battle: the Ward Pylon's lights, Stardust, the wave, the way to the Academy and the Book.

signal word_pressed
signal flash_pressed
signal book_pressed
signal academy_pressed
signal debug_pressed

const STARDUST := preload("res://assets/painted/ui/item-star.webp")
const PYLON := preload("res://assets/painted/battle/ward-pylon.webp")
const BOOK := preload("res://assets/painted/ui/icon-book.webp")
const GATE := preload("res://assets/painted/ui/icon-gate.webp")
const WORD := preload("res://assets/painted/ui/skill-word.webp")
const FLASH := preload("res://assets/painted/ui/skill-prism.webp")
const SKILL := Vector2(132, 124)
const TAPS_FOR_DEBUG := 3
const TAPS_WITHIN_MSEC := 900

## Where Stardust flies to when it is earned.
const TOTAL_POINT := Vector2(306, 54)

var _total := Label.new()
var _treasure := Label.new()
var _lights := Label.new()
var _wave := Label.new()
var _wave_note := Label.new()
var _gate: Button
var _word: Button
var _word_label := Label.new()
## Sydney's Prism Flash, only while she helps.
var _flash: Button
var _flash_label := Label.new()
var _hints := HintBar.new()
var _banner := Art.label(106, 1180)
var _banner_tween: Tween
var _card := PanelContainer.new()
var _card_tween: Tween
var _shown_total := 0.0
var _taps: Array[int] = []


## A clock made of 24 little dots that go out one by one.
class TimerRing:
	extends Node2D
	const DOTS := 24
	const RADIUS := 32.0
	const DOT := 8.0
	var share := 1.0:
		set(value):
			if ceili(value * DOTS) != ceili(share * DOTS):
				queue_redraw()
			share = value

	func _draw() -> void:
		for i in DOTS:
			var at := Vector2.from_angle(i * TAU / DOTS - PI / 2) * RADIUS
			var lit := i >= DOTS - ceili(share * DOTS)
			draw_circle(at, DOT / 2, Color("e8743f") if lit else Color("dcc298"), true, -1, true)


## 1240 becomes "1,240", and 1.5 stays "1.5".
static func amount(number: float) -> String:
	var digits := str(int(number))
	var spaced := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			spaced += ","
		spaced += digits[i]
	return spaced if is_equal_approx(number, int(number)) else "%s.%d" % [spaced, int(number * 10) % 10]



func _ready() -> void:
	_shown_total = GameState.battle.stardust

	_panel(Rect2(8, 8, 252, 92))
	var pylon := PaperPopup.picture(PYLON, 3, 1)
	pylon.custom_minimum_size = Vector2(60, 76)
	pylon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place_picture(pylon, Vector2(24, 16))
	_place(_lights, Rect2(98, 17, 150, 44), 39)
	var lights_note := Label.new()
	lights_note.text = "lights"
	_place(lights_note, Rect2(98, 50, 150, 32), 19)

	_panel(Rect2(268, 8, 330, 92))
	_place_picture(PaperPopup.picture(STARDUST, 1, 3), Vector2(292, 30))
	_place(_total, Rect2(350, 17, 230, 44), 39)
	_place(_treasure, Rect2(350, 50, 230, 32), 19)
	var secret := Button.new()
	secret.flat = true
	secret.focus_mode = Control.FOCUS_NONE
	secret.position = Vector2(268, 8)
	secret.size = Vector2(330, 92)
	secret.modulate.a = 0
	secret.pressed.connect(_count_taps)
	add_child(secret)

	_panel(Rect2(606, 8, 330, 92))
	_place(_wave, Rect2(634, 17, 284, 44), 37)
	_place(_wave_note, Rect2(634, 50, 284, 32), 19)

	_gate = PaperPopup.button("", func() -> void: academy_pressed.emit(), Vector2(114, 92))
	_gate.position = Vector2(944, 8)
	add_child(_gate)
	var gate_picture := PaperPopup.picture(GATE, 1, 3)
	gate_picture.position = Vector2(21, 10)
	_gate.add_child(gate_picture)

	var book := PaperPopup.button("", func() -> void: book_pressed.emit(), Vector2(104, 92))
	book.position = Vector2(1066, 8)
	add_child(book)
	_place_picture(PaperPopup.picture(BOOK, 1, 3), Vector2(1079, 18))

	_word = _skill_button(WORD, func() -> void: word_pressed.emit(), Vector2(524, 690), _word_label)
	# On the left, because cards come up on the right.
	_flash = _skill_button(FLASH, func() -> void: flash_pressed.emit(), Vector2(382, 690), _flash_label)

	add_child(_hints)

	_banner.position = Vector2(0, 250)
	_banner.theme_type_variation = &"ForestTitle"
	_banner.hide()
	add_child(_banner)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.hide()
	add_child(_card)


func _process(delta: float) -> void:
	var battle := GameState.battle
	_shown_total = move_toward(_shown_total, battle.stardust, maxf(40, absf(battle.stardust - _shown_total) * 6) * delta)
	_total.text = amount(roundi(_shown_total))
	_treasure.text = GameState.name_of("stardust")
	_lights.text = "%d" % battle.lights
	_wave.text = "Wave %d of %d" % [battle.wave, battle.map.waves.size()] if battle.wave else "Get ready!"
	_wave_note.text = battle.map.display_name
	_gate.disabled = not battle.is_calm()
	_gate.modulate.a = 0.5 if _gate.disabled else 1.0
	_word.visible = battle.knows(&"word_of_truth")
	_word.disabled = not battle.can_speak_word()
	_word_label.text = str(ceili(battle.hero.word_left)) if battle.hero.word_left > 0 else ""
	_flash.visible = battle.helper != null
	if battle.helper:
		_flash.disabled = not battle.can_prism_flash()
		_flash_label.text = str(ceili(battle.helper.flash_left)) if battle.helper.flash_left > 0 else ""


## Stays until it changes. Empty takes it away.
func hint(text: String) -> void:
	_hints.hint(text)


## Shows for a moment, over the hint.
func note(text: String) -> void:
	_hints.note(text)


## A big word across the grove for a moment.
func announce(text: String, color: Color) -> void:
	_banner.text = text
	_banner.add_theme_color_override("font_color", color)
	_banner.modulate.a = 0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.25)
	_banner_tween.tween_interval(1.8)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.5)
	_banner_tween.tween_callback(_banner.hide)


## A small card with someone's picture. The wave goes on behind it.
func show_card(shown: Control, text: String) -> void:
	for part in _card.get_children():
		_card.remove_child(part)
		part.queue_free()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(shown)
	row.add_child(PaperPopup.line(text, 35))
	_card.add_child(row)
	_card.show()
	_card.reset_size()
	_card.position = Vector2(1172, 812) - _card.size
	if _card_tween:
		_card_tween.kill()
	_card_tween = create_tween()
	_card_tween.tween_interval(3)
	_card_tween.tween_callback(_card.hide)


func _count_taps() -> void:
	var now := Time.get_ticks_msec()
	_taps.append(now)
	_taps = _taps.filter(func(at: int) -> bool: return now - at < TAPS_WITHIN_MSEC)
	if _taps.size() >= TAPS_FOR_DEBUG:
		_taps.clear()
		debug_pressed.emit()


## A picture to tap, with the seconds until it can be used again on top.
func _skill_button(picture: Texture2D, press: Callable, at: Vector2, wait: Label) -> Button:
	var button := PaperPopup.button("", press, SKILL)
	button.position = at
	add_child(button)
	var icon := PaperPopup.picture(picture, 1, 3)
	icon.position = Vector2(30, 24)
	button.add_child(icon)
	wait.size = SKILL
	wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wait.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wait.theme_type_variation = &"ForestLabel"
	wait.add_theme_font_size_override("font_size", 53)
	wait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(wait)
	return button


func _panel(area: Rect2) -> void:
	var panel := Panel.new()
	panel.position = area.position
	panel.size = area.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)


func _place(label: Label, area: Rect2, font_size: int) -> void:
	label.position = area.position
	label.size = area.size
	label.add_theme_font_size_override("font_size", font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


func _place_picture(shown: TextureRect, at: Vector2) -> void:
	shown.position = at
	shown.size = shown.custom_minimum_size
	add_child(shown)
