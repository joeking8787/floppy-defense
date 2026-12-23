class_name NameBook
extends PaperPopup
## Everything she can name, in one place. Tapping a row asks for a new name.

signal rename(question: String, current: String, set_name: Callable)

const PLACES: Dictionary[String, String] = {"grove": "This place", "nook": "The nests", "stardust": "The treasure"}


func _init() -> void:
	super("Names", 1010)
	add_text("Tap one to change it")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 10)
	_page.add_child(grid)
	for thing in PLACES:
		_add(grid, PLACES[thing], GameState.name_of(thing), func(given: String) -> void: GameState.names[thing] = given)
	for id in GameState.met:
		var kind := Catalog.enemy(id)
		_add(
			grid,
			"A kind of friend",
			GameState.kind_name(kind),
			func(given: String) -> void: GameState.names["kind:" + kind.id] = given
		)
	for nest in GameState.nook.nests:
		var friend := nest.friend
		if friend:
			_add(grid, "Lives here", GameState.friend_name(friend), func(given: String) -> void: friend.own_name = given)
	add_row().add_child(button("Done", close, Vector2(270, 76)))


func _add(grid: GridContainer, what: String, current: String, set_name: Callable) -> void:
	var ask := func() -> void:
		rename.emit("What should the name be?", current, set_name)
		close()
	var row := button("%s:  %s" % [what, current], ask, Vector2(470, 68))
	row.add_theme_font_size_override("font_size", 30)
	grid.add_child(row)
