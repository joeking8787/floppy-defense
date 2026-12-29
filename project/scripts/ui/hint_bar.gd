class_name HintBar
extends PanelContainer
## A strip of paper with a few words: a hint that stays, and notes that cover it for a moment.

const NOTE_SEC := 2.4
const TOP := 106.0
## The Academy's is slimmer, under a slimmer top bar.
const SLIM_TOP := 83.0
const SLIM_FONT := 26
## While she decorates it is above her wall, where it hides nothing.
const HIGHEST := 2.0

## Where its middle is.
var middle := 590.0
## The hint waits while something else is talking. Notes still show.
var is_quiet := false

var _top := TOP
var _words := Label.new()
var _hint := ""
var _note_left := 0.0


static func slim() -> HintBar:
	var bar := HintBar.new()
	bar._top = SLIM_TOP
	bar.theme_type_variation = &"SlimPaper"
	bar._words.add_theme_font_size_override("font_size", SLIM_FONT)
	return bar


func move_up(is_up: bool) -> void:
	_top = HIGHEST if is_up else SLIM_TOP


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_words)
	hide()


func _process(delta: float) -> void:
	_note_left -= delta
	if _note_left <= 0:
		_write("" if is_quiet else _hint)
	position = Vector2(middle - size.x / 2, _top)


## Stays until it changes. Empty takes it away.
func hint(text: String) -> void:
	_hint = text


## Shows for a moment, over the hint.
func note(text: String) -> void:
	_write(text)
	_note_left = NOTE_SEC


## The note has said enough.
func hush() -> void:
	_note_left = 0


func _write(text: String) -> void:
	visible = not text.is_empty()
	if _words.text != text:
		_words.text = text
		reset_size()
