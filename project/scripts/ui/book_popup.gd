class_name BookPopup
extends PaperPopup
## The Lumari Book: every kind with every glow and shimmer, her friends from before the battle maps, the dinosaurs she
## has beaten, and her names.

signal rename(question: String, thing: String)

const HIDDEN := Color(0.16, 0.12, 0.2, 0.75)
const UNKNOWN := Color("b8a890")
const PLACES: Dictionary[String, String] = {"nook": "Your base", "stardust": "Your treasure"}
const TABS: Array[String] = ["Lumari", "Friends", "Dinosaurs", "Names"]
const FRIENDS_PER_PAGE := 8

var _body := VBoxContainer.new()
var _tabs: Array[Button] = []
var _first_friend := 0


func _init(tab := 0) -> void:
	super("Lumari Book", 1040)
	var row := add_row()
	for i in TABS.size():
		var made := button(TABS[i], show_tab.bind(i), Vector2(196, 72))
		# Only someone with an older game has friends here.
		made.visible = i != 1 or not GameState.friends.is_empty()
		_tabs.append(made)
		row.add_child(made)
	row.add_child(button("Done", close, Vector2(160, 72)))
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
		1: _show_friends()
		2: _show_dinosaurs()
		3: _show_names()


func _show_lumari() -> void:
	var kinds := Catalog.familiars()
	_body.add_child(line("%d of %d found" % [GameState.found.size(), kinds.size() * (4 + Catalog.weathers().size())], 34))
	var grid := _grid(4)
	for rarity in 4:
		for kind in kinds:
			var known := Lumari.glow_page(kind, rarity as Lumari.Rarity) in GameState.found
			var cell := HBoxContainer.new()
			cell.custom_minimum_size = Vector2(244, 88)
			cell.add_theme_constant_override("separation", 10)
			var shown := picture(kind.tier_textures[0], FamiliarData.POSES, 2)
			shown.custom_minimum_size = Vector2(68, 68)
			shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			shown.modulate = Color.WHITE if known else HIDDEN
			cell.add_child(framed(shown, Lumari.RARITY_COLORS[rarity] if known else UNKNOWN, 4))
			var words := line("%s\n%s" % [Lumari.RARITY_NAMES[rarity], kind.display_name if known else "?"], 24)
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
		var known := Lumari.shimmer_page(kind, weather) in GameState.found
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		var shown := picture(kind.tier_textures[0], FamiliarData.POSES, 2)
		shown.custom_minimum_size = Vector2(56, 60)
		shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if known:
			shown.material = Shimmer.material(weather)
		else:
			shown.modulate = HIDDEN
		cell.add_child(framed(shown, weather.rim_colors[0] if known else UNKNOWN, 4))
		cell.add_child(line(weather.shimmer_name, 24))
		row.add_child(cell)
	return row


func _show_friends() -> void:
	var friends := GameState.friends
	_body.add_child(line("%d friends live at the Academy" % friends.size() if friends.size() > 1 else "Your friend lives at the Academy", 34))
	var grid := _grid(4)
	for friend: Lumari in friends.slice(_first_friend, _first_friend + FRIENDS_PER_PAGE):
		var cell := VBoxContainer.new()
		cell.custom_minimum_size = Vector2(236, 206)
		cell.add_theme_constant_override("separation", 0)
		var shown := picture(friend.kind.friend_texture, FamiliarData.POSES, 3)
		shown.material = Shimmer.material(friend.shimmer)
		cell.add_child(framed(shown, Lumari.RARITY_COLORS[friend.rarity]))
		cell.add_child(line(friend.display_name(), 32))
		cell.add_child(line(friend.looks(), 26))
		grid.add_child(cell)
	if friends.size() > FRIENDS_PER_PAGE:
		_body.add_child(button("More", _turn, Vector2(270, 72)))


func _turn() -> void:
	_first_friend += FRIENDS_PER_PAGE
	if _first_friend >= GameState.friends.size():
		_first_friend = 0
	show_tab(1)


func _show_dinosaurs() -> void:
	_body.add_child(line("Most in one wave: %d" % GameState.best_wave, 34))
	var grid := _grid(3)
	for kind in Catalog.enemies():
		var count: int = GameState.defeated.get(kind.id, 0)
		var card := card_button(func() -> void: rename.emit("What are they called?", "kind:" + kind.id), Vector2(300, 236))
		card.disabled = count == 0
		var shown := picture(kind.sprite_texture, EnemyData.POSES, 1.4 if kind.is_boss else 3.2)
		shown.modulate = Color.WHITE if count else HIDDEN
		card.get_child(0).add_child(shown)
		card.get_child(0).add_child(line(GameState.kind_name(kind) if count else "?", 32))
		card.get_child(0).add_child(line("%s beaten" % Hud.amount(count) if count else "Not met yet", 26))
		grid.add_child(card)


func _show_names() -> void:
	_body.add_child(line("Tap one to change it. Dinosaurs change their names on their own page.", 32))
	for thing in PLACES:
		# The base from the older game keeps the name she gave it.
		if thing == "nook" and thing not in GameState.names:
			continue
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
