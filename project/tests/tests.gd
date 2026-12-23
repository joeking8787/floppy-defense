extends Node
## Runs every function here whose name starts with "test_".
##   godot --headless --path project res://tests/tests.tscn

const STEP := 0.05
## Two long hedges that make the way wind up and down.
const MAZE: Array[Vector2i] = [
	Vector2i(6, 0), Vector2i(6, 1), Vector2i(6, 2), Vector2i(6, 3), Vector2i(6, 4),
	Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 3), Vector2i(3, 4), Vector2i(3, 5),
]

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


## A field where nobody comes until a test sends them.
func make_field() -> Field:
	var field := Field.new(Catalog.balance)
	field.rest_left = INF
	field.random.seed = 7
	field.arrived.connect(func(_w: Field.Walker) -> void: _events.append("arrived"))
	field.sparkle_sent.connect(func(_f: Field.Planted, _w: Field.Walker) -> void: _events.append("sent"))
	field.sparkle_landed.connect(func(_w: Field.Walker) -> void: _events.append("landed"))
	field.cleansed.connect(func(_w: Field.Walker, _b: Field.Bubble) -> void: _events.append("cleansed"))
	field.reached_nook.connect(func(_w: Field.Walker) -> void: _events.append("reached"))
	field.hatched.connect(func(_f: Field.Planted) -> void: _events.append("hatched"))
	field.floated_home.connect(func(_b: Field.Bubble) -> void: _events.append("floated"))
	field.wave_finished.connect(
		func(number: int, safe: bool) -> void: _events.append("wave %d %s" % [number, "safe" if safe else "not safe"])
	)
	return field


func plant(field: Field, kind: StringName, space: Vector2i) -> Field.Planted:
	return field.plant(Catalog.familiar(kind), space, 0)


func arrive(field: Field, kind: StringName, big := false) -> Field.Walker:
	return field.arrive(Friend.new(Catalog.enemy(kind), big))


## Puts a walker in the middle of a space, about to leave it.
func stand(walker: Field.Walker, space: Vector2i) -> void:
	walker.from = space
	walker.to = space + Vector2i.LEFT
	walker.along = 0


func run(thing: Object, seconds: float) -> void:
	for i in roundi(seconds / STEP):
		thing.call("step", STEP)


func run_wave(field: Field) -> void:
	field.start_wave()
	while not field.resting:
		field.step(STEP)


# Data


func test_every_data_file_is_complete() -> void:
	same(Catalog.familiar_ids().size(), 4)
	same(Catalog.enemy_ids().size(), 3)
	for id: StringName in Catalog.familiar_ids():
		var data := Catalog.familiar(id)
		same(data.sprite_texture != null and data.sparkle_texture != null, true)
		same(data.cost > 0 and data.hatch_sec > 0 and data.restock_count > 0, true)
	for id: StringName in Catalog.enemy_ids():
		var data := Catalog.enemy(id)
		same(data.sprite_texture != null and data.blighted_texture != null, true)
		same(data.stardust_per_sec > 0, true)
	same(Catalog.enemy(Catalog.balance.first_friend) != null, true)


func test_pictures_have_4_frames_and_blighted_ones_line_up() -> void:
	for id: StringName in Catalog.familiar_ids():
		same(Catalog.familiar(id).sprite_texture.get_width() % 4, 0)
	for id: StringName in Catalog.enemy_ids():
		var data := Catalog.enemy(id)
		same(data.sprite_texture.get_width() % 4, 0)
		same(data.blighted_texture.get_size(), data.sprite_texture.get_size())


# The grid


func test_the_way_is_the_shortest_one() -> void:
	var way := make_field().route()
	same(way[0], Field.PORTAL)
	same(way[-1], Field.NOOK)
	# 7 across and 2 down, with both ends counted, plus the portal and the Nook.
	same(way.size(), 12)


func test_a_hedge_bends_the_way() -> void:
	var field := make_field()
	var before := field.route()
	same(field.add_hedge(before[4]), true)
	same(before[4] in field.route(), false)
	for space in MAZE:
		field.add_hedge(space)
	same(field.route().size() > before.size() + 6, true)


func test_the_way_can_never_be_closed() -> void:
	var field := make_field()
	for row in Field.ROWS - 1:
		same(field.add_hedge(Vector2i(4, row)), true)
	same(field.ask(Vector2i(4, 5)), Field.Answer.BLOCKS_THE_WAY)
	same(field.add_hedge(Vector2i(4, 5)), false)
	same(plant(field, &"twinkle", Vector2i(4, 5)), null)


func test_nobody_can_be_shut_in() -> void:
	var field := make_field()
	for space: Vector2i in [Vector2i(0, 1), Vector2i(1, 0)]:
		var walker := arrive(field, &"glimmerbug")
		walker.from = Vector2i(1, 0) if space == Vector2i(0, 1) else Vector2i(0, 1)
		walker.to = Vector2i(0, 0)
		same(field.ask(space), Field.Answer.YES)
		field.walkers.clear()
	field.add_hedge(Vector2i(0, 1))
	var inside := arrive(field, &"glimmerbug")
	inside.from = Vector2i(0, 0)
	inside.to = Vector2i(0, 0)
	same(field.ask(Vector2i(1, 0)), Field.Answer.BLOCKS_THE_WAY)


func test_taken_and_busy_spaces_are_refused() -> void:
	var field := make_field()
	plant(field, &"twinkle", Vector2i(2, 2))
	same(field.ask(Vector2i(2, 2)), Field.Answer.TAKEN)
	same(field.ask(Vector2i(8, 0)), Field.Answer.TAKEN)
	same(field.ask(Field.ENTRY), Field.Answer.TAKEN)
	same(field.ask(Field.EXIT), Field.Answer.TAKEN)
	stand(arrive(field, &"glimmerbug"), Vector2i(4, 1))
	same(field.ask(Vector2i(4, 1)), Field.Answer.BUSY)
	same(field.ask(Vector2i(3, 1)), Field.Answer.BUSY)


func test_moving_a_familiar_frees_its_old_space() -> void:
	var field := make_field()
	var twinkle := plant(field, &"twinkle", Vector2i(2, 2))
	same(field.move(twinkle, Vector2i(5, 5)), true)
	same(field.familiar_at(Vector2i(2, 2)), null)
	same(field.is_open(Vector2i(2, 2)), true)


## The only gap is the space it is leaving, so moving it is what opens the way.
func test_a_familiar_can_move_into_the_last_gap_beside_it() -> void:
	var field := make_field()
	for row in Field.ROWS - 2:
		field.add_hedge(Vector2i(4, row))
	var twinkle := plant(field, &"twinkle", Vector2i(4, 4))
	same(field.move(twinkle, Vector2i(4, 5)), true)


# Walking and cleansing


func test_a_glimmerbug_takes_its_time_over_each_space() -> void:
	var field := make_field()
	var bug := arrive(field, &"glimmerbug")
	run(field, bug.friend.kind.sec_per_space * 2.5)
	same(bug.position().is_equal_approx(Vector2(5.5, 1)), true)


func test_one_that_reaches_the_nook_is_gone_and_nothing_is_lost() -> void:
	var field := make_field()
	arrive(field, &"glimmerbug")
	run(field, 1.8 * 11 + 0.2)
	same(_events, ["arrived", "reached"] as Array[String])
	same(field.walkers.size(), 0)


func test_walkers_follow_a_way_that_changes_under_them() -> void:
	var field := make_field()
	arrive(field, &"glimmerbug")
	run(field, 1)
	for space in MAZE:
		field.add_hedge(space)
	run(field, 1.8 * 11)
	same(_events.has("reached"), false)
	run(field, 60)
	same(_events.has("reached"), true)


func test_twinkle_cleanses_a_glimmerbug_in_4_sparkles() -> void:
	var field := make_field()
	plant(field, &"twinkle", Vector2i(4, 2))
	arrive(field, &"glimmerbug")
	run(field, 14)
	same(_events.count("landed"), 4)
	same(_events.count("cleansed"), 1)
	same(field.bubbles.size(), 1)


func test_twinkle_reaches_2_spaces_all_around() -> void:
	var field := make_field()
	plant(field, &"twinkle", Vector2i(4, 3))
	var snail := arrive(field, &"shellsnail")
	for space: Vector2i in [Vector2i(4, 1), Vector2i(2, 3), Vector2i(6, 3), Vector2i(4, 5)]:
		stand(snail, space)
		same(field.in_reach(field.familiars[0]).size(), 1)
	stand(snail, Vector2i(6, 1))
	same(field.in_reach(field.familiars[0]).size(), 0)


func test_an_egg_helps_nobody_until_it_hatches() -> void:
	var field := make_field()
	field.plant(Catalog.familiar(&"unicorn"), Vector2i(4, 3), 5)
	stand(arrive(field, &"shellsnail"), Vector2i(5, 1))
	run(field, 4.9)
	same(_events, ["arrived"] as Array[String])
	run(field, 0.2)
	same(_events.slice(1), ["hatched", "sent"] as Array[String])


func test_mariposa_shares_her_sparkles_between_2() -> void:
	var field := make_field()
	plant(field, &"mariposa", Vector2i(4, 2))
	var snails: Array[Field.Walker] = []
	for col: int in [3, 4, 5]:
		snails.append(arrive(field, &"shellsnail"))
		stand(snails[-1], Vector2i(col, 1))
	run(field, 0.5)
	same(snails.map(func(snail: Field.Walker) -> float: return snail.blight), [192.0, 192.0, 200.0])


func test_grizzla_slows_by_40_percent() -> void:
	var field := make_field()
	plant(field, &"grizzla", Vector2i(4, 2))
	var snail := arrive(field, &"shellsnail")
	stand(snail, Vector2i(5, 1))
	run(field, 0.4)
	var before := snail.along
	run(field, 1)
	same(snail.along - before, 0.6 / 3)


func test_a_late_sparkle_does_not_cleanse_twice() -> void:
	var field := make_field()
	plant(field, &"unicorn", Vector2i(4, 3))
	plant(field, &"unicorn", Vector2i(5, 3))
	stand(arrive(field, &"glimmerbug"), Vector2i(5, 1))
	run(field, 1)
	same(_events.count("cleansed"), 1)


func test_a_bubble_floats_home_after_20_seconds() -> void:
	var field := make_field()
	field.add_bubble(Friend.new(Catalog.enemy(&"puffpaw")), Vector2(2, 2))
	run(field, 19.8)
	same(field.bubbles.size(), 1)
	run(field, 0.4)
	same(_events, ["floated"] as Array[String])


# Waves


func test_no_wave_comes_before_the_first_familiar() -> void:
	var field := make_field()
	field.rest_left = 1
	field.plant(Catalog.familiar(&"twinkle"), Vector2i(4, 2), 10)
	run(field, 9)
	same(field.resting, true)
	run(field, 3)
	same(field.resting, false)


func test_a_wave_ends_when_everyone_is_through_and_says_if_the_nook_was_safe() -> void:
	for helped: bool in [true, false]:
		_events.clear()
		var field := make_field()
		var kind: StringName = &"unicorn" if helped else &"twinkle"
		plant(field, kind, Vector2i(7, 5))
		run_wave(field)
		same(_events.count("arrived"), 4)
		same(_events[-1], "wave 1 safe" if helped else "wave 1 not safe")
		same(field.wave, 2)


## The heart of it: the same 3 Familiars do much better with a good plan.
func test_where_she_puts_things_matters() -> void:
	var planned: Array[Vector2i] = [Vector2i(3, 3), Vector2i(6, 2), Vector2i(3, 2)]
	var careless: Array[Vector2i] = [Vector2i(1, 5), Vector2i(5, 4), Vector2i(2, 0)]
	var through: Array[int] = []
	for spots: Array[Vector2i] in [planned, careless]:
		_events.clear()
		var field := make_field()
		for space in spots:
			plant(field, &"twinkle", space)
		if spots == planned:
			for space in MAZE:
				same(space in planned or field.add_hedge(space), true)
		field.wave = 3
		run_wave(field)
		through.append(_events.count("reached"))
	same(through[0], 0)
	same(through[1] >= 3, true)


# The Cozy Nook


func test_a_friend_makes_stardust_and_she_scoops_it() -> void:
	var nook := Nook.new(Catalog.balance)
	nook.settle(Friend.new(Catalog.enemy(&"puffpaw")), nook.nests[0])
	run(nook, 10.1)
	same(nook.scoop(nook.nests[0]), 40)
	same(nook.stardust, 140)
	same(nook.scoop(nook.nests[0]), 0)


func test_big_and_shimmer_friends_make_more() -> void:
	var puffpaw := Catalog.enemy(&"puffpaw")
	same(Friend.new(puffpaw, true).rate(), 6.0)
	same(Friend.new(puffpaw, false, true).rate(), 16.0)


func test_a_dim_nest_makes_nothing_until_it_is_lit() -> void:
	var nook := Nook.new(Catalog.balance)
	var nest := nook.nests[1]
	nook.settle(Friend.new(Catalog.enemy(&"glimmerbug")), nest)
	run(nook, 5)
	var heap := nest.heap
	same(nook.dim_one(RandomNumberGenerator.new()), nest)
	run(nook, 5)
	same(nest.heap, heap)
	same(nook.dim_one(RandomNumberGenerator.new()), null)


func test_a_friend_who_makes_room_leaves_a_gift() -> void:
	var nook := Nook.new(Catalog.balance)
	nook.settle(Friend.new(Catalog.enemy(&"glimmerbug")), nook.nests[0])
	run(nook, 10.1)
	same(nook.settle(Friend.new(Catalog.enemy(&"puffpaw")), nook.nests[0]), 40)
	same(nook.nests[0].friend.kind.id, &"puffpaw")


func test_nests_cost_more_each_time_and_run_out() -> void:
	var nook := Nook.new(Catalog.balance)
	same(nook.buy_nest(), false)
	nook.stardust = 1_000_000
	for price in Catalog.balance.nest_prices:
		same(nook.next_nest_price(), price)
		same(nook.buy_nest(), true)
	same(nook.nests.size(), 8)
	same(nook.buy_nest(), false)


func test_time_away_pays_a_quarter_for_up_to_2_hours() -> void:
	var nook := Nook.new(Catalog.balance)
	nook.settle(Friend.new(Catalog.enemy(&"puffpaw")), nook.nests[0])
	same(nook.made_while_away(-50), 0)
	same(nook.made_while_away(30), 0)
	same(nook.made_while_away(600), 600)
	same(nook.made_while_away(1_000_000), 7200)


# Sydney's shop


func test_the_shop_sells_out_and_restocks() -> void:
	var nook := Nook.new(Catalog.balance)
	nook.stardust = 1000
	var shop := Shop.new(Catalog.balance)
	var twinkle := Catalog.familiar(&"twinkle")
	for i in 5:
		same(shop.buy(twinkle, nook), true)
	same(shop.buy(twinkle, nook), false)
	same(nook.stardust, 750)
	run(shop, 120.1)
	same(shop.buy(twinkle, nook), true)


func test_she_cannot_spend_what_she_does_not_have() -> void:
	var nook := Nook.new(Catalog.balance)
	same(Shop.new(Catalog.balance).buy(Catalog.familiar(&"mariposa"), nook), false)
	same(nook.stardust, 100)


# Saving


func test_a_save_brings_everything_back() -> void:
	GameState.start_new_game()
	var twinkle := GameState.field.plant(Catalog.familiar(&"twinkle"), Vector2i(4, 2), 20)
	twinkle.own_name = "Zippy"
	twinkle.hatch_left = 12
	GameState.field.add_hedge(Vector2i(5, 5))
	GameState.field.wave = 6
	GameState.field.add_bubble(Friend.new(Catalog.enemy(&"puffpaw"), true), Vector2(3, 2))
	GameState.carried = Friend.new(Catalog.enemy(&"shellsnail"), false, true)
	GameState.nook.stardust = 432
	GameState.nook.nests[0].heap = 9.5
	GameState.nook.nests[0].dim = true
	GameState.basket.append(&"grizzla")
	GameState.shop.stock[&"twinkle"] = 1
	GameState.names["stardust"] = "Sparkles"
	GameState.met.append(&"glimmerbug")
	GameState.lesson = 3
	GameState.welcomed = 12
	SaveManager.save_game()
	GameState.start_new_game()
	same(SaveManager.load_game(), true)
	var field := GameState.field
	same(field.familiar_at(Vector2i(4, 2)).own_name, "Zippy")
	same(field.familiar_at(Vector2i(4, 2)).hatch_left, 12.0)
	same(field.hedges, [Vector2i(5, 5)] as Array[Vector2i])
	same(field.wave, 6)
	same(field.bubbles.map(func(bubble: Field.Bubble) -> StringName: return bubble.friend.kind.id), [&"puffpaw", &"shellsnail"])
	same([field.bubbles[0].friend.big, field.bubbles[1].friend.shimmer], [true, true])
	same(GameState.nook.stardust, 432)
	same(GameState.nook.nests[0].heap, 9.5)
	same(GameState.nook.nests[0].dim, true)
	same(GameState.nook.nests[0].friend.kind.id, &"glimmerbug")
	same(GameState.basket, [&"grizzla"] as Array[StringName])
	same(GameState.shop.stock[&"twinkle"], 1)
	same(GameState.name_of("stardust"), "Sparkles")
	same(GameState.name_of("nook"), "Cozy Nook")
	same(GameState.met, [&"glimmerbug"] as Array[StringName])
	same(GameState.lesson, 3)
	same(GameState.welcomed, 12)


func test_coming_back_later_brings_a_gift_once() -> void:
	GameState.start_new_game()
	SaveManager.save_game()
	var text := FileAccess.get_file_as_string(SaveManager.path)
	var saved: Dictionary = JSON.parse_string(text)
	saved["saved_at"] = Time.get_unix_time_from_system() - 3600
	_write_save(JSON.stringify(saved))
	SaveManager.load_game()
	same(GameState.away_gift, 900)
	GameState.collect_away_gift()
	same(GameState.nook.stardust, 1000)
	same(GameState.away_gift, 0)


func test_a_safe_wave_and_a_rescue_count_right_away() -> void:
	GameState.start_new_game()
	var field := GameState.field
	plant(field, &"unicorn", Vector2i(7, 5))
	run_wave(field)
	same(GameState.welcomed, 4)
	same(GameState.nook.stardust, 100 + Catalog.balance.safe_wave_bonus)


func test_progress_saves_right_away() -> void:
	_forget_saves()
	EventBus.progress_made.emit()
	same(FileAccess.file_exists(SaveManager.path), true)


## The first shape a save ever had, from the lane game. Never change this text: it stands for saves already on iPads.
func test_a_version_1_save_keeps_its_count_and_starts_a_grove() -> void:
	_write_save('{"save_version":1,"welcomed":3,"familiars":[{"kind":"grizzla","col":4,"row":2},{"kind":"twinkle"}]}')
	same(SaveManager.load_game(), true)
	same(GameState.welcomed, 3)
	same(GameState.nook.stardust, 100)
	same(GameState.nook.nests[0].friend.kind.id, &"glimmerbug")
	same(GameState.field.familiars.size(), 0)


func test_what_no_longer_fits_is_given_back() -> void:
	_write_save(
		'{"save_version":2,"stardust":5,"nests":[{"friend":{"kind":"who"}}],"hedges":[[0,0],[0,0]],'
		+ '"familiars":[{"kind":"twinkle","col":1,"row":1},{"kind":"grizzla","col":1,"row":1},{"kind":"who"}]}'
	)
	same(SaveManager.load_game(), true)
	same(GameState.field.familiars.size(), 1)
	same(GameState.basket, [&"grizzla"] as Array[StringName])
	same(GameState.nook.stardust, 15)
	same(GameState.nook.nests[0].friend, null)


func test_an_unreadable_save_starts_a_new_game_and_is_kept() -> void:
	for text: String in ["{oops", "[]", '{"save_version":1}', '{"save_version":2,"familiars":[]}', '{"save_version":2,"familiars":[],"nests":[],"stardust":[]}']:
		GameState.start_new_game()
		_write_save(text)
		same(SaveManager.load_game(), false)
		same(GameState.nook.stardust, Catalog.balance.starting_stardust)
		same(FileAccess.get_file_as_string(SaveManager.path + ".unreadable"), text)


func _write_save(text: String) -> void:
	FileAccess.open(SaveManager.path, FileAccess.WRITE).store_string(text)


func _forget_saves() -> void:
	for path: String in [SaveManager.path, SaveManager.path + ".unreadable"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
