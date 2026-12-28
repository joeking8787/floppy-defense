class_name QuestPanel
extends SidePanel
## Olivia's Quest Book: a row for each task, and what the chosen one still needs.

signal show_pressed(quest: QuestData)
signal read_pressed(quest: QuestData)

const TICK := preload("res://assets/painted/ui/icon-tick.webp")
const ROW := Vector2(544, 64)
const ALL_DONE := "Everyone here has a roof, because you helped. Olivia is writing the next task."

## The task the words below are about, or null when all are done and none is chosen.
var chosen: QuestData

## What Olivia says once every task is done.
var _advice := ""
var _rows: Dictionary[QuestData, Button] = {}
var _ticks: Dictionary[QuestData, TextureRect] = {}
var _words: Label
var _help: Label
var _button: Button


func _init(for_spot: Academy.Spot, advice: String, first: QuestData = null) -> void:
	super(for_spot, "Olivia's Quest Book")
	_advice = advice
	chosen = first if first else GameState.current_quest()
	_page.add_theme_constant_override("separation", 6)
	_heading.add_child(PaperPopup.line(_level_words(), 20))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	_page.add_child(rows)
	for quest in Catalog.quests():
		rows.add_child(_row(quest))
	_words = add_words("", 22)
	_help = add_words("", 22)
	_help.add_theme_color_override("font_color", OrdersPanel.ENOUGH)
	_button = PaperPopup.button("", _press, Vector2(360, 64))
	_button.size_flags_horizontal = SIZE_SHRINK_CENTER
	_page.add_child(_button)
	_process(0)


## The Academy goes on beside the book, so a building may be finished while she reads.
func _process(_delta: float) -> void:
	for quest in _rows:
		_rows[quest].set_pressed_no_signal(quest == chosen)
		_ticks[quest].modulate.a = 1.0 if GameState.is_quest_done(quest) else 0.0
	var is_done := chosen != null and GameState.is_quest_done(chosen)
	_words.text = chosen.book if chosen else ALL_DONE
	_help.text = _advice if not chosen else "" if is_done else help_for(chosen)
	_help.visible = not _help.text.is_empty()
	_button.visible = chosen != null
	_button.text = "Read again" if is_done else "Show me"


## What is still missing for a task that isn't done.
static func help_for(quest: QuestData) -> String:
	var academy := GameState.academy
	match quest.goal:
		QuestData.Goal.SEND_ORDER:
			if range(academy.orders.size()).any(academy.can_send):
				return "Your basket has what a friend needs. Send it!"
			return "Grow some Glow Moss in a garden bed first."
		QuestData.Goal.BUILD:
			var building := academy.spot(quest.target)
			if building.stage == Academy.Stage.SCAFFOLD:
				return "Cakey and Cakey are building it right now!"
			if academy.level() < building.data.level:
				var stars := academy.data.level_stars[building.data.level - 1] - academy.stars
				return "You need %d more Academy %s from orders." % [stars, "star" if stars == 1 else "stars"]
			var bricks := building.data.build_cost - academy.bricks
			if bricks > 0:
				return _bricks_words(bricks)
			return "You have enough Bricks to rebuild it!"
		QuestData.Goal.SHUT_PORTAL:
			return "Step into the Portal Circle and go on a Foray."
		QuestData.Goal.RESCUE:
			if GameState.is_on_expedition():
				return "They are still waiting. Go back through the Portal Circle!"
			return "Step into the Portal Circle to look for them."
		QuestData.Goal.MEND:
			var bridge := academy.spot(quest.target)
			if bridge.stage == Academy.Stage.SCAFFOLD:
				return "Cakey and Cakey are building it right now!"
			if academy.is_for_later(bridge):
				return "Bring a family home first. They will help you mend it."
			if academy.can_give(bridge):
				return "You have something for the bridge. Every bit helps!"
			if bridge.still_needs(Academy.BRICKS) > 0:
				return _bricks_words(bridge.still_needs(Academy.BRICKS))
			for what in bridge.data.needs:
				var missing := bridge.still_needs(what)
				if missing > 0:
					return "You need %d more %s from Badger Hollow." % [missing, Catalog.item(what).in_words(missing)]
	return ""


static func _bricks_words(missing: int) -> String:
	return "You need %d more %s from orders." % [missing, "Brick" if missing == 1 else "Bricks"]


func _press() -> void:
	if GameState.is_quest_done(chosen):
		read_pressed.emit(chosen)
	else:
		show_pressed.emit(chosen)


func _level_words() -> String:
	var academy := GameState.academy
	if not academy.next_level_at():
		return "Academy level %d" % academy.level()
	return "Academy level %d. Level %d needs %d more stars" % [academy.level(), academy.level() + 1, academy.next_level_at() - academy.stars]


func _row(quest: QuestData) -> Button:
	var made := PaperPopup.button("", func() -> void: chosen = quest, ROW)
	made.toggle_mode = true
	var inside := HBoxContainer.new()
	inside.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	inside.offset_left = 16
	inside.offset_right = -16
	inside.add_theme_constant_override("separation", 10)
	inside.mouse_filter = MOUSE_FILTER_IGNORE
	made.add_child(inside)
	inside.add_child(PaperPopup.fitted(quest.picture, quest.frames, quest.frame, Vector2(60, 54)))
	var title := PaperPopup.line(quest.title, 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	inside.add_child(title)
	_ticks[quest] = PaperPopup.fitted(TICK, 1, 0, Vector2(42, 42))
	inside.add_child(_ticks[quest])
	_rows[quest] = made
	return made
