class_name BookPopup
extends PaperPopup
## The collection book: every Lumari at every rarity and with every shimmer, the dinosaurs she has beaten, and her names.

signal rename(question: String, thing: String)

const HIDDEN := Color(0.16, 0.12, 0.2, 0.75)
const UNKNOWN := Color("b8a890")
const PLACES: Dictionary[String, String] = {"nook": "Your base", "stardust": "Your treasure"}
const TABS: Array[String] = ["Lumari", "Dinosaurs", "Names"]

var _body := VBoxContainer.new()
var _tabs: Array[Button] = []


func _init(tab := 0) -> void:
	super("Collection book", 1040)
	var row := add_row()
	for i in TABS.size():
		var made := button(TABS[i], show_tab.bind(i), Vector2(230, 72))
		_tabs.append(made)
		row.add_child(made)
	row.add_child(button("Done", close, Vector2(200, 72)))
	_body.custom_minimum_size.y = 540
	_body.alignment = BoxContainer.ALIGNMENT_CENTER
	_body.add_theme_constant_override("separation", 12)
	_page.add_child(_body)
	show_tab(tab)


func show_tab(tab: int) -> void:
	for i in _tabs.size():
		_tabs[i].modulate = Color.WHITE if i == tab else Color(0.82, 0.78, 0.76)
	for part in _body.get_children():
		_body.remove_child(part)
		part.queue_free()
	match tab:
		0: _show_lumari()
		1: _show_dinosaurs()
		2: _show_names()


func _show_lumari() -> void:
	var kinds := Catalog.familiars()
	_body.add_child(line("%d of %d found" % [GameState.found.size(), kinds.size() * (4 + Catalog.weathers().size())], 34))
	var grid := _grid(4)
	for rarity in 4:
		for kind in kinds:
			var page := Lumari.new(kind, rarity as Lumari.Rarity)
			var known := page.page() in GameState.found
			var cell := HBoxContainer.new()
			cell.custom_minimum_size = Vector2(244, 88)
			cell.add_theme_constant_override("separation", 10)
			var shown := picture(kind.sprite_texture, 4, 2)
			shown.custom_minimum_size = Vector2(68, 68)
			shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			shown.modulate = Color.WHITE if known else HIDDEN
			cell.add_child(LumariPopup.framed(shown, page.color() if known else UNKNOWN, 4))
			var words := line("%s\n%s" % [page.rarity_name(), GameState.short_name(kind) if known else "?"], 26)
			words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			cell.add_child(words)
			grid.add_child(cell)
	for kind in kinds:
		grid.add_child(_shimmer_row(kind))


## One small frame for each shimmer this kind can have.
func _shimmer_row(kind: FamiliarData) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for weather in Catalog.weathers():
		var one := Lumari.new(kind)
		one.shimmer = weather
		var known := one.shimmer_page() in GameState.found
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		var shown := picture(kind.sprite_texture, 4, 2)
		shown.custom_minimum_size = Vector2(56, 60)
		shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if known:
			shown.material = Shimmer.material(weather)
		else:
			shown.modulate = HIDDEN
		cell.add_child(LumariPopup.framed(shown, weather.rim_colors[0] if known else UNKNOWN, 4))
		cell.add_child(line(weather.shimmer_name, 24))
		row.add_child(cell)
	return row


func _show_dinosaurs() -> void:
	_body.add_child(line("Most in one wave: %d" % GameState.best_wave, 34))
	var grid := _grid(3)
	for kind in Catalog.enemies():
		var count: int = GameState.defeated.get(kind.id, 0)
		var card := card_button(func() -> void: rename.emit("What are they called?", "kind:" + kind.id), Vector2(300, 236))
		card.disabled = count == 0
		var shown := picture(kind.sprite_texture, 4, 1 if kind.is_boss else 2)
		if kind.is_boss:
			shown.custom_minimum_size *= 1.5
		shown.modulate = Color.WHITE if count else HIDDEN
		card.get_child(0).add_child(shown)
		card.get_child(0).add_child(line(GameState.kind_name(kind) if count else "?", 32))
		card.get_child(0).add_child(line("%s beaten" % Hud.amount(count) if count else "Not met yet", 26))
		grid.add_child(card)


func _show_names() -> void:
	_body.add_child(line("Tap one to change it. Tap a Lumari in the grove to rename it.", 32))
	for thing in PLACES:
		var ask := func() -> void: rename.emit("What should it be called?", thing)
		_body.add_child(button("%s:  %s" % [PLACES[thing], GameState.name_of(thing)], ask, Vector2(640, 88)))


func _grid(columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	_body.add_child(grid)
	return grid
