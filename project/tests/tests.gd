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


## A wave where nobody comes until a test sends them. Floppy waits far from the path.
func make_battle(wave := 1) -> Battle:
	var battle := Battle.new(Catalog.balance, Nook.new(Catalog.balance))
	battle.wave = wave
	battle.random.seed = 7
	# Pebbles have a test of their own.
	battle.balance = Catalog.balance.duplicate()
	battle.balance.pebble_chance = 0
	battle.start_wave()
	battle._arrivals.clear()
	battle.weather.stop()
	battle.hero.position = Vector2(9.5, 6)
	battle.defeated.connect(func(_d: Battle.Dinosaur) -> void: _events.append("defeated"))
	battle.reached_lantern.connect(func(_d: Battle.Dinosaur) -> void: _events.append("reached"))
	battle.egg_popped.connect(func() -> void: _events.append("egg"))
	battle.bumped.connect(func() -> void: _events.append("bumped"))
	battle.wave_ended.connect(
		func(tally: Battle.Tally) -> void: _events.append("wave %d %s" % [tally.wave, "lasted" if tally.lasted else "over"])
	)
	return battle


func guard(battle: Battle, kind: StringName, stone := 0, rarity := Lumari.Rarity.COMMON) -> Lumari:
	var one := Lumari.new(Catalog.familiar(kind), rarity)
	battle.nook.lumari.append(one)
	battle.nook.open_stones = maxi(battle.nook.open_stones, stone + 1)
	battle.nook.place(one, stone)
	return one


## Sends one in that stands still at a tile of the path.
func stand(battle: Battle, kind: StringName, tile: Vector2i) -> Battle.Dinosaur:
	var dinosaur := battle.arrive(Catalog.enemy(kind))
	dinosaur.along = Battle.PATH.find(tile)
	dinosaur.speed = 0
	return dinosaur


func lucks(nook: Nook) -> Array[int]:
	var all: Array[int] = []
	for egg in nook.eggs:
		all.append(egg.luck)
	return all


func fill_basket(nook: Nook, with: Array[int]) -> void:
	nook.eggs.clear()
	for luck in with:
		nook.add_egg(luck)


## A star that has just landed.
func land_star(battle: Battle, weather: StringName, tile: Vector2) -> Weather.Star:
	var star := Weather.Star.new()
	star.kind = Catalog.weather(weather)
	star.position = tile
	star.left = Catalog.balance.star_sec
	battle.weather.stars.append(star)
	return star


func make_academy() -> Academy:
	return Academy.new(Catalog.academy)


func wait_for(academy: Academy, seconds: float) -> void:
	for i in roundi(seconds / STEP):
		academy.step(STEP)


func run(battle: Battle, seconds: float) -> void:
	for i in roundi(seconds / STEP):
		battle.step(STEP)


# Data


func test_every_data_file_is_complete() -> void:
	same(Catalog.familiars().size(), 4)
	same(Catalog.enemies().size(), 5)
	same(Catalog.skills().size(), 3)
	for data in Catalog.familiars():
		same(data.sprite_texture != null and data.sparkle_texture != null and not data.about.is_empty(), true)
		same(data.sprite_texture.get_width() % 4, 0)
	for data in Catalog.enemies():
		same(data.sprite_texture != null, true)
		same(data.sprite_texture.get_width() % 4, 0)
	for data in Catalog.skills():
		same(data.icon != null, true)
	same(Catalog.weathers().map(func(one: WeatherData) -> StringName: return one.id), [&"starfall", &"frostglow", &"prism_rain"])
	for data in Catalog.weathers():
		same(data.mote_texture != null and not data.shimmer_about.is_empty() and data.shimmer_power > 1, true)
		same(Catalog.shimmer(data.shimmer_id), data)
	same(Catalog.shimmer(&""), null)
	same(Catalog.weather(Catalog.balance.first_weather).id, &"starfall")
	same(Catalog.boss().id, &"ember")
	for odds: Vector4 in Catalog.balance.egg_luck + ([Catalog.balance.first_egg_luck, Catalog.balance.boss_egg_luck] as Array[Vector4]):
		same(odds.x + odds.y + odds.z + odds.w, 1.0)


func test_the_path_is_joined_up_and_stones_stand_beside_it() -> void:
	for i in range(1, Battle.PATH.size()):
		same((Battle.PATH[i] - Battle.PATH[i - 1]).length(), 1.0)
	for stone in Battle.STONES:
		same(stone in Battle.PATH, false)
		same(Battle.PATH.any(func(tile: Vector2i) -> bool: return (tile - stone).length() < 1.5), true)


# Waves


func test_each_wave_brings_who_it_should() -> void:
	var battle := Battle.new(Catalog.balance, Nook.new(Catalog.balance))
	for wave in range(1, 11):
		battle.wave = wave
		var counts := {}
		var last := 0.0
		for arrival in battle.plan_wave():
			counts[arrival.kind.id] = counts.get(arrival.kind.id, 0) + 1
			same(arrival.at >= last, true)
			last = arrival.at
			same(arrival.kind.first_wave <= wave, true)
		same(last < battle.length(), true)
		same(counts.has(&"stomposaur"), wave >= 2)
		same(counts.get(&"thornback", 0), 1 if wave >= 3 and wave % 5 else 0)
		same(counts.get(&"ember", 0), 0 if wave % 5 else 1)


func test_a_wave_lasts_a_minute_and_the_boss_wave_two() -> void:
	var battle := make_battle()
	run(battle, 59.9)
	same(battle.running, true)
	run(battle, 0.2)
	same(_events, ["egg", "wave 1 lasted"] as Array[String])
	same(battle.wave, 2)
	same(battle.nook.stardust, 100)
	same(make_battle(5).time_left, 120.0)


func test_later_rounds_are_tougher() -> void:
	var first := make_battle(1).arrive(Catalog.enemy(&"stomposaur"))
	var later := make_battle(4).arrive(Catalog.enemy(&"stomposaur"))
	var next_round := make_battle(6).arrive(Catalog.enemy(&"stomposaur"))
	same(first.max_blight, 120.0)
	same(later.max_blight > first.max_blight and later.speed > first.speed, true)
	same(next_round.max_blight > later.max_blight, true)
	same(make_battle(5).arrive(Catalog.boss()).max_blight, 4300.0)


func test_a_dinosaur_that_gets_through_dims_the_lantern() -> void:
	var battle := make_battle()
	battle.arrive(Catalog.enemy(&"stomposaur")).along = Battle.PATH.size() - 1.1
	run(battle, 1)
	same(_events, ["reached"] as Array[String])
	same(battle.lights, 18)


func test_game_over_keeps_what_she_earned_and_starts_the_wave_again() -> void:
	var battle := make_battle(3)
	battle.nook.stardust = 500
	battle.nook.add_egg(1)
	var drop := Battle.Drop.new()
	drop.worth = 15
	drop.left = 10
	battle.drops.append(drop)
	for i in 3:
		battle.arrive(Catalog.enemy(&"thornback")).along = Battle.PATH.size() - 1.01
	run(battle, 1)
	same(_events, ["reached", "reached", "reached", "wave 3 over"] as Array[String])
	same(battle.wave, 3)
	same(battle.nook.stardust, 515)
	same(lucks(battle.nook), [1] as Array[int])
	battle.start_wave()
	same(battle.lights, 20)


# Fighting


func test_a_lumari_takes_blight_off_what_is_near_its_stone() -> void:
	var battle := make_battle()
	guard(battle, &"twinkle", 0)
	var near := stand(battle, &"stomposaur", Vector2i(3, 2))
	var far := stand(battle, &"stomposaur", Vector2i(1, 1))
	run(battle, 0.5)
	same(near.blight, 110.0)
	same(far.blight, 120.0)


func test_rarity_and_level_make_it_stronger() -> void:
	var one := Lumari.new(Catalog.familiar(&"twinkle"), Lumari.Rarity.LEGENDARY)
	same(one.power(), 40.0)
	one.level = 5
	same(one.power(), 80.0)
	same(one.cheer(), 0.6)


func test_mariposa_splits_and_gives_both_to_one_alone() -> void:
	var battle := make_battle()
	guard(battle, &"mariposa", 0)
	var first := stand(battle, &"stomposaur", Vector2i(3, 2))
	run(battle, 0.5)
	same(first.blight, 104.0)
	var second := stand(battle, &"stomposaur", Vector2i(5, 2))
	run(battle, 1)
	same([first.blight, second.blight], [96.0, 112.0])


func test_grizzla_slows() -> void:
	var battle := make_battle()
	guard(battle, &"grizzla", 0)
	var slowed := stand(battle, &"shellback", Vector2i(3, 2))
	run(battle, 0.5)
	same(slowed.slow_percent, 0.4)


func test_the_unicorn_reaches_the_whole_path() -> void:
	var battle := make_battle()
	guard(battle, &"unicorn", 2)
	var far := stand(battle, &"shellback", Vector2i(1, 3))
	run(battle, 0.5)
	same(far.blight, 250.0)


func test_floppy_fights_what_is_near_her() -> void:
	var battle := make_battle()
	battle.hero.position = Vector2(4, 3)
	var near := stand(battle, &"stomposaur", Vector2i(5, 3))
	run(battle, 2)
	# Pops at 0, 0.67 and 1.33 seconds.
	same(near.blight, 84.0)
	battle.nook.skills.append(&"twinkle_twins")
	run(battle, 2)
	same(near.blight, 12.0)


func test_a_big_bump_makes_floppy_dizzy_for_a_while() -> void:
	var battle := make_battle(3)
	battle.hero.position = Vector2(5, 3)
	stand(battle, &"thornback", Vector2i(5, 3))
	run(battle, 0.1)
	same(_events, ["bumped"] as Array[String])
	battle.hero.go_to(Vector2(7, 5))
	run(battle, 1)
	same(battle.hero.position, Vector2(5, 3))
	run(battle, 4)
	same(battle.hero.position, Vector2(7, 5))
	same(_events.count("bumped"), 1)


func test_the_word_pushes_back_and_wakes_everyone() -> void:
	var battle := make_battle()
	var one := guard(battle, &"twinkle", 5)
	one.asleep_left = 4
	battle.hero.position = Vector2(5, 3)
	var near := stand(battle, &"stomposaur", Vector2i(5, 3))
	same(battle.speak_word(), false)
	battle.nook.skills.append(&"word_of_truth")
	same(battle.speak_word(), true)
	same(near.blight, 40.0)
	same(near.position(), Vector2(5, 2))
	same(one.asleep_left, 0.0)
	same(battle.speak_word(), false)
	run(battle, 20.1)
	same(battle.can_speak_word(), true)


func test_the_dragon_puts_a_lumari_to_sleep() -> void:
	var battle := make_battle(5)
	var one := guard(battle, &"twinkle", 0)
	var dragon := stand(battle, &"ember", Vector2i(3, 2))
	run(battle, 8.1)
	same(one.asleep_left > 3.5, true)
	var before := dragon.blight
	run(battle, 3)
	same(dragon.blight, before)
	run(battle, 2)
	same(dragon.blight < before, true)


func test_beating_the_dragon_brings_a_special_egg() -> void:
	var battle := make_battle(5)
	var dragon := stand(battle, &"ember", Vector2i(3, 2))
	battle._take_off(dragon, 5000)
	same(lucks(battle.nook).count(Nook.BOSS_LUCK), 1)
	same(battle.nook.eggs.size(), 6)
	run(battle, 9)
	same(battle.running, false)
	same(battle.tally.boss_beaten and battle.tally.lasted, true)


# Floppy on the move


func test_floppy_walks_around_a_stone() -> void:
	var battle := make_battle()
	var hero := battle.hero
	hero.position = Vector2(4, 0)
	hero.go_to(Vector2(4, 3.6))
	var closest := INF
	for i in 80:
		battle.step(STEP)
		closest = minf(closest, hero.position.distance_to(Battle.STONES[0]))
	same(hero.position, Vector2(4, 3.6))
	same(closest > 0.35, true)


func test_bunny_hop_is_faster() -> void:
	var far: Array[float] = []
	for skills: Array in [[], [&"bunny_hop"]]:
		var battle := make_battle()
		battle.nook.skills.assign(skills)
		battle.hero.position = Vector2(0, 5)
		battle.hero.go_to(Vector2(9, 5.5))
		run(battle, 1)
		far.append(battle.hero.position.distance_to(Vector2(0, 5)))
	same(absf(far[1] / far[0] - 1.5) < 0.05, true)


func test_guard_mode_goes_out_and_comes_back() -> void:
	var battle := make_battle()
	battle.guard_mode = true
	battle.hero.position = Vector2(4, 3)
	battle.hero.post = Vector2(4, 3)
	stand(battle, &"pip_raptor", Vector2i(5, 1))
	run(battle, 6)
	same(_events, ["defeated"] as Array[String])
	same(battle.hero.position.distance_to(Vector2(4, 3)) < 0.2, true)


# Glow Weather


func test_weather_keeps_to_its_waves() -> void:
	var battle := Battle.new(Catalog.balance, Nook.new(Catalog.balance))
	battle.random.seed = 5
	var counts := {}
	for i in 4000:
		for wave: int in [1, 2, 3, 5, 7, 10]:
			battle.weather.plan(wave, battle.is_boss_wave(wave))
			var coming := battle.weather.coming()
			if wave == 1 or wave % 5 == 0:
				same(coming, null)
			elif wave == 2:
				same(coming.id, &"starfall")
			else:
				var id: StringName = coming.id if coming else &""
				counts[id] = counts.get(id, 0) + 1 / 8000.0
	for expected: Array in [[&"", 0.5], [&"starfall", 0.3], [&"frostglow", 0.15], [&"prism_rain", 0.05]]:
		same(absf(counts[expected[0]] - expected[1]) < 0.02, true)


func test_weather_drops_four_stars_out_of_reach_beside_stones() -> void:
	for wave_seed in 20:
		var battle := make_battle()
		battle.random.seed = wave_seed
		guard(battle, &"twinkle", 0)
		battle.hero.position = Vector2(4, 1)
		var stars: Array[Weather.Star] = []
		battle.weather.star_fell.connect(func(star: Weather.Star) -> void: stars.append(star))
		battle.weather.plan(2, false)
		run(battle, 14.9)
		same(battle.weather.kind, null)
		run(battle, 15.2)
		same(battle.weather.kind, Catalog.weather(&"starfall"))
		run(battle, 21)
		same(battle.weather.kind, null)
		same([stars.size(), battle.tally.stars, battle.tally.stars_caught, battle.weather.stars.size()], [4, 4, 0, 0])
		for star in stars:
			var tile := Vector2i(star.position)
			same(tile in Battle.PATH or tile in Battle.STONES, false)
			same(star.position.distance_to(battle.hero.position) > Catalog.balance.collect_reach, true)
			same(Battle.STONES.slice(0, 3).any(func(stone: Vector2i) -> bool: return stone.distance_to(tile) < 1.5), true)


func test_a_star_can_only_be_caught_between_landing_and_fading() -> void:
	var battle := make_battle()
	guard(battle, &"twinkle", 0)
	var star := land_star(battle, &"starfall", Vector2(4, 3))
	star.fall_left = 1.2
	battle.hero.position = Vector2(4, 3)
	run(battle, 1)
	same(battle.tally.stars_caught, 0)
	run(battle, 0.5)
	same(battle.tally.stars_caught, 1)
	battle.hero.position = Vector2(9.5, 6)
	land_star(battle, &"prism_rain", Vector2(4, 3))
	run(battle, 7.1)
	battle.hero.position = Vector2(4, 3)
	run(battle, 0.5)
	same(battle.tally.stars_caught, 1)


func test_a_star_goes_to_the_nearest_lumari_that_can_use_it() -> void:
	var battle := make_battle()
	var near := guard(battle, &"twinkle", 0)
	var far := guard(battle, &"mariposa", 1)
	var resting := Lumari.new(Catalog.familiar(&"grizzla"))
	battle.nook.lumari.append(resting)
	battle.hero.position = Vector2(4, 3)
	land_star(battle, &"starfall", Vector2(4, 3))
	battle.step(STEP)
	same([near.shimmer, far.shimmer], [Catalog.weather(&"starfall"), null])
	same(near.power(), 15.0)
	# Neither of these two gives way to the other, so it goes to the next one along.
	land_star(battle, &"frostglow", Vector2(4, 3))
	battle.step(STEP)
	same([near.shimmer, far.shimmer], [Catalog.weather(&"starfall"), Catalog.weather(&"frostglow")])
	# Nobody on a stone is left for this one.
	land_star(battle, &"starfall", Vector2(4, 3))
	battle.step(STEP)
	same([battle.nook.stardust, battle.tally.scooped], [50, 50])
	land_star(battle, &"prism_rain", Vector2(4, 3))
	battle.step(STEP)
	same(near.shimmer, Catalog.weather(&"prism_rain"))
	same(near.power(), 25.0)
	same(resting.shimmer, null)
	same(battle.tally.stars_caught, 4)
	same(battle.tally.shimmering, [near, far] as Array[Lumari])


func test_a_shimmer_never_gets_weaker() -> void:
	var one := Lumari.new(Catalog.familiar(&"twinkle"), Lumari.Rarity.EPIC)
	one.take(Catalog.weather(&"prism_rain"))
	same(one.cheer(), 0.125)
	for weather in Catalog.weathers():
		same(one.take(weather), false)
	same(one.take(null), false)
	same(one.shimmer.id, &"prism_rain")


func test_a_joining_spare_passes_on_a_better_shimmer() -> void:
	var nook := Nook.new(Catalog.balance)
	for ids: Array in [[&"", &"starfall", &"starfall"], [&"prism_rain", &"starfall", &"prism_rain"], [&"starfall", &"prism_rain", &"prism_rain"]]:
		var one := Lumari.new(Catalog.familiar(&"twinkle"))
		one.shimmer = Catalog.weather(ids[0])
		var spare := Lumari.new(Catalog.familiar(&"twinkle"))
		spare.shimmer = Catalog.weather(ids[1])
		nook.lumari.assign([one, spare])
		same(nook.join(one, spare), true)
		same(one.shimmer.id, ids[2])


func test_frostlit_sparkles_slow_a_little() -> void:
	var battle := make_battle()
	var one := guard(battle, &"twinkle", 0)
	one.take(Catalog.weather(&"frostglow"))
	var slowed := stand(battle, &"shellback", Vector2i(3, 2))
	run(battle, 0.5)
	same(slowed.slow_percent, 0.25)
	guard(battle, &"grizzla", 1)
	run(battle, 3)
	# Grizzla's own frost is stronger, and Twinkle's doesn't undo it.
	same(slowed.slow_percent, 0.4)


func test_an_egg_from_weather_sometimes_shimmers() -> void:
	var battle := make_battle()
	for i in 400:
		battle._add_egg()
	same(battle.nook.eggs.any(func(egg: Nook.Egg) -> bool: return egg.shimmer != null), false)
	battle.nook.eggs.clear()
	battle.weather.start(Catalog.weather(&"frostglow"))
	for i in 4000:
		battle._add_egg()
	var glowing := battle.nook.eggs.filter(func(egg: Nook.Egg) -> bool: return egg.shimmer != null)
	same(absf(glowing.size() / 4000.0 - 0.25) < 0.03, true)
	battle.nook.eggs.assign([glowing[0]])
	same(battle.nook.hatch().shimmer.id, &"frostglow")


func test_the_end_of_a_wave_clears_the_sky() -> void:
	var battle := make_battle()
	battle.weather.start(Catalog.weather(&"starfall"))
	battle.step(STEP)
	same(battle.weather.stars.size(), 1)
	battle._end(false)
	same([battle.weather.kind, battle.weather.stars.size()], [null, 0])
	same(battle.nook.stardust, 0)


func test_weather_called_from_the_test_panel_comes_early() -> void:
	var battle := make_battle(5)
	battle._end(false)
	battle.weather.call_for_next_wave(Catalog.weather(&"prism_rain"))
	battle.start_wave()
	run(battle, 2.1)
	same(battle.weather.kind.id, &"prism_rain")


func test_the_book_files_shimmers() -> void:
	GameState.start_new_game()
	var battle := GameState.battle
	battle.start_wave()
	battle.hero.position = Vector2(4, 3)
	land_star(battle, &"starfall", Vector2(4, 3))
	battle.step(STEP)
	same(GameState.found, ["twinkle:0", "twinkle:starlit"] as Array[String])
	same(GameState.full_name(GameState.nook.guard_of(0)), "Starlit Common Twinkle")


# Stardust and eggs


func test_stardust_only_counts_when_floppy_scoops_it() -> void:
	for close: bool in [true, false]:
		var battle := make_battle()
		battle._take_off(stand(battle, &"stomposaur", Vector2i(3, 2)), 500)
		if close:
			battle.hero.position = Vector2(3, 2)
		run(battle, 13.9)
		# 25 falls as 12 and 13, and is worth half as much again.
		same(battle.nook.stardust, 18 + 20 if close else 0)
		same(battle.drops.size(), 0 if close else 2)
		run(battle, 0.2)
		same(battle.nook.stardust, 18 + 20 if close else 0)
		same(battle.drops.size(), 0)


func test_stardust_still_fresh_when_the_wave_ends_is_hers() -> void:
	var battle := make_battle()
	battle._take_off(stand(battle, &"stomposaur", Vector2i(3, 2)), 500)
	battle._end(false)
	same(battle.nook.stardust, 25)


func test_dropped_stardust_pops_luckier_and_luckier_eggs() -> void:
	var battle := make_battle(3)
	for i in 5:
		battle._take_off(stand(battle, &"thornback", Vector2i(3, 2)), 5000)
	same(lucks(battle.nook), [0, 0, 1, 1, 2] as Array[int])
	same(battle.meter(), 0.0)
	battle._take_off(stand(battle, &"shellback", Vector2i(3, 2)), 5000)
	same(battle.meter(), 0.4)


func test_the_first_egg_is_rare_and_the_dragons_is_epic_or_better() -> void:
	var nook := Nook.new(Catalog.balance)
	for i in 40:
		fill_basket(nook, [Nook.FIRST_LUCK, Nook.BOSS_LUCK])
		same(nook.hatch().rarity, Lumari.Rarity.RARE)
		same(nook.hatch().rarity >= Lumari.Rarity.EPIC, true)
	same(nook.hatch(), null)


func test_luck_comes_out_as_often_as_promised() -> void:
	var nook := Nook.new(Catalog.balance)
	nook.random.seed = 3
	var counts := [0, 0, 0, 0]
	for i in 4000:
		nook.add_egg(2)
		counts[nook.hatch().rarity] += 1
	for rarity in 4:
		same(absf(counts[rarity] / 4000.0 - Catalog.balance.egg_luck[2][rarity]) < 0.03, true)


func test_a_new_kind_comes_out_of_the_very_next_egg() -> void:
	var nook := Nook.new(Catalog.balance)
	fill_basket(nook, [0, 0])
	same(nook.open_kind(Catalog.familiar(&"unicorn")), false)
	nook.stardust = 3500
	same(nook.open_kind(Catalog.familiar(&"unicorn")), true)
	same(nook.stardust, 0)
	same(nook.hatch().kind.id, &"unicorn")


# The Nook


func test_levels_stones_and_skills_cost_what_they_say() -> void:
	var nook := Nook.new(Catalog.balance)
	var one := Lumari.new(Catalog.familiar(&"twinkle"))
	nook.lumari.append(one)
	nook.stardust = 40 + 100 + 250 + 600 + 300 + 700 + 1500 + 250
	for price: int in [40, 100, 250, 600]:
		same(nook.level_price(one), price)
		same(nook.level_up(one), true)
	same(nook.level_up(one), false)
	for i in 3:
		same(nook.open_stone(), true)
	same(nook.open_stone(), false)
	same(nook.learn(Catalog.skill(&"bunny_hop")), true)
	same(nook.learn(Catalog.skill(&"bunny_hop")), false)
	same(nook.stardust, 0)


func test_a_spare_of_the_same_kind_gives_a_level() -> void:
	var battle := make_battle()
	var one := guard(battle, &"twinkle", 0)
	var spare := Lumari.new(Catalog.familiar(&"twinkle"))
	var other := Lumari.new(Catalog.familiar(&"grizzla"))
	battle.nook.lumari.append_array([spare, other])
	same(battle.nook.join(one, other), false)
	same(battle.nook.join(one, spare), true)
	same(one.level, 2)
	same(battle.nook.lumari, [one, other] as Array[Lumari])


func test_two_lumari_swap_places() -> void:
	var battle := make_battle()
	var first := guard(battle, &"twinkle", 0)
	var second := guard(battle, &"mariposa", 1)
	battle.nook.place(first, 1)
	same([first.stone, second.stone], [1, 0])
	same(battle.nook.place(first, 5), false)


func test_resting_lumari_cheer_for_what_floppy_scoops() -> void:
	for close: bool in [true, false]:
		var battle := make_battle()
		guard(battle, &"twinkle", 5, Lumari.Rarity.LEGENDARY)
		var resting := Lumari.new(Catalog.familiar(&"twinkle"), Lumari.Rarity.EPIC)
		resting.level = 2
		battle.nook.lumari.append(resting)
		same(battle.nook.cheer(), 0.1)
		battle._take_off(stand(battle, &"stomposaur", Vector2i(3, 2)), 500)
		if close:
			battle.hero.position = Vector2(3, 2)
		run(battle, 15)
		battle._end(false)
		same(battle.tally.cheer, 4 if close else 0)
		same(battle.nook.stardust, 38 + 4 if close else 0)


func test_cheering_has_a_limit() -> void:
	var nook := Nook.new(Catalog.balance)
	for i in 9:
		nook.lumari.append(Lumari.new(Catalog.familiar(&"twinkle"), Lumari.Rarity.LEGENDARY))
	same(nook.cheer(), 0.5)


func test_nothing_is_earned_without_playing() -> void:
	GameState.start_new_game()
	GameState.nook.stardust = 7
	GameState.hatch()
	run(GameState.battle, 600)
	SaveManager.save_game()
	SaveManager.load_game()
	same(GameState.nook.stardust, 7)


# Saving


func test_everything_comes_back_after_saving() -> void:
	GameState.start_new_game()
	var nook := GameState.nook
	nook.stardust = 432
	var one := GameState.hatch()
	one.own_name = "Zippy"
	one.level = 3
	nook.open_stones = 4
	nook.place(one, 3)
	fill_basket(nook, [2, Nook.BOSS_LUCK])
	nook.eggs[1].shimmer = Catalog.weather(&"prism_rain")
	one.shimmer = Catalog.weather(&"frostglow")
	nook.kinds.append(&"mariposa")
	nook.promised.append(&"mariposa")
	nook.skills.append(&"word_of_truth")
	GameState.battle.wave = 4
	GameState.battle.guard_mode = true
	GameState.names["stardust"] = "Sparkles"
	GameState.asked.append("stardust")
	GameState.defeated[&"pip_raptor"] = 31
	GameState.best_wave = 22
	GameState.lesson = 3
	SaveManager.save_game()
	GameState.start_new_game()
	same(SaveManager.load_game(), true)
	nook = GameState.nook
	same(nook.stardust, 432)
	same(nook.lumari.size(), 2)
	same([nook.guard_of(3).own_name, nook.guard_of(3).level, nook.guard_of(3).rarity], ["Zippy", 3, Lumari.Rarity.RARE])
	same(nook.guard_of(0).kind.id, &"twinkle")
	same(lucks(nook), [2, Nook.BOSS_LUCK] as Array[int])
	same([nook.eggs[0].shimmer, nook.eggs[1].shimmer], [null, Catalog.weather(&"prism_rain")])
	same([nook.guard_of(3).shimmer, nook.guard_of(0).shimmer], [Catalog.weather(&"frostglow"), null])
	same(nook.kinds, [&"twinkle", &"mariposa"] as Array[StringName])
	same(nook.promised, [&"mariposa"] as Array[StringName])
	same(nook.skills, [&"word_of_truth"] as Array[StringName])
	same(GameState.battle.wave, 4)
	same(GameState.battle.guard_mode, true)
	same(GameState.name_of("stardust"), "Sparkles")
	same(GameState.name_of("nook"), "Cozy Nook")
	same(GameState.asked, ["stardust"] as Array[String])
	same(GameState.found, ["twinkle:0", "twinkle:1"] as Array[String])
	same(GameState.defeated[&"pip_raptor"], 31)
	same(GameState.best_wave, 22)
	same(GameState.lesson, 3)


func test_dinosaurs_sometimes_leave_a_pebble() -> void:
	var battle := make_battle()
	battle.balance.pebble_chance = Catalog.balance.pebble_chance
	battle.pebble_random.seed = 5
	var pebbles := 0
	for i in 1000:
		battle.drops.clear()
		battle._defeat(battle.arrive(Catalog.enemy(&"pip_raptor")))
		pebbles += battle.drops.filter(func(drop: Battle.Drop) -> bool: return drop.is_pebble).size()
	same(pebbles > 160 and pebbles < 240, true)


func test_a_pebble_goes_to_the_academy_and_pays_no_stardust() -> void:
	GameState.start_new_game()
	var battle := GameState.battle
	battle.start_wave()
	battle._arrivals.clear()
	battle.weather.stop()
	battle.hero.position = Vector2(9.5, 6)
	battle._drop_pebble(Vector2(1, 1))
	var stardust := GameState.nook.stardust
	same(GameState.to_save()["academy"]["basket"], {&"dino_pebble": 1})
	same(GameState.academy.count(&"dino_pebble"), 0)
	battle.hero.position = Vector2(1, 1)
	run(battle, STEP)
	same(GameState.academy.count(&"dino_pebble"), 1)
	same([battle.tally.pebbles, battle.tally.scooped, GameState.nook.stardust], [1, 0, stardust])
	# One still on the ground when the wave ends is hers, like Stardust.
	battle._drop_pebble(Vector2(7, 1))
	battle._end(true)
	same(GameState.academy.count(&"dino_pebble"), 2)


# The Academy


func test_every_place_at_the_academy_is_complete() -> void:
	var walker := AcademyWalker.new()
	walker.position = Catalog.map.start
	same(Catalog.map.ground.size(), Catalog.map.things.size())
	for data in Catalog.buildings():
		same(data.sprite_texture != null and not data.display_name.is_empty(), true)
		same(data.sprite_texture.get_width() % data.frames, 0)
		same(walker.is_open(data.door), true)
		if data.job != BuildingData.Job.LATER:
			same(walker.can_reach(data.door), true)
			same(data.bubble != null, true)
		if data.job == BuildingData.Job.GROW:
			same(Catalog.item(data.grows) != null and SpotView.READY.has(data.grows), true)
	for item in Catalog.items():
		same(item.icon != null and item.most_wanted >= item.least_wanted, true)
	for friend in Academy.FRIENDS:
		same(OrdersPanel.FACES.has(friend), true)


func test_the_cracked_bridge_closes_the_west_bank() -> void:
	var walker := AcademyWalker.new()
	walker.position = Catalog.map.start
	for id: StringName in [&"mill", &"barn", &"owl_post", &"manor"]:
		same(walker.can_reach(Catalog.building(id).door), false)


func test_floppy_walks_around_the_hall() -> void:
	var walker := AcademyWalker.new()
	var hall := Catalog.building(&"hall").footprint
	walker.position = Vector2(50.5, 28.5)
	walker.go_to(Vector2(80.5, 20.5))
	var seconds := 0.0
	while walker.is_running() and seconds < 60:
		walker.advance(Catalog.academy.walk_speed * STEP)
		seconds += STEP
		same(Rect2(hall).has_point(walker.position), false)
	same(walker.position, Vector2(80.5, 20.5))


func test_crossing_the_academy_takes_a_quarter_of_a_minute() -> void:
	var walker := AcademyWalker.new()
	walker.position = Vector2(2.5, 52.5)
	walker.go_to(Vector2(94.5, 48.5))
	var seconds := 0.0
	while walker.is_running():
		walker.advance(Catalog.academy.walk_speed * STEP)
		seconds += STEP
	same(walker.position, Vector2(94.5, 48.5))
	same(seconds > 12 and seconds < 17, true)


func test_a_joystick_slides_along_walls() -> void:
	var walker := AcademyWalker.new()
	# Just below the Hall, pushing up into it and to the right.
	walker.position = Vector2(56.5, 26.5)
	for i in 10:
		walker.push(Vector2(0.7, -0.7), 0.2)
	same(walker.position.y >= 26 and walker.position.x > 57.5, true)
	same(walker.is_running(), true)
	walker.push(Vector2.ZERO, 0)
	same(walker.is_running(), false)


func test_standing_at_a_door_is_enough_to_use_it() -> void:
	var academy := make_academy()
	for one in academy.spots:
		same(academy.spot_at(one.data.door), one)
		same(academy.spot_at(one.data.door + Vector2(0.7, 0)), one)
	same(academy.spot_at(Vector2(48, 38)), null)


func test_moss_grows_in_half_a_minute() -> void:
	var academy := make_academy()
	var bed := academy.spot(&"moss_bed_1")
	same([academy.collect(bed), academy.plant(bed), academy.plant(bed)], [false, true, false])
	wait_for(academy, 29)
	same([bed.is_ripe(), academy.collect(bed)], [false, false])
	wait_for(academy, 1.1)
	same([bed.is_ripe(), academy.collect(bed), academy.count(&"glow_moss")], [true, true, 2])
	same([bed.is_planted, academy.plant(bed)], [false, true])


func test_the_cafe_bakes_one_after_another() -> void:
	var academy := make_academy()
	var cafe := academy.spot(&"cafe")
	var recipe := Catalog.recipe(&"moss_muffin")
	same(academy.make(cafe, recipe), false)
	academy.add(&"glow_moss", 9)
	same([academy.make(cafe, recipe), academy.make(cafe, recipe), academy.make(cafe, recipe)], [true, true, true])
	# The queue is full, and nothing is taken for a muffin that can't be made.
	same([academy.make(cafe, recipe), academy.count(&"glow_moss")], [false, 3])
	wait_for(academy, 21)
	same([cafe.ready.size(), cafe.queue.size()], [1, 2])
	wait_for(academy, 40)
	same([cafe.ready.size(), cafe.queue.size()], [3, 0])
	same([academy.collect(cafe), academy.count(&"moss_muffin"), cafe.ready.size()], [true, 3, 0])


func test_the_first_order_pays_for_the_first_dorm() -> void:
	var academy := make_academy()
	var dorm := academy.spot(&"dorm_1")
	same([academy.orders.size(), academy.orders[0].from, academy.orders[0].needs], [3, &"mushy", {&"glow_moss": 2}])
	same([academy.send(0), academy.rebuild(dorm)], [false, false])
	academy.add(&"glow_moss", 3)
	same([academy.send(0), academy.count(&"glow_moss"), academy.sent], [true, 1, 1])
	same([academy.bricks >= dorm.data.build_cost, academy.stars], [true, 1])
	same(academy.orders.size(), 3)
	same([academy.rebuild(dorm), dorm.stage, academy.rebuild(dorm)], [true, Academy.Stage.SCAFFOLD, false])
	wait_for(academy, 9)
	same(dorm.stage, Academy.Stage.SCAFFOLD)
	wait_for(academy, 1.1)
	same(dorm.stage, Academy.Stage.BUILT)


func test_what_comes_later_cannot_be_rebuilt_yet() -> void:
	var academy := make_academy()
	academy.bricks = 999
	same([academy.rebuild(academy.spot(&"mill")), academy.bricks], [false, 999])


func test_orders_ask_for_what_she_can_get() -> void:
	var academy := make_academy()
	academy.random.seed = 3
	for i in 300:
		var before := academy.orders[1]
		academy.swap(1)
		var order := academy.orders[1]
		same(order.needs != before.needs and order.from != before.from, true)
		for item in order.needs:
			var data := Catalog.item(item)
			same(data.wanted_after == 0 and order.needs[item] >= data.least_wanted and order.needs[item] <= data.most_wanted, true)
	same([academy.bricks, academy.sent], [0, 0])
	academy.sent = 10
	var asked := {}
	for i in 300:
		academy.swap(2)
		asked.merge(academy.orders[2].needs)
	same(asked.size(), Catalog.items().size())


func test_academy_timers_wait_while_the_game_is_closed() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.plant(academy.spot(&"moss_bed_1"))
	academy.add(&"glow_moss", 5)
	academy.make(academy.spot(&"cafe"), Catalog.recipe(&"moss_muffin"))
	academy.bricks = 25
	academy.stars = 4
	academy.rebuild(academy.spot(&"dorm_1"))
	wait_for(academy, 5)
	var wanted: Array = academy.orders.map(func(order: Academy.Order) -> Dictionary: return order.needs)
	GameState.names["dorm_1"] = "Acorn House"
	GameState.joystick = true
	SaveManager.save_game()
	# However long ago that was, the file says how much is left and nothing about the time.
	GameState.start_new_game()
	same(SaveManager.load_game(), true)
	academy = GameState.academy
	same(is_equal_approx(snappedf(academy.spot(&"moss_bed_1").left, 0.1), 25), true)
	same(is_equal_approx(snappedf(academy.spot(&"cafe").left, 0.1), 15), true)
	same(is_equal_approx(snappedf(academy.spot(&"dorm_1").left, 0.1), 5), true)
	same([academy.bricks, academy.stars, academy.count(&"glow_moss")], [5, 4, 3])
	same(academy.orders.map(func(order: Academy.Order) -> Dictionary: return order.needs), wanted)
	same([GameState.place_name(academy.spot(&"dorm_1").data), GameState.joystick], ["Acorn House", true])
	wait_for(academy, 26)
	same([academy.spot(&"moss_bed_1").is_ripe(), academy.spot(&"cafe").ready.size(), academy.spot(&"dorm_1").stage], [true, 1, Academy.Stage.BUILT])


## From the build with Glow Weather, before the Academy. Never change this text: it stands for saves already on iPads.
func test_a_version_4_save_keeps_everything_and_finds_a_cracked_academy() -> void:
	_write_save(
		'{"asked":["nook","stardust","stars"],"best_wave":44,"defeated":{"pip_raptor":90},"eggs":[{"luck":1,"shimmer":"starlit"}],'
		+ '"found":["twinkle:0"],"guard_mode":false,"kinds":["twinkle"],"lesson":6,"lumari":['
		+ '{"kind":"twinkle","level":3,"name":"Zippy","rarity":0,"shimmer":"starlit","stone":0}],'
		+ '"names":{"nook":"Sunny Hollow"},"open_stones":4,"promised":[],"save_version":4,"skills":["bunny_hop"],"stardust":512,"wave":7}'
	)
	same(SaveManager.load_game(), true)
	var nook := GameState.nook
	same([nook.stardust, nook.lumari[0].own_name, nook.lumari[0].level, GameState.battle.wave], [512, "Zippy", 3, 7])
	same([nook.lumari[0].shimmer, nook.eggs[0].shimmer], [Catalog.shimmer(&"starlit"), Catalog.shimmer(&"starlit")])
	var academy := GameState.academy
	same([academy.bricks, academy.basket.size(), academy.orders.size(), academy.spot(&"dorm_1").stage], [0, 0, 3, Academy.Stage.CRACKED])
	same(academy.orders[0].needs, Catalog.academy.first_needs)
	SaveManager.save_game()
	same(JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))["save_version"], 5.0)


func test_a_muddled_academy_save_is_tidied() -> void:
	var academy := make_academy()
	academy.from_save({
		"bricks": -5.0, "basket": {"who": 3.0, "glow_moss": 2.0, "star_sap": -1.0}, "orders": [7, {"from": "who", "needs": {"glow_moss": 1.0}}],
		"places": {"mill": {"stage": 2.0}, "dorm_1": {"stage": 9.0}, "moss_bed_1": {"planted": true, "left": 900.0}, "cafe": {"queue": ["who", "moss_muffin"], "left": 99.0}},
	})
	same([academy.bricks, academy.basket, academy.orders.size()], [0, {&"glow_moss": 2}, 3])
	same([academy.spot(&"mill").stage, academy.spot(&"dorm_1").stage], [Academy.Stage.CRACKED, Academy.Stage.BUILT])
	same([academy.spot(&"moss_bed_1").left, academy.spot(&"cafe").queue.size(), academy.spot(&"cafe").left], [30.0, 1, 20.0])


func test_saving_in_a_wave_keeps_stardust_on_the_ground() -> void:
	GameState.start_new_game()
	GameState.battle.start_wave()
	GameState.battle._take_off(GameState.battle.arrive(Catalog.enemy(&"stomposaur")), 500)
	SaveManager.save_game()
	SaveManager.load_game()
	same(GameState.nook.stardust, 25)
	same(GameState.battle.running, false)
	same(GameState.battle.wave, 1)
	same(GameState.defeated[&"stomposaur"], 1)


func test_progress_saves_right_away() -> void:
	_forget_saves()
	EventBus.progress_made.emit()
	same(FileAccess.file_exists(SaveManager.path), true)


## Saves on iPads sit in the folder of the game's first title, so a new title must not move them.
func test_a_new_title_keeps_the_save_folder() -> void:
	same(OS.get_user_data_dir().ends_with("/godot/app_userdata/Familiars"), true)


## The first shape a save ever had, from the lane game. Never change this text: it stands for saves already on iPads.
func test_a_version_1_save_starts_afresh_with_a_thank_you() -> void:
	_write_save('{"save_version":1,"welcomed":3,"familiars":[{"kind":"grizzla","col":4,"row":2},{"kind":"twinkle"}]}')
	same(SaveManager.load_game(), true)
	same(GameState.nook.stardust, 3)
	same(GameState.nook.lumari.size(), 1)
	same(lucks(GameState.nook), [Nook.FIRST_LUCK] as Array[int])


## From the first Floppy's Grove, before Glow Weather. Never change this text either.
func test_a_version_3_save_keeps_everything_and_has_no_shimmers() -> void:
	_write_save(
		'{"asked":["nook","stardust"],"best_wave":31,"defeated":{"pip_raptor":40},"eggs":[1,-2],"found":["twinkle:0","twinkle:1"],'
		+ '"guard_mode":false,"kinds":["twinkle","mariposa"],"lesson":6,"lumari":['
		+ '{"kind":"twinkle","level":2,"name":"","rarity":0,"stone":0},{"kind":"twinkle","level":1,"name":"Zippy","rarity":1,"stone":-1}],'
		+ '"names":{"nook":"Sunny Hollow"},"open_stones":4,"promised":[],"save_version":3,"skills":["bunny_hop"],"stardust":321,"wave":4}'
	)
	same(SaveManager.load_game(), true)
	var nook := GameState.nook
	same(lucks(nook), [1, Nook.BOSS_LUCK] as Array[int])
	same(nook.eggs.map(func(egg: Nook.Egg) -> WeatherData: return egg.shimmer), [null, null])
	same(nook.lumari.map(func(one: Lumari) -> WeatherData: return one.shimmer), [null, null])
	same([nook.stardust, nook.open_stones, nook.lumari[0].level, nook.lumari[1].own_name], [321, 4, 2, "Zippy"])
	same([GameState.battle.wave, GameState.name_of("nook"), GameState.found.size()], [4, "Sunny Hollow", 2])
	SaveManager.save_game()
	same(JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))["save_version"], 5.0)
	same(SaveManager.load_game(), true)
	same(lucks(GameState.nook), [1, Nook.BOSS_LUCK] as Array[int])


func test_what_no_longer_fits_is_left_out() -> void:
	_write_save(
		'{"save_version":3,"stardust":5,"skills":["flying"],"kinds":["who"],"defeated":{"who":3},'
		+ '"lumari":[{"kind":"who"},{"kind":"twinkle","stone":0,"level":99},{"kind":"twinkle","stone":0},{"kind":"twinkle","stone":5},7]}'
	)
	same(SaveManager.load_game(), true)
	same(GameState.nook.lumari.map(func(one: Lumari) -> int: return one.stone), [0, Lumari.RESTING, Lumari.RESTING])
	same(GameState.nook.lumari[0].level, 5)
	same(GameState.nook.skills.size() + GameState.defeated.size(), 0)


func test_an_unreadable_save_starts_a_new_game_and_is_kept() -> void:
	for text: String in ["{oops", "[]", '{"save_version":1}', '{"save_version":3}', '{"save_version":3,"lumari":[],"stardust":[]}']:
		GameState.start_new_game()
		_write_save(text)
		same(SaveManager.load_game(), false)
		same(GameState.nook.lumari.size(), 1)
		same(FileAccess.get_file_as_string(SaveManager.path + ".unreadable"), text)


func _write_save(text: String) -> void:
	FileAccess.open(SaveManager.path, FileAccess.WRITE).store_string(text)


func _forget_saves() -> void:
	for path: String in [SaveManager.path, SaveManager.path + ".unreadable"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
