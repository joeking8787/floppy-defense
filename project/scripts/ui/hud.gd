class_name Hud
extends Node2D
## What is always on screen: the wave timer, Stardust, the egg meter, the book, and one big button.

signal start_pressed
signal word_pressed
signal book_pressed
signal debug_pressed

const STARDUST := preload("res://assets/sprites/stardust.png")
const EGG := preload("res://assets/sprites/egg.png")
const BOOK := preload("res://assets/sprites/book.png")
const WORD := preload("res://assets/sprites/skill-word.png")
const TAPS_FOR_DEBUG := 3
const TAPS_WITHIN_MSEC := 900
const METER_WIDTH := 200.0

## Where Stardust flies to when it is earned.
const TOTAL_POINT := Vector2(420, 54)
const EGG_POINT := Vector2(720, 54)

var _total := Label.new()
var _rate := Label.new()
var _wave := Label.new()
var _wave_note := Label.new()
var _ring := TimerRing.new()
var _meter := ColorRect.new()
var _eggs := Label.new()
var _start: Button
var _word: Button
var _word_label := Label.new()
var _hint_panel := PanelContainer.new()
var _hint := Label.new()
var _banner := Art.label(120, 1180)
var _banner_tween: Tween
var _card := PanelContainer.new()
var _card_tween: Tween
var _shown_total := 0.0
var _note_left := 0.0
var _hint_text := ""
var _taps: Array[int] = []


## A clock made of 24 little squares that go out one by one.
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
			var at := (Vector2.from_angle(i * TAU / DOTS - PI / 2) * RADIUS).snappedf(2)
			var lit := i >= DOTS - ceili(share * DOTS)
			draw_rect(Rect2(at - Vector2.ONE * DOT / 2, Vector2.ONE * DOT), Color("e8743f") if lit else Color("dcc298"))


## 1240 becomes "1,240", and 1.5 stays "1.5".
static func amount(number: float) -> String:
	var digits := str(int(number))
	var spaced := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			spaced += ","
		spaced += digits[i]
	return spaced if is_equal_approx(number, int(number)) else "%s.%d" % [spaced, int(number * 10) % 10]


static func percent(share: float) -> String:
	return "+%d%%" % roundi(share * 100)


func _ready() -> void:
	_shown_total = GameState.nook.stardust

	_panel(Rect2(8, 8, 252, 92))
	_ring.position = Vector2(60, 54)
	add_child(_ring)
	_place(_wave, Rect2(104, 14, 150, 48), 44)
	_place(_wave_note, Rect2(104, 56, 150, 34), 28)

	_panel(Rect2(268, 8, 330, 92))
	_place_picture(PaperPopup.picture(STARDUST, 1, 4), Vector2(284, 28))
	_place(_total, Rect2(346, 10, 240, 54), 54)
	_place(_rate, Rect2(346, 58, 240, 34), 26)
	var secret := Button.new()
	secret.flat = true
	secret.focus_mode = Control.FOCUS_NONE
	secret.position = Vector2(268, 8)
	secret.size = Vector2(330, 92)
	secret.modulate.a = 0
	secret.pressed.connect(_count_taps)
	add_child(secret)

	_panel(Rect2(606, 8, 330, 92))
	_place_picture(PaperPopup.picture(EGG, 4, 2), Vector2(622, 22))
	for part: Array in [[Color("3a2438"), Rect2(690, 24, METER_WIDTH + 12, 28)], [Color("dcc298"), Rect2(696, 30, METER_WIDTH, 16)]]:
		var bar := ColorRect.new()
		bar.color = part[0]
		bar.position = part[1].position
		bar.size = part[1].size
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	_meter.color = Color("f5a9d8")
	_meter.position = Vector2(696, 30)
	_meter.size = Vector2(0, 16)
	_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_meter)
	_place(_eggs, Rect2(690, 56, 220, 34), 28)

	var book := PaperPopup.button("", func() -> void: book_pressed.emit(), Vector2(104, 92))
	book.position = Vector2(1066, 8)
	add_child(book)
	_place_picture(PaperPopup.picture(BOOK, 1, 3), Vector2(1079, 18))

	_start = PaperPopup.button("", func() -> void: start_pressed.emit(), Vector2(380, 92))
	_start.add_theme_font_size_override("font_size", 52)
	_start.position = Vector2(400, 720)
	add_child(_start)

	_word = PaperPopup.button("", func() -> void: word_pressed.emit(), Vector2(132, 124))
	_word.position = Vector2(524, 690)
	add_child(_word)
	var icon := PaperPopup.picture(WORD, 1, 3)
	icon.position = Vector2(18, 12)
	_word.add_child(icon)
	_word_label.size = Vector2(132, 124)
	_word_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_word_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_word_label.theme_type_variation = &"ForestLabel"
	_word_label.add_theme_font_size_override("font_size", 60)
	_word_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_word.add_child(_word_label)

	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_panel.add_child(_hint)
	add_child(_hint_panel)
	_hint_panel.hide()

	_banner.position = Vector2(0, 250)
	_banner.hide()
	add_child(_banner)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.hide()
	add_child(_card)


func _process(delta: float) -> void:
	var nook := GameState.nook
	var battle := GameState.battle
	_shown_total = move_toward(_shown_total, nook.stardust, maxf(40, absf(nook.stardust - _shown_total) * 6) * delta)
	_total.text = amount(roundi(_shown_total))
	_rate.text = GameState.name_of("stardust") + ("  %s cheer" % percent(nook.cheer()) if nook.cheer() else "")

	_wave.text = "Wave %d" % battle.wave
	_wave_note.text = "%d left" % ceili(battle.time_left) if battle.running else "Dragon!" if battle.is_boss_wave() else "Ready?"
	_ring.share = battle.time_left / battle.length() if battle.running else 1.0
	_meter.size.x = Art.snap(METER_WIDTH * battle.meter()) if battle.running else 0.0
	_eggs.text = "%d this wave" % battle.tally.eggs if battle.running else "%d to hatch" % nook.eggs.size()

	_start.visible = not battle.running
	_start.text = "Start wave %d" % battle.wave
	_word.visible = battle.running and battle.knows(&"word_of_truth")
	_word.disabled = not battle.can_speak_word()
	_word_label.text = str(ceili(battle.hero.word_left)) if battle.hero.word_left > 0 else ""

	_note_left -= delta
	if _note_left <= 0:
		_write(_hint_text)


## Stays until it changes. Empty takes it away.
func hint(text: String) -> void:
	_hint_text = text


## Shows for a moment, over the hint.
func note(text: String) -> void:
	_write(text)
	_note_left = 2.4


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
	row.add_child(PaperPopup.line(text, 40))
	_card.add_child(row)
	_card.show()
	_card.reset_size()
	_card.position = Vector2(1172, 812) - _card.size
	if _card_tween:
		_card_tween.kill()
	_card_tween = create_tween()
	_card_tween.tween_interval(3)
	_card_tween.tween_callback(_card.hide)


## The top middle of the start button, for an arrow.
func start_point() -> Vector2:
	return _start.position + Vector2(_start.size.x / 2, -20)


func _write(text: String) -> void:
	_hint_panel.visible = not text.is_empty()
	if _hint.text == text:
		return
	_hint.text = text
	_hint_panel.reset_size()
	_hint_panel.position = Vector2(590 - _hint_panel.size.x / 2, 106)


func _count_taps() -> void:
	var now := Time.get_ticks_msec()
	_taps.append(now)
	_taps = _taps.filter(func(at: int) -> bool: return now - at < TAPS_WITHIN_MSEC)
	if _taps.size() >= TAPS_FOR_DEBUG:
		_taps.clear()
		debug_pressed.emit()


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
