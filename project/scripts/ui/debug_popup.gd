class_name DebugPopup
extends PaperPopup
## For testing: three quick taps on the Stardust total, or on the Bricks at the Academy, open it.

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
	&"teleport": "Teleport to next building",
	&"names": "Forget names and news",
}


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
