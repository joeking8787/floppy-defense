class_name DebugPopup
extends PaperPopup
## For testing: three quick taps on the Stardust total, or on the Bricks at the Academy, open it.
## So do seven on the gear, away from battles. The first opens the settings, which count the rest.

signal chosen(what: StringName)

const CHOICES: Dictionary[StringName, String] = {
	&"stardust": "Add 500 Stardust",
	&"fast": "4x speed on or off",
	&"kinds": "Open every kind of Lumari",
	&"skills": "Learn every skill",
	&"weather": "Call weather",
	&"names": "Forget all names",
	&"map": "Start the map again",
	&"new": "Start a new game",
}
const ACADEMY_CHOICES: Dictionary[StringName, String] = {
	&"bricks": "Give 200 Bricks",
	&"pebbles": "Give 5 pebbles",
	&"stars": "Give 5 Academy stars",
	&"timers": "Finish all timers",
	&"materials": "Give 10 of all materials",
	&"quest": "Finish current quest",
	&"all_quests": "Finish all quests",
	&"sydney": "Sydney joins now",
	&"teleport": "Teleport to next building",
	&"names": "Forget names and news",
}
## These need the Academy on screen. GameState.debug does the rest.
const ONLY_AT_ACADEMY: Array[StringName] = [&"teleport", &"names"]
const SETTINGS_TAPS := 7
const SETTINGS_WINDOW_MSEC := 4000
const GEAR := preload("res://assets/painted/ui/icon-gear.webp")
## Where the gear is on every screen that has one.
const GEAR_AREA := Rect2(1064, 8, 108, 92)

static var _settings_taps: Array[int] = []


func _init(state: String, choices := CHOICES) -> void:
	super("For grown-ups", 900)
	add_text(state)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	_page.add_child(grid)
	for what in choices:
		grid.add_child(button(choices[what], _choose.bind(what), Vector2(400, 80)))
	add_row().add_child(button("Done", close, Vector2(300, 80)))


func _choose(what: StringName) -> void:
	close()
	chosen.emit(what)


## For Floppy's room and Expeditions.
static func away() -> DebugPopup:
	var choices := ACADEMY_CHOICES.duplicate()
	for what in ONLY_AT_ACADEMY:
		choices.erase(what)
	return DebugPopup.new("Bricks: %d" % GameState.academy.bricks, choices)


## True on the 7th quick tap on any gear.
static func record_settings_tap() -> bool:
	var now := Time.get_ticks_msec()
	_settings_taps = _settings_taps.filter(func(at: int) -> bool: return now - at <= SETTINGS_WINDOW_MSEC)
	_settings_taps.append(now)
	if _settings_taps.size() < SETTINGS_TAPS:
		return false
	_settings_taps.clear()
	return true


## The title of the settings with a gear beside it, and a gear nobody sees right over the one they were opened with.
## Taps on either count.
static func add_gears(popup: PaperPopup, title: String, tapped: Callable) -> void:
	var heading := popup.add_row()
	var words := line(title, 46)
	words.theme_type_variation = &"Title"
	heading.add_child(words)
	var small := button("", tapped, Vector2(72, 72))
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		small.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	heading.add_child(small)
	var shown := picture(GEAR, 1, 2.2)
	shown.position = (small.custom_minimum_size - shown.custom_minimum_size) / 2
	small.add_child(shown)
	var unseen := button("", tapped, GEAR_AREA.size)
	unseen.position = GEAR_AREA.position
	unseen.modulate.a = 0
	popup.add_child(unseen)
