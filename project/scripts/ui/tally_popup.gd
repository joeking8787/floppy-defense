class_name TallyPopup
extends PaperPopup
## The end of a wave: the numbers count up one after another. Also the game over screen.

const COUNT_SEC := 0.5

var _tween: Tween


func _init(tally: Battle.Tally, is_best: bool) -> void:
	super(_title(tally), 720)
	if not tally.lasted:
		add_text("The Glow Lantern went out.\nYou keep everything you earned!")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 60)
	_page.add_child(grid)
	var rows: Array[Array] = [
		["Dinosaurs beaten", tally.defeated],
		["%s scooped up" % GameState.name_of("stardust"), tally.scooped],
		["Eggs", tally.eggs],
	]
	if tally.pebbles:
		rows.append(["Dino Pebbles for the Academy", tally.pebbles])
	if tally.cheer:
		rows.append(["Cheers from the nests", tally.cheer])
	if tally.bonus:
		rows.append(["Kept the Lantern lit", tally.bonus])
	if tally.stars:
		rows.append(["Wishing stars caught", tally.stars_caught, " of %d" % tally.stars])
	for row in rows:
		var words := line(row[0], 40)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		grid.add_child(words)
		var number := line("0", 48)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		number.custom_minimum_size.x = 140
		number.set_meta("goal", row[1])
		number.set_meta("after", row[2] if row.size() > 2 else "")
		number.add_to_group(&"counting")
		grid.add_child(number)
	if tally.shimmering:
		_show_shimmers(grid, tally.shimmering)
	if is_best:
		add_text("Your best wave ever!", 42)
	var again := "Try wave %d again" % tally.wave
	add_row().add_child(button("Hooray!" if tally.lasted else again, close, Vector2(420, 90)))


func _ready() -> void:
	_tween = create_tween()
	for number: Label in get_tree().get_nodes_in_group(&"counting"):
		if is_ancestor_of(number):
			var write := func(value: float) -> void: number.text = Hud.amount(roundi(value)) + str(number.get_meta("after"))
			_tween.tween_method(write, 0.0, float(number.get_meta("goal")), COUNT_SEC)


func _show_shimmers(grid: GridContainer, all: Array[Lumari]) -> void:
	var words := line("New shimmers", 40)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	grid.add_child(words)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	for one in all:
		var shown := picture(one.kind.sprite_texture, 4, 2)
		shown.material = Shimmer.material(one.shimmer)
		row.add_child(shown)
	grid.add_child(row)


static func _title(tally: Battle.Tally) -> String:
	if tally.boss_beaten:
		return "You beat %s!" % GameState.kind_name(Catalog.boss())
	return "Wave %d done!" % tally.wave if tally.lasted else "Game over"
