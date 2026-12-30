class_name QuestBookPopup
extends PaperPopup
## Olivia's Quest Book, for reading away from the Academy: every task, and what the chosen one still needs.
## At the Academy the QuestPanel is the same book, and can also show the way.

const ROW := Vector2(600, 64)

## The task the words below are about, or null when all are done and none is chosen.
var chosen := GameState.current_quest()

var _rows: Dictionary[QuestData, Button] = {}
var _ticks: Dictionary[QuestData, TextureRect] = {}
var _words: Label
var _help: Label


func _init() -> void:
	super("Olivia's Quest Book", 660)
	_page.add_theme_constant_override("separation", 8)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	_page.add_child(rows)
	for quest in Catalog.quests():
		rows.add_child(_row(quest))
	_words = _add_words()
	_help = _add_words()
	_help.add_theme_color_override("font_color", OrdersPanel.ENOUGH)
	add_row().add_child(button("Done", close, Vector2(300, 76)))
	_process(0)


## The Academy's timers run while she reads, so a building may be finished.
func _process(_delta: float) -> void:
	for quest in _rows:
		_rows[quest].set_pressed_no_signal(quest == chosen)
		_ticks[quest].modulate.a = 1.0 if GameState.is_quest_done(quest) else 0.0
	_words.text = chosen.book if chosen else QuestPanel.ALL_DONE
	_help.text = QuestPanel.help_for(chosen) if chosen and not GameState.is_quest_done(chosen) else ""
	_help.visible = not _help.text.is_empty()


func _add_words() -> Label:
	var words := add_text("", 24)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD
	words.custom_minimum_size.x = ROW.x
	return words


func _row(quest: QuestData) -> Button:
	var made := button("", func() -> void: chosen = quest, ROW)
	made.toggle_mode = true
	var inside := HBoxContainer.new()
	inside.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	inside.offset_left = 16
	inside.offset_right = -16
	inside.add_theme_constant_override("separation", 10)
	inside.mouse_filter = MOUSE_FILTER_IGNORE
	made.add_child(inside)
	inside.add_child(fitted(quest.picture, quest.frames, quest.frame, Vector2(60, 54)))
	var title := line(quest.title, 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	inside.add_child(title)
	_ticks[quest] = fitted(QuestPanel.TICK, 1, 0, Vector2(42, 42))
	inside.add_child(_ticks[quest])
	_rows[quest] = made
	return made
