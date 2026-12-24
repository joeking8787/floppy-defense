class_name NamePopup
extends PaperPopup
## Lets her type a name on big letter keys. Our own keys, because the iPad's keyboard would push the game around.

signal chosen(new_name: String)

const ROWS: Array[String] = ["QWERTYUIOP", "ASDFGHJKL'", "ZXCVBNM"]
const KEY := Vector2(86, 80)
const IDEAS: Array[String] = [
	"Nibbles", "Sunny", "Pip", "Bubbles", "Clover", "Twig", "Dewdrop", "Biscuit", "Pebble", "Fern", "Button",
	"Marmalade", "Pudding", "Waffles", "Acorn", "Bramble", "Snuggle", "Noodle", "Pickle", "Sprinkle"
]

var _text := ""
## The name offered at the start goes away as soon as she types.
var _untouched := true
var _fallback := ""
var _shown: Label


## `shown` is a picture of whoever gets the name, or null.
func _init(question: String, current: String, shown: Control = null, ideas := IDEAS) -> void:
	super("" if shown else question, 1010)
	if shown:
		var top := add_row(24)
		top.add_child(shown)
		var words := line(question, 48)
		words.theme_type_variation = &"Title"
		top.add_child(words)
	_text = current
	_fallback = current
	_shown = add_text("", 64)
	_shown.custom_minimum_size.y = 76
	for letters in ROWS:
		var row := add_row(8)
		for letter in letters:
			row.add_child(button(letter, _type.bind(letter), KEY))
		if letters == ROWS[-1]:
			row.add_child(button("Undo", _erase, Vector2(170, KEY.y)))
	var bottom := add_row()
	bottom.add_child(button("Skip", _skip, Vector2(170, 84)))
	bottom.add_child(button("Surprise me", func() -> void: _suggest(ideas), Vector2(260, 84)))
	bottom.add_child(button("Space", _type.bind(" "), Vector2(200, 84)))
	bottom.add_child(button("Keep", _finish, Vector2(260, 84)))
	_refresh()


## For an iPad with a real keyboard.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed:
		return
	get_viewport().set_input_as_handled()
	if key.keycode == KEY_ENTER:
		_finish()
	elif key.keycode == KEY_BACKSPACE:
		_erase()
	else:
		var letter := String.chr(key.unicode).to_upper() if key.unicode else ""
		if letter and (letter == " " or ROWS.any(func(row: String) -> bool: return letter in row)):
			_type(letter)


func _type(letter: String) -> void:
	if _untouched:
		_text = ""
		_untouched = false
	if _text.length() >= GameState.NAME_LENGTH or (letter == " " and (_text.is_empty() or _text.ends_with(" "))):
		return
	_text += letter if _text.is_empty() or _text.ends_with(" ") else letter.to_lower()
	_refresh()


func _erase() -> void:
	_untouched = false
	_text = _text.left(-1)
	_refresh()


func _suggest(ideas: Array[String]) -> void:
	_untouched = true
	_text = ideas.filter(func(idea: String) -> bool: return idea != _text).pick_random()
	_refresh()


func _finish() -> void:
	var name_given := _text.strip_edges()
	chosen.emit(name_given if name_given else _fallback)
	close()


## Leaves the name as it was.
func _skip() -> void:
	chosen.emit(_fallback)
	close()


func _refresh() -> void:
	_shown.text = _text if _untouched else _text + "_"
