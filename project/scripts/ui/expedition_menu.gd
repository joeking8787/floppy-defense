class_name ExpeditionMenu
extends PaperPopup
## How hard dinosaurs bump, whether Gregory helps by himself, and the way home.

signal home_pressed
signal debug_pressed


func _init() -> void:
	super("", 760)
	DebugPopup.add_gears(self, "Expedition", _count_tap)
	_add_choice("Dinosaurs", "Gentle", "Brave", GameState.gentle, func(first: bool) -> void: GameState.gentle = first)
	_add_choice("Gregory's Frost Stomp", "By himself", "I tap it", GameState.helps_themselves, func(first: bool) -> void: GameState.helps_themselves = first)
	add_row().add_child(button("Keep going", close, Vector2(420, 84)))
	add_row().add_child(button("Go home for now", _go_home, Vector2(420, 84)))
	add_text("Your lit Ward Pylons will wait for you.", 26)


func _add_choice(about: String, first: String, second: String, is_first: bool, choose: Callable) -> void:
	add_text(about, 32)
	var row := add_row(16)
	var buttons: Array[Button] = []
	var show_choice := func(first_now: bool) -> void:
		buttons[0].text = ("* %s *" if first_now else "%s") % first
		buttons[1].text = ("%s" if first_now else "* %s *") % second
		buttons[0].modulate.a = 1.0 if first_now else 0.6
		buttons[1].modulate.a = 0.6 if first_now else 1.0
	for is_one: bool in [true, false]:
		var pick := func() -> void:
			choose.call(is_one)
			show_choice.call(is_one)
		buttons.append(button("", pick, Vector2(300, 84)))
		row.add_child(buttons[-1])
	show_choice.call(is_first)


func _go_home() -> void:
	close()
	home_pressed.emit()

func _count_tap() -> void:
	if DebugPopup.record_settings_tap():
		close()
		debug_pressed.emit()
