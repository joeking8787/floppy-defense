class_name GivePanel
extends SidePanel
## What a cracked bridge needs, or what a keeper wishes for. She gives a few at a time, and a friend says something after each gift.

signal give_pressed(what: StringName)

const ICON := Vector2(72, 72)
const FACE := Vector2(110, 130)
## Every line has this much room, so the buttons stay under her finger.
const SPEECH := Vector2(400, 150)

## What the keeper of this place wishes for, or null for a bridge.
var _wish: WishData
var _counts: Dictionary[StringName, Label] = {}
var _gives: Dictionary[StringName, Button] = {}
var _face := HBoxContainer.new()
var _name := PaperPopup.line("", 24)
var _words := PaperPopup.line("", 28)
var _thanked := 0


func _init(for_spot: Academy.Spot, for_wish: WishData = null) -> void:
	_wish = for_wish
	super(for_spot, for_wish.title if for_wish else for_spot.data.display_name)
	add_words(_wish.ask if _wish else spot.data.ask, 26)
	for what in _needs():
		_add_need(what)
	var said := add_row()
	_face.custom_minimum_size = FACE
	said.add_child(_face)
	var column := VBoxContainer.new()
	column.custom_minimum_size = SPEECH
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	said.add_child(column)
	column.add_child(_name)
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD
	_words.custom_minimum_size.x = SPEECH.x
	column.add_child(_words)
	_process(0)


func _process(_delta: float) -> void:
	var academy := GameState.academy
	for what in _counts:
		var all := _needs()[what]
		var still := academy.wish_still_needs(_wish, what) if _wish else spot.still_needs(what)
		var is_enough := still <= 0
		_counts[what].text = "%d/%d" % [all - still, all]
		_counts[what].add_theme_color_override("font_color", OrdersPanel.ENOUGH if is_enough else PaperPopup.INK)
		_gives[what].disabled = (academy.next_wish_gift(_wish, what) if _wish else academy.next_gift(spot, what)) <= 0


func _needs() -> Dictionary[StringName, int]:
	return _wish.needs if _wish else spot.data.needs


## The next friend in turn says something.
func thank() -> void:
	var thanks := _wish.thanks if _wish else spot.data.thanks
	var line := thanks[_thanked % thanks.size()]
	_thanked += 1
	var friend: Array = OrdersPanel.FACES[QuestData.speaker(line)]
	for old in _face.get_children():
		_face.remove_child(old)
		old.queue_free()
	_face.add_child(PaperPopup.fitted(friend[1], friend[2] if friend.size() > 2 else Person.FRAMES, 0, FACE))
	_name.text = friend[0]
	_words.text = QuestData.words(line)


func _add_need(what: StringName) -> void:
	var row := add_row()
	var item := Catalog.item(what)
	row.add_child(PaperPopup.fitted(item.icon if item else OrdersPanel.BRICK, 1, 0, ICON))
	var beside := VBoxContainer.new()
	beside.size_flags_horizontal = SIZE_EXPAND_FILL
	beside.alignment = BoxContainer.ALIGNMENT_CENTER
	beside.add_theme_constant_override("separation", 0)
	beside.add_child(PaperPopup.line(item.in_words(2) if item else "Bricks", 26))
	_counts[what] = PaperPopup.line("", 36)
	beside.add_child(_counts[what])
	row.add_child(beside)
	_gives[what] = PaperPopup.button("Give", func() -> void: give_pressed.emit(what), Vector2(180, 84))
	row.add_child(_gives[what])
