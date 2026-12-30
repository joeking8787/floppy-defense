class_name SettingsPopup
extends PaperPopup
## How she likes to walk, and the way back to the main menu.

signal chosen(joystick: bool)
signal title_pressed
signal debug_pressed

const TICK := preload("res://assets/painted/ui/icon-tick.webp")


func _init() -> void:
	super("", 760)
	DebugPopup.add_gears(self, "Settings", _count_tap)
	add_text("How should Floppy walk?")
	_add_way(false, "Tap", "Tap where to go,\nor hold your finger down")
	_add_way(true, "Joystick", "Left thumb walks,\nthe right button does things")
	var ways_out := add_row()
	ways_out.add_child(button("Main menu", _leave, Vector2(300, 84)))
	ways_out.add_child(button("Done", close, Vector2(300, 84)))


func _add_way(joystick: bool, title: String, about: String) -> void:
	var choose := func() -> void:
		GameState.joystick = joystick
		chosen.emit(joystick)
		close()
	var row := add_row(16)
	var tick := picture(TICK, 1, 3)
	tick.modulate.a = 1.0 if GameState.joystick == joystick else 0.0
	row.add_child(tick)
	row.add_child(button(title, choose, Vector2(220, 100)))
	var words := line(about, 26)
	words.custom_minimum_size.x = 340
	row.add_child(words)


func _leave() -> void:
	close()
	title_pressed.emit()

func _count_tap() -> void:
	if DebugPopup.record_settings_tap():
		close()
		debug_pressed.emit()
