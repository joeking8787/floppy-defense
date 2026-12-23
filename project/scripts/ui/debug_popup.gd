class_name DebugPopup
extends PaperPopup
## For testing: three quick taps on the Stardust total open it.

signal chosen(what: StringName)

const CHOICES: Dictionary[StringName, String] = {
	&"stardust": "Add 1,000 Stardust",
	&"egg": "Add an egg",
	&"boss": "Skip to the Dragon",
	&"fast": "10x speed on or off",
	&"away": "Pretend 2 hours away",
	&"names": "Forget all names",
	&"guard": "Guard mode on or off",
	&"new": "Start a new game",
}


func _init(state: String) -> void:
	super("For grown-ups", 900)
	add_text(state)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	_page.add_child(grid)
	for what in CHOICES:
		grid.add_child(button(CHOICES[what], _choose.bind(what), Vector2(400, 80)))
	add_row().add_child(button("Done", close, Vector2(300, 80)))


func _choose(what: StringName) -> void:
	close()
	chosen.emit(what)
