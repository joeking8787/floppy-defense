class_name SettingsPopup
extends PaperPopup
## How she likes to walk.

signal chosen(joystick: bool)

const TICK := preload("res://assets/sprites/academy/small-tick.png")


func _init() -> void:
	super("Settings", 760)
	add_text("How should Floppy walk?")
	_add_way(false, "Tap", "Tap where to go,\nor hold your finger down")
	_add_way(true, "Joystick", "Left thumb walks,\nthe right button does things")
	add_row().add_child(button("Done", close, Vector2(300, 84)))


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
	var words := line(about, 30)
	words.custom_minimum_size.x = 340
	row.add_child(words)
