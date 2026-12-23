extends Node
## Runs every function here whose name starts with "test_".
##   godot --headless --path project res://tests/tests.tscn

const STEP := 0.05

var _failures := 0
var _events: Array[String] = []


func _ready() -> void:
	SaveManager.path = "user://test-save.json"
	var count := 0
	for method in get_method_list():
		var title: String = method["name"]
		if not title.begins_with("test_"):
			continue
		count += 1
		var before := _failures
		_events.clear()
		call(title)
		print("%s  %s" % ["ok  " if _failures == before else "FAIL", title.trim_prefix("test_").replace("_", " ")])
	_forget_saves()
	print("%d tests, %d failed checks" % [count, _failures])
	get_tree().quit(1 if _failures or count == 0 else 0)


func same(actual: Variant, expected: Variant) -> void:
	var matches: bool = is_equal_approx(actual, expected) if actual is float else actual == expected
	if not matches:
		_failures += 1
		printerr("    expected %s, got %s" % [expected, actual])
		print_stack()


## Paths with nobody arriving on their own, unless `arrivals` says so.
func make(tray: Array[StringName] = [&"twinkle"], arrivals: Array[StringName] = []) -> Defense:
	var balance := Catalog.balance.duplicate() as BalanceData
	balance.arrival_order = arrivals
	var defense := Defense.new(balance)
	for kind in tray:
		defense.add_to_tray(Catalog.familiar(kind))
	defense.arrived.connect(func(target: Defense.Corrupted) -> void: _events.append("arrived " + target.data.id))
	defense.sparkle_sent.connect(func(_f: Defense.Placed, _t: Defense.Corrupted) -> void: _events.append("sent"))
	defense.sparkle_landed.connect(func(_t: Defense.Corrupted) -> void: _events.append("landed"))
	defense.cleansed.connect(func(_t: Defense.Corrupted) -> void: _events.append("cleansed"))
	defense.returned.connect(func(_t: Defense.Corrupted) -> void: _events.append("returned"))
	return defense


func arrive(defense: Defense, kind: StringName, row := 0, x := float(Defense.COLS)) -> Defense.Corrupted:
	var target := defense.arrive(Catalog.enemy(kind), row)
	target.x = x
	return target


func place(defense: Defense, col: int, row: int) -> bool:
	return defense.place(defense.tray[0], Vector2i(col, row))


func run(defense: Defense, seconds: float) -> void:
	for i in roundi(seconds / STEP):
		defense.step(STEP)


func test_every_data_file_is_complete() -> void:
	same(Catalog.familiar_ids().size(), 4)
	same(Catalog.enemy_ids().size(), 3)
	for id: StringName in Catalog.familiar_ids():
		same(Catalog.familiar(id).sprite_texture != null and Catalog.familiar(id).sparkle_texture != null, true)
	for id: StringName in Catalog.enemy_ids():
		same(Catalog.enemy(id).sprite_texture != null and Catalog.enemy(id).blighted_texture != null, true)
	for id in Catalog.balance.starter_tray:
		same(Catalog.familiar(id) != null, true)
	for id in Catalog.balance.arrival_order:
		same(Catalog.enemy(id) != null, true)


func test_pictures_have_4_frames_and_blighted_ones_line_up() -> void:
	for id: StringName in Catalog.familiar_ids():
		same(Catalog.familiar(id).sprite_texture.get_width() % 4, 0)
	for id: StringName in Catalog.enemy_ids():
		var data := Catalog.enemy(id)
		same(data.sprite_texture.get_width() % 4, 0)
		same(data.blighted_texture.get_size(), data.sprite_texture.get_size())


func test_placing_moves_a_familiar_from_the_tray() -> void:
	var defense := make()
	same(place(defense, 2, 1), true)
	same(defense.tray.size(), 0)
	same(defense.familiar_at(Vector2i(2, 1)).data.id, &"twinkle")


func test_a_taken_space_is_refused_and_the_familiar_stays_in_the_tray() -> void:
	var defense := make([&"twinkle", &"mariposa"])
	place(defense, 0, 0)
	same(place(defense, 0, 0), false)
	same(defense.tray[0].data.id, &"mariposa")


func test_a_space_off_the_paths_is_refused() -> void:
	var defense := make()
	same(place(defense, 0, 3), false)
	same(place(defense, 5, 0), false)


func test_moving_a_placed_familiar_frees_its_old_space() -> void:
	var defense := make()
	place(defense, 0, 0)
	same(defense.place(defense.familiars[0], Vector2i(4, 2)), true)
	same(defense.familiar_at(Vector2i(0, 0)), null)
	same(defense.familiars.size(), 1)


func test_a_glimmerbug_crosses_one_space_in_4_seconds() -> void:
	var defense := make()
	var bug := arrive(defense, &"glimmerbug")
	run(defense, 4)
	same(bug.x, 4.0)


func test_one_that_slips_past_returns_and_nothing_is_lost() -> void:
	var defense := make()
	arrive(defense, &"glimmerbug")
	run(defense, 20.1)
	same(_events, ["arrived glimmerbug", "returned"] as Array[String])
	same(defense.corrupted.size(), 0)


func test_arrivals_come_every_3_seconds_in_order() -> void:
	var defense := make([], [&"glimmerbug", &"puffpaw"])
	run(defense, 9.1)
	same(_events, ["arrived glimmerbug", "arrived puffpaw", "arrived glimmerbug"] as Array[String])


func test_twinkle_cleanses_a_glimmerbug_in_4_sparkles() -> void:
	var defense := make()
	place(defense, 2, 0)
	arrive(defense, &"glimmerbug")
	run(defense, 6)
	same(_events.count("landed"), 4)
	same(_events.count("cleansed"), 1)
	same(defense.corrupted.size(), 0)


func test_familiars_leave_other_paths_alone() -> void:
	var defense := make()
	place(defense, 2, 0)
	var bug := arrive(defense, &"glimmerbug", 1)
	run(defense, 6)
	same(bug.blight, 40.0)


func test_twinkle_reaches_3_spaces_ahead_and_no_further() -> void:
	var defense := make()
	place(defense, 0, 0)
	var snail := arrive(defense, &"shellsnail", 0, 4.5)
	defense.step(STEP)
	same(_events.has("sent"), false)
	snail.x = 3.9
	defense.step(STEP)
	same(_events.has("sent"), true)


func test_only_the_unicorn_reaches_behind_itself() -> void:
	for kind: StringName in [&"twinkle", &"unicorn"]:
		_events.clear()
		var defense := make([kind])
		place(defense, 3, 0)
		arrive(defense, &"shellsnail", 0, 1.5)
		defense.step(STEP)
		same(_events.has("sent"), kind == &"unicorn")


func test_mariposa_shares_her_sparkles_between_the_2_nearest() -> void:
	var defense := make([&"mariposa"])
	place(defense, 0, 0)
	var far := arrive(defense, &"shellsnail", 0, 2.8)
	var near := arrive(defense, &"shellsnail", 0, 1.5)
	var middle := arrive(defense, &"shellsnail", 0, 2.0)
	run(defense, 0.5)
	same([far.blight, near.blight, middle.blight], [500.0, 492.0, 492.0])


func test_mariposa_gives_both_sparkles_to_one_that_is_alone() -> void:
	var defense := make([&"mariposa"])
	place(defense, 0, 0)
	var snail := arrive(defense, &"shellsnail", 0, 2.0)
	run(defense, 0.5)
	same(snail.blight, 484.0)


func test_grizzla_slows_by_40_percent_for_2_seconds() -> void:
	var defense := make([&"grizzla"])
	place(defense, 3, 0)
	var snail := arrive(defense, &"shellsnail")
	run(defense, 0.4)
	var before := snail.x
	run(defense, 1)
	same(before - snail.x, 0.6 / 6)
	defense.familiars.clear()
	run(defense, 2.5)
	before = snail.x
	run(defense, 1)
	same(before - snail.x, 1.0 / 6)


func test_a_late_sparkle_does_not_cleanse_twice() -> void:
	var defense := make([&"unicorn", &"unicorn"])
	place(defense, 0, 0)
	place(defense, 1, 0)
	arrive(defense, &"glimmerbug")
	run(defense, 1)
	same(_events.count("cleansed"), 1)


func test_a_save_brings_everything_back() -> void:
	GameState.start_new_game()
	var mariposa: Defense.Placed = GameState.defense.tray[3]
	GameState.defense.place(mariposa, Vector2i(2, 1))
	GameState.welcomed = 12
	SaveManager.save_game()
	GameState.start_new_game()
	same(SaveManager.load_game(), true)
	same(GameState.welcomed, 12)
	same(GameState.defense.familiar_at(Vector2i(2, 1)).data.id, &"mariposa")
	same(GameState.defense.tray.size(), Catalog.balance.starter_tray.size() - 1)


func test_a_cleanse_counts_as_soon_as_it_happens() -> void:
	GameState.start_new_game()
	var defense := GameState.defense
	defense.place(defense.tray[0], Vector2i(2, 0))
	defense.arrive(Catalog.enemy(&"glimmerbug"), 0).blight = 5
	run(defense, 2.9)
	same(GameState.welcomed, 1)


func test_placing_and_welcoming_save_right_away() -> void:
	for something_happens: Callable in [
		func() -> void: EventBus.familiar_placed.emit(),
		func() -> void: EventBus.friend_welcomed.emit(&"glimmerbug"),
	]:
		_forget_saves()
		something_happens.call()
		same(FileAccess.file_exists(SaveManager.path), true)


## The first shape a save ever had. Never change this text: it stands for saves already on iPads.
func test_a_version_1_save_still_loads() -> void:
	_write_save('{"save_version":1,"welcomed":3,"familiars":[{"kind":"grizzla","col":4,"row":2},{"kind":"twinkle"}]}')
	same(SaveManager.load_game(), true)
	same(GameState.welcomed, 3)
	same(GameState.defense.familiar_at(Vector2i(4, 2)).data.id, &"grizzla")
	same(GameState.defense.tray.size(), 1)


func test_a_familiar_that_no_longer_fits_waits_in_the_tray() -> void:
	_write_save(
		'{"save_version":1,"familiars":[{"kind":"twinkle","col":0,"row":0},{"kind":"grizzla","col":0,"row":0},{"kind":"who"},7]}'
	)
	SaveManager.load_game()
	same(GameState.defense.familiars.size(), 1)
	same(GameState.defense.tray.size(), 1)


func test_an_unreadable_save_starts_a_new_game_and_is_kept() -> void:
	for text: String in ["{oops", "[]", '{"save_version":1}', '{"save_version":1,"welcomed":[],"familiars":[]}']:
		GameState.start_new_game()
		_write_save(text)
		same(SaveManager.load_game(), false)
		same(GameState.defense.tray.size(), Catalog.balance.starter_tray.size())
		same(FileAccess.get_file_as_string(SaveManager.path + ".unreadable"), text)


func _write_save(text: String) -> void:
	FileAccess.open(SaveManager.path, FileAccess.WRITE).store_string(text)


func _forget_saves() -> void:
	for path: String in [SaveManager.path, SaveManager.path + ".unreadable"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
