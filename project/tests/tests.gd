extends Node
## Runs every function here whose name starts with "test_".
##   godot --headless --path project res://tests/tests.tscn

const STEP := 0.05
## Grass that is far from everything.
const AWAY := Vector2(9.9, 11)
const TIER_2_ITEMS: Array[StringName] = [&"moon_berry", &"moon_berry_tart", &"star_sap_tea"]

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
		# For the few that need a frame to go by.
		await call(title)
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


## A battle where nobody comes until a test sends them. Floppy waits far from the path.
func make_battle(skills: Array[StringName] = []) -> Battle:
	# Pebbles have a test of their own.
	var balance: BalanceData = Catalog.balance.duplicate()
	balance.pebble_chance = 0
	var battle := Battle.new(balance, Catalog.battle_map(&"clover_path"), skills)
	battle.random.seed = 7
	battle.hero.position = AWAY
	battle.defeated.connect(func(_d: Battle.Dinosaur) -> void: _events.append("defeated"))
	battle.reached_pylon.connect(func(_d: Battle.Dinosaur) -> void: _events.append("reached"))
	battle.out_of_puff.connect(func(_t: Tower) -> void: _events.append("puffed"))
	battle.hero_dizzy.connect(
		func(hero: Hero) -> void:
			if hero == battle.hero:
				_events.append("puffed")
	)
	battle.wave_cleared.connect(func() -> void: _events.append("cleared"))
	battle.ended.connect(func(won: bool) -> void: _events.append("won" if won else "lost"))
	return battle


## A tower that has already hatched.
func guard(battle: Battle, kind: StringName, stone := 0, glow := Lumari.Rarity.COMMON) -> Tower:
	battle._glows[stone] = glow
	return battle._make_tower(Catalog.familiar(kind), stone)


## Sends one in that stands still on the path beside a stone.
func stand(battle: Battle, kind: StringName, stone := 0) -> Battle.Dinosaur:
	var dinosaur := battle.arrive(Catalog.enemy(kind))
	dinosaur.along = battle.curve.get_closest_offset(battle.stones[stone])
	dinosaur.position = battle.curve.sample_baked(dinosaur.along)
	dinosaur.speed = 0
	return dinosaur


## A star that has just landed.
func land_star(battle: Battle, weather: StringName, tile: Vector2) -> Weather.Star:
	var star := Weather.Star.new()
	star.kind = Catalog.weather(weather)
	star.position = tile
	star.left = Catalog.balance.star_sec
	battle.weather.stars.append(star)
	return star


## An Academy where no harvest is golden. Those have tests of their own.
func make_academy() -> Academy:
	var data: AcademyData = Catalog.academy.duplicate()
	data.golden_chance = 0
	return Academy.new(data)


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
		same(data.tier_textures.size() == data.tier_prices.size() and data.friend_texture != null and data.sparkle_texture != null and not data.about.is_empty(), true)
		for picture: Texture2D in data.tier_textures + ([data.friend_texture] as Array[Texture2D]):
			same(picture.get_width() % FamiliarData.POSES, 0)
		same(data.tier_prices.size(), Catalog.balance.tier_power.size())
	same(Catalog.familiars().filter(func(one: FamiliarData) -> bool: return one.starts_open).size(), 1)
	for data in Catalog.enemies():
		same(data.sprite_texture != null and data.spacing_sec > 0, true)
		same(data.sprite_texture.get_width() % EnemyData.POSES, 0)
	for data in Catalog.skills():
		same(data.icon != null, true)
	same(Catalog.weathers().map(func(one: WeatherData) -> StringName: return one.id), [&"starfall", &"frostglow", &"prism_rain"])
	for data in Catalog.weathers():
		same(data.mote_texture != null and not data.shimmer_about.is_empty() and data.shimmer_power > 1, true)
		same(Catalog.shimmer(data.shimmer_id), data)
	same(Catalog.shimmer(&""), null)
	same(Catalog.weather(Catalog.balance.first_weather).id, &"starfall")
	var luck := Catalog.balance.glow_luck
	same(luck.x + luck.y + luck.z + luck.w, 1.0)


func test_every_map_can_be_played() -> void:
	for map in Catalog.battle_maps():
		same(map.ground != null and not map.display_name.is_empty() and map.waves.size() > 0, true)
		var battle := Battle.new(Catalog.balance, map, [])
		var stones := battle.stones
		for i in stones.size():
			var to_path := battle.curve.get_closest_point(stones[i]).distance_to(stones[i])
			same(to_path > 0.8 and to_path < 2, true)
			for j in i:
				same(stones[i].distance_to(stones[j]) > 2, true)
			# The bubble never covers a stone.
			same(Rect2(map.bubble - WaveBubble.SIZE / 2, WaveBubble.SIZE).has_point(map.stones[i]), false)
		for part in ",".join(map.waves).split(","):
			var words := part.strip_edges().split(" ")
			same(float(words[1] if words[0] == "wait" else words[0]) > 0 and (words[0] == "wait" or Catalog.enemy(words[1]) != null), true)
		# Something she can pay for right away.
		same(map.purse >= 2 * Catalog.familiar(&"twinkle").tier_prices[0], true)


# Waves


func test_a_wave_waits_until_it_is_called() -> void:
	var battle := make_battle()
	run(battle, 60)
	same([battle.wave, battle.dinosaurs.size(), battle.can_call(), battle.early_bonus()], [0, 0, true, 0])
	same(battle.next_wave(), {Catalog.enemy(&"pip_raptor"): 16, Catalog.enemy(&"stomposaur"): 2} as Dictionary[EnemyData, int])
	same(battle.call_wave(), true)
	same([battle.wave, battle.can_call(), battle.call_wave()], [1, false, false])
	run(battle, 1)
	same(battle.dinosaurs.size(), 2)


func test_calling_early_pays_less_and_less() -> void:
	var battle := make_battle()
	battle.call_wave()
	battle._arrivals.clear()
	stand(battle, &"stomposaur")
	same([battle.can_call(), battle.early_bonus()], [true, 30])
	run(battle, 5)
	same(battle.early_bonus(), 20)
	var before := battle.stardust
	battle.call_wave()
	same(battle.stardust, before + 20)
	battle._arrivals.clear()
	run(battle, 16)
	same(battle.early_bonus(), 0)


func test_lasting_every_wave_wins() -> void:
	var battle := make_battle()
	for i in battle.map.waves.size():
		same(battle.is_over, false)
		battle.call_wave()
		battle._arrivals.clear()
		battle.arrive(Catalog.enemy(&"pip_raptor"))
		battle._defeat(battle.dinosaurs[0])
		run(battle, 3)
	same(_events.filter(func(event: String) -> bool: return event != "defeated"), ["cleared", "cleared", "cleared", "cleared", "won"])
	same([battle.has_won, battle.stars(), battle.stardust, battle.can_call()], [true, 3, 0, false])


func test_a_dinosaur_that_gets_through_dims_the_pylon() -> void:
	var battle := make_battle()
	battle.arrive(Catalog.enemy(&"stomposaur")).along = 99
	battle.step(STEP)
	same([battle.lights, _events], [18, ["reached", "cleared"] as Array[String]])


func test_lights_left_are_stars() -> void:
	var battle := make_battle()
	for want: Array in [[20, 3], [17, 3], [16, 2], [10, 2], [9, 1], [1, 1]]:
		battle.lights = want[0]
		same(battle.stars(), want[1])
	battle.lights = 20
	battle.retried = true
	same(battle.stars(), 1)


func test_trying_again_goes_back_to_when_the_wave_began() -> void:
	var battle := make_battle()
	battle.build(Catalog.familiar(&"twinkle"), 0)
	battle.wave = 2
	battle.lights = 3
	var glow := battle.towers[0].glow
	battle.call_wave()
	battle.grow(battle.towers[0])
	battle.build(Catalog.familiar(&"twinkle"), 1)
	battle.lights = 0
	battle.step(STEP)
	same(_events, ["lost"] as Array[String])
	same([battle.is_over, battle.can_call(), battle.build(Catalog.familiar(&"twinkle"), 3)], [true, false, false])
	battle.retry()
	same([battle.wave, battle.lights, battle.stardust, battle.towers.size()], [2, 10, 140 + 60, 1])
	same([battle.towers[0].tier, battle.towers[0].glow, battle.is_over, battle.stars()], [1, glow, false, 1])
	# And a little more the next time.
	battle.call_wave()
	same(battle.wave, 3)
	battle._end(false)
	battle.retry()
	same([battle.wave, battle.stardust], [2, 260])


# Fighting


func test_a_tower_takes_blight_off_what_is_near_its_stone() -> void:
	var battle := make_battle()
	guard(battle, &"twinkle")
	var near := stand(battle, &"thornback", 0)
	var far := stand(battle, &"thornback", 5)
	run(battle, 2.9)
	same([near.blight, far.blight], [870.0, 900.0])


func test_tier_glow_and_shimmer_make_it_stronger() -> void:
	var tower := guard(make_battle(), &"twinkle", 0, Lumari.Rarity.LEGENDARY)
	same(tower.power(), 11.5)
	tower.tier = 3
	same(tower.power(), 34.5)
	tower.shimmer = Catalog.weather(&"starfall")
	same(tower.power(), 37.95)


func test_prism_splits_and_goes_through_shells() -> void:
	var battle := make_battle()
	guard(battle, &"mariposa")
	var one := stand(battle, &"shellback")
	run(battle, 0.5)
	same(one.blight, 284.0)
	var other := stand(battle, &"shellback")
	run(battle, 1)
	same([one.blight, other.blight], [276.0, 292.0])


func test_a_hard_shell_halves_what_others_do() -> void:
	var battle := make_battle()
	guard(battle, &"twinkle")
	var one := stand(battle, &"shellback")
	run(battle, 0.5)
	same(one.blight, 295.0)


func test_sunbeam_touches_everyone_in_the_burst() -> void:
	var battle := make_battle()
	guard(battle, &"unicorn")
	var crowd: Array[Battle.Dinosaur] = []
	for i in 5:
		crowd.append(stand(battle, &"stomposaur"))
	run(battle, 0.5)
	same(crowd.all(func(one: Battle.Dinosaur) -> bool: return one.blight == 90), true)


func test_frost_slows_and_holds_two() -> void:
	var battle := make_battle()
	var tower := guard(battle, &"grizzla")
	var crowd: Array[Battle.Dinosaur] = []
	for i in 3:
		crowd.append(stand(battle, &"thornback"))
	run(battle, 0.5)
	same(crowd.filter(func(one: Battle.Dinosaur) -> bool: return one.is_held).size(), 2)
	same(crowd[0].slow_percent, 0.4)
	battle.send_home(tower)
	same(crowd.any(func(one: Battle.Dinosaur) -> bool: return one.is_held), false)


func test_only_some_reach_the_dragon_in_the_air() -> void:
	for kind: StringName in [&"twinkle", &"mariposa", &"grizzla", &"unicorn"]:
		var battle := make_battle()
		guard(battle, kind)
		var ember := stand(battle, &"ember")
		run(battle, 3)
		same(ember.blight < 4300, Catalog.familiar(kind).reaches_flyers)
		same(ember.is_held, false)


func test_floppy_fights_what_is_near_her() -> void:
	for twins: bool in [false, true]:
		var battle := make_battle()
		if twins:
			battle.skills.append(&"twinkle_twins")
		var near := stand(battle, &"thornback")
		battle.hero.position = near.position
		run(battle, 0.6)
		same(near.blight, 884.0 if twins else 892.0)


func test_floppy_holds_one_until_she_is_out_of_puff() -> void:
	var battle := make_battle()
	var one := stand(battle, &"stomposaur")
	one.speed = 0.9
	one.blight = 9999
	var along := one.along
	battle.hero.position = one.position
	run(battle, 8)
	same([one.is_held, is_equal_approx(one.along, along)], [true, true])
	run(battle, 0.6)
	same([_events, battle.hero.is_dizzy(), one.is_held], [["puffed"] as Array[String], true, false])
	run(battle, 3)
	same(one.along > along + 2, true)
	battle.hero.go_to(AWAY)
	same(battle.hero.is_running(), false)
	run(battle, 2)
	same([battle.hero.is_dizzy(), battle.hero.grip.puff], [false, 100.0])


func test_floppy_lets_go_when_she_walks_away() -> void:
	var battle := make_battle()
	var one := stand(battle, &"stomposaur")
	battle.hero.position = one.position
	run(battle, 1)
	same(one.is_held, true)
	battle.hero.go_to(battle.stones[1] + Vector2(0, 1))
	run(battle, 0.2)
	same(one.is_held, false)


func test_the_word_pushes_back_and_wakes_everyone() -> void:
	var battle := make_battle([&"word_of_truth"] as Array[StringName])
	var tower := guard(battle, &"twinkle", 4)
	tower.asleep_left = 4
	same(battle.can_speak_word(), false)
	var one := stand(battle, &"thornback")
	var along := one.along
	battle.hero.position = one.position
	same([battle.speak_word(), battle.speak_word()], [true, false])
	same([one.blight, one.along, tower.asleep_left], [820.0, along - 1.5, 0.0])
	run(battle, 20.1)
	same(battle.can_speak_word(), true)


func test_the_dragon_puts_a_tower_to_sleep() -> void:
	var battle := make_battle()
	var tower := guard(battle, &"twinkle", 0)
	guard(battle, &"twinkle", 5)
	stand(battle, &"ember")
	run(battle, 8.05)
	same([tower.asleep_left > 3.8, battle.towers[1].asleep_left, tower.can_fight()], [true, 0.0, false])
	run(battle, 4)
	same(tower.can_fight(), true)


# Towers


func test_hatching_growing_and_going_home_cost_what_they_say() -> void:
	var battle := make_battle()
	battle.stardust = 60 + 90 + 140
	var star := Catalog.familiar(&"twinkle")
	same([battle.build(star, 0), battle.build(star, 0), battle.stardust], [true, false, 230])
	var tower := battle.tower_at(0)
	stand(battle, &"thornback")
	run(battle, 1.3)
	same([tower.can_fight(), battle.dinosaurs[0].blight], [false, 900.0])
	run(battle, 0.6)
	same(battle.dinosaurs[0].blight < 900, true)
	same([battle.grow(tower), battle.grow(tower), battle.grow(tower)], [true, true, false])
	same([tower.tier, tower.grow_price(), battle.stardust, tower.refund()], [3, 0, 0, 203])
	battle.send_home(tower)
	same([battle.stardust, battle.tower_at(0)], [203, null])


func test_glows_come_as_often_as_promised_and_never_leave_her_with_none() -> void:
	var counts := [0, 0, 0, 0]
	var battle := make_battle()
	for i in 4000:
		battle._glows.fill(-1)
		counts[battle._roll_glow()] += 1
	for glow in 4:
		same(absf(counts[glow] / 4000.0 - Catalog.balance.glow_luck[glow]) < 0.03, true)
	for i in 200:
		battle._glows.fill(-1)
		battle._glows[0] = Lumari.Rarity.COMMON
		battle._glows[3] = Lumari.Rarity.COMMON
		same(battle._roll_glow() > Lumari.Rarity.COMMON, true)


func test_a_stone_keeps_its_glow_all_battle() -> void:
	var battle := make_battle()
	battle.stardust = 9999
	battle.build(Catalog.familiar(&"twinkle"), 2)
	var glow := battle.tower_at(2).glow
	for i in 20:
		battle.send_home(battle.tower_at(2))
		battle.build(Catalog.familiar(&"mariposa"), 2)
		same(battle.tower_at(2).glow, glow)


# Floppy on the move


func test_floppy_walks_around_a_stone() -> void:
	var battle := make_battle()
	var hero := battle.hero
	var stone := battle.stones[4]
	hero.position = stone + Vector2(-1.5, 0)
	hero.go_to(stone + Vector2(1.5, 0))
	var goal := hero.goal()
	var closest := INF
	while hero.is_running():
		battle.step(STEP)
		closest = minf(closest, hero.position.distance_to(stone))
	same(hero.position.distance_to(goal) < 0.1 and goal.distance_to(stone) > 1, true)
	same(closest > 0.35, true)


func test_bunny_hop_is_faster() -> void:
	var seconds: Array[float] = [0, 0]
	for i in 2:
		var battle := make_battle()
		if i:
			battle.skills.append(&"bunny_hop")
		battle.hero.go_to(battle.curve.sample_baked(1))
		while battle.hero.is_running():
			battle.step(0.01)
			seconds[i] += 0.01
	same(absf(seconds[0] / seconds[1] - Catalog.balance.hop_speed) < 0.05, true)


# Glow Weather


func test_weather_keeps_to_its_waves() -> void:
	var weather := make_battle().weather
	weather.plan(1, false)
	same(weather.coming(), null)
	weather.plan(2, false)
	same(weather.coming().id, &"starfall")
	weather.plan(5, true)
	same(weather.coming(), null)
	var came := {}
	for i in 1000:
		weather.plan(4, false)
		came[weather.coming()] = came.get(weather.coming(), 0) + 1
	same(absf(came[null] / 1000.0 - 0.5) < 0.05, true)
	same(came.size(), 4)


func test_weather_drops_four_stars_out_of_reach_beside_stones() -> void:
	for i in 20:
		var battle := make_battle()
		battle.random.seed = i
		var landed: Array[Vector2] = []
		battle.weather.star_fell.connect(func(star: Weather.Star) -> void: landed.append(star.position))
		stand(battle, &"thornback")
		battle.weather.start(Catalog.weather(&"starfall"))
		run(battle, 21)
		same([landed.size(), battle.stars_seen, battle.weather.kind], [4, 4, null])
		for place in landed:
			same(place.distance_to(battle.hero.position) > Catalog.balance.collect_reach, true)
			same(battle.curve.get_closest_point(place).distance_to(place) > 0.8, true)


func test_every_place_a_star_lands_can_be_walked_to() -> void:
	for map in Catalog.battle_maps():
		var battle := Battle.new(Catalog.balance, map, [])
		var places := battle.weather._landing_places(Vector2(-9, -9))
		same(places.size() >= Catalog.balance.stars_per_weather, true)
		for place in places:
			battle.hero.go_to(place)
			same(battle.hero.goal().distance_to(place) < Catalog.balance.collect_reach, true)


func test_a_star_can_only_be_caught_between_landing_and_fading() -> void:
	var battle := make_battle()
	var star := land_star(battle, &"starfall", battle.hero.position)
	star.fall_left = 1
	run(battle, 0.9)
	same(battle.stars_caught, 0)
	run(battle, 0.3)
	same([battle.stars_caught, battle.weather.stars.size()], [1, 0])
	land_star(battle, &"starfall", battle.stones[5])
	run(battle, 7.1)
	same([battle.stars_caught, battle.weather.stars.size()], [1, 0])


func test_a_star_goes_to_the_nearest_tower_without_a_shimmer() -> void:
	var battle := make_battle()
	var near := guard(battle, &"twinkle", 3)
	var far := guard(battle, &"twinkle", 5)
	var at := battle.stones[3] + Vector2(0, 1)
	battle.hero.position = at
	var before := battle.stardust
	for want: Array in [[&"starlit", null, 0], [&"starlit", &"frostlit", 0], [&"starlit", &"frostlit", 20]]:
		land_star(battle, &"starfall" if want[1] == null else &"frostglow", at)
		battle.step(STEP)
		same(near.shimmer.shimmer_id, want[0])
		same(far.shimmer.shimmer_id if far.shimmer else null, want[1])
		same(battle.stardust, before + want[2])


func test_frostlit_sparkles_slow_a_little() -> void:
	var battle := make_battle()
	guard(battle, &"twinkle", 0).shimmer = Catalog.weather(&"frostglow")
	var slowed := stand(battle, &"thornback")
	run(battle, 0.5)
	same(slowed.slow_percent, 0.25)
	battle._slow(slowed, 0.4, 5)
	run(battle, 1)
	# A Frost Lumari's own frost is stronger, and this one doesn't undo it.
	same(slowed.slow_percent, 0.4)


func test_the_end_clears_the_sky() -> void:
	var battle := make_battle()
	battle.weather.start(Catalog.weather(&"starfall"))
	battle.step(STEP)
	same(battle.weather.stars.size(), 1)
	battle._end(false)
	same([battle.weather.kind, battle.weather.stars.size()], [null, 0])


func test_weather_called_from_the_test_panel_comes_early() -> void:
	var battle := make_battle()
	battle.weather.call_for_next_wave(Catalog.weather(&"prism_rain"))
	battle.call_wave()
	run(battle, 2.1)
	same(battle.weather.kind.id, &"prism_rain")


func test_the_book_files_glows_and_shimmers() -> void:
	GameState.start_new_game()
	var battle := GameState.battle
	battle._glows[0] = Lumari.Rarity.EPIC
	battle.build(Catalog.familiar(&"twinkle"), 0)
	land_star(battle, &"starfall", battle.hero.position)
	battle.step(STEP)
	same(GameState.found, ["twinkle:2", "twinkle:starlit"] as Array[String])


# Stardust


func test_floppy_scoops_half_as_much_again() -> void:
	for close: bool in [true, false]:
		var battle := make_battle()
		var before := battle.stardust
		var one := stand(battle, &"stomposaur")
		if close:
			battle.hero.position = one.position
		battle._take_off(one, 500)
		run(battle, 2.4)
		same(battle.stardust, before + (12 if close else 0))
		run(battle, 0.2)
		same([battle.stardust, battle.scooped], [before + (12 if close else 8), 12 if close else 0])
		same(battle.is_calm(), true)


func test_a_big_one_drops_all_it_should() -> void:
	var battle := make_battle()
	var before := battle.stardust
	battle._take_off(stand(battle, &"thornback"), 5000)
	same(battle.drops.size(), 4)
	run(battle, 3)
	same(battle.stardust, before + 60)


func test_nothing_is_earned_without_playing() -> void:
	GameState.start_new_game()
	run(GameState.battle, 600)
	SaveManager.save_game()
	SaveManager.load_game()
	same([GameState.battle.stardust, GameState.academy.bricks], [200, 0])


func test_stars_pay_bricks_once() -> void:
	GameState.start_new_game()
	for want: Array in [[12, 20], [20, 10], [20, 5], [3, 5]]:
		GameState.start_battle(Catalog.battle_map(&"clover_path"))
		GameState.battle.lights = want[0]
		var before := GameState.academy.bricks
		GameState.battle._end(true)
		same([GameState.academy.bricks - before, GameState.won_bricks], [want[1], want[1]])
	same(GameState.map_stars, {&"clover_path": 3} as Dictionary[StringName, int])
	GameState.start_battle(Catalog.battle_map(&"clover_path"))
	var bricks := GameState.academy.bricks
	GameState.battle._end(false)
	same(GameState.academy.bricks, bricks)


func test_dinosaurs_sometimes_leave_a_pebble() -> void:
	var battle := make_battle()
	battle.balance.pebble_chance = Catalog.balance.pebble_chance
	battle.pebble_random.seed = 5
	var pebbles := 0
	for i in 1000:
		battle.drops.clear()
		battle._defeat(battle.arrive(Catalog.enemy(&"pip_raptor")))
		pebbles += battle.drops.filter(func(drop: Battle.Drop) -> bool: return drop.is_pebble).size()
	same(pebbles > 70 and pebbles < 130, true)


func test_a_pebble_goes_to_the_academy_and_pays_no_stardust() -> void:
	GameState.start_new_game()
	var battle := GameState.battle
	battle.hero.position = AWAY
	battle._drop_pebble(battle.stones[5])
	same(GameState.to_save()["academy"]["basket"], {&"dino_pebble": 1})
	same(GameState.academy.count(&"dino_pebble"), 0)
	battle.hero.position = battle.stones[5]
	run(battle, STEP)
	same([GameState.academy.count(&"dino_pebble"), battle.stardust, battle.scooped], [1, 200, 0])
	# One still on the ground when the Ward Pylon goes dark is hers too.
	battle._drop_pebble(battle.stones[0])
	battle._end(false)
	same(GameState.academy.count(&"dino_pebble"), 2)


# The Academy


func test_every_place_at_the_academy_is_complete() -> void:
	var walker := make_academy().make_walker()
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
	for friend in Academy.FRIENDS + Academy.FAMILIES:
		same(OrdersPanel.FACES.has(friend), true)


func test_only_the_academy_has_a_calm_ground() -> void:
	var academy := GroundView.make(Catalog.map)
	var woods := GroundView.make(Catalog.expeditions()[0].ground(), 2.0, true)
	for view: GroundView in [academy, woods]:
		add_child(view)
	var calm: ShaderMaterial = academy.material
	var inked: ShaderMaterial = woods.material
	same(calm.get_shader_parameter(&"ink"), 0.0)
	same(inked.get_shader_parameter(&"ink"), 1.0)
	for texture: StringName in [&"grass", &"path", &"cobbles", &"water", &"bank"]:
		same((calm.get_shader_parameter(texture) as Texture2D).resource_path.get_file().begins_with("wash-"), true)
		same((inked.get_shader_parameter(texture) as Texture2D).resource_path.get_file().begins_with("wash-"), false)
	academy.free()
	woods.free()


## Calm is quiet colours and soft lines, never flat: dirt keeps its grit and paving its stones.
func test_the_academys_dirt_and_stone_have_texture() -> void:
	for ground: Array in [["wash-path", 10.0, Vector3(202.8, 179.0, 146.3)], ["wash-stone", 18.0, Vector3(171.6, 159.3, 142.9)]]:
		var picture := Image.load_from_file(ProjectSettings.globalize_path("res://assets/painted/ground/%s.webp" % ground[0]))
		var count := 0
		var sum := Vector3.ZERO
		var squares := 0.0
		for y in range(0, picture.get_height(), 5):
			for x in range(0, picture.get_width(), 5):
				var color := picture.get_pixel(x, y)
				var here := Vector3(color.r, color.g, color.b) * 255.0
				sum += here
				squares += pow((here.x + here.y + here.z) / 3.0, 2)
				count += 1
		var average: Vector3 = sum / count
		var light := (average.x + average.y + average.z) / 3.0
		var spread := sqrt(squares / count - light * light)
		same([ground[0], spread >= ground[1]], [ground[0], true])
		# As light and as colourful as when it was a flat wash, so everyone still stands out.
		var off: Vector3 = (average / ground[2] - Vector3.ONE).abs()
		same([ground[0], maxf(off.x, maxf(off.y, off.z)) <= 0.03], [ground[0], true])


func test_a_bridge_reaches_the_road_at_both_ends() -> void:
	# The road runs on under it, and its deck covers more than the tiles of the river.
	same([GroundView.LOW[0].contains("="), GroundView.LOW[1].contains("=")], [true, true])
	var deck := Image.load_from_file(ProjectSettings.globalize_path("res://assets/painted/academy/bridge-across.webp"))
	same(deck.get_width() + Scenery.BRIDGE_STEP.x >= MapData.BRIDGE_DECK.x * 64 + 20, true)
	same(Scenery.BRIDGE_STEP.x <= -20, true)
	for x: int in [1, deck.get_width() - 2]:
		same(deck.get_pixel(x, 94 + 64).a > 0.9, true)


## Two small regions far apart, in letters. Buildings stay out of it.
func _two_regions() -> MapData:
	var map := MapData.new()
	for at: Vector2i in [Vector2i(0, 60), Vector2i(150, 60)]:
		var region := RegionData.new()
		region.id = &"west" if at.x == 0 else &"east"
		region.at = at
		region.size = Vector2i(4, 2)
		region.ground = PackedStringArray([".:.:", "...."])
		region.things = PackedStringArray(["F...", "f..."]) if at.x == 0 else PackedStringArray(["n...", "...."])
		map.regions.append(region)
	return map


func test_regions_stand_side_by_side_in_one_world() -> void:
	var map := _two_regions()
	same(map.size(), Vector2i(154, 62))
	same([map.ground[60].left(5), map.ground[60].right(5), map.ground[0][0]], [".:.:^", "^.:.:", "^"])
	same([map.things[60][0], map.things[61][0], map.things[60][150], map.things[60][80]], ["F", "f", "n", "."])
	same([map.region_at(Vector2(3.9, 61.5)), map.region_at(Vector2(4.1, 61)), map.region_at(Vector2(150, 60))], [map.regions[0], null, map.regions[1]])
	same([map.regions[0].distance_to(Vector2(2, 61)), map.regions[0].distance_to(Vector2(14, 61))], [0.0, 10.0])
	# Nobody walks where nothing is drawn yet.
	same(Rect2i(80, 60, 1, 1) in map.solid(), true)


func test_a_region_far_away_lets_go_of_its_pictures() -> void:
	var map := _two_regions()
	var loader := RegionLoader.new(map)
	var told: Array[String] = []
	loader.came.connect(func(region: RegionData) -> void: told.append("+" + region.id))
	loader.went.connect(func(region: RegionData) -> void: told.append("-" + region.id))
	var fountain := Scenery.ACADEMY + "fountain.webp"
	same(ResourceLoader.has_cached(fountain), false)
	loader.look(Vector2(2, 61), true)
	same([told, ResourceLoader.has_cached(fountain)], [["+west"] as Array[String], true])
	# Between coming and going nothing changes.
	loader.look(Vector2(4 + RegionLoader.COMES + 5, 61))
	same(told.size(), 1)
	# One picture a frame: the east has three banners.
	var by_the_east := Vector2(150 - RegionLoader.COMES + 1, 61)
	loader.look(by_the_east)
	same([told, ResourceLoader.has_cached(fountain), loader.has(map.regions[1])], [["+west", "-west"] as Array[String], false, false])
	loader.look(by_the_east)
	loader.look(by_the_east)
	same([told.back(), loader.has(map.regions[1])], ["+east", true])
	# Turning round before it was all there says nothing, because nobody ever showed it.
	var early := RegionLoader.new(map)
	early.look(by_the_east)
	early.went.connect(func(_region: RegionData) -> void: told.append("wrong"))
	early.look(Vector2(75, 0))
	same(told.back(), "+east")


func test_a_region_can_go_and_come_back_whole() -> void:
	GameState.start_new_game()
	GameState.asked.append("academy")
	GameState.rescued.append(&"badgers")
	var academy := GameState.academy
	academy.spot(&"dorm_1").stage = Academy.Stage.BUILT
	var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
	add_child(world)
	var region := Catalog.map.regions[0]
	var count := func() -> Array[int]: return [world._things.get_child_count(), world._flat.get_child_count(), world._effects.get_child_count(), world._views.size()]
	var before: Array[int] = count.call()
	same(before[3], academy.spots.size())
	# Only what is near the screen is drawn, and that is never everything.
	var drawn: int = world._shown[region].still.filter(func(one: CanvasItem) -> bool: return one.visible).size()
	same(drawn > 20 and drawn < world._shown[region].still.size(), true)
	var gone: Array[Node] = world._shown[region].nodes.duplicate()
	world._hide_region(region)
	same(gone.all(func(node: Node) -> bool: return node.is_queued_for_deletion()), true)
	for node in gone:
		node.free()
	same(world._views.size(), 0)
	# Something that ripens or is finished far away is no trouble.
	academy.ripened.emit(academy.spot(&"moss_bed_1"))
	academy.built.emit(academy.spot(&"dorm_1"))
	world._show_region(region)
	same(count.call(), before)
	world.free()
	GameState.start_new_game()


func test_every_place_and_picture_belongs_to_a_region() -> void:
	var loader := RegionLoader.new(Catalog.map)
	for data in Catalog.buildings():
		var region := Catalog.map.region_at(data.foot)
		same(region != null and data.picture in loader.pictures(region), true)
	for region in Catalog.map.regions:
		if region.is_closed():
			continue
		same([region.ground.size(), region.things.size()], [region.size.y, region.size.y])
		for y in region.size.y:
			same([region.ground[y].length(), region.things[y].length()], [region.size.x, region.size.x])
		for picture in loader.pictures(region):
			same(ResourceLoader.exists(picture), true)


func test_a_closed_region_is_only_mist() -> void:
	var map := Catalog.map
	same([map.size(), map.closed_regions().size()], [Vector2i(96, 96), 2])
	var loader := RegionLoader.new(map)
	loader.look(Vector2(90, 32.5), true)
	same(map.closed_regions().any(loader.has), false)
	var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
	add_child(world)
	same(world._world.get_children().filter(func(one: Node) -> bool: return one is MistView).size(), 2)
	same(world._camera.bounds.size, (Vector2(96, 96) + Vector2.ONE * AcademyWorld.PEEK) * AcademyWorld.TILE)
	world.free()


func test_the_academy_has_wide_roads_and_plenty_of_free_ground() -> void:
	var map := Catalog.map
	for y in range(35, 62):
		same([map.ground[y].substr(30, 5).replace("=", ":"), map.ground[y].substr(62, 5)], [":::::", ":::::"])
	for y: int in [30, 31, 32, 33, 34, 62, 63, 64, 65, 66]:
		same(map.ground[y].substr(2, 90).replace("=", ":"), ":".repeat(90))
	var taken := map.solid()
	for data in Catalog.buildings():
		taken.append(data.footprint)
	var free := 0
	for y in 96:
		for x in 96:
			if map.ground[y][x] == "." and not taken.any(func(patch: Rect2i) -> bool: return patch.has_point(Vector2i(x, y))):
				free += 1
	print("      %d%% of the Academy is empty grass" % roundi(free * 100.0 / (96 * 96)))
	same(free * 3 > 96 * 96, true)


func test_small_things_stay_off_the_roads_and_give_way_to_buildings() -> void:
	for region in Catalog.map.regions:
		if region.details.is_empty():
			continue
		same(region.details.size(), region.size.y)
		for row in region.details:
			same([row.length(), row.lstrip("." + DetailsView.LETTERS)], [region.size.x, ""])
		var spots := DetailsView.spots(region)
		same(spots.is_empty(), false)
		for spot in spots:
			var letter := region.details[spot.y - region.at.y][spot.x - region.at.x]
			same([spot, Catalog.map.ground[spot.y][spot.x]], [spot, "~" if letter in DetailsView.IN_WATER else "."])
			for building in Catalog.buildings():
				same([spot, building.id, building.footprint.has_point(spot)], [spot, building.id, false])
		# Only the letters of the ground and the things on it are walls.
		var before := Catalog.map.solid()
		var details := region.details
		region.details = PackedStringArray()
		same(Catalog.map.solid(), before)
		region.details = details


func test_strewn_blades_and_pebbles_stay_at_the_edge_of_a_path() -> void:
	for region in Catalog.map.regions:
		if not region.strewn.has_area():
			continue
		var strewn := DetailsView.make(region)
		var pieces := strewn._strewn()
		same(pieces.is_empty(), false)
		for piece in pieces:
			var tile := piece.foot / AcademyWorld.TILE
			var near := Rect2(tile - Vector2.ONE * 0.6, Vector2.ONE * 1.2)
			var is_at_edge := false
			for corner: Vector2 in [near.position, near.end, Vector2(near.end.x, near.position.y), Vector2(near.position.x, near.end.y), Vector2(tile.x, near.position.y), Vector2(tile.x, near.end.y), Vector2(near.position.x, tile.y), Vector2(near.end.x, tile.y)]:
				var there := Vector2i(corner.floor())
				if Rect2i(Vector2i.ZERO, Catalog.map.size()).has_point(there):
					is_at_edge = is_at_edge or Catalog.map.ground[there.y][there.x] == ":"
			same([tile, is_at_edge], [tile, true])
		strewn.free()


func test_every_screen_has_something_small_to_find() -> void:
	# What an iPad shows of the Academy, less a tile at each edge.
	var screen := Vector2i((Vector2(1180, 820) / 0.38 / AcademyWorld.TILE).floor()) - Vector2i.ONE * 2
	for region in Catalog.map.regions:
		var finds: Array[Vector2i] = []
		for spot in DetailsView.spots(region):
			if region.details[spot.y - region.at.y][spot.x - region.at.x] in DetailsView.FINDS:
				finds.append(spot)
		if finds.is_empty():
			continue
		var bare := 0
		for y in region.size.y - screen.y:
			for x in region.size.x - screen.x:
				var seen := Rect2i(region.at + Vector2i(x, y), screen)
				if not finds.any(func(spot: Vector2i) -> bool: return seen.has_point(spot)):
					bare += 1
		same([region.id, bare], [region.id, 0])


## When this fails, run tools/measure_feet.gd.
func test_everything_stands_on_its_painted_foot() -> void:
	var pictures := Feet.standing()
	same((load(Feet.DATA) as FeetData).feet.size(), pictures.size())
	for picture in pictures:
		var texture: Texture2D = load(picture)
		same([picture, Feet.of(texture)], [picture, Feet.measure(texture, pictures[picture])])
	var edges := (load(Feet.DATA) as FeetData).edges
	same(edges.size(), Feet.grounded().size())
	for picture in Feet.grounded():
		same([picture, edges[picture] == Feet.measure_edge(load(picture), pictures[picture])], [picture, true])
	for y in Catalog.map.things.size():
		for x in Catalog.map.things[y].length():
			var letter := Catalog.map.things[y][x]
			if letter in Scenery.FLAT or letter in Scenery.JOINED or letter == ".":
				continue
			var thing := Scenery.make(Catalog.map, x, y)
			same([letter, thing.position.y], [letter, (y + 1) * AcademyWorld.TILE])
			var painted_to := (thing.offset.y + thing.texture.get_height() / 2.0 - Feet.of(thing.texture).z) * thing.scale.y
			same([letter, absf(painted_to) < 0.01], [letter, true])
			thing.free()


func test_buildings_stand_in_the_ground() -> void:
	for building in Catalog.buildings():
		if building.picture not in Feet.grounded():
			continue
		var half := Art.size(building.sprite_texture, building.frames).x / 2
		for frame in building.frames:
			var lines := Feet.edge(building.sprite_texture, building.frames, frame)
			same([building.id, lines.is_empty()], [building.id, false])
			for line in lines:
				for point in line:
					# On its own painted edge: never beside the building, and never below it.
					same([building.id, absf(point.x) <= half and point.y <= 1 and point.y >= -Feet.HANGS], [building.id, true])
			for root in Tufts.along(building, frame):
				same([building.id, absf(building.foot.x + root.x / AcademyWorld.TILE - building.door.x) >= building.doorstep / 2], [building.id, true])


func test_only_soft_plants_lean() -> void:
	# Stumps, stones, mushrooms, bushes, tools, leaves, stepping stones and what floats.
	for letter in "urocb" + "mkaep" + "1234" + "yniq":
		same([letter, DetailsView._tall(DetailsView.LETTERS.find(letter))], [letter, 0.0])
	same([DetailsView._tall(DetailsView.PEBBLE), DetailsView._tall(DetailsView.STROKES)], [0.0, 0.0])
	var picture := (load(DetailsView.PICTURE) as Texture2D).get_size()
	var rows := ceilf(DetailsView.FRAMES / float(DetailsView.COLUMNS))
	same((DetailsView.SWAY as Shader).code.contains("ROWS = %.1f;" % rows), true)
	for frame in DetailsView.FRAMES:
		var tall := DetailsView._tall(frame)
		if not tall:
			continue
		var color := DetailsView.leaning(frame, tall, 1, Vector2(100, 200))
		# The tip goes as far as it should, however tall the plant is, and nothing else is ever this red.
		same([frame, is_equal_approx((color.r - 2) * tall / (picture.y / rows), DetailsView.TIP)], [frame, true])
		same([frame, color.b], [frame, float(frame / DetailsView.COLUMNS)])
	# With Calm on the wind lies down.
	GameState.calm = true
	same(DetailsView.wind().get_shader_parameter(&"breeze"), 0.0)
	GameState.calm = false
	same(DetailsView.wind().get_shader_parameter(&"breeze"), 1.0)


func test_every_lamp_glows_and_windows_light_up_once_mended() -> void:
	var lamps := 0
	for y in Catalog.map.things.size():
		for x in Catalog.map.things[y].length():
			if Catalog.map.things[y][x] != Scenery.LAMP:
				continue
			lamps += 1
			var lamp := Scenery.make(Catalog.map, x, y)
			same([x, y, lamp.find_children("*", "WarmLight", true, false).size()], [x, y, 1])
			lamp.free()
	same(lamps > 0, true)
	var with_lights: Array[String] = []
	for building in Catalog.buildings():
		if building.lights:
			with_lights.append(building.id)
			var frame := Rect2(Vector2.ZERO, building.sprite_texture.get_size() / Vector2(building.frames, 1))
			for light in building.lights:
				same([building.id, frame.has_point(light.get_center())], [building.id, true])
	with_lights.sort()
	same(with_lights, ["cafe", "cottage", "dorm_1", "dorm_2", "hall", "library", "observatory"] as Array[String])
	var academy := make_academy()
	for id in with_lights:
		var spot := academy.spot(id)
		var view := SpotView.make(spot)
		add_child(view)
		same([id, view._light.lit], [id, 1.0 if spot.data.starts_built else 0.0])
		if not spot.data.starts_built:
			spot.stage = Academy.Stage.SCAFFOLD
			view._process(1)
			same([id, view._light.lit], [id, 0.0])
			spot.stage = Academy.Stage.BUILT
			view._process(SpotView.LIGHT_SEC)
			same([id, view._light.lit], [id, 1.0])
			view._light._process(0)
			same([id, view._light.visible], [id, true])
		view.bubble.free()
		view.free()


func test_a_shadow_never_falls_over_anyone() -> void:
	var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
	add_child(world)
	same(world._things.y_sort_enabled, true)
	same(world._flat.get_index() < world._things.get_index(), true)
	same(world._flat.get_children().any(func(node: Node) -> bool: return node is ShadowsView and not node._feet.is_empty()), true)
	same(world._things.find_children("*", "ShadowsView", true, false).size(), 0)
	# Nor does light: it lies on the ground, or hangs from what it shines from.
	for light: WarmLight in world.find_children("*", "WarmLight", true, false):
		same(light.get_parent() == world._flat or light.get_parent() is Sprite2D, true)
	same(world._floppy.shadow is ContactShadow and world._floppy.shadow.show_behind_parent, true)
	world.free()


func test_every_door_faces_south() -> void:
	for data in Catalog.buildings():
		if data.footprint.has_area() and data.id not in [&"east_gate", &"south_gate"]:
			same([data.id, data.door.y > data.footprint.end.y - 0.01 and data.door.y < data.foot.y + 1.5], [data.id, true])


func test_nobody_gets_past_the_gates() -> void:
	var walker := make_academy().make_walker()
	walker.position = Catalog.map.start
	for id: StringName in [&"east_gate", &"south_gate"]:
		var gate := Catalog.building(id)
		same([gate.job, walker.can_reach(gate.door), gate.about.ends_with("together one day!")], [BuildingData.Job.LATER, true, true])
	for y in 96:
		for x in 96:
			if y > 87 and x > 45 or x > 91:
				same(walker.can_reach(Vector2(x + 0.5, y + 0.5)) and not (y < 89 and x < 92), false)


func test_a_tapped_gate_says_what_is_in_the_way() -> void:
	GameState.start_new_game()
	GameState.asked.append("academy")
	var says: Dictionary[StringName, String] = {
		&"east_gate": "The east gate: Brambles are in the way. We will clear them together one day!",
		&"south_gate": "The south gate: The bridge is broken. We can mend it together one day!",
	}
	for id in says:
		var gate := Catalog.building(id)
		var walker := GameState.academy.walker
		walker.position = gate.door - (Vector2(3, 0) if id == &"east_gate" else Vector2(0, 3))
		var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
		add_child(world)
		world._camera.force_update_scroll()
		world._tap(world._world.get_global_transform_with_canvas() * (Rect2(gate.footprint).get_center() * AcademyWorld.TILE))
		same([world._wanted.data.id if world._wanted else &"", world._hud.hints._words.text == says[id]], [id, false])
		walker.advance(20)
		same(walker.position, gate.door)
		world._arrive()
		same([world._hud.hints._words.text, world._hud.hints._note_left > 0], [says[id], true])
		world.free()
	GameState.start_new_game()


func test_a_bridge_is_only_walked_between_its_walls() -> void:
	var walker := make_academy().make_walker()
	var bridges := 0
	for y in 96:
		for x in 96:
			if Catalog.map.things[y][x] != MapData.BRIDGE:
				continue
			bridges += 1
			walker.position = Vector2(x - 0.5, y + 1.5)
			same(walker.can_reach(Vector2(x + 9.5, y + 1.5)), true)
			for i in 9:
				var open: Array[bool] = []
				for down in range(-1, 4):
					open.append(walker.is_open(Vector2(x + i + 0.5, y + down + 0.5)))
				same(open, [false, true, true, true, false] as Array[bool])
	same(bridges, 3)


func test_the_slim_top_bar_holds_a_full_basket() -> void:
	GameState.start_new_game()
	for item in Catalog.items():
		GameState.academy.add(item.id, 12)
	var hud := AcademyHud.new()
	add_child(hud)
	hud._process(0.1)
	var basket: Control = hud._basket_row.get_parent()
	same(basket.get_combined_minimum_size().y <= AcademyHud.BAR_HEIGHT, true)
	same(basket.get_combined_minimum_size().x <= AcademyHud.BASKET_AREA.size.x, true)
	hud.free()
	GameState.start_new_game()


func test_the_cracked_bridge_closes_the_northwest_block() -> void:
	var walker := make_academy().make_walker()
	walker.position = Catalog.map.start
	for id: StringName in [&"barn", &"owl_post", &"manor"]:
		same(walker.can_reach(Catalog.building(id).door), false)
	same(walker.can_reach(Catalog.building(&"mill").door), true)


## A game with a family home, and this many Bricks and Stomp Stones.
func bridge_game(bricks: int, stones: int) -> Academy.Spot:
	GameState.start_new_game()
	GameState.asked.append("academy")
	GameState.rescued.append(&"badgers")
	var academy := GameState.academy
	academy.home.assign(GameState.rescued)
	academy.bricks = bricks
	if stones:
		academy.add(&"stomp_stone", stones)
	return academy.spot(&"west_bridge")


func mend_bridge(academy: Academy) -> void:
	var bridge := academy.spot(&"west_bridge")
	bridge.stage = Academy.Stage.SCAFFOLD
	bridge.left = STEP
	academy.step(STEP * 2)


func test_the_bridge_only_takes_what_she_gives() -> void:
	var bridge := bridge_game(200, 0)
	var academy := GameState.academy
	academy.home.clear()
	same([academy.is_for_later(bridge), academy.can_give(bridge), academy.give(bridge, Academy.BRICKS), academy.bricks], [true, false, false, 200])
	academy.home.assign(GameState.rescued)
	same([academy.is_for_later(bridge), academy.is_mendable(bridge)], [false, true])
	# Nothing she hasn't got.
	same([academy.give(bridge, &"stomp_stone"), bridge.given.is_empty()], [false, true])
	same([academy.give(bridge, Academy.BRICKS), academy.bricks, bridge.given[Academy.BRICKS]], [true, 190, 10])
	# Less than ten, and then none.
	academy.bricks = 7
	same([academy.give(bridge, Academy.BRICKS), academy.bricks, bridge.given[Academy.BRICKS]], [true, 0, 17])
	same([academy.give(bridge, Academy.BRICKS), academy.can_give(bridge)], [false, false])
	# Only as many as it still needs.
	academy.bricks = 100
	for i in 5:
		academy.give(bridge, Academy.BRICKS)
	same([academy.bricks, bridge.given[Academy.BRICKS], bridge.stage], [77, 40, Academy.Stage.CRACKED])
	academy.add(&"stomp_stone", 6)
	var came: Array[Academy.Spot] = []
	academy.scaffolded.connect(func(one: Academy.Spot) -> void: came.append(one))
	for i in 6:
		same(academy.give(bridge, &"stomp_stone"), i < 4)
	same([academy.count(&"stomp_stone"), bridge.stage, bridge.left, came.size()], [2, Academy.Stage.SCAFFOLD, 10.0, 1])
	wait_for(academy, 9)
	same(bridge.stage, Academy.Stage.SCAFFOLD)
	wait_for(academy, 1.2)
	same(bridge.stage, Academy.Stage.BUILT)
	GameState.start_new_game()


func test_the_bridge_is_never_something_to_rebuild() -> void:
	var bridge := bridge_game(1000, 9)
	var academy := GameState.academy
	academy.stars = 1000
	same([academy.is_open(bridge), academy.can_rebuild(bridge), academy.rebuild(bridge)], [false, false, false])
	while academy.next_to_rebuild():
		same(academy.next_to_rebuild() != bridge, true)
		academy.next_to_rebuild().stage = Academy.Stage.BUILT
	GameState.start_new_game()


func test_a_mended_bridge_is_walked_between_its_walls() -> void:
	var academy := make_academy()
	mend_bridge(academy)
	var walker := academy.walker
	for id: StringName in [&"barn", &"owl_post", &"manor"]:
		same([id, walker.can_reach(Catalog.building(id).door)], [id, true])
	for y in range(23, 30):
		var open: Array[bool] = []
		for x in range(9, 16):
			open.append(walker.is_open(Vector2(x + 0.5, y + 0.5)))
		# The grass goes on beside its posts at both ends, and the river in between.
		same([y, open], [y, [y in [23, 29], false, true, true, true, false, y in [23, 29]] as Array[bool]])
	walker.position = Vector2(12.5, 31.2)
	walker.go_to(Vector2(12.5, 20.5))
	for i in 200:
		walker.advance(0.2)
	same(walker.position, Vector2(12.5, 20.5))
	# Pushing against either wall all the way back.
	for side: float in [-1.0, 1.0]:
		walker.position = Vector2(12.5, 23.5)
		for i in 60:
			walker.push(Vector2(side * 0.7, 0.7), 0.1)
			if walker.position.y > 23 and walker.position.y < 30:
				same(walker.position.x > 11 and walker.position.x < 14, true)
		same(walker.position.y > 27, true)
	# There is nothing to use where she came onto it.
	same(academy.spot_at(Catalog.building(&"west_bridge").door), null)


func test_places_move_across_the_mended_bridge_and_never_shut_it() -> void:
	var academy := make_academy()
	var plot := academy.spot(&"plot_1")
	var there := func(tile: Vector2i) -> Vector2i: return tile - plot.data.footprint.position
	# Nobody can get to it before.
	same(academy.fit(plot, there.call(Vector2i(3, 18))), Academy.Fit.BLOCKS_THE_WAY)
	mend_bridge(academy)
	for y in range(23, 32):
		for x in range(9, 15):
			same([x, y, academy.fit(plot, there.call(Vector2i(x, y)))], [x, y, Academy.Fit.NO_ROOM])
	same(academy.move(plot, there.call(Vector2i(3, 18))), true)
	# From either side, a long row of plots never closes an end: some stand there, and then one no longer may.
	for from: Vector2 in [Catalog.map.start, Vector2(12.5, 20.5)]:
		academy.walker.position = from
		for spot in movable(academy):
			for y in [22, 21, 32]:
				for x in range(8, 17):
					var by := Vector2i(x, y) - spot.data.footprint.position
					if academy.fit(spot, by) != Academy.Fit.FITS:
						continue
					academy.move(spot, by)
					same([spot.data.id, x, y, academy.walker.can_reach(Vector2(12.5, 27.5)), academy.walker.can_reach(Catalog.building(&"barn").door), academy.walker.can_reach(Catalog.map.start)], [spot.data.id, x, y, true, true, true])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(academy.to_save()))
	var loaded := make_academy()
	loaded.from_save(saved)
	same(loaded.spots.map(func(one: Academy.Spot) -> Vector2i: return one.moved), academy.spots.map(func(one: Academy.Spot) -> Vector2i: return one.moved))
	same(loaded.walker.position, Vector2(12.5, 20.5))
	# A save with a plot right across the north end opens it again.
	saved["places"] = {"west_bridge": saved["places"]["west_bridge"], "greenhouse": {"foot": _foot_at(Catalog.building(&"greenhouse"), Vector2i(10, 22 - Catalog.building(&"greenhouse").footprint.size.y + 1))}}
	loaded = make_academy()
	loaded.from_save(saved)
	same([loaded.spot(&"greenhouse").moved, loaded.walker.can_reach(Catalog.building(&"barn").door)], [Vector2i.ZERO, true])


func test_what_she_gave_the_bridge_survives_closing_the_game() -> void:
	var bridge := bridge_game(30, 2)
	GameState.academy.give(bridge, Academy.BRICKS)
	GameState.academy.give(bridge, &"stomp_stone")
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	var academy := GameState.academy
	bridge = academy.spot(&"west_bridge")
	same([bridge.given, bridge.stage, academy.bricks, academy.count(&"stomp_stone")], [{&"bricks": 10, &"stomp_stone": 1}, Academy.Stage.CRACKED, 20, 1])
	# Halfway through mending.
	academy.bricks = 30
	academy.add(&"stomp_stone", 2)
	for i in 3:
		academy.give(bridge, Academy.BRICKS)
		academy.give(bridge, &"stomp_stone")
	wait_for(academy, 4)
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	academy = GameState.academy
	bridge = academy.spot(&"west_bridge")
	same([bridge.stage, bridge.left > 5.9 and bridge.left < 6.1, bridge.given], [Academy.Stage.SCAFFOLD, true, {&"bricks": 40, &"stomp_stone": 4}])
	wait_for(academy, 7)
	# Closed on the far side.
	academy.walker.position = Vector2(12.5, 18.5)
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	same([GameState.academy.spot(&"west_bridge").stage, GameState.academy.walker.position], [Academy.Stage.BUILT, Vector2(12.5, 18.5)])
	GameState.start_new_game()


func test_a_muddled_bridge_in_a_save_is_tidied() -> void:
	var gifts: Array = [
		[null, 0, 0], ["many", 0, 0], [[], 0, 0], [{"bricks": -5.0, "stomp_stone": "x"}, 0, 0], [{"bricks": 0.4, "gold": 9.0}, 0, 0],
		[{"bricks": 1e30, "stomp_stone": 2.0}, 40, 2],
	]
	for one: Array in gifts:
		var academy := make_academy()
		academy.from_save({"places": {"west_bridge": {"stage": 0.0, "given": one[0]}}})
		var bridge := academy.spot(&"west_bridge")
		same([one[0], bridge.given.get(&"bricks", 0), bridge.given.get(&"stomp_stone", 0), bridge.given.has(&"gold"), bridge.stage], [one[0], one[1], one[2], false, Academy.Stage.CRACKED])
	# Full, but nobody came to mend it.
	var full := make_academy()
	full.from_save({"places": {"west_bridge": {"stage": 0.0, "given": {"bricks": 900.0, "stomp_stone": 4.0}}}})
	same([full.spot(&"west_bridge").stage, full.spot(&"west_bridge").left], [Academy.Stage.SCAFFOLD, 10.0])
	wait_for(full, 10.2)
	same(full.walker.can_reach(Catalog.building(&"barn").door), true)


func test_she_mends_the_bridge_with_her_finger_and_taps_across() -> void:
	var bridge := bridge_game(45, 5)
	var academy := GameState.academy
	GameState.rescued.clear()
	academy.home.clear()
	academy.walker.position = bridge.data.door
	var world := open_academy()
	world._act()
	same([world._panel, world._hud.hints._words.text], [null, "West Bridge: It is cracked. We can mend it one day"])
	academy.home.append(&"badgers")
	world._act()
	var panel := world._panel as GivePanel
	same(panel != null, true)
	for frame in 3:
		await get_tree().process_frame
	var tall := panel.size.y
	same(tall <= SidePanel.AREA.size.y and panel.size.x <= SidePanel.AREA.size.x, true)
	var heard: Array[String] = []
	var counts: Array[String] = []
	for what: StringName in [&"bricks", &"stomp_stone", &"bricks", &"stomp_stone", &"bricks", &"stomp_stone", &"bricks", &"stomp_stone"]:
		var give := panel._gives[what]
		same([what, give.disabled, give.size.x >= 64 and give.size.y >= 64], [what, false, true])
		var place := give.global_position
		give.pressed.emit()
		heard.append(panel._name.text)
		await get_tree().process_frame
		await get_tree().process_frame
		counts.append(panel._counts[what].text)
		# The buttons stay under her finger.
		same([panel.size.y, give.global_position], [tall, place])
	same(heard.slice(0, 3), ["Badger dad", "Little Cakey", "Badger dad"] as Array[String])
	same(counts, ["10/40", "1/4", "20/40", "2/4", "30/40", "3/4", "40/40", "4/4"] as Array[String])
	same([academy.bricks, academy.count(&"stomp_stone"), bridge.stage], [5, 1, Academy.Stage.SCAFFOLD])
	same([panel._gives[&"bricks"].disabled, panel._gives[&"stomp_stone"].disabled], [true, true])
	academy.finish_timers()
	same([world._panel, world._hud.hints._words.text], [null, "The West Bridge is mended!"])
	pass_frames(world, 1)
	world._view(bridge)._process(0)
	same(world._view(bridge)._picture.frame, 1)
	# A tap on the deck walks there, and not to where she gave things.
	look_at_tile(world, Vector2(12.5, 27))
	world._tap(on_screen(world, Vector2(12.5, 25.5)))
	same(world._wanted, null)
	academy.walker.advance(40)
	same(academy.walker.position.distance_to(Vector2(12.5, 25.5)) < 0.01, true)
	world.free()
	GameState.start_new_game()


func test_floppy_walks_around_the_hall() -> void:
	var walker := make_academy().make_walker()
	var hall := Catalog.building(&"hall").footprint
	walker.position = Vector2(48.5, 29.5)
	walker.go_to(Vector2(48.5, 12.5))
	var seconds := 0.0
	while walker.is_running() and seconds < 60:
		walker.advance(Catalog.academy.walk_speed * STEP)
		seconds += STEP
		same(Rect2(hall).has_point(walker.position), false)
	same(walker.position, Vector2(48.5, 12.5))


func test_crossing_the_academy_takes_a_quarter_of_a_minute() -> void:
	var walker := make_academy().make_walker()
	walker.position = Vector2(2.5, 64.5)
	walker.go_to(Vector2(90.5, 32.5))
	var seconds := 0.0
	while walker.is_running():
		walker.advance(Catalog.academy.walk_speed * STEP)
		seconds += STEP
	same(walker.position, Vector2(90.5, 32.5))
	same(seconds > 12 and seconds < 17, true)


func test_a_joystick_slides_along_walls() -> void:
	var walker := make_academy().make_walker()
	# Just below the Hall, pushing up into it and to the right.
	walker.position = Vector2(38.5, 28.5)
	for i in 10:
		walker.push(Vector2(0.7, -0.7), 0.2)
	same(walker.position.y >= 28 and walker.position.x > 39.5, true)
	same(walker.is_running(), true)
	walker.push(Vector2.ZERO, 0)
	same(walker.is_running(), false)


func test_standing_at_a_door_is_enough_to_use_it() -> void:
	var academy := make_academy()
	for one in academy.spots:
		same(academy.spot_at(one.data.door), one)
		same(academy.spot_at(one.data.door + Vector2(0.7, 0)), one)
	same(academy.spot_at(Vector2(48, 38)), null)


# Moving places


func movable(academy: Academy) -> Array[Academy.Spot]:
	return academy.spots.filter(func(one: Academy.Spot) -> bool: return not one.data.is_fixed)


## The nearest other spot where a place fits, at least this many tiles away.
func somewhere_else(academy: Academy, one: Academy.Spot, least := 1) -> Vector2i:
	for far in range(least, 96):
		for y in range(-far, far + 1):
			for x: int in range(-far, far + 1) if absi(y) == far else [-far, far]:
				if academy.fit(one, Vector2i(x, y)) == Academy.Fit.FITS:
					return Vector2i(x, y)
	return Vector2i.ZERO


## Every door and keeper, the plaza and the families' homes, walked to and not only looked up.
func shut_ways(academy: Academy) -> Array[StringName]:
	var shut: Array[StringName] = []
	var walker := academy.make_walker()
	walker.position = academy.walker.position
	for one in academy.spots:
		# These lie behind the cracked bridge.
		if one.data.id in [&"barn", &"manor", &"owl_post"]:
			continue
		for point in one.ways():
			if not walker.can_reach(point):
				shut.append(one.data.id)
	for point: Vector2 in [Catalog.map.start] + Catalog.expeditions().map(func(map: ExpeditionData) -> Vector2: return map.home):
		if not walker.can_reach(point):
			shut.append(&"the plaza or a family")
	return shut


func test_every_place_starts_where_the_data_files_put_it() -> void:
	var academy := make_academy()
	same([academy.spots.size(), movable(academy).size()], [29, 23])
	for one in academy.spots:
		var kind := Catalog.building(one.data.id)
		same([one.moved, one.data.foot, one.data.door, one.data.footprint, one.data.keeper_at, one.data.sign_at], [Vector2i.ZERO, kind.foot, kind.door, kind.footprint, kind.keeper_at, kind.sign_at])
		same(academy.fit(one, Vector2i.ZERO), Academy.Fit.NO_ROOM if kind.is_fixed else Academy.Fit.FITS)
		same(academy.to_save()["places"][one.data.id].has("foot"), false)
	same(shut_ways(academy), [] as Array[StringName])


func test_every_place_can_move_and_brings_everything_along() -> void:
	for id: StringName in movable(make_academy()).map(func(one: Academy.Spot) -> StringName: return one.data.id):
		var academy := make_academy()
		var one := academy.spot(id)
		if one.data.job != BuildingData.Job.LATER:
			one.stage = Academy.Stage.BUILT
		if one.data.job == BuildingData.Job.PLOT:
			one.decoration = &"lamp"
		academy.plant(one)
		for recipe in Catalog.recipes(id):
			one.queue.append(recipe)
		one.left = 5.0
		var before: Dictionary = academy.to_save()["places"][id]
		var door := one.data.door
		var by := somewhere_else(academy, one, 3)
		same([id, by != Vector2i.ZERO, academy.move(one, by)], [id, true, true])
		var kind := Catalog.building(id)
		same([one.data.foot, one.data.door, one.data.footprint], [kind.foot + Vector2(by), door + Vector2(by), Rect2i(kind.footprint.position + by, kind.footprint.size)])
		same([one.data.keeper_at, one.data.sign_at], [kind.keeper_at + Vector2(by) if kind.keeper_at else Vector2.ZERO, Vector2.ZERO])
		academy.walker.go_to(one.data.door)
		academy.walker.advance(500)
		same([id, academy.walker.position, academy.spot_at(academy.walker.position)], [id, one.data.door, one])
		var after: Dictionary = academy.to_save()["places"][id]
		same(after.has("foot"), true)
		after.erase("foot")
		same(after, before)
		same(GameState.place_name(one.data), GameState.place_name(kind))
		same(shut_ways(academy), [] as Array[StringName])
		# The way back is always open to it, once she isn't standing there herself.
		academy.walker.position = Catalog.map.start
		same([id, academy.move(one, -by), one.data.foot, academy.to_save()["places"][id].has("foot")], [id, true, kind.foot, false])


func test_a_place_only_stands_on_free_ground() -> void:
	var academy := make_academy()
	var plot := academy.spot(&"plot_1")
	var tried := {"water": 0, "cliff": 0, "bridge": 0, "thing": 0}
	var map := Catalog.map
	var solid := {}
	for patch in map.solid():
		for y in range(patch.position.y, patch.end.y):
			for x in range(patch.position.x, patch.end.x):
				solid[Vector2i(x, y)] = true
	for y in 96:
		for x in 95:
			var letters := map.ground[y].substr(x, 2)
			var kind := "water" if "~" in letters else "cliff" if letters.lstrip(MapData.OPEN) else "bridge" if "=" in letters else "thing" if solid.has(Vector2i(x, y)) or solid.has(Vector2i(x + 1, y)) else ""
			if kind:
				tried[kind] += 1
				same([x, y, academy.fit(plot, Vector2i(x, y) - plot.data.footprint.position)], [x, y, Academy.Fit.NO_ROOM])
	same(tried.values().min() > 0, true)
	for off: Vector2i in [Vector2i(-1, 40), Vector2i(95, 40), Vector2i(40, -1), Vector2i(40, 96), Vector2i(-500, 900)]:
		same(academy.fit(plot, off - plot.data.footprint.position), Academy.Fit.NO_ROOM)
	for other in academy.spots:
		if other != plot:
			same([other.data.id, academy.fit(plot, other.space().get_center() - plot.data.footprint.position)], [other.data.id, Academy.Fit.NO_ROOM])
	# Roads and plazas are fine, and what stands in a refused spot hasn't moved.
	same(map.ground[63].substr(40, 2), "::")
	same([academy.move(plot, Vector2i(40, -9)), plot.moved], [false, Vector2i.ZERO])
	same(academy.move(plot, Vector2i(40, 63) - plot.data.footprint.position), true)
	for id: StringName in [&"east_gate", &"south_gate", &"west_bridge", &"barn", &"manor", &"owl_post"]:
		same(academy.move(academy.spot(id), Vector2i(1, 0)), false)


func test_a_place_never_shuts_anything_in() -> void:
	var academy := make_academy()
	var plot := academy.spot(&"plot_1")
	var there := func(point: Vector2) -> Vector2i: return Vector2i(point) - plot.data.footprint.position
	# On a door, on a keeper, on the plaza, where a family strolls, and on Floppy herself.
	academy.walker.position = Vector2(48.5, 64.5)
	for point: Vector2 in [academy.spot(&"library").data.door, academy.spot(&"library").data.keeper_at, Catalog.map.start, Catalog.expeditions()[0].home, academy.walker.position]:
		same([point, academy.fit(plot, there.call(point))], [point, Academy.Fit.BLOCKS_THE_WAY])
	# Without her there it is only a road.
	academy.walker.position = Vector2(60.5, 64.5)
	same(academy.fit(plot, there.call(Vector2(48.5, 64.5))), Academy.Fit.FITS)
	# Wherever the rules say no, something really would be shut.
	academy = make_academy()
	var tried := 0
	var walker := academy.make_walker()
	for one in movable(academy):
		for y in range(0, 96, 7):
			for x in range(0, 96, 7):
				var by := Vector2i(x, y) - Vector2i(one.first.foot)
				if academy.fit(one, by) != Academy.Fit.BLOCKS_THE_WAY:
					continue
				tried += 1
				one.stand(by)
				academy._lay_ground()
				walker.position = Catalog.map.start
				same([one.data.id, by, shut_ways(academy).is_empty()], [one.data.id, by, false])
				one.stand(Vector2i.ZERO)
				academy._lay_ground()
	same(tried > 20, true)


func test_every_door_works_after_500_moves() -> void:
	var academy := make_academy()
	var random := RandomNumberGenerator.new()
	random.seed = 11
	var places := movable(academy)
	var moves := 0
	var asked := 0
	var slowest := 0
	var spent := 0
	while moves < 500 and asked < 100000:
		asked += 1
		var one := places[random.randi() % places.size()]
		var by := Vector2i(random.randi_range(0, 95), random.randi_range(0, 95)) - Vector2i(one.data.foot)
		var began := Time.get_ticks_usec()
		var fits := academy.fit(one, by)
		var took := Time.get_ticks_usec() - began
		if fits == Academy.Fit.NO_ROOM:
			continue
		slowest = maxi(slowest, took)
		if fits == Academy.Fit.BLOCKS_THE_WAY:
			continue
		same(academy.move(one, by), true)
		moves += 1
		spent += took
		var shut := shut_ways(academy)
		same([moves, shut], [moves, [] as Array[StringName]])
		for i in places.size():
			for j in i:
				if places[i].space().intersects(places[j].space()):
					same([places[i].data.id, places[j].data.id], [])
		# She wanders too, so the check is not always made from the plaza.
		academy.walker.position = one.data.door
	same(moves, 500)
	print("      asking whether a place fits takes %.1f ms, and %.1f at most" % [spent / 500000.0, slowest / 1000.0])
	# What she left is what she finds.
	var saved: Dictionary = JSON.parse_string(JSON.stringify(academy.to_save()))
	var loaded := make_academy()
	loaded.from_save(saved)
	same(loaded.spots.map(func(one: Academy.Spot) -> Vector2i: return one.moved), academy.spots.map(func(one: Academy.Spot) -> Vector2i: return one.moved))
	same(loaded.walker.position.distance_to(academy.walker.position) < 0.001, true)


func test_everybody_walks_around_the_new_spot_and_over_the_old_one() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var student := StudentView.make(Catalog.building(&"hall").keeper_texture, Vector2(48.5, 31.5), 0)
	var bed := academy.spot(&"moss_bed_1")
	var old := bed.data.footprint
	same(academy.move(bed, somewhere_else(academy, bed, 5)), true)
	var new := bed.data.footprint
	for walker: Walker in [academy.walker, student.walker]:
		for patch: Rect2i in [old, new]:
			var walked_over := false
			walker.position = Vector2(patch.position) + Vector2(patch.size.x / 2.0, -0.5)
			walker.go_to(Vector2(patch.position) + Vector2(patch.size.x / 2.0, patch.size.y + 0.5))
			same(walker.is_running(), true)
			while walker.is_running():
				walker.advance(0.2)
				walked_over = walked_over or Rect2(patch).has_point(walker.position)
			same(walked_over, patch == old)
	student.free()
	# The greenhouse overlaps a wall of the map, which stays when it leaves.
	var greenhouse := academy.spot(&"greenhouse")
	var walls := {}
	for patch in Catalog.map.solid():
		var under := patch.intersection(greenhouse.data.footprint)
		if under.has_area():
			walls[under.position] = true
	same(walls.is_empty(), false)
	var stood := greenhouse.data.footprint
	same(academy.move(greenhouse, somewhere_else(academy, greenhouse, 14)), true)
	for y in range(stood.position.y, stood.end.y):
		for x in range(stood.position.x, stood.end.x):
			var tile := Vector2i(x, y)
			var is_taken := greenhouse.data.footprint.has_point(tile)
			same([tile, academy.walker.is_open(Vector2(tile) + Vector2.ONE * 0.5)], [tile, not walls.has(tile) and not is_taken])
	GameState.start_new_game()


func test_flowers_give_way_to_where_a_place_stands_now() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var region: RegionData = Catalog.map.regions[0]
	var before := DetailsView.spots(region)
	var plot := academy.spot(&"plot_1")
	var flower := Vector2i.ZERO
	for tile in before:
		if academy.move(plot, tile - plot.data.footprint.position):
			flower = tile
			break
	same(flower != Vector2i.ZERO, true)
	same([flower in before, flower in DetailsView.spots(region)], [true, false])
	GameState.start_new_game()
	same(DetailsView.spots(region), before)


# Floppy's Cottage


func open_home() -> HomeWorld:
	var world: HomeWorld = load("res://scenes/home_world.tscn").instantiate()
	world.academy_pressed.connect(func() -> void: _events.append("out"))
	add_child(world)
	return world


## Where a square of the room is on the screen.
func in_room(world: HomeWorld, square: Vector2) -> Vector2:
	return world._world.get_global_transform_with_canvas() * (square * HomeWorld.SQUARE)


func tap_room(world: HomeWorld, square: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = in_room(world, square)
		event.pressed = pressed
		world._input(event)
		if pressed:
			world._unhandled_input(event)


func pass_home(world: HomeWorld, seconds: float) -> void:
	for i in roundi(seconds * 60):
		world._process(1 / 60.0)


## The cottage as it stands once Cakey and Cakey are done.
func mend_cottage() -> Academy.Spot:
	var cottage := GameState.academy.spot(&"cottage")
	cottage.stage = Academy.Stage.BUILT
	GameState.asked.append("cottage")
	# No story waits for her either.
	for quest in Catalog.quests():
		GameState._mark_quest(quest, true)
	return cottage


func test_the_cracked_cottage_is_mended_with_bricks() -> void:
	var academy := make_academy()
	var cottage := academy.spot(&"cottage")
	same([cottage.data.display_name, cottage.data.build_cost, cottage.data.level, cottage.data.job], ["Floppy's Cottage", 30, 1, BuildingData.Job.COTTAGE])
	academy.bricks = 29
	same(academy.rebuild(cottage), false)
	academy.bricks = 31
	same([academy.rebuild(cottage), academy.bricks, cottage.stage], [true, 1, Academy.Stage.SCAFFOLD])
	wait_for(academy, academy.data.build_sec + STEP)
	same(cottage.stage, Academy.Stage.BUILT)


func test_the_cottage_door_is_the_painted_one() -> void:
	var data := Catalog.building(&"cottage")
	# The door is in the middle of both paintings.
	same([data.frames, absf(data.door.x - data.foot.x) < 0.3], [2, true])


func test_olivia_gives_her_the_cottage_once() -> void:
	GameState.start_new_game()
	for quest in Catalog.quests():
		GameState._mark_quest(quest, true)
	var cottage := GameState.academy.spot(&"cottage")
	var world := open_academy()
	same(world._short_name(cottage.data), "Cottage")
	cottage.stage = Academy.Stage.BUILT
	world._tell_news()
	var words: Array[String] = []
	for label: Label in world._popup.find_children("*", "Label", true, false):
		words.append(label.text)
	same(["Olivia" in words, "You found a bed for everyone else first. This door is yours, Floppy." in words], [true, true])
	var button: Button = world._popup.find_children("*", "Button", true, false)[0]
	button.pressed.emit()
	world._tell_news()
	same([world._popup, GameState.asked.count("cottage")], [null, 1])
	world.free()
	GameState.start_new_game()


func test_only_a_tap_on_the_mended_cottage_takes_her_in() -> void:
	for by: Vector2i in [Vector2i.ZERO, Vector2i.ONE]:
		for joystick: bool in [false, true]:
			GameState.start_new_game()
			GameState.joystick = joystick
			var academy := GameState.academy
			var cottage := mend_cottage()
			if by:
				same(academy.move(cottage, somewhere_else(academy, cottage, 6)), true)
			academy.walker.position = cottage.data.door + Vector2(3, 1)
			var world := open_academy()
			var went := [0]
			world.home_pressed.connect(func() -> void: went[0] += 1)
			# Right past the door, and standing at it.
			academy.walker.go_to(cottage.data.door)
			while academy.walker.is_running():
				world._process(1 / 60.0)
			world._process(1 / 60.0)
			same(went[0], 0)
			if joystick:
				world._act()
			else:
				look_at_tile(world, cottage.data.foot)
				# Another building may stand in front of a part of it.
				var spot := Vector2(-4, -1)
				while world._view_at((cottage.data.foot + spot) * AcademyWorld.TILE) != world._view(cottage):
					spot.x += 0.5
				touch(world, on_screen(world, cottage.data.foot + spot), true)
				touch(world, on_screen(world, cottage.data.foot + spot), false)
				for i in 200:
					world._process(1 / 60.0)
			same([by, joystick, went[0]], [by, joystick, 1])
			world.free()
	GameState.start_new_game()


func test_the_room_has_a_place_for_everything() -> void:
	var data := Catalog.room
	same([data.size, data.wall_space, data.pieces.size()], [Vector2i(14, 6), Rect2i(0, -4, 14, 4), 3])
	var floor_area := Rect2i(Vector2i.ZERO, data.size)
	var taken: Array[Rect2i] = [data.doormat]
	for id in data.pieces:
		var piece := Catalog.furniture(id)
		if piece.place == FurnitureData.Place.HANGS:
			same([id, data.wall_space.encloses(Rect2i(data.pieces[id], piece.size))], [id, true])
		else:
			taken.append(Rect2i(data.pieces[id], piece.size))
	same(data.kept_free, [Rect2i(6, 0, 2, 1), Rect2i(0, 3, 1, 2), Rect2i(13, 3, 1, 2)] as Array[Rect2i])
	var room := new_cottage().room
	for i in taken.size():
		same([i, floor_area.encloses(taken[i])], [i, true])
		for other in taken.slice(i + 1) + data.kept_free:
			same([i, taken[i].intersects(other)], [i, false])
	# She can walk to every doorway, now and later.
	for way in data.kept_free + ([data.doormat] as Array[Rect2i]):
		same([way, room.walker.can_reach(Rect2(way).get_center().clamp(Vector2(0.6, 0.4), Vector2(data.size) - Vector2(0.6, 0.4)))], [way, true])


func test_floppy_goes_around_her_furniture() -> void:
	var room := new_cottage().room
	for place in room.places:
		if place.data.place == FurnitureData.Place.STANDS:
			same([place.data.id, room.walker.is_open(Rect2(place.area).get_center())], [place.data.id, false])
		same([place.data.id, room.walker.can_reach(room.beside(place))], [place.data.id, true])
	# From one side of the bed to the other.
	room.walker.position = Vector2(0.6, 1)
	room.walker.go_to(Vector2(5, 1))
	var bed := Rect2(room.places[0].area)
	var is_around := true
	while room.walker.is_running():
		room.walker.advance(0.05)
		is_around = is_around and not bed.has_point(room.walker.position)
	same([is_around, room.walker.position.distance_to(Vector2(5, 1)) < 0.01], [true, true])
	# With the joystick, straight at it and out of the room.
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		room.walker.position = Vector2(3, 3)
		for i in 400:
			room.walker.push(way, 0.05)
		same([way, Rect2(Vector2.ZERO, room.data.size).has_point(room.walker.position), bed.has_point(room.walker.position)], [way, true, false])


func test_a_tap_brings_her_to_the_bed_the_chest_and_the_window() -> void:
	GameState.start_new_game()
	unpack()
	var world := open_home()
	for place in world._room.places:
		if place.data.place == FurnitureData.Place.LIES:
			continue
		var view: FurnitureView = world._views[place]
		var on_screen_size: Vector2 = view.area().size * world._world.scale
		same([place.data.id, on_screen_size.x > 63.9 and on_screen_size.y > 63.9], [place.data.id, true])
		tap_room(world, view.area().get_center() / HomeWorld.SQUARE)
		pass_home(world, 6)
		same([place.data.id, world._room.place_at(world._room.walker.position) == place], [place.data.id, true])
		same([place.data.id, world._hud.hints._hint, view._hopping != null], [place.data.id, place.data.about, true])
		# The line goes once she walks on.
		tap_room(world, Vector2(7, 4))
		pass_home(world, 0.5)
		same([place.data.id, world._hud.hints._hint], [place.data.id, ""])
		pass_home(world, 4)
	var mat := world._mat_area().size * world._world.scale
	same(mat.x > 63.9 and mat.y > 63.9, true)
	same(_events, [] as Array[String])
	world.free()
	# The Calm setting keeps the line and leaves out the hop.
	GameState.calm = true
	world = open_home()
	world._use(world._room.places[0])
	same([world._views[world._room.places[0]]._hopping, world._hud.hints._hint.is_empty()], [null, false])
	GameState.calm = false
	world.free()


func test_she_is_in_front_of_a_piece_below_its_foot_and_behind_it_above() -> void:
	GameState.start_new_game()
	var world := open_home()
	var bed: FurnitureView = world._views[world._room.places[0]]
	world._room.walker.position = Vector2(0.6, 1)
	world._process(0)
	same([world._things.y_sort_enabled, world._floppy.get_parent() == bed.get_parent(), world._floppy.position.y < bed.position.y], [true, true, true])
	world._room.walker.position = Vector2(2.5, 2.4)
	world._process(0)
	same(world._floppy.position.y > bed.position.y, true)
	world.free()


func test_only_the_doormat_takes_her_out() -> void:
	GameState.start_new_game()
	var mat := Rect2(Catalog.room.doormat).get_center()
	var world := open_home()
	# Walking over it is not enough.
	world._room.walker.go_to(mat)
	pass_home(world, 3)
	same(_events, [] as Array[String])
	tap_room(world, Vector2(3, 4))
	pass_home(world, 4)
	tap_room(world, mat)
	pass_home(world, 5)
	same(_events, ["out"] as Array[String])
	world.free()
	# With the joystick the button does it, and only on the mat.
	_events.clear()
	GameState.joystick = true
	world = open_home()
	world._room.walker.position = Vector2(4, 4)
	world._act()
	same(_events, [] as Array[String])
	world._room.walker.position = mat
	world._act()
	same(_events, ["out"] as Array[String])
	world.free()
	GameState.start_new_game()


func test_the_room_works_with_a_held_finger_and_the_arrow_keys() -> void:
	GameState.start_new_game()
	var world := open_home()
	var start := world._room.walker.position
	var finger := InputEventScreenTouch.new()
	finger.position = in_room(world, Vector2(9, 4))
	finger.pressed = true
	world._unhandled_input(finger)
	pass_home(world, 0.5)
	var drag := InputEventScreenDrag.new()
	drag.position = in_room(world, Vector2(3, 4))
	world._unhandled_input(drag)
	pass_home(world, 3)
	same(world._room.walker.position.distance_to(Vector2(3, 4)) < 0.7, true)
	world._input(finger)
	finger.pressed = false
	world._input(finger)
	Input.action_press(&"walk_right")
	var before := world._room.walker.position
	pass_home(world, 1)
	Input.action_release(&"walk_right")
	same(is_equal_approx(world._room.walker.position.x - before.x, Catalog.room.walk_speed), true)
	same([start, world._room.walker.is_running()], [Vector2(7, 5.5), true])
	world.free()


func test_she_comes_out_at_the_cottage_wherever_it_stands() -> void:
	GameState.start_new_game()
	GameState.asked.append("academy")
	var academy := GameState.academy
	var cottage := mend_cottage()
	academy.move(cottage, somewhere_else(academy, cottage, 6))
	var bed := academy.spot(&"moss_bed_1")
	academy.plant(bed)
	var left := bed.left
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main._show_academy()
	main._show_home()
	same(main._world is HomeWorld, true)
	for i in 10:
		main._process(0.05)
	same(bed.left < left, true)
	main._leave_home()
	same([main._world is AcademyWorld, academy.walker.position], [true, cottage.data.door])
	main.free()
	GameState.start_new_game()


func test_no_picture_of_the_room_is_held_outside_it() -> void:
	GameState.start_new_game()
	var pictures := [Catalog.room.shell, Catalog.paper(&"cream_plaster").picture, Catalog.paper(&"warm_plank").picture, Catalog.furniture(&"starter_bed").picture]
	var is_held := func() -> Array: return pictures.map(func(path: String) -> bool: return ResourceLoader.has_cached(path))
	same(is_held.call(), [false, false, false, false])
	var world := open_home()
	same(is_held.call(), [true, true, true, true])
	# Another wallpaper takes the place of the old one, and the cards go with the tray.
	GameState.academy.bricks = 10
	world._start_decorating()
	world._decorate._tap_card(card_of(world, &"blue_stripes"))
	same([is_held.call(), ResourceLoader.has_cached(Catalog.paper(&"blue_stripes").picture)], [[true, false, true, true], true])
	world._tray.open_tab(DecorTray.Tab.STANDS)
	same(ResourceLoader.has_cached(Catalog.furniture(&"bookshelf").picture), true)
	world._stop_decorating()
	await get_tree().process_frame
	same(ResourceLoader.has_cached(Catalog.furniture(&"bookshelf").picture), false)
	world.free()
	same([is_held.call(), ResourceLoader.has_cached(Catalog.paper(&"blue_stripes").picture)], [[false, false, false, false], false])
	GameState.start_new_game()


func test_the_garden_covers_a_screen_of_any_shape() -> void:
	for sees: Vector2 in [Vector2(0, 100), Vector2(-250, 100), Vector2(-20, 390)]:
		var reached := [0.0, 0.0]
		var sum := 0.0
		for piece in ShellView.pieces(100, 40, 25, sees.x, sees.y):
			reached = [minf(reached[0], piece.at), maxf(reached[1], piece.at + piece.size)]
			sum += piece.size
		# All of it, with no gap and nothing twice.
		same([sees, reached[0] <= sees.x, reached[1] >= sees.y, sum], [sees, true, true, reached[1] - reached[0]])


func test_a_game_closed_inside_goes_on_at_the_academy() -> void:
	GameState.start_new_game()
	var cottage := mend_cottage()
	var bricks := GameState.academy.bricks
	GameState.academy.walker.position = cottage.data.door
	var world := open_home()
	SaveManager.save_game()
	world.free()
	GameState.start_new_game()
	same(GameState.academy.spot(&"cottage").stage, Academy.Stage.CRACKED)
	same(SaveManager.load_game(), true)
	same([GameState.academy.spot(&"cottage").stage, GameState.academy.walker.position, GameState.academy.bricks], [Academy.Stage.BUILT, cottage.data.door, bricks])
	GameState.start_new_game()


# Inside the Greenhouse


func open_greenhouse(is_first := false) -> InteriorWorld:
	GameState.academy.spot(&"greenhouse").stage = Academy.Stage.BUILT
	if not is_first:
		GameState.asked.append("inside:greenhouse")
	var world: InteriorWorld = load("res://scenes/interior_world.tscn").instantiate()
	world.building = &"greenhouse"
	add_child(world)
	return world


## No harvest is golden until this is called with a 1. Call it with 0.1 in the end.
func set_golden_chance(chance: float) -> void:
	Catalog.academy.golden_chance = chance


func test_the_greenhouse_leads_in_once_it_is_mended() -> void:
	GameState.start_new_game()
	GameState.asked.append_array(["academy", "inside:greenhouse"])
	var academy := GameState.academy
	academy.stars = 5
	var house := academy.spot(&"greenhouse")
	same(academy.move(house, somewhere_else(academy, house, 14)), true)
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main._show_academy()
	var asked: Array[StringName] = []
	var outside: AcademyWorld = main._world
	outside.interior_pressed.connect(func(building: StringName) -> void: asked.append(building))
	outside._use(house)
	same([asked.size(), outside._panel is TalkPanel], [0, true])
	house.stage = Academy.Stage.BUILT
	academy.plant(house)
	house.left = 0
	# Nothing is picked out here any more.
	outside._use(house)
	same([asked, house.is_ripe(), academy.count(&"glow_moss")], [[&"greenhouse"] as Array[StringName], true, 0])
	main._show_interior(&"greenhouse")
	var world: InteriorWorld = main._world
	same([world._inside.tables().size(), world._is_on_mat(world._walker.position)], [8, true])
	world._walker.go_to(Vector2(28.5, 25.5))
	walk_on(world)
	var left := [0]
	world.academy_pressed.connect(func() -> void: left[0] += 1)
	world._walker.go_to(Vector2(28.5, 29.5))
	walk_on(world)
	same(left[0], 1)
	main._leave_building(&"greenhouse")
	same([main._world is AcademyWorld, academy.walker.position], [true, house.data.door])
	main.free()
	GameState.start_new_game()


func test_she_never_walks_through_a_wall_of_the_greenhouse() -> void:
	var map: InteriorData = load("res://data/interiors/greenhouse_map.tres")
	var ground := AcademyGround.new(map)
	var reached := ground.reach(map.start, map.taken())
	same([map.size(), map.tables().size()], [Vector2i(56, 30), 8])
	for y in map.size().y:
		for x in map.size().x:
			var is_table := map.tables().any(func(table: Rect2i) -> bool: return table.has_point(Vector2i(x, y)))
			if is_table or not map.is_floor(Vector2i(x, y)):
				same([x, y, ground.is_in(reached, Vector2(x + 0.5, y + 0.5))], [x, y, false])
	for table in map.tables():
		# Two free rows all around it.
		for y in range(table.position.y - 2, table.end.y + 2):
			for x in range(table.position.x - 2, table.end.x + 2):
				if not table.has_point(Vector2i(x, y)):
					same([x, y, ground.is_in(ground.reach(map.start, []), Vector2(x + 0.5, y + 0.5))], [x, y, true])
	# From end to end, and into the Classroom only through the glass door.
	for far: Vector2 in [Vector2(0.5, 24.5), Vector2(55.5, 24.5), Vector2(20.5, 7.5), Vector2(35.5, 12.5)]:
		same([far, ground.is_in(reached, far)], [far, true])
	var doorway: Array[Rect2i] = [Rect2i(27, 16, 3, 1)]
	same(ground.is_in(ground.reach(map.start, doorway), Vector2(28.5, 10.5)), false)


func test_the_glass_door_is_never_shut_in_her_face() -> void:
	GameState.start_new_game()
	var world := open_greenhouse()
	var door := world._doors[0]
	var look := func(tile: Vector2) -> float:
		world._walker.position = tile
		world._process(1 / 60.0)
		for i in 30:
			door._process(1 / 60.0)
		return door.modulate.a
	same([look.call(Vector2(28.5, 26.5)), look.call(Vector2(10.5, 20.5))], [1.0, 1.0])
	for y: float in [20.5, 18.5, 15.5, 12.5]:
		same([y, look.call(Vector2(28.5, y)) < 0.5], [y, true])
	same(look.call(Vector2(28.5, 9.5)), 1.0)
	# The view comes along to the Classroom.
	world._camera._process(1)
	var below := world._camera.position.y
	world._walker.position = Vector2(28.5, 26.5)
	world._process(1 / 60.0)
	for i in 120:
		world._camera._process(1 / 60.0)
	same(world._camera.position.y > below, true)
	world.free()
	GameState.start_new_game()


func test_any_table_plants_and_picks_everything() -> void:
	GameState.start_new_game()
	set_golden_chance(0)
	var academy := GameState.academy
	var house := academy.spot(&"greenhouse")
	var world := open_greenhouse()
	var shows := func(texture: Texture2D) -> bool:
		world._process(1 / 60.0)
		return world._table_bubble.visible and world._table_bubble.texture == texture
	same(shows.call(SpotView.SEED), true)
	# A tap on the picture of a table on the screen.
	var table := world._tables[1]
	world._tap(world._world.get_global_transform_with_canvas() * table.area().get_center())
	same(world._wanted, table)
	walk_on(world)
	same([house.is_planted, house.left, world._used, world._nearest], [true, 30.0, table, table])
	same(shows.call(SpotView.SLEEP), true)
	# It grows in every pot of every table. Another tap while it does only says how long.
	wait_for(academy, 15)
	for one in world._tables:
		one._process(0)
		same([one._mosses.size(), one._mosses[2].visible, one._glows[0].visible], [3, true, false])
	var half := table._mosses[0].scale.x
	world._act()
	same([house.is_planted, academy.count(&"glow_moss")], [true, 0])
	wait_for(academy, 15.1)
	table._process(0)
	same([shows.call(SpotView.READY[&"glow_moss"]), table._glows[0].visible, table._mosses[0].scale.x > half], [true, true, true])
	# Another table picks it.
	var other := world._tables[6]
	world._send_to(other)
	walk_on(world)
	same([house.is_planted, academy.count(&"glow_moss"), world._used], [false, 4, other])
	# The bubble makes way for the words, and a tap on it then plants again.
	same(world._table_bubble.visible, false)
	for i in 70:
		world._process(1 / 60.0)
	same(shows.call(SpotView.SEED), true)
	world._tap(world._world.get_global_transform_with_canvas() * world._table_bubble.position)
	walk_on(world)
	same(house.is_planted, true)
	# The moss beds outside ripen without a stir in here.
	academy.plant(academy.spot(&"moss_bed_1"))
	wait_for(academy, 31)
	same(house.is_ripe(), true)
	world.free()
	set_golden_chance(0.1)
	GameState.start_new_game()


func test_a_golden_harvest_at_a_table_says_so() -> void:
	GameState.start_new_game()
	set_golden_chance(1)
	var academy := GameState.academy
	var world := open_greenhouse()
	var said := func() -> Array:
		return world._effects.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	var house := academy.spot(&"greenhouse")
	world._tend(world._tables[0])
	house.left = 0
	world._tend(world._tables[0])
	same([academy.count(&"glow_moss"), said.call()], [8, ["Golden harvest! +8 Glow Moss"]])
	set_golden_chance(0)
	world._tend(world._tables[0])
	house.left = 0
	world._tend(world._tables[0])
	same([academy.count(&"glow_moss"), said.call()[1]], [12, "+4 Glow Moss"])
	world.free()
	set_golden_chance(0.1)
	GameState.start_new_game()


func test_friends_come_to_the_greenhouse_once_they_are_home() -> void:
	GameState.start_new_game()
	var who := func(world: InteriorWorld) -> Array:
		return world._people.map(func(view: IndoorPersonView) -> StringName: return view.person.who)
	var world := open_greenhouse(true)
	same(who.call(world), [&"hartwood"])
	# Nobody stands there yet, so nothing is in her way.
	same(world._walker.is_open(Vector2(31.5, 5.5)), true)
	world._say_hello()
	same([hear_out(world), GameState.asked.count("inside:greenhouse")], [["Thank you!"] as Array[String], 1])
	world.free()
	GameState.academy.spot(&"dorm_1").stage = Academy.Stage.BUILT
	world = open_greenhouse()
	await get_tree().process_frame
	same([who.call(world), world._popup], [[&"hartwood", &"pip"], null])
	world.free()
	GameState.rescued.append(&"badgers")
	world = open_greenhouse()
	same(who.call(world), [&"hartwood", &"pip", &"hollyhock", &"tansy"])
	same(world._walker.is_open(Vector2(31.5, 5.5)), false)
	for view in world._people:
		world._send_to(view)
		walk_on(world)
		same([view.person.who, hear_out(world)], [view.person.who, ["Next", "Thank you!"] as Array[String]])
	world.free()
	GameState.start_new_game()


func test_everything_in_the_greenhouse_is_large_enough_to_tap() -> void:
	GameState.start_new_game()
	GameState.academy.spot(&"dorm_1").stage = Academy.Stage.BUILT
	GameState.rescued.append(&"badgers")
	var world := open_greenhouse()
	for view: Node2D in world._people + world._tables:
		var size: Vector2 = view.area().size * world._world.scale
		same([view.position, size.x >= 64, size.y >= 64], [view.position, true, true])
	world._process(1 / 60.0)
	same(2 * IndoorPersonView.BUBBLE * world._table_bubble.scale.x * world._world.scale.x >= 64, true)
	same(world._inside.doormat.size.x * MapWorld.TILE * world._world.scale.x >= 64, true)
	world.free()
	GameState.start_new_game()


func test_no_picture_of_the_greenhouse_is_held_outside_it() -> void:
	GameState.start_new_game()
	var map: InteriorData = load("res://data/interiors/greenhouse_map.tres")
	var pictures: Array = map.floors.values() + map.walls.values()
	for id in map.pieces.values():
		var picture := Catalog.interior_piece(id).picture
		if "/interiors/" in picture:
			pictures.append(picture)
	var is_held := func() -> bool: return pictures.any(func(path: String) -> bool: return ResourceLoader.has_cached(path))
	same([pictures.size(), is_held.call()], [16, false])
	var world := open_greenhouse()
	same(pictures.all(func(path: String) -> bool: return ResourceLoader.has_cached(path)), true)
	world.free()
	same(is_held.call(), false)
	GameState.start_new_game()


## A version 17 save from before the Greenhouse had an inside, with moss half grown in it. Never change this text.
func test_a_version_17_save_goes_on_growing_in_the_greenhouse() -> void:
	GameState.start_new_game()
	set_golden_chance(0)
	var foot := Catalog.building(&"greenhouse").foot
	_write_save(
		'{"academy":{"at":[48.5,64.5],"basket":{"glow_moss":1},"bricks":95,"places":{"greenhouse":{"decoration":"","foot":[%s,%s],"left":14.0,"planted":true,"queue":[],"ready":[],"stage":2}},' % [foot.x, foot.y]
		+ '"sent":21,"spare":{},"stars":60},"asked":["academy","greenhouse"],"friends":[],"kinds":["twinkle"],"music":false,"rescued":["badgers"],"save_version":17,"stay_home":[]}'
	)
	same([SaveManager.load_game(), SaveManager.SAVE_VERSION], [true, 18])
	var academy := GameState.academy
	var house := academy.spot(&"greenhouse")
	same([house.stage, house.is_planted, house.left], [Academy.Stage.BUILT, true, 14.0])
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main._show_interior(&"greenhouse")
	var world: InteriorWorld = main._world
	wait_for(academy, 4)
	# Closed in here, it goes on from there, outside.
	SaveManager.save_game()
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))["academy"]
	same([saved["at"], is_equal_approx(saved["places"]["greenhouse"]["left"], 10.0)], [[48.5, 64.5], true])
	wait_for(academy, 10.1)
	# Without the hello, which has a test of its own.
	world._popup = null
	world._send_to(world._tables[2])
	walk_on(world)
	same([house.is_planted, academy.count(&"glow_moss")], [false, 5])
	main._leave_building(&"greenhouse")
	same([main._world is AcademyWorld, academy.walker.position], [true, house.data.door])
	main.free()
	set_golden_chance(0.1)
	GameState.start_new_game()


# Wishes


const OVEN := "res://assets/painted/interiors/cafe/cafe-oven-big.webp"
const SMALL_OVEN := "res://assets/painted/home/bread-oven.webp"
const SUNROOF := "res://assets/painted/interiors/shared/wall-glass-hall-sunroof.webp"
const GLASS_WALL := "res://assets/painted/interiors/greenhouse/wall-glass-hall.webp"


func give_whole_wish(academy: Academy, wish: WishData) -> void:
	for what in wish.needs:
		if what == Academy.BRICKS:
			academy.bricks += wish.needs[what]
		else:
			academy.add(what, wish.needs[what])
		while academy.give_wish(wish, what):
			pass


func stands_in(world: InteriorWorld, picture: String) -> int:
	return world._things.get_children().filter(func(node: Node) -> bool: return node is Sprite2D and node.texture and node.texture.resource_path == picture).size()


func button_with(panel: Node, text: String) -> Button:
	for button: Button in panel.find_children("*", "Button", true, false):
		if button.text == text:
			return button
	return null


func test_every_wish_is_complete() -> void:
	same(Catalog.wishes().map(func(wish: WishData) -> StringName: return wish.id), [&"cafe_big_oven", &"greenhouse_sunroof"])
	for wish in Catalog.wishes():
		same([Catalog.wish(wish.id), wish in Catalog.wishes_for(wish.building), wish.title.is_empty(), wish.ask.is_empty()], [wish, true, false, false])
		var map: InteriorData = load(Catalog.building(wish.building).interior)
		same([wish.id, map.people.any(func(person: InteriorPersonData) -> bool: return person.who == wish.keeper)], [wish.id, true])
		same([wish.id, map.tiers.any(func(tier: InteriorTierData) -> bool: return tier.tier == wish.grants_tier)], [wish.id, true])
		same(wish.gifts.keys(), wish.needs.keys())
		for what in wish.needs:
			same([what, what == Academy.BRICKS or Catalog.item(what) != null, wish.gifts[what] > 0], [what, true, true])
		same([wish.thanks.is_empty(), wish.complete_lines.is_empty()], [false, false])
		for line in wish.thanks + wish.complete_lines:
			same([line, OrdersPanel.FACES.has(QuestData.speaker(line)), QuestData.words(line).length() <= 120], [line, true, true])
	same([Catalog.recipes(&"cafe").map(func(one: RecipeData) -> StringName: return one.id), Catalog.wish(&"who")], [[&"moss_muffin", &"star_sap_tea", &"moon_berry_tart"], null])


func test_a_wish_only_takes_what_she_gives() -> void:
	var academy := make_academy()
	var cafe := academy.spot(&"cafe")
	var wish := academy.active_wish(cafe)
	same([wish, academy.can_give_wish(wish), academy.give_wish(wish, &"bricks")], [Catalog.wish(&"cafe_big_oven"), false, false])
	var told: Array = []
	academy.wish_gave.connect(func(_wish: WishData, what: StringName, count: int) -> void: told.append([what, count]))
	academy.wish_completed.connect(func(one: WishData) -> void: told.append(one.id))
	academy.bricks = 7
	academy.add(&"moss_muffin", 5)
	same([academy.next_wish_gift(wish, &"bricks"), academy.give_wish(wish, &"bricks"), academy.bricks], [5, true, 2])
	# Only what is left, and never what she doesn't have.
	same([academy.next_wish_gift(wish, &"bricks"), academy.give_wish(wish, &"bricks"), academy.give_wish(wish, &"bricks"), academy.bricks], [2, true, false, 0])
	while academy.give_wish(wish, &"moss_muffin"):
		pass
	same([academy.count(&"moss_muffin"), academy.wish_still_needs(wish, &"moss_muffin"), academy.wish_still_needs(wish, &"bricks")], [2, 0, 18])
	# Nothing is ever lost, however long it takes.
	wait_for(academy, 600)
	same([academy.wish_given(wish, &"bricks"), cafe.tier, academy.is_wish_done(wish)], [7, 1, false])
	academy.bricks = 100
	academy.add(&"star_sap", 2)
	for what: StringName in [&"star_sap", &"bricks"]:
		while academy.give_wish(wish, what):
			pass
	same([academy.bricks, cafe.tier, academy.is_wish_done(wish), academy.active_wish(cafe)], [82, 2, true, null])
	same([told[0], told[-2], told[-1], told.count(wish.id)], [[&"bricks", 5], [&"bricks", 3], wish.id, 1])
	same([academy.give_wish(wish, &"bricks"), academy.next_gift(academy.spot(&"west_bridge"), &"bricks")], [false, 0])


func test_the_sunroof_waits_for_the_greenhouse_and_the_badgers() -> void:
	var academy := make_academy()
	var house := academy.spot(&"greenhouse")
	var wish := Catalog.wish(&"greenhouse_sunroof")
	academy.bricks = 100
	same([academy.active_wish(house), academy.give_wish(wish, &"bricks")], [null, false])
	house.stage = Academy.Stage.BUILT
	same([academy.active_wish(house), academy.give_wish(wish, &"bricks")], [null, false])
	house.stage = Academy.Stage.CRACKED
	academy.home = [&"badgers"]
	same(academy.active_wish(house), null)
	house.stage = Academy.Stage.BUILT
	same([academy.active_wish(house), academy.give_wish(wish, &"bricks"), academy.bricks], [wish, true, 95])


func test_what_she_gave_for_a_wish_survives_closing_the_game() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var wish := Catalog.wish(&"cafe_big_oven")
	academy.bricks = 12
	academy.add(&"moss_muffin")
	academy.give_wish(wish, &"bricks")
	academy.give_wish(wish, &"moss_muffin")
	SaveManager.save_game()
	GameState.start_new_game()
	same(GameState.academy.wishes, {})
	same(SaveManager.load_game(), true)
	academy = GameState.academy
	same([academy.wish_given(wish, &"bricks"), academy.wish_given(wish, &"moss_muffin"), academy.bricks, academy.spot(&"cafe").tier, academy.active_wish(academy.spot(&"cafe"))], [5, 1, 7, 1, wish])
	give_whole_wish(academy, wish)
	academy.add(&"star_sap")
	academy.add(&"glow_moss")
	same(academy.make(academy.spot(&"cafe"), Catalog.recipe(&"star_sap_tea")), true)
	SaveManager.save_game()
	same([SaveManager.load_game(), GameState.academy.is_wish_done(wish), GameState.academy.spot(&"cafe").tier, GameState.academy.spot(&"cafe").queue], [true, true, 2, [Catalog.recipe(&"star_sap_tea")] as Array[RecipeData]])
	GameState.start_new_game()


func test_a_muddled_wish_in_a_save_is_tidied() -> void:
	var wish := Catalog.wish(&"cafe_big_oven")
	var read := func(text: String) -> Academy:
		var academy := make_academy()
		academy.from_save(JSON.parse_string(text))
		return academy
	for text: String in ['{}', '{"wishes":7}', '{"wishes":{"cafe_big_oven":[]}}', '{"wishes":{"who":{"done":true}}}', '{"wishes":{"cafe_big_oven":{"given":{"bricks":-4,"who":3,"star_sap":"x"},"done":"yes"}}}']:
		var academy: Academy = read.call(text)
		same([text, academy.wishes, academy.spot(&"cafe").tier], [text, {}, 1])
	var some: Academy = read.call('{"wishes":{"cafe_big_oven":{"given":{"bricks":900,"glow_gear":2,"star_sap":1},"done":false}}}')
	same([some.wishes[wish.id]["given"], some.is_wish_done(wish)], [{&"bricks": 25, &"star_sap": 1}, false])
	# With everything it came true, and the other way round. Then the building is as good as that.
	for text: String in ['{"wishes":{"cafe_big_oven":{"given":{"bricks":25,"moss_muffin":3,"star_sap":2},"done":false}}}', '{"wishes":{"cafe_big_oven":{"given":{},"done":true}},"places":{"cafe":{"tier":-3}}}']:
		var academy: Academy = read.call(text)
		same([text, academy.is_wish_done(wish), academy.spot(&"cafe").tier, academy.wish_still_needs(wish, &"bricks")], [text, true, 2, 0])


## A version 17 save from before keepers had wishes, with a muffin in the oven and a bridge half mended. Never change this text.
func test_a_version_17_save_finds_every_building_as_it_was() -> void:
	GameState.start_new_game()
	_write_save(
		'{"academy":{"at":[48.5,64.5],"basket":{"glow_moss":4,"star_sap":3},"bricks":95,"orders":[{"from":"fox","needs":{"glow_moss":3}}],"places":{"cafe":{"decoration":"","left":9.0,"planted":false,"queue":["moss_muffin"],"ready":["moss_muffin"],"stage":2},'
		+ '"greenhouse":{"decoration":"","left":14.0,"planted":true,"queue":[],"ready":[],"stage":2},"west_bridge":{"decoration":"","given":{"bricks":10},"left":0.0,"planted":false,"queue":[],"ready":[],"stage":0}},'
		+ '"sent":21,"spare":{"lamp":1},"stars":60},"asked":["academy"],"friends":[],"kinds":["twinkle"],"music":false,"rescued":["badgers"],"save_version":17,"stay_home":[]}'
	)
	same(SaveManager.load_game(), true)
	var academy := GameState.academy
	same([academy.spots.all(func(one: Academy.Spot) -> bool: return one.tier == 1), academy.wishes], [true, {}])
	same([academy.bricks, academy.stars, academy.sent, academy.basket, academy.spare], [95, 60, 21, {&"glow_moss": 4, &"star_sap": 3}, {&"lamp": 1}])
	var cafe := academy.spot(&"cafe")
	same([cafe.queue.size(), cafe.ready.size(), cafe.left, academy.spot(&"greenhouse").is_planted, academy.spot(&"west_bridge").given], [1, 1, 9.0, true, {&"bricks": 10}])
	same([academy.orders[0].from, academy.orders[0].needs], [&"fox", {&"glow_moss": 3}])
	wait_for(academy, 9.1)
	academy.collect(cafe)
	same([academy.count(&"moss_muffin"), academy.make(cafe, Catalog.recipe(&"moss_muffin")), academy.make(cafe, Catalog.recipe(&"star_sap_tea"))], [2, true, false])
	same([academy.active_wish(cafe).id, academy.active_wish(academy.spot(&"greenhouse")).id], [&"cafe_big_oven", &"greenhouse_sunroof"])
	SaveManager.save_game()
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))
	same([saved["save_version"], saved["academy"]["places"]["cafe"]["tier"], saved["academy"]["wishes"]], [18.0, 1.0, {}])
	same(OlderSaves.migrate({"save_version": 17.0, "academy": {"places": {"cafe": {"stage": 2.0}, "who": 3.0}}}, 18), {"save_version": 18.0, "academy": {"places": {"cafe": {"stage": 2.0, "tier": 1.0}, "who": 3.0}, "wishes": {}}})
	GameState.start_new_game()


## Half as much again for what grows back by itself, and twice as much as soon as something rare goes in.
func test_what_she_makes_pays_more_than_what_goes_in() -> void:
	# From an Expedition, or from a better building.
	var rare: Array[StringName] = [&"dino_pebble", &"stomp_stone", &"thorn_timber", &"moon_berry"]
	var pays := {}
	for made in Catalog.items():
		var recipe := Catalog.recipe_for(made.id)
		if not recipe:
			continue
		var goes_in := 0
		for item in recipe.needs:
			goes_in += Catalog.item(item).bricks * recipe.needs[item]
		var times := 2.0 if recipe.needs.keys().any(func(item: StringName) -> bool: return item in rare) else 1.5
		same([made.id, made.bricks], [made.id, ceili(goes_in * times)])
		pays[made.id] = made.bricks
	same(pays, {&"moss_muffin": 15, &"star_sap_tea": 23, &"glow_gear": 44, &"moon_berry_tart": 54})


func test_a_better_greenhouse_brings_moon_berries_too() -> void:
	for golden: bool in [false, true]:
		var academy := make_academy()
		academy.data.golden_chance = 1 if golden else 0
		var house := academy.spot(&"greenhouse")
		house.stage = Academy.Stage.BUILT
		var times := 2 if golden else 1
		for tier: int in [1, 2]:
			house.tier = tier
			academy.basket.clear()
			academy.plant(house)
			house.left = 0
			same([tier, academy.collect(house), academy.count(&"glow_moss"), academy.count(&"moon_berry")], [tier, true, 4 * times, 2 * times if tier == 2 else 0])
		# The beds outside go on as before.
		var bed := academy.spot(&"moss_bed_1")
		bed.tier = 2
		academy.basket.clear()
		academy.plant(bed)
		bed.left = 0
		same([academy.collect(bed), academy.basket.keys()], [true, [&"glow_moss"]])


func test_mushys_wish_never_stands_in_the_way_of_his_muffins() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.add(&"glow_moss", 2)
	academy.bricks = 30
	var world := open_cafe()
	world._process(1 / 60.0)
	# A heart from far away, and his oven from near by.
	same([world._keeper().bubble.visible, world._keeper().bubble.texture], [true, InteriorWorld.WISH])
	world._send_to(world._keeper())
	walk_on(world)
	var make := world._panel as MakePanel
	same([make != null, make._tabs.size(), button_with(make, "Make one").disabled], [true, 0, false])
	button_with(make, "Make one").pressed.emit()
	same(academy.spot(&"cafe").queue.size(), 1)
	button_with(make, "Wish").pressed.emit()
	var give := world._panel as GivePanel
	var words: Array = give.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	same(["Bricks", "Moss Muffin", "Star Sap"].all(func(called: String) -> bool: return called in words), true)
	same([give != null, give._gives.keys(), give._gives[&"bricks"].disabled, give._gives[&"star_sap"].disabled], [true, [&"bricks", &"moss_muffin", &"star_sap"], false, true])
	give._gives[&"bricks"].pressed.emit()
	give._process(0)
	same([give._counts[&"bricks"].text, give._words.text, academy.bricks], ["5/25", "Cakey and Cakey are stacking the warm stone right now!", 25])
	give._gives[&"bricks"].pressed.emit()
	same(give._words.text, "Ooh, that smells cozy already. Almost ready to bake!")
	# It is saved with every gift.
	same(JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))["academy"]["wishes"]["cafe_big_oven"]["given"], {"bricks": 10.0})
	world.free()
	GameState.start_new_game()


func test_the_big_oven_comes_while_she_looks_on() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var wish := Catalog.wish(&"cafe_big_oven")
	var world := open_cafe()
	same([stands_in(world, SMALL_OVEN), stands_in(world, OVEN)], [1, 0])
	var at := Vector2(25.5, 8.5)
	world._walker.position = at
	world._process(1 / 60.0)
	world._open_job()
	button_with(world._panel, "Wish").pressed.emit()
	give_whole_wish(academy, wish)
	same([world._panel, stands_in(world, SMALL_OVEN), stands_in(world, OVEN), world._walker.position], [null, 0, 1, at])
	var ovens := world._things.get_children().filter(func(node: Node) -> bool: return node is Sprite2D and node.texture and node.texture.resource_path == OVEN)
	same(ovens[0].get_children().any(func(node: Node) -> bool: return node is WarmLight), true)
	# She can still walk about, and never into the oven.
	same([world._walker.is_open(Vector2(26.5, 4.5)), world._walker.can_reach(Vector2(9.5, 12.5))], [false, true])
	for i in 100:
		world._process(1 / 60.0)
	same([hear_out(world), world._news.is_empty()], [["Thank you!"] as Array[String], true])
	world._process(1 / 60.0)
	# No more heart, and a tab for each of three recipes.
	same([world._keeper().bubble.visible, world._wish], [false, null])
	academy.basket = {&"star_sap": 1, &"glow_moss": 3, &"moon_berry": 2, &"moss_muffin": 1}
	world._open_job()
	var panel := world._panel as MakePanel
	same([panel._tabs.size(), button_with(panel, "Wish"), panel._recipe.id], [3, null, &"moss_muffin"])
	button_with(panel, "Make one").pressed.emit()
	for i: int in [1, 2]:
		panel._tabs[i].pressed.emit()
		button_with(panel, "Make one").pressed.emit()
	panel._process(0)
	same(academy.spot(&"cafe").queue.map(func(recipe: RecipeData) -> StringName: return recipe.id), [&"moss_muffin", &"star_sap_tea", &"moon_berry_tart"])
	same([panel._name.text, panel._needs.keys(), panel._slots[1].texture], ["Moon-berry Tart", [&"moon_berry", &"moss_muffin"], Catalog.item(&"star_sap_tea").icon])
	world._panel.close()
	wait_for(academy, 76)
	# Each waits in his bubble with a picture of its own.
	same([academy.spot(&"cafe").ready.size(), academy.spot(&"cafe").ready.all(func(item: StringName) -> bool: return SpotView.READY.has(item))], [3, true])
	world._process(1 / 60.0)
	academy.collect(academy.spot(&"cafe"))
	same([academy.count(&"star_sap_tea"), academy.count(&"moon_berry_tart")], [1, 1])
	world.free()
	same(ResourceLoader.has_cached(OVEN), false)
	# The next time it is there from the start.
	world = open_cafe()
	same([stands_in(world, SMALL_OVEN), stands_in(world, OVEN)], [0, 1])
	world.free()
	GameState.start_new_game()


func test_hartwood_wishes_for_a_sunroof_once_the_badgers_are_home() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var world := open_greenhouse()
	world._process(1 / 60.0)
	same([world._people[0].person.who, world._people[0].bubble.visible], [&"hartwood", false])
	world._talk_to(world._people[0])
	same([world._panel, hear_out(world)], [null, ["Next", "Thank you!"] as Array[String]])
	world.free()
	GameState.rescued.append(&"badgers")
	academy.home.assign(GameState.rescued)
	set_golden_chance(0)
	world = open_greenhouse()
	world._tend(world._tables[0])
	world._send_to(world._people[0])
	walk_on(world)
	same([world._panel is GivePanel, world._people[0].bubble.texture == InteriorWorld.WISH, world._tables.size()], [true, true, 8])
	same([ResourceLoader.has_cached(GLASS_WALL), ResourceLoader.has_cached(SUNROOF)], [true, false])
	# Where a new table will stand, she is moved aside.
	world._walker.position = Vector2(5.5, 23.5)
	give_whole_wish(academy, Catalog.wish(&"greenhouse_sunroof"))
	same([world._tables.size(), ResourceLoader.has_cached(GLASS_WALL), ResourceLoader.has_cached(SUNROOF)], [10, false, true])
	same([world._walker.is_open(world._walker.position), world._walker.can_reach(Vector2(28.5, 27.5)), world._floppy.walker == world._walker], [true, true, true])
	for i in 100:
		world._process(1 / 60.0)
	same(hear_out(world), ["Thank you!"] as Array[String])
	# What was growing goes on, at the new tables too.
	academy.spot(&"greenhouse").left = 0
	var table: GrowingTableView = world._tables.filter(func(one: GrowingTableView) -> bool: return one.tiles.position.x == 3)[0]
	academy.basket.clear()
	for child in world._effects.find_children("*", "Label", true, false):
		child.free()
	world._send_to(table)
	walk_on(world)
	same([academy.count(&"glow_moss"), academy.count(&"moon_berry"), world._used], [4, 2, table])
	var said: Array = world._effects.find_children("*", "Label", true, false)
	same([said.map(func(label: Label) -> String: return label.text), said[1].position.y > said[0].position.y], [["+4 Glow Moss", "+2 Moon-berries"], true])
	# And then he has his own words again.
	world._talk_to(world._people[0])
	same(hear_out(world), ["Next", "Thank you!"] as Array[String])
	world.free()
	same([ResourceLoader.has_cached(GLASS_WALL), ResourceLoader.has_cached(SUNROOF)], [false, false])
	set_golden_chance(0.1)
	GameState.start_new_game()


func test_there_is_room_around_every_table_of_the_better_greenhouse() -> void:
	var map: InteriorData = (load("res://data/interiors/greenhouse_map.tres") as InteriorData).at_tier(2)
	var open := AcademyGround.new(map).reach(map.start, [])
	same([map.tables().size(), map.walls["W"], map.walls["C"] != SUNROOF], [10, SUNROOF, true])
	var ground := AcademyGround.new(map)
	for table in map.tables():
		for y in range(table.position.y - 2, table.end.y + 2):
			for x in range(table.position.x - 2, table.end.x + 2):
				if not table.has_point(Vector2i(x, y)):
					same([x, y, ground.is_in(open, Vector2(x + 0.5, y + 0.5))], [x, y, true])


func test_the_panels_of_a_wish_fit_and_can_be_tapped() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.home = [&"badgers"]
	var cafe := academy.spot(&"cafe")
	var panels: Array[SidePanel] = []
	for wish in Catalog.wishes():
		for line in wish.thanks:
			panels.append(GivePanel.new(academy.spot(wish.building), wish))
			(panels[-1] as GivePanel).thank()
	panels.append(MakePanel.new(cafe))
	(panels[-1] as MakePanel).offer_wish()
	cafe.tier = 2
	# A later wish may come beside the tabs.
	panels.append(MakePanel.new(cafe))
	(panels[-1] as MakePanel).offer_wish()
	(panels[-1] as MakePanel).choose(Catalog.recipe(&"moon_berry_tart"))
	for panel in panels:
		panel.theme = load("res://data/theme.tres")
		add_child(panel)
		for frame in 3:
			await get_tree().process_frame
		same([panel.size.x <= SidePanel.AREA.size.x, panel.size.y <= SidePanel.AREA.size.y, panel.size], [true, true, panel.size])
		for button: Button in panel.find_children("*", "Button", true, false):
			same([button.text, button.size.x >= 64 and button.size.y >= 64], [button.text, true])
		panel.free()
	GameState.start_new_game()


# Inside the Café


func open_cafe(is_first := false) -> InteriorWorld:
	if not is_first:
		GameState.asked.append("inside:cafe")
	var world: InteriorWorld = load("res://scenes/interior_world.tscn").instantiate()
	add_child(world)
	return world


## Lets her walk until she stands still or goes out.
func walk_on(world: InteriorWorld) -> void:
	for i in 1200:
		world._process(1 / 60.0)
		if world._is_going or not world._walker.is_running() and not world._wanted:
			return


func in_cafe(world: InteriorWorld, tile: Vector2) -> Vector2:
	return world._world.get_global_transform_with_canvas() * (tile * MapWorld.TILE)


func test_every_inside_is_complete() -> void:
	var count := 0
	for spot in GameState.academy.spots:
		if not spot.data.interior:
			continue
		count += 1
		var first: InteriorData = load(spot.data.interior)
		same([first.at_tier(1), first.tiers.all(func(tier: InteriorTierData) -> bool: return tier.tier > 1)], [first, true])
		check_inside(spot, first, first)
		for tier in first.tiers:
			check_inside(spot, first.at_tier(tier.tier), first)
	same(count, 3)


## `first` is the same building before anything about it got better.
func check_inside(spot: Academy.Spot, map: InteriorData, first: InteriorData) -> void:
	var tiles := map.size()
	for y in tiles.y:
		same([y, map.ground[y].length(), map.things[y].length()], [y, tiles.x, tiles.x])
		for x in tiles.x:
			var letter := map.ground[y][x]
			same([x, y, letter in map.floors or letter in map.walls or letter in [InteriorData.TOP, MapData.BLANK]], [x, y, true])
			letter = map.things[y][x]
			if letter == ".":
				continue
			if first.tiers.any(func(tier: InteriorTierData) -> bool: return tier.pieces.has(letter)) and not map.piece(letter):
				# It comes later, and leaves nothing behind now.
				same([letter, map, map.covers(letter)], [letter, first, Vector2i.ZERO])
				continue
			same([letter, map.piece(letter) != null], [letter, true])
			# What stands is on the floor, and leaves the doorways free.
			if map.covers(letter):
				var under := map.under(x, y)
				for i in under.size.x:
					same([letter, map.ground[y][under.position.x + i] in [".", ":"]], [letter, true])
	for picture: String in map.walls.values() + map.floors.values():
		same([picture, ResourceLoader.exists(picture)], [picture, true])
	for piece in map.pieces.values():
		same([piece, ResourceLoader.exists(Catalog.interior_piece(piece).picture)], [piece, true])
	# Everybody can be reached from the door, and nobody stands in a table.
	var ground := AcademyGround.new(map)
	for tile in map.taken():
		same([tile, ground.is_free(tile)], [tile, true])
	var reached := ground.reach(map.start, map.taken())
	for person in map.people:
		same([person.who, ground.is_in(reached, person.from), OrdersPanel.FACES.has(person.who)], [person.who, true, true])
	for i in map.seats.size():
		# Friends sit behind their table, where she can't walk into them.
		same([i, ground.is_in(reached, map.seats_from[i]), ground.is_in(reached, map.seats[i])], [i, true, false])
	for line in Array(map.people.map(func(person: InteriorPersonData) -> PackedStringArray: return person.lines)).reduce(func(all: Array, lines: PackedStringArray) -> Array: return all + Array(lines), [map.hello]):
		same([line, OrdersPanel.FACES.has(QuestData.speaker(line)), QuestData.words(line).length() <= 120], [line, true, true])
	# A keeper, or tables to tend in place of one. She can stand in front of every table.
	var keepers := map.people.filter(func(person: InteriorPersonData) -> bool: return person.is_keeper).size()
	same([spot.data.id, keepers, map.seats.size()], [spot.data.id, 0 if map.tables() else 1, map.seats_from.size()])
	for table in map.tables():
		for x in range(table.position.x, table.end.x):
			same([x, ground.is_in(reached, Vector2(x + 0.5, table.end.y + 0.5))], [x, true])
	# Its keeper is in here, so not out there too.
	same([spot.data.keeper_at, spot.data.keeper_texture != null], [Vector2.ZERO, keepers > 0])


func test_she_never_walks_through_a_wall_of_the_cafe() -> void:
	var map: InteriorData = load("res://data/interiors/cafe_map.tres")
	var ground := AcademyGround.new(map)
	var reached := ground.reach(map.start, map.taken())
	for y in map.size().y:
		for x in map.size().x:
			if not map.is_floor(Vector2i(x, y)):
				same([x, y, ground.is_in(reached, Vector2(x + 0.5, y + 0.5))], [x, y, false])
	# Behind the counter, into the Kitchen, and only through the doorway.
	same([ground.is_in(reached, Vector2(4.5, 4.5)), ground.is_in(reached, Vector2(25.5, 8.5))], [true, true])
	var doorway: Array[Rect2i] = map.taken()
	doorway.append(Rect2i(18, 8, 1, 3))
	same(ground.is_in(ground.reach(map.start, doorway), Vector2(25.5, 8.5)), false)


func test_the_whole_cafe_is_on_the_screen_and_stays_still() -> void:
	GameState.start_new_game()
	var world := open_cafe()
	var stood := world._camera.position
	var sees := Rect2(stood - Vector2(1180, 820) / world._world.scale / 2, Vector2(1180, 820) / world._world.scale)
	for ledge in WallsView.ledges(world._inside):
		same([ledge, sees.encloses(ledge)], [ledge, true])
	for corner: Vector2 in [Vector2(0.5, 4.5), Vector2(29.5, 12.5), Vector2(29.5, 5.5)]:
		world._walker.position = corner
		for i in 30:
			world._process(1 / 60.0)
			world._camera._process(1 / 60.0)
		same([corner, world._camera.position.is_equal_approx(stood)], [corner, true])
	world._hud._process(1 / 60.0)
	same(world._hud._move.visible, false)
	world.free()
	GameState.start_new_game()


func test_the_door_of_the_cafe_leads_in_and_the_doormat_out_again() -> void:
	GameState.start_new_game()
	GameState.asked.append_array(["academy", "inside:cafe"])
	var academy := GameState.academy
	var cafe := academy.spot(&"cafe")
	same(academy.move(cafe, somewhere_else(academy, cafe, 6)), true)
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main._show_academy()
	var asked: Array[StringName] = []
	(main._world as AcademyWorld).interior_pressed.connect(func(building: StringName) -> void: asked.append(building))
	(main._world as AcademyWorld)._use(cafe)
	same(asked, [&"cafe"] as Array[StringName])
	main._show_interior(&"cafe")
	var world: InteriorWorld = main._world
	var left := [0]
	world.academy_pressed.connect(func() -> void: left[0] += 1)
	same([world._walker.position, world._is_on_mat(world._walker.position)], [Vector2(9.5, 13.5), true])
	# She came in on it, so standing there does nothing.
	for i in 20:
		world._process(1 / 60.0)
	same(left[0], 0)
	world._walker.go_to(Vector2(9.5, 10.5))
	walk_on(world)
	same(left[0], 0)
	world._walker.go_to(Vector2(9.5, 13.5))
	walk_on(world)
	for i in 20:
		world._process(1 / 60.0)
	same(left[0], 1)
	main._leave_building(&"cafe")
	same([main._world is AcademyWorld, academy.walker.position], [true, cafe.data.door])
	main.free()
	# A tap on the mat she stands on takes her out too.
	world = open_cafe()
	world.academy_pressed.connect(func() -> void: left[0] += 1)
	world._tap(in_cafe(world, Vector2(9.5, 13.5)))
	walk_on(world)
	same(left[0], 2)
	world.free()
	GameState.start_new_game()


func test_going_in_ten_times_leaves_the_academy_as_it_was() -> void:
	GameState.start_new_game()
	GameState.asked.append_array(["academy", "inside:cafe"])
	var academy := GameState.academy
	var grid := func() -> Array[bool]:
		var all: Array[bool] = []
		for y in Catalog.map.size().y:
			for x in Catalog.map.size().x:
				all.append(academy.walker.is_open(Vector2(x + 0.5, y + 0.5)))
		return all
	var before: Array[bool] = grid.call()
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	for i in 10:
		main._show_interior(&"cafe")
		(main._world as InteriorWorld)._walker.go_to(Vector2(22.5, 10.5))
		for frame in 10:
			main._world._process(1 / 60.0)
		main._leave_building(&"cafe")
		same([i, academy.walker.position], [i, academy.spot(&"cafe").data.door])
		await get_tree().process_frame
	same(grid.call() == before, true)
	main.free()
	GameState.start_new_game()


func test_mushy_bakes_at_his_counter() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.basket[&"glow_moss"] = 4
	var world := open_cafe()
	world._tap(in_cafe(world, world._keeper().position / MapWorld.TILE - Vector2(0, 1.5)))
	same(world._wanted, world._keeper())
	walk_on(world)
	same(world._panel is MakePanel, true)
	(world._panel as MakePanel).make_pressed.emit(Catalog.recipe(&"moss_muffin"))
	var cafe := academy.spot(&"cafe")
	same([cafe.queue.size(), academy.count(&"glow_moss")], [1, 2])
	# With the panel open it goes straight into the basket, as outside.
	wait_for(academy, 30)
	same([cafe.ready.size(), academy.count(&"moss_muffin")], [0, 1])
	# Walking away closes it. What is ready then waits in his bubble.
	academy.make(cafe, Catalog.recipe(&"moss_muffin"))
	world._walker.position = Vector2(25.5, 9.5)
	world._process(1 / 60.0)
	wait_for(academy, 30)
	world._process(1 / 60.0)
	same([world._panel, cafe.ready.size(), world._keeper().bubble.visible], [null, 1, true])
	world._send_to(world._keeper())
	walk_on(world)
	same([cafe.ready.size(), academy.count(&"moss_muffin")], [0, 2])
	world.free()
	GameState.start_new_game()


func test_cakey_and_cakey_talk_and_mushy_says_hello_once() -> void:
	GameState.start_new_game()
	var world := open_cafe(true)
	world._say_hello()
	same(world._popup != null, true)
	same(hear_out(world), ["Thank you!"] as Array[String])
	same(GameState.asked.count("inside:cafe"), 1)
	for view in world._people.filter(func(one: IndoorPersonView) -> bool: return one.person and not one.person.is_keeper):
		world._send_to(view)
		walk_on(world)
		same([view.person.who, hear_out(world)], [view.person.who, ["Next", "Thank you!"] as Array[String]])
	world.free()
	world = open_cafe()
	await get_tree().process_frame
	same(world._popup, null)
	world.free()
	GameState.start_new_game()


func test_a_friend_at_a_table_has_one_order() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.orders[0].from = &"mushy"
	academy.orders[1].from = &"fox"
	academy.orders[2].from = &"mouse"
	var world := open_cafe()
	# Mushy is behind his counter.
	same(world._guests.map(func(one: IndoorPersonView) -> bool: return one != null), [false, true, true])
	var guest := world._guests[1]
	var order := academy.orders[1]
	for item in order.needs:
		academy.basket[item] = order.needs[item]
	var bricks := academy.bricks
	world._send_to(guest)
	walk_on(world)
	var panel := world._panel as OrdersPanel
	same([panel != null, panel._sends.keys(), panel._cards.get_child_count()], [true, [1], 1])
	# Send, and nothing to swap a friend with.
	same(panel._cards.find_children("*", "Button", true, false).size(), 1)
	panel.send_pressed.emit(1)
	same([academy.bricks, academy.orders[1] == order], [bricks + order.bricks, false])
	world._process(1 / 60.0)
	same([guest.is_leaving, world._guests[1] == guest], [true, false])
	same(world._guests[1] == null or world._guests[1].order == academy.orders[1], true)
	world.free()
	GameState.start_new_game()


func test_everybody_in_the_cafe_is_large_enough_to_tap() -> void:
	GameState.start_new_game()
	GameState.academy.orders[0].from = &"mouse"
	var world := open_cafe()
	for view in world._people:
		var size := view.area().size * world._world.scale
		same([view.position, size.x >= 64, size.y >= 64], [view.position, true, true])
	var mat := world._inside.doormat.size * MapWorld.TILE * world._world.scale.x
	same(mat.x >= 64, true)
	world.free()
	GameState.start_new_game()


func test_no_picture_of_the_cafe_is_held_outside_it() -> void:
	GameState.start_new_game()
	var map: InteriorData = load("res://data/interiors/cafe_map.tres")
	var pictures: Array = map.floors.values() + map.walls.values() + [map.people[1].picture, Catalog.interior_piece(&"cafe_counter").picture]
	var is_held := func() -> bool: return pictures.any(func(path: String) -> bool: return ResourceLoader.has_cached(path))
	same(is_held.call(), false)
	var world := open_cafe()
	same(pictures.all(func(path: String) -> bool: return ResourceLoader.has_cached(path)), true)
	world.free()
	same(is_held.call(), false)
	GameState.start_new_game()


## A version 16 save from before there was an inside. The Café stands somewhere else, with a muffin in the oven.
func test_a_version_16_save_opens_the_cafe_and_comes_out_at_its_door() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.move(academy.spot(&"cafe"), somewhere_else(academy, academy.spot(&"cafe"), 6))
	var foot := academy.spot(&"cafe").data.foot
	_write_save(
		'{"academy":{"at":[48.5,64.5],"basket":{"glow_moss":4},"bricks":95,"places":{"cafe":{"decoration":"","foot":[%s,%s],"left":9.0,"planted":false,"queue":["moss_muffin"],"ready":["moss_muffin"],"stage":2}},' % [foot.x, foot.y]
		+ '"sent":21,"spare":{},"stars":60},"asked":["academy"],"friends":[],"kinds":["twinkle"],"music":false,"rescued":["badgers"],"save_version":16,"stay_home":[]}'
	)
	same(SaveManager.load_game(), true)
	academy = GameState.academy
	var cafe := academy.spot(&"cafe")
	same([cafe.data.foot, cafe.queue.size(), cafe.ready.size(), academy.bricks, SaveManager.SAVE_VERSION], [foot, 1, 1, 95, 18])
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main._show_interior(&"cafe")
	same(main._world is InteriorWorld, true)
	# Closed in here, it goes on outside. Nothing of the inside is saved but that he has said hello.
	SaveManager.save_game()
	same(JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))["academy"]["at"], [48.5, 64.5])
	main._leave_building(&"cafe")
	same([academy.walker.position, cafe.ready.size(), academy.bricks], [cafe.data.door, 1, 95])
	main.free()
	GameState.start_new_game()


# Inside Academy Hall


func open_the_hall() -> InteriorWorld:
	GameState.asked.append("inside:hall")
	var world: InteriorWorld = load("res://scenes/interior_world.tscn").instantiate()
	world.building = &"hall"
	add_child(world)
	return world


## Each letter of the Hall's map that is this piece, as the tiles under it.
func tiles_of(map: InteriorData, id: StringName) -> Array[Rect2i]:
	var all: Array[Rect2i] = []
	for y in map.size().y:
		for x in map.size().x:
			if map.pieces.get(map.things[y][x], &"") == id:
				all.append(map.under(x, y))
	return all


func test_she_walks_through_all_three_rooms_of_the_hall() -> void:
	var map: InteriorData = load("res://data/interiors/hall_map.tres")
	same([Catalog.building(&"hall").interior, map.size()], [map.resource_path, Vector2i(47, 31)])
	var ground := AcademyGround.new(map)
	var reached := ground.reach(map.start, map.taken())
	var stood: Array[Rect2i] = []
	for id in map.pieces.values():
		if Catalog.interior_piece(id).stands():
			stood.append_array(tiles_of(map, id))
	same(stood.size(), 11)
	for y in map.size().y:
		for x in map.size().x:
			if not map.is_floor(Vector2i(x, y)) or stood.any(func(under: Rect2i) -> bool: return under.has_point(Vector2i(x, y))):
				same([x, y, ground.is_in(reached, Vector2(x + 0.5, y + 0.5))], [x, y, false])
	# Every corner of the Great Hall, the Training Hall and the Entrance Hall.
	for far: Vector2 in [Vector2(0.5, 4.5), Vector2(29.5, 14.5), Vector2(31.5, 20.5), Vector2(46.5, 29.5), Vector2(0.5, 29.5), Vector2(29.5, 20.5)]:
		same([far, ground.is_in(reached, far)], [far, true])
	# Only through their own doorways.
	same(ground.is_in(ground.reach(map.start, [Rect2i(13, 16, 3, 1)]), Vector2(14.5, 10.5)), false)
	same(ground.is_in(ground.reach(map.start, [Rect2i(30, 24, 1, 3)]), Vector2(40.5, 24.5)), false)
	# Two free rows around every table, but only one behind the high table, which stands close to the back wall.
	for table in tiles_of(map, &"long_table") + tiles_of(map, &"high_table"):
		for y in range(maxi(table.position.y - 2, 4), table.end.y + 2):
			for x in range(table.position.x - 2, table.end.x + 2):
				if not table.has_point(Vector2i(x, y)):
					same([x, y, ground.is_in(reached, Vector2(x + 0.5, y + 0.5))], [x, y, true])
	# The mat lies flat, so she can stand on it.
	same(ground.is_in(reached, Vector2(39.5, 25.5)), true)


func test_the_rope_keeps_her_off_the_stairs_of_the_hall() -> void:
	var map: InteriorData = load("res://data/interiors/hall_map.tres")
	var stairs := tiles_of(map, &"stairs_up_stone")[0]
	# Right across the foot of the stairs, all the way.
	same(tiles_of(map, &"rope_barrier"), [Rect2i(stairs.position + Vector2i(0, stairs.size.y), stairs.size)] as Array[Rect2i])
	GameState.start_new_game()
	var world := open_the_hall()
	for frame in 300:
		world._walker.push(Vector2(-1, -1), 0.1)
	world._walker.go_to(Rect2(stairs).get_center())
	walk_on(world)
	same(Rect2(stairs.merge(tiles_of(map, &"rope_barrier")[0])).has_point(world._walker.position), false)
	world.free()
	GameState.start_new_game()


func test_four_banners_hang_in_the_hall_and_one_place_is_free() -> void:
	var map: InteriorData = load("res://data/interiors/hall_map.tres")
	var banners := map.pieces.values().filter(func(id: StringName) -> bool: return id.begins_with("banner"))
	same([banners.size(), banners.has(&"banner_lioness"), banners.has(&"banner_bear"), banners.has(&"banner_raven"), banners.has(&"banner_stag")], [4, true, true, true, true])
	GameState.start_new_game()
	var world := open_the_hall()
	var hanging: Array[Rect2] = []
	for node in world._flat.get_children():
		if node is Sprite2D and node.texture and "/hall/banner-" in node.texture.resource_path:
			hanging.append(node.transform * node.get_rect())
	same(hanging.size(), 4)
	# High on the wall, and a banner's width and more free between the last one and the corner.
	var last := 0.0
	for room in hanging:
		same([room, room.position.y >= 16 * MapWorld.TILE, room.end.y <= 20 * MapWorld.TILE], [room, true, true])
		last = maxf(last, room.end.x)
	same(30 * MapWorld.TILE - last > hanging[0].size.x * 1.25, true)
	world.free()
	GameState.start_new_game()


func test_olivia_opens_her_quest_book_inside_the_hall() -> void:
	GameState.start_new_game()
	hear_stories()
	var world := open_the_hall()
	same([world._keeper().person.who, world._keeper().order], [&"olivia", null])
	world._tap(in_cafe(world, world._keeper().position / MapWorld.TILE - Vector2(0, 1.5)))
	walk_on(world)
	var book := world._panel as QuestPanel
	same([book != null, book.chosen.number], [true, 1])
	# It stays open where she stands, and closes once she walks away.
	world._process(1 / 60.0)
	same(world._panel, book)
	world._walker.position = Vector2(5.5, 27.5)
	world._process(1 / 60.0)
	same(world._panel, null)
	# A task that is done is read again, and then the book is back.
	finish_quest(1)
	world._send_to(world._keeper())
	walk_on(world)
	book = world._panel
	book.chosen = Catalog.quests()[0]
	book._press()
	same(hear_out(world).size(), 6)
	same([(world._panel as QuestPanel).chosen.number, world._panel_at], [1, world._walker.position])
	# The button opens the other book, which leaves no panel behind it.
	world._open_quest_book()
	same([world._popup is QuestBookPopup, world._panel], [true, null])
	world.free()
	GameState.start_new_game()


func test_olivia_says_what_to_rebuild_when_the_quest_book_is_done() -> void:
	bridge_task(0, 0)
	GameState._mark_quest(Catalog.quests()[5], true)
	GameState.academy.spot(&"west_bridge").stage = Academy.Stage.BUILT
	same(GameState.current_quest(), null)
	var world := open_the_hall()
	world._open_job()
	var book: QuestPanel = world._panel
	same([book.chosen, book._help.text, book._help.text.is_empty()], [null, world._advice(), false])
	world.free()
	GameState.start_new_game()


func test_show_me_inside_the_hall_leads_on_outside() -> void:
	GameState.start_new_game()
	hear_stories()
	GameState.asked.append_array(["academy", "inside:hall"])
	var academy := GameState.academy
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main._show_interior(&"hall")
	var world: InteriorWorld = main._world
	world._process(1 / 60.0)
	same(world._hud.hints._hint, "")
	world._send_to(world._keeper())
	walk_on(world)
	var book: QuestPanel = world._panel
	book.chosen = Catalog.quests()[2]
	book._press()
	world._process(1 / 60.0)
	same([world._panel, world.guide, world._hud.hints._hint], [null, academy.spot(&"portal"), "Step outside, then follow the arrow to the Portal Circle"])
	# Over the doormat, as she would go.
	world._walker.go_to(Vector2(14.5, 30.5))
	walk_on(world)
	same([world._is_going, main._curtain.visible], [true, true])
	# The curtain closes first.
	for i in 2000:
		if main._world is AcademyWorld:
			break
		await get_tree().process_frame
	var outside := main._world as AcademyWorld
	same(outside != null, true)
	if not outside:
		main.free()
		return
	outside._teach()
	same([outside.guide, outside._arrow.visible, outside._hud.hints._hint], [academy.spot(&"portal"), true, "Follow the arrow to the Portal Circle"])
	main.free()
	GameState.start_new_game()


func test_commander_india_talks_and_olivia_says_hello_once() -> void:
	GameState.start_new_game()
	var world := open_the_hall()
	GameState.asked.erase("inside:hall")
	world._say_hello()
	same([hear_out(world), GameState.asked.count("inside:hall")], [["Thank you!"] as Array[String], 1])
	var india: IndoorPersonView = world._people.filter(func(view: IndoorPersonView) -> bool: return view.person.who == &"prof_kinetic")[0]
	world._send_to(india)
	walk_on(world)
	same([OrdersPanel.name_of(&"prof_kinetic"), hear_out(world)], ["Commander India", ["Next", "Thank you!"] as Array[String]])
	# Everybody is large enough to tap, and so is the doormat.
	for view in world._people:
		var size := view.area().size * world._world.scale
		same([view.person.who, size.x >= 64, size.y >= 64], [view.person.who, true, true])
	same(world._inside.doormat.size.x * MapWorld.TILE * world._world.scale.x >= 64, true)
	world.free()
	world = open_the_hall()
	await get_tree().process_frame
	same(world._popup, null)
	world.free()
	GameState.start_new_game()


func test_the_hall_door_fades_and_its_hearth_glows() -> void:
	GameState.start_new_game()
	var world := open_the_hall()
	same(world._doors.size(), 1)
	for look: Array in [[Vector2(14.5, 27.5), false], [Vector2(14.5, 17.5), true], [Vector2(14.5, 8.5), false]]:
		world._walker.position = look[0]
		world._process(1 / 60.0)
		for i in 30:
			world._doors[0]._process(1 / 60.0)
		same([look[0], world._doors[0].modulate.a < 0.5], look)
	var hearths := world._things.get_children().filter(func(node: Node) -> bool: return node is Sprite2D and node.texture and "great-hearth" in node.texture.resource_path)
	same([hearths.size(), hearths[0].get_children().any(func(node: Node) -> bool: return node is WarmLight)], [1, true])
	world.free()
	GameState.start_new_game()


func test_no_picture_of_the_hall_is_held_outside_it() -> void:
	GameState.start_new_game()
	var map: InteriorData = load("res://data/interiors/hall_map.tres")
	var pictures: Array = map.floors.values() + map.walls.values()
	for id in map.pieces.values():
		pictures.append(Catalog.interior_piece(id).picture)
	same(pictures.all(func(path: String) -> bool: return "/interiors/hall/" in path or "/interiors/shared/" in path), true)
	var is_held := func() -> bool: return pictures.any(func(path: String) -> bool: return ResourceLoader.has_cached(path))
	same([pictures.size(), is_held.call()], [23, false])
	var world := open_the_hall()
	same(pictures.all(func(path: String) -> bool: return ResourceLoader.has_cached(path)), true)
	world.free()
	same(is_held.call(), false)
	GameState.start_new_game()


## A version 17 save from before the Hall had an inside, where it stands somewhere else. Never change this text.
func test_a_version_17_save_walks_into_the_hall_and_out_of_its_door() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var by := somewhere_else(academy, academy.spot(&"hall"), 1)
	same([by != Vector2i.ZERO, academy.move(academy.spot(&"hall"), by)], [true, true])
	var foot := academy.spot(&"hall").data.foot
	_write_save(
		'{"academy":{"at":[48.5,64.5],"basket":{"glow_moss":4},"bricks":95,"places":{"hall":{"decoration":"","foot":[%s,%s],"left":0.0,"planted":false,"queue":[],"ready":[],"stage":2}},' % [foot.x, foot.y]
		+ '"sent":21,"spare":{},"stars":60},"asked":["academy"],"friends":[],"kinds":["twinkle"],"music":false,"rescued":["badgers"],"save_version":17,"stay_home":[]}'
	)
	same([SaveManager.load_game(), SaveManager.SAVE_VERSION], [true, 18])
	academy = GameState.academy
	var hall := academy.spot(&"hall")
	same([hall.data.foot, academy.bricks], [foot, 95])
	var main: Node2D = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main._show_academy()
	var asked: Array[StringName] = []
	(main._world as AcademyWorld).interior_pressed.connect(func(building: StringName) -> void: asked.append(building))
	(main._world as AcademyWorld)._use(hall)
	same(asked, [&"hall"] as Array[StringName])
	# The button outside still opens the book where she is.
	(main._world as AcademyWorld)._press_quest_book()
	same(main._world._panel is QuestPanel, true)
	main._show_interior(&"hall")
	(main._world as InteriorWorld)._say_hello()
	hear_out(main._world)
	(main._world as InteriorWorld)._open_job()
	same(main._world._panel is QuestPanel, true)
	# Closed in here, it goes on outside. Only that she heard the hello is new.
	SaveManager.save_game()
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))
	same([saved["save_version"], saved["academy"]["at"], "inside:hall" in saved["asked"]], [18.0, [48.5, 64.5], true])
	main._leave_building(&"hall")
	same([main._world is AcademyWorld, academy.walker.position, hall.data.door], [true, hall.data.door, Catalog.building(&"hall").door + Vector2(by)])
	main.free()
	same([SaveManager.load_game(), GameState.academy.spot(&"hall").data.foot, "inside:hall" in GameState.asked], [true, foot, true])
	GameState.start_new_game()


# Decorating her room


func new_cottage(bricks := 0) -> Cottage:
	var academy := make_academy()
	academy.bricks = bricks
	return Cottage.new(Catalog.room, academy)


func piece(id: StringName) -> FurnitureData:
	return Catalog.furniture(id)


func has_piece(cottage: Cottage, id: StringName) -> Room.Place:
	for place in cottage.room.places:
		if place.data.id == id:
			return place
	return null


## Both gifts are in the room, so no hint invites her any more.
func unpack() -> void:
	GameState.cottage.put_down(piece(&"braided_rug"), Vector2i(8, 3))
	GameState.cottage.put_down(piece(&"moss_pot"), Vector2i(13, 0))


func test_every_piece_and_paper_is_complete() -> void:
	same([Catalog.all_furniture().size(), Catalog.papers().size()], [51, 16])
	var price := 0
	for kind in Catalog.all_furniture():
		same([kind.id, kind.display_name.is_empty(), kind.about.is_empty(), ResourceLoader.exists(kind.picture), kind.cost >= 0], [kind.id, false, false, true, true])
		var is_hers := Catalog.room.pieces.has(kind.id) or Catalog.room.gifts.has(kind.id)
		same([kind.id, kind.cost == 0], [kind.id, is_hers])
		price += kind.cost
		# The picture stays within the squares it takes, but for a pixel or two.
		var size := Art.size(load(kind.picture)) / HomeWorld.SQUARE
		same([kind.id, size.x <= kind.size.x + 0.05], [kind.id, true])
		if kind.place != FurnitureData.Place.STANDS:
			same([kind.id, size.y <= kind.size.y + 0.05], [kind.id, true])
	for paper in Catalog.papers():
		same([paper.id, paper.display_name.is_empty(), ResourceLoader.exists(paper.picture), ResourceLoader.exists(paper.swatch)], [paper.id, false, true, true])
		price += paper.cost
	same(price, 695)


func test_every_piece_and_paper_has_a_number_and_kind_words_of_its_own() -> void:
	var unkind := RegEx.create_from_string("(?i)\\b(kill|damage|health|death)")
	var numbers: Array[Array] = [[], []]
	var ids: Array[StringName] = []
	for kind in Catalog.all_furniture():
		same([kind.id, kind.id in ids, kind.number in numbers[0], kind.size.x >= 1 and kind.size.y >= 1], [kind.id, false, false, true])
		same([kind.id, unkind.search(kind.display_name + " " + kind.about) == null], [kind.id, true])
		ids.append(kind.id)
		numbers[0].append(kind.number)
	for paper in Catalog.papers():
		same([paper.id, paper.id in ids, paper.number in numbers[1], unkind.search(paper.display_name) == null, paper.cost >= 0], [paper.id, false, false, true, true])
		ids.append(paper.id)
		numbers[1].append(paper.number)
	# The rooms' own sets come last, in the order of the rooms.
	same([numbers[0].slice(-24), numbers[1].slice(-6)], [range(32, 56), range(11, 17)])
	same(SaveManager.SAVE_VERSION, 18)


func test_the_new_rooms_are_as_she_left_them() -> void:
	GameState.start_new_game()
	mend_cottage()
	GameState.academy.bricks = 1000
	var cottage := GameState.cottage
	var sets: Dictionary[StringName, Vector2i] = {
		&"plush_sofa": Vector2i(8, 1), &"large_floral_rug": Vector2i(8, 2), &"soup_pot_shelf": Vector2i(8, -2), &"tall_wardrobe": Vector2i(9, 4)
	}
	for id in sets:
		same([id, cottage.put_down(piece(id), sets[id]) != null], [id, true])
	same([cottage.show_paper(Catalog.paper(&"kitchen_sage")), cottage.show_paper(Catalog.paper(&"slate_stone"))], [true, true])
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	for id in sets:
		same([id, has_piece(GameState.cottage, id).area.position], [id, sets[id]])
	same([GameState.cottage.wall, GameState.cottage.floor, GameState.academy.bricks], [&"kitchen_sage", &"slate_stone", 1000 - 25 - 15 - 10 - 20 - 10 - 15])
	GameState.start_new_game()


func test_two_of_the_same_sort_never_overlap() -> void:
	var cottage := new_cottage(500)
	var room := cottage.room
	var fits := Room.Fit.FITS
	var no_room := Room.Fit.NO_ROOM
	# A chair on the bed, off the floor and up the wall. A rug under the bed. A clock behind it, and on the window.
	same([room.fit(piece(&"wooden_chair"), Vector2i(3, 1)), room.fit(piece(&"tea_table"), Vector2i(13, 2)), room.fit(piece(&"wooden_chair"), Vector2i(9, -1))], [no_room, no_room, no_room])
	same([room.fit(piece(&"braided_rug"), Vector2i(1, 0)), room.fit(piece(&"wall_clock"), Vector2i(2, -1)), room.fit(piece(&"wall_clock"), Vector2i(5, -2))], [fits, fits, no_room])
	same([room.fit(piece(&"wall_clock"), Vector2i(9, 0)), room.fit(piece(&"window_wide"), Vector2i(12, -4)), room.fit(piece(&"window_wide"), Vector2i(11, -4))], [no_room, no_room, fits])
	# Rugs may lie in a doorway and nothing else may. Nothing at all covers the doormat.
	for way in room.data.kept_free:
		same([way, room.fit(piece(&"wooden_chair"), way.position)], [way, Room.Fit.BLOCKS_THE_WAY])
	same([room.fit(piece(&"braided_rug"), Vector2i(6, 0)), room.fit(piece(&"braided_rug"), Vector2i(5, 4))], [fits, no_room])
	for x in [6, 7]:
		same(room.fit(piece(&"wooden_chair"), Vector2i(x, 5)), Room.Fit.BLOCKS_THE_WAY)
	# Two rugs, and a chair on one. It can move one square, over where it is now.
	same([cottage.put_down(piece(&"braided_rug"), Vector2i(8, 2)) != null, cottage.put_down(piece(&"star_rug"), Vector2i(10, 3))], [true, null])
	var table := cottage.put_down(piece(&"tea_table"), Vector2i(8, 2))
	same([cottage.move(table, Vector2i(9, 2)), table.area.position], [true, Vector2i(9, 2)])
	# She walks over the rug and around the table.
	same([room.walker.is_open(Vector2(8.4, 2.5)), room.walker.is_open(Vector2(10, 2.5))], [true, false])


func test_every_corner_can_be_used() -> void:
	var cottage := new_cottage(500)
	for at: Vector2i in [Vector2i(0, 0), Vector2i(13, 0), Vector2i(0, 5), Vector2i(13, 5)]:
		var pot := cottage.put_down(piece(&"fern_pot"), at)
		same([at, pot != null and cottage.room.walker.can_reach(cottage.room.beside(pot))], [at, true])


func test_no_arrangement_traps_floppy() -> void:
	var cottage := new_cottage(5000)
	var room := cottage.room
	# A wall of chairs in front of the doormat, one after the other.
	var put: Array[bool] = []
	for at: Vector2i in [Vector2i(5, 5), Vector2i(8, 5), Vector2i(5, 4), Vector2i(8, 4), Vector2i(6, 4), Vector2i(7, 4)]:
		put.append(cottage.put_down(piece(&"wooden_chair"), at) != null)
	same(put, [true, true, true, true, true, false])
	same(room.fit(piece(&"wooden_chair"), Vector2i(7, 4)), Room.Fit.BLOCKS_THE_WAY)
	# Whatever she does, every doorway and every piece can be reached.
	var random := RandomNumberGenerator.new()
	random.seed = 5
	var kinds := Catalog.all_furniture().filter(func(kind: FurnitureData) -> bool: return kind.cost > 0)
	for round in 4:
		cottage = new_cottage(50000)
		room = cottage.room
		for i in 120:
			var at := Vector2i(random.randi_range(0, 13), random.randi_range(-4, 5))
			if i % 3 == 2:
				cottage.move(room.places[random.randi() % room.places.size()], at)
			else:
				cottage.put_down(kinds[random.randi() % kinds.size()], at)
		room.come_in()
		var taken := 0
		for place in room.places:
			if place.data.place == FurnitureData.Place.STANDS:
				taken += 1
				same([round, place.data.id, room.walker.can_reach(room.beside(place)), place.area.intersects(room.data.doormat)], [round, place.data.id, true, false])
		same(taken > 8, true)
		for way in room.data.kept_free:
			same([round, way, room.walker.can_reach(Rect2(way).get_center().clamp(Vector2(0.625, 0.375), Vector2(13.375, 5.625)))], [round, way, true])


func test_each_piece_is_paid_for_once() -> void:
	var cottage := new_cottage(22)
	var bricks := func() -> int: return cottage._academy.bricks
	var chair := piece(&"cozy_armchair")
	# Nothing for one that doesn't fit.
	same([cottage.put_down(chair, Vector2i(1, 0)), bricks.call(), cottage.can_undo()], [null, 22, false])
	var place := cottage.put_down(chair, Vector2i(8, 2))
	same([place != null, bricks.call()], [true, 7])
	# Away and back again is free. A second one isn't, and she has too few.
	cottage.put_away(place)
	same([cottage.tray[&"cozy_armchair"], cottage.can_take(chair)], [1, true])
	same([cottage.put_down(chair, Vector2i(9, 2)) != null, bricks.call(), cottage.tray.has(&"cozy_armchair")], [true, 7, false])
	same([cottage.can_take(chair), cottage.put_down(chair, Vector2i(3, 3)), bricks.call()], [false, null, 7])
	# Gifts have no price, so there is only one of each.
	same([cottage.put_down(piece(&"moss_pot"), Vector2i(5, 3)) != null, bricks.call(), cottage.can_take(piece(&"moss_pot"))], [true, 7, false])
	# A wallpaper is paid for once as well.
	cottage._academy.bricks = 12
	var stripes := Catalog.paper(&"blue_stripes")
	same([cottage.show_paper(stripes), cottage.wall, bricks.call()], [true, &"blue_stripes", 2])
	same([cottage.show_paper(stripes), cottage.show_paper(Catalog.paper(&"cream_plaster")), cottage.show_paper(stripes), bricks.call()], [false, true, true, 2])
	same([cottage.show_paper(Catalog.paper(&"soft_check")), cottage.floor], [false, &"warm_plank"])


func test_undo_goes_back_step_by_step_and_returns_the_bricks() -> void:
	var cottage := new_cottage(40)
	var was: Array[String] = []
	var now := func() -> String: return JSON.stringify([cottage.to_save(), cottage._academy.bricks])
	var steps: Array[Callable] = [
		func() -> void: cottage.put_down(piece(&"bookshelf"), Vector2i(8, 1)),
		func() -> void: cottage.move(has_piece(cottage, &"bookshelf"), Vector2i(9, 2)),
		func() -> void: cottage.show_paper(Catalog.paper(&"soft_check")),
		func() -> void: cottage.put_away(has_piece(cottage, &"starter_bed")),
		func() -> void: cottage.put_down(piece(&"starter_bed"), Vector2i(2, 2)),
		func() -> void: cottage.put_down(piece(&"wall_clock"), Vector2i(1, -4)),
		func() -> void: cottage.put_away(has_piece(cottage, &"bookshelf")),
	]
	for step in steps:
		was.append(now.call())
		step.call()
		same(now.call() != was[-1], true)
	same(cottage._academy.bricks, 5)
	var paid: Array[int] = []
	while cottage.can_undo():
		paid.append(cottage.undo())
		same(now.call(), was.pop_back())
	same([paid, cottage.undo(), was.size(), cottage._academy.bricks], [[0, 5, 0, 0, 15, 0, 15] as Array[int], -1, 0, 40])
	# Not further back than when she tapped Decorate.
	cottage.put_down(piece(&"bookshelf"), Vector2i(8, 1))
	cottage.start_decorating()
	same(cottage.can_undo(), false)


func test_a_tapped_card_lands_on_the_first_free_place() -> void:
	var cottage := new_cottage(500)
	same(cottage.room.first_free(piece(&"wooden_chair")), Vector2i(0, 0))
	# The rug isn't hidden under the bed, and the garland has all of the wall.
	same([cottage.room.first_free(piece(&"braided_rug")), cottage.room.first_free(piece(&"leaf_garland"))], [Vector2i(4, 0), Vector2i(0, -4)])
	cottage = new_cottage(50000)
	var clock := piece(&"wall_clock")
	for i in 56 - 4:
		cottage.put_down(clock, cottage.room.first_free(clock))
	same(cottage.room.first_free(clock), null)


## The card of this piece or paper, with its tab open.
func card_of(world: HomeWorld, id: StringName) -> DecorTray.Card:
	for tab: DecorTray.Tab in DecorTray.Tab.values():
		world._tray.open_tab(tab)
		for card in world._tray._cards:
			if (card.kind.id if card.kind else card.paper.id) == id:
				return card
	return null


## Down at the first point, through the others, and up at the last. On the screen.
func pull_in_room(world: HomeWorld, points: Array[Vector2], canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.position = points[0]
	event.pressed = true
	world._input(event)
	world._unhandled_input(event)
	for point in points.slice(1):
		var drag := InputEventScreenDrag.new()
		drag.position = point
		world._input(drag)
	var up := InputEventScreenTouch.new()
	up.position = points[-1]
	up.canceled = canceled
	world._input(up)


func open_decorating(bricks: int) -> HomeWorld:
	GameState.start_new_game()
	GameState.academy.bricks = bricks
	GameState.calm = true
	var world := open_home()
	world._start_decorating()
	pass_home(world, 1)
	return world


func close_decorating(world: HomeWorld) -> void:
	world.free()
	GameState.calm = false
	GameState.start_new_game()


func test_she_pulls_taps_moves_and_puts_away() -> void:
	var world := open_decorating(20)
	var cottage := GameState.cottage
	same([world._room.walker.position, world._world.position.y], [Vector2(7, 5.5), world._low_y - HomeWorld.UP])
	# Pulled up into the room, where its middle is under her finger.
	var card := card_of(world, &"wooden_chair").get_global_rect().get_center()
	pull_in_room(world, [card, card + Vector2(2, -30), in_room(world, Vector2(9.5, 2.2))])
	var chair := has_piece(cottage, &"wooden_chair")
	same([chair.area.position, GameState.academy.bricks, world._views[chair].get_parent()], [Vector2i(9, 2), 15, world._things])
	# On amber it goes back to the tray and costs nothing.
	pull_in_room(world, [card, card + Vector2(2, -30), in_room(world, Vector2(2.5, 0.8))])
	same([world._hud.hints._words.text, GameState.academy.bricks], ["Something is in the way", 15])
	world._decorate.settle()
	same(cottage.room.places.size(), 4)
	# Moved, and let go where it can't be.
	pull_in_room(world, [in_room(world, Vector2(9.5, 2.6)), in_room(world, Vector2(4.5, 3.6))])
	same(chair.area.position, Vector2i(4, 3))
	pull_in_room(world, [in_room(world, Vector2(4.5, 3.6)), in_room(world, Vector2(6.5, 5.6))])
	same([world._hud.hints._words.text, chair.area.position], ["Floppy needs to get past", Vector2i(4, 3)])
	# A finger that is taken away changes nothing.
	pull_in_room(world, [in_room(world, Vector2(4.5, 3.6)), in_room(world, Vector2(9.5, 3.6))], true)
	world._decorate.settle()
	same([chair.area.position, world._views[chair].square], [Vector2i(4, 3), Vector2(4, 3)])
	# Onto the tray, and with Undo back again.
	pull_in_room(world, [in_room(world, Vector2(4.5, 3.6)), world._hud.page.position + Vector2(700, 760)])
	same([has_piece(cottage, &"wooden_chair"), cottage.tray[&"wooden_chair"], world._views.has(chair)], [null, 1, false])
	world._decorate.undo()
	same([has_piece(cottage, &"wooden_chair"), cottage.tray.has(&"wooden_chair"), world._views.has(chair)], [chair, false, true])
	var shift := world._hud.page.position
	# A swipe along the cards only scrolls them. A tap puts one in the first free place.
	pull_in_room(world, [shift + Vector2(800, 750), shift + Vector2(700, 748), shift + Vector2(600, 600)])
	same([world._tray._row.position.x < -100, cottage.room.places.size()], [true, 4])
	var pot := card_of(world, &"moss_pot").get_global_rect().get_center()
	pull_in_room(world, [pot, pot])
	same([has_piece(cottage, &"moss_pot").area.position, cottage.tray.has(&"moss_pot")], [Vector2i(0, 0), false])
	# Too few Bricks.
	GameState.academy.bricks = 2
	pull_in_room(world, [card, card])
	same([world._hud.hints._words.text, GameState.academy.bricks, cottage.room.places.size()], ["A few more Bricks first", 2, 5])
	same(_events, [] as Array[String])
	world._stop_decorating()
	same([world._world.position.y, world._tray, world._decorate.is_on], [world._low_y, null, false])
	close_decorating(world)


func test_she_hangs_lays_and_papers() -> void:
	var world := open_decorating(60)
	var cottage := GameState.cottage
	var card := card_of(world, &"star_rug").get_global_rect().get_center()
	pull_in_room(world, [card, card + Vector2(0, -30), in_room(world, Vector2(3, 1))])
	card = card_of(world, &"window_wide").get_global_rect().get_center()
	pull_in_room(world, [card + Vector2(30, 0), card + Vector2(30, -40)])
	world._decorate.settle()
	world._tray.scroll(-600)
	card = world._tray._cards.filter(func(one: DecorTray.Card) -> bool: return one.kind.id == &"window_wide")[0].get_global_rect().get_center()
	pull_in_room(world, [card, card + Vector2(0, -30), in_room(world, Vector2(9.5, -3))])
	var rug := has_piece(cottage, &"star_rug")
	var window := has_piece(cottage, &"window_wide")
	same([rug.area.position, world._views[rug].get_parent(), window.area.position, world._views[window].get_parent()], [Vector2i(2, 0), world._rugs, Vector2i(8, -4), world._hung])
	world._decorate._tap_card(card_of(world, &"rose_blossom"))
	world._decorate._tap_card(card_of(world, &"pale_plank"))
	same([world._wall.texture.resource_path, world._floor.texture.resource_path, GameState.academy.bricks], [Catalog.paper(&"rose_blossom").picture, Catalog.paper(&"pale_plank").picture, 15])
	world._decorate.undo()
	same([world._floor.texture.resource_path, GameState.academy.bricks], [Catalog.paper(&"warm_plank").picture, 30])
	world._stop_decorating()
	# Outside decorating a window hops and tells about itself, and a rug is only floor.
	var view := world._views[window]
	tap_room(world, view.area().get_center() / HomeWorld.SQUARE)
	pass_home(world, 5)
	same([world._about, absf(world._room.walker.position.x - 9.5) < 0.3, world._room.walker.position.y < 1], [window.data.about, true, true])
	cottage.put_down(piece(&"braided_rug"), Vector2i(8, 3))
	world._lay_out()
	tap_room(world, Vector2(9.5, 4))
	pass_home(world, 5)
	same([world._about, world._room.walker.position.distance_to(Vector2(9.5, 4)) < 0.1], ["", true])
	close_decorating(world)


func test_everything_in_the_tray_is_large_enough() -> void:
	var world := open_decorating(7)
	for i in 3:
		await get_tree().process_frame
	var buttons: Array[Rect2] = []
	for button: Button in world._tray.find_children("*", "Button", true, false):
		buttons.append(button.get_global_rect())
		same([button.text, button.size.x >= 64 and button.size.y >= 64], [button.text, true])
	buttons.append(world._tray._strip.get_global_rect())
	for i in buttons.size():
		same([i, Rect2(Vector2.ZERO, Vector2(1180, 820)).encloses(Rect2(buttons[i].position - world._hud.page.position, buttons[i].size))], [i, true])
		for other in buttons.slice(i + 1):
			same([i, buttons[i].intersects(other)], [i, false])
	for tab: DecorTray.Tab in DecorTray.Tab.values():
		world._tray.open_tab(tab)
		await get_tree().process_frame
		for card in world._tray._cards:
			var inside: Control = card.get_child(0)
			same([card.get_index(), card.size.x >= 64, inside.get_combined_minimum_size().x <= card.size.x, inside.get_combined_minimum_size().y <= card.size.y], [card.get_index(), true, true, true])
	same([world._hud._gear.visible, world._hud._move.visible, world._hud._bricks.is_visible_in_tree()], [false, false, true])
	close_decorating(world)


func test_the_hint_goes_once_she_unpacks_a_gift() -> void:
	GameState.start_new_game()
	var world := open_home()
	pass_home(world, 0.1)
	same(world._hud.hints._hint, HomeWorld.INVITE)
	GameState.cottage.put_down(piece(&"moss_pot"), Vector2i(4, 3))
	pass_home(world, 0.1)
	same(world._hud.hints._hint, "")
	world.free()
	GameState.start_new_game()


func test_her_room_is_as_she_left_it() -> void:
	var world := open_decorating(60)
	var cottage := GameState.cottage
	var wait_for_card := card_of(world, &"wooden_chair").get_global_rect().get_center()
	pull_in_room(world, [wait_for_card, wait_for_card + Vector2(0, -30), in_room(world, Vector2(9.5, 2.2))])
	world._decorate._tap_card(card_of(world, &"green_ferns"))
	# Closed in the middle of decorating, with one more in her hand. Every change saved itself.
	var before := JSON.stringify(cottage.to_save())
	world._decorate.take(in_room(world, Vector2(9.5, 2.6)), world._views[has_piece(cottage, &"wooden_chair")], has_piece(cottage, &"wooden_chair"))
	world._decorate.drag(in_room(world, Vector2(3.5, 4.6)))
	same(SaveManager.load_game(), true)
	same([JSON.parse_string(JSON.stringify(GameState.cottage.to_save())), GameState.academy.bricks], [JSON.parse_string(before), 45])
	world.free()
	GameState.calm = false
	# Out, the cottage somewhere else, and in again.
	var academy := GameState.academy
	academy.move(mend_cottage(), somewhere_else(academy, academy.spot(&"cottage"), 6))
	world = open_home()
	same([world._views.size(), world._wall.texture.resource_path], [4, Catalog.paper(&"green_ferns").picture])
	world.free()
	GameState.start_new_game()


func test_a_version_12_save_has_her_room_and_two_gifts() -> void:
	same(SaveManager.SAVE_VERSION, 18)
	for stage: int in [0, 2]:
		_write_save(
			'{"academy":{"at":[48.0,34.0],"basket":{"moss_muffin":2.0},"bricks":15,"places":{"cottage":{"left":0.0,"stage":%d}},"sent":9,"stars":9},' % stage
			+ '"asked":["academy"],"battle":{},"friends":[],"kinds":["twinkle"],"names":{},"rescued":["badgers"],"save_version":12,"skills":["bunny_hop"]}'
		)
		same(SaveManager.load_game(), true)
		var cottage := GameState.cottage
		var there := cottage.room.places.map(func(place: Room.Place) -> Array: return [place.data.id, place.area.position])
		same(there, [[&"starter_bed", Vector2i(1, 0)], [&"wardrobe_chest", Vector2i(11, 0)], [&"window_round_top", Vector2i(4, -3)]])
		same([cottage.tray, cottage.wall, cottage.floor, cottage.papers], [{&"braided_rug": 1, &"moss_pot": 1} as Dictionary[StringName, int], &"cream_plaster", &"warm_plank", [&"cream_plaster", &"warm_plank"] as Array[StringName]])
		same([GameState.academy.spot(&"cottage").stage, GameState.academy.bricks, GameState.academy.count(&"moss_muffin"), GameState.academy.stars, GameState.rescued, GameState.skills], [stage, 15, 2, 9, [&"badgers"] as Array[StringName], [&"bunny_hop"] as Array[StringName]])
	GameState.start_new_game()


func test_a_muddled_room_loses_nothing_she_owns() -> void:
	var load_home := func(home: String) -> Cottage:
		_write_save('{"academy":{},"friends":[],"save_version":13,"home":%s}' % home)
		same([home, SaveManager.load_game()], [home, true])
		return GameState.cottage
	var cottage: Cottage = load_home.call(
		'{"rooms":{"center":{"wall":"evening_stars","floor":"rose_blossom","furniture":['
		+ '{"id":"starter_bed","x":1,"y":0},{"id":"wooden_chair","x":2,"y":1},{"id":"tea_table","x":40,"y":2},{"id":"star_lamp"},'
		+ '{"id":"throne","x":5,"y":3},7,{"id":"wall_clock","x":"a","y":-2},{"id":"wardrobe_chest","x":6,"y":5}]}},'
		+ '"tray":{"wooden_chair":2,"throne":4,"moss_pot":-3,"braided_rug":"x"},"papers":["soft_check","velvet",9]}'
	)
	same(cottage.room.places.map(func(place: Room.Place) -> StringName: return place.data.id), [&"starter_bed"])
	same(cottage.tray, {&"wooden_chair": 3, &"tea_table": 1, &"star_lamp": 1, &"wall_clock": 1, &"wardrobe_chest": 1} as Dictionary[StringName, int])
	same([cottage.wall, cottage.floor, cottage.papers], [&"evening_stars", &"warm_plank", [&"cream_plaster", &"warm_plank", &"soft_check", &"evening_stars"] as Array[StringName]])
	# Without anything that makes sense it is the room from the start.
	for home: String in ["{}", "[]", '{"rooms":3,"tray":[],"papers":{}}', '{"rooms":{"center":{"furniture":"x"}}}']:
		cottage = load_home.call(home)
		same([home, cottage.room.places.size(), cottage.has_all_gifts()], [home, 3, true])
	GameState.start_new_game()


# The wings of Floppy's Cottage


## The Badgers are home, she has plenty, and the cottage stands where a wing fits on either side.
func ready_for_wings() -> Academy.Spot:
	GameState.start_new_game()
	var academy := GameState.academy
	var cottage := mend_cottage()
	GameState.rescued.assign([&"badgers"])
	academy.home.assign([&"badgers"])
	academy.bricks = 100
	academy.add(&"stomp_stone", 2)
	academy.add(&"thorn_timber", 3)
	for y in range(-40, 41):
		for x in range(-40, 41):
			var by := Vector2i(x, y)
			if academy.fit(cottage, by) != Academy.Fit.FITS:
				continue
			cottage.stand(by)
			var both := academy.can_fit_cottage_wing(Cottage.WEST_WING.merge(Cottage.EAST_WING))
			cottage.stand(Vector2i.ZERO)
			if both == Academy.Fit.FITS:
				same(academy.move(cottage, by), true)
				return cottage
	same("a place with room for both wings", "found")
	return cottage


func test_a_version_13_save_has_a_bedroom_and_no_wings() -> void:
	# From the build before wings. Never change this text: it stands for saves already on iPads.
	_write_save(
		'{"academy":{"bricks":41,"places":{"cottage":{"left":0.0,"stage":2}}},"asked":["academy","cottage"],"friends":[],"kinds":["twinkle"],"rescued":["badgers"],"save_version":13,'
		+ '"home":{"papers":["cream_plaster","warm_plank","evening_stars"],"rooms":{"center":{"floor":"warm_plank","furniture":[{"id":"starter_bed","x":2,"y":2},{"id":"bookshelf","x":8,"y":1}],"wall":"evening_stars"}},'
		+ '"tray":{"moss_pot":1,"wardrobe_chest":1,"wooden_chair":2}}}'
	)
	same(SaveManager.load_game(), true)
	var cottage := GameState.cottage
	same([cottage.wings, cottage.rooms.keys(), cottage.room_kind_of("center").id], [[] as Array[String], ["center"] as Array[String], &"bedroom"])
	same(cottage.room.places.map(func(place: Room.Place) -> Array: return [place.data.id, place.area.position]), [[&"starter_bed", Vector2i(2, 2)], [&"bookshelf", Vector2i(8, 1)]])
	same(cottage.tray, {&"moss_pot": 1, &"wardrobe_chest": 1, &"wooden_chair": 2} as Dictionary[StringName, int])
	same([cottage.wall, cottage.floor, cottage.papers], [&"evening_stars", &"warm_plank", [&"cream_plaster", &"warm_plank", &"evening_stars"] as Array[StringName]])
	same([GameState.academy.bricks, GameState.academy.spot(&"cottage").space().size], [41, Vector2i(8, 4)])
	var older := OlderSaves.migrate({"save_version": 13.0, "home": {"rooms": {"center": {}}}}, 18)
	same(older, {"save_version": 18.0, "academy": {"wishes": {}}, "home": {"rooms": {"center": {"kind": "bedroom"}}, "wings": []}, "music": true, "stay_home": []})
	GameState.start_new_game()


func test_a_version_14_save_opens_with_music_on() -> void:
	# From the build before music. Never change this text: it stands for saves already on iPads.
	_write_save('{"academy":{"bricks":41},"asked":["academy"],"friends":[],"joystick":true,"kinds":["twinkle"],"rescued":["badgers"],"save_version":14}')
	GameState.music = false
	same([SaveManager.load_game(), GameState.music, GameState.joystick, GameState.academy.bricks], [true, true, true, 41])
	same(OlderSaves.migrate({"save_version": 14.0, "joystick": true}, 18), {"save_version": 18.0, "academy": {"wishes": {}}, "joystick": true, "music": true, "stay_home": []})
	GameState.start_new_game()


# Music


func test_music_stays_off_once_she_turns_it_off() -> void:
	GameState.start_new_game()
	var settings := SettingsPopup.new()
	add_child(settings)
	same([settings._switch.text, settings._switch.custom_minimum_size >= Vector2(64, 64)], ["On", true])
	settings._switch.pressed.emit()
	same([settings._switch.text, GameState.music], ["Off", false])
	settings.free()
	GameState.start_new_game()
	same(GameState.music, true)
	same([SaveManager.load_game(), GameState.music], [true, false])
	GameState.start_new_game()
	Music.set_enabled(true)


## A player of its own, with nothing of the scenes before in it.
func make_music() -> Node:
	var music: Node = load("res://scripts/autoload/music.gd").new()
	add_child(music)
	return music


func test_music_without_its_file_is_only_silent() -> void:
	GameState.start_new_game()
	var music := make_music()
	music._paths = {&"peaceful": "res://assets/audio/music/not-there.mp3"} as Dictionary[StringName, String]
	for track: StringName in [&"peaceful", &"rescue", &"peaceful"]:
		music.play(track)
		same([music._player.playing, music._player.stream == null, music.is_changing()], [false, true, false])
	same(music._missing, [&"peaceful", &"rescue"] as Array[StringName])
	music.free()


func test_one_song_makes_way_for_the_next() -> void:
	GameState.start_new_game()
	var music := make_music()
	var path := func() -> String: return music._player.stream.resource_path if music._player.stream else ""
	for track: StringName in music.TRACKS:
		same([track, ResourceLoader.exists(music.TRACKS[track])], [track, true])
	# A little more than either fade.
	var past: float = music.FADE_IN_SEC + 0.1
	music.play(&"peaceful")
	same([music._player.playing, music._player.stream.loop, path.call()], [true, true, music.TRACKS[&"peaceful"]])
	# The same again carries on, and so does coming back before the song is gone.
	music.play(&"peaceful")
	same(music.is_changing(), false)
	music.play(&"defense")
	same([music.is_changing(), path.call()], [true, music.TRACKS[&"peaceful"]])
	music.play(&"peaceful")
	same([music.is_changing(), path.call()], [false, music.TRACKS[&"peaceful"]])
	music.play(&"defense")
	music._fade.custom_step(past)
	same([music.is_changing(), music._player.playing, path.call()], [false, true, music.TRACKS[&"defense"]])
	music._fade.custom_step(past)
	same(music._player.volume_db, music.MUSIC_DB)
	# Another app and back.
	EventBus.page_hidden.emit()
	same(music._player.stream_paused, true)
	EventBus.page_shown.emit()
	same(music._player.stream_paused, false)
	# Off keeps the song, and coming back to the game doesn't start it.
	music.set_enabled(false)
	music._fade.custom_step(past)
	EventBus.page_shown.emit()
	same([music._player.stream_paused, path.call()], [true, music.TRACKS[&"defense"]])
	# In another scene while it is off nothing loads until it is on again.
	GameState.music = false
	music.play(&"rescue")
	same([path.call(), music.is_changing()], ["", false])
	music.set_enabled(true)
	same([music._player.playing, path.call()], [true, music.TRACKS[&"rescue"]])
	music.stop()
	music._fade.custom_step(past)
	same([music._player.playing, path.call()], [false, ""])
	music.free()
	GameState.start_new_game()


func test_every_room_kind_is_complete() -> void:
	same(Catalog.room_kinds().map(func(kind: RoomKindData) -> StringName: return kind.id), [&"bedroom", &"kitchen", &"living_area", &"dressing_room"])
	for kind in Catalog.room_kinds():
		var papers := [Catalog.paper(kind.default_wall), Catalog.paper(kind.default_floor)]
		same([kind.id, papers[0].is_floor, papers[1].is_floor, kind.display_name.is_empty(), kind.about.is_empty()], [kind.id, false, true, false, false])


func test_spending_takes_bricks_and_things_or_nothing() -> void:
	var academy := Academy.new(Catalog.academy)
	academy.bricks = 30
	academy.add(&"stomp_stone", 2)
	academy.add(&"thorn_timber", 3)
	var too_dear: Dictionary[StringName, int] = {Academy.BRICKS: 31, &"stomp_stone": 1}
	var too_many: Dictionary[StringName, int] = {Academy.BRICKS: 1, &"stomp_stone": 3}
	for cost: Dictionary[StringName, int] in [too_dear, too_many]:
		same([academy.can_afford(cost), academy.spend(cost), academy.bricks, academy.count(&"stomp_stone")], [false, false, 30, 2])
	same([academy.spend({Academy.BRICKS: 25, &"stomp_stone": 2, &"thorn_timber": 1}), academy.bricks], [true, 5])
	same(academy.basket, {&"thorn_timber": 2} as Dictionary[StringName, int])


func test_a_wing_is_built_where_there_is_room_and_moves_with_the_cottage() -> void:
	var cottage := ready_for_wings()
	var academy := GameState.academy
	var stood := cottage.data.footprint.position
	# Not before the Badgers are home, and not without the stones.
	GameState.rescued.clear()
	same([GameState.add_cottage_wing("east"), academy.bricks], [Academy.Fit.NO_ROOM, 100])
	GameState.rescued.assign([&"badgers"])
	academy.basket[&"stomp_stone"] = 1
	same([GameState.add_cottage_wing("east"), academy.bricks, academy.count(&"stomp_stone")], [Academy.Fit.NO_ROOM, 100, 1])
	academy.basket[&"stomp_stone"] = 2
	same([GameState.add_cottage_wing("north"), GameState.cottage.wings], [Academy.Fit.NO_ROOM, [] as Array[String]])
	same(cottage.space(), Rect2i(stood, Vector2i(8, 4)))
	same([GameState.add_cottage_wing("east"), academy.bricks, academy.basket.has(&"stomp_stone")], [Academy.Fit.FITS, 75, false])
	same([cottage.space(), cottage.walls()], [Rect2i(stood, Vector2i(11, 4)), [Rect2i(stood, Vector2i(11, 4))] as Array[Rect2i]])
	same(academy.walker.is_open(Vector2(stood) + Vector2(9.5, 1.5)), false)
	same([GameState.add_cottage_wing("east"), academy.bricks], [Academy.Fit.NO_ROOM, 75])
	# The second one has a price of its own.
	same([GameState.add_cottage_wing("west"), academy.bricks, academy.count(&"thorn_timber")], [Academy.Fit.FITS, 40, 1])
	same(cottage.space(), Rect2i(stood + Vector2i(-3, 0), Vector2i(14, 4)))
	same(shut_ways(academy), [] as Array[StringName])
	var by := somewhere_else(academy, cottage)
	same([by != Vector2i.ZERO, academy.move(cottage, by), cottage.space()], [true, true, Rect2i(stood + by + Vector2i(-3, 0), Vector2i(14, 4))])
	# Where it first stood there is no ground for the wings.
	same(academy.fit(cottage, -cottage.moved), Academy.Fit.NO_ROOM)
	# And all of it is there again.
	var space := cottage.space()
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	same([GameState.cottage.wings, GameState.academy.spot(&"cottage").space(), GameState.academy.bricks], [["east", "west"] as Array[String], space, 40])
	GameState.start_new_game()


func test_painted_wings_are_measured_and_come_with_the_cottage() -> void:
	same(SpotView.wing_pictures().size(), 2)
	var region := Catalog.map.region_at(Catalog.building(&"cottage").foot)
	var loader := RegionLoader.new(Catalog.map)
	for picture in SpotView.wing_pictures():
		var texture: Texture2D = load(picture)
		var foot := Feet.of(texture)
		# As wide as the three tiles of ground it takes.
		same([picture, absf((foot.y - foot.x) * Art.unit(texture) - 3 * AcademyWorld.TILE) <= 12, Feet.edge(texture).is_empty()], [picture, true, false])
		for other in Catalog.map.regions:
			same([picture, other.id, picture in loader.pictures(other)], [picture, other.id, other == region])
	for side in SpotView.WING_LIGHTS:
		var size := (load(SpotView.COTTAGE_WINGS[side]) as Texture2D).get_size()
		same([side, Rect2(Vector2.ZERO, size).encloses(SpotView.WING_LIGHTS[side])], [side, true])


func test_the_cottage_shows_the_wings_she_built() -> void:
	var spot := ready_for_wings()
	var tile := AcademyWorld.TILE
	var view := SpotView.make(spot)
	add_child(view)
	var shadows := ShadowsView.new()
	add_child(shadows)
	view.cast(shadows)
	var alone := view.area()
	same([view._shown_wings().size(), shadows._buildings.size()], [0, 1])
	var wide: Array[float] = [alone.size.x]
	for side: String in ["west", "east"]:
		same(GameState.add_cottage_wing(side), Academy.Fit.FITS)
		view._process(0)
		var wing := view._wings[side]
		same([side, wing.visible, wing.get_index() < view._picture.get_index(), shadows._buildings.get(wing)], [side, true, true, view.position + wing.position])
		# Its walls end where its ground does.
		var foot := Feet.of(wing.texture)
		var outer := (foot.x if side == "west" else foot.y) - wing.texture.get_width() / 2.0 + wing.position.x
		same([side, absf(absf(outer) - 7 * tile) < 12], [side, true])
		wide.append(view.area().size.x)
	same([wide[1] > wide[0] + 2 * tile, wide[2] > wide[1] + 2 * tile], [true, true])
	# Lifted, nothing of it is left on the ground, and nothing comes back by itself.
	view.drop_shadow(shadows)
	view._process(0)
	same(shadows._buildings.size(), 0)
	view.cast(shadows)
	same(shadows._buildings.size(), 3)
	# Tapped again while it still hops, everything comes to rest where it stood.
	var stood := view._wings["west"].position
	view.hop()
	await get_tree().create_timer(0.05).timeout
	view.hop()
	await get_tree().create_timer(0.4).timeout
	same([view._wings["west"].position, view._wings["west"].scale], [stood, Vector2.ONE])
	# A game without them.
	GameState.cottage.wings.clear()
	view._process(0)
	same([view._shown_wings().size(), shadows._buildings.size(), view.area()], [0, 1, alone])
	view.bubble.free()
	view.free()
	shadows.free()
	GameState.start_new_game()


func test_a_cottage_with_wings_is_moved_whole() -> void:
	var spot := ready_for_wings()
	for side: String in ["west", "east"]:
		same(GameState.add_cottage_wing(side), Academy.Fit.FITS)
	GameState.academy.walker.position = spot.data.door
	var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
	add_child(world)
	var view := world._view(spot)
	var shadows := world._shown_with(view).shadows
	var before := shadows._buildings.size()
	world._on_lifted(view)
	same(shadows._buildings.size(), before - 3)
	view.carry(Vector2(64, 0))
	world._on_stood(spot, true)
	var again := world._view(spot)
	same([again != view, again._shown_wings().size(), shadows._buildings.size()], [true, 2, before])
	world.free()
	GameState.start_new_game()


func test_a_wing_never_stands_on_another_place_or_on_blocked_land() -> void:
	ready_for_wings()
	var academy := GameState.academy
	var cottage := academy.spot(&"cottage")
	same([academy.move(cottage, -cottage.moved), cottage.moved], [true, Vector2i.ZERO])
	# In the west is a dorm, and in the east the land is in the way.
	for wing: String in ["west", "east"]:
		same([wing, academy.can_fit_cottage_wing(Cottage.wing_local_rect(wing)), GameState.add_cottage_wing(wing)], [wing, Academy.Fit.NO_ROOM, Academy.Fit.NO_ROOM])
	same([academy.bricks, academy.count(&"stomp_stone"), academy.count(&"thorn_timber"), GameState.cottage.wings, cottage.space().size], [100, 2, 3, [] as Array[String], Vector2i(8, 4)])
	GameState.start_new_game()


func test_each_room_keeps_its_own_things() -> void:
	ready_for_wings()
	GameState.academy.bricks = 1000
	GameState.add_cottage_wing("east")
	GameState.add_cottage_wing("west")
	var cottage := GameState.cottage
	cottage.put_down(piece(&"moss_pot"), Vector2i(13, 0))
	same([cottage.can_undo(), cottage.enter("north"), cottage.active_id], [true, false, "center"])
	same([cottage.enter("east"), cottage.can_undo(), cottage.room.places.size(), cottage.room.walker.position], [true, false, 0, Vector2(1.4, 4)])
	cottage.show_paper(Catalog.paper(&"blue_stripes"))
	same(cottage.put_down(piece(&"tea_table"), Vector2i(6, 2)) != null, true)
	same([cottage.enter("center", "east"), cottage.room.walker.position], [true, Vector2(12.6, 4)])
	same([cottage.wall, cottage.floor, cottage.room.places.size(), cottage.room_kind_of("center").id], [&"cream_plaster", &"warm_plank", 4, &"bedroom"])
	# Something can stand in the west room too, though its doormat is by the far wall.
	same([cottage.enter("west"), cottage.room.walker.position], [true, Vector2(12.6, 4)])
	same([cottage.put_down(piece(&"wooden_chair"), Vector2i(3, 2)) != null, cottage.room.fit(piece(&"wooden_chair"), Vector2i(13, 3))], [true, Room.Fit.BLOCKS_THE_WAY])
	cottage.enter("center", "west")
	same(cottage.room.walker.position, Vector2(1.4, 4))
	same([cottage.enter("center"), cottage.room.walker.position], [true, Vector2(7, 5.5)])
	# Another name for a room changes nothing in it.
	var before := cottage.to_save()
	same([cottage.set_room_kind("east", &"kitchen"), cottage.set_room_kind("east", &"dungeon"), cottage.set_room_kind("north", &"kitchen")], [true, false, false])
	var after := cottage.to_save()
	same(after["rooms"]["east"]["kind"], &"kitchen")
	after["rooms"]["east"]["kind"] = before["rooms"]["east"]["kind"]
	same(after, before)
	cottage.set_room_kind("east", &"kitchen")
	SaveManager.save_game()
	same([SaveManager.load_game(), GameState.cottage == cottage], [true, false])
	same(JSON.stringify(GameState.cottage.to_save()), JSON.stringify(cottage.to_save()))
	GameState.start_new_game()


func test_a_muddled_wing_loses_nothing_she_owns() -> void:
	_write_save(
		'{"academy":{},"friends":[],"save_version":14,"home":{"wings":["east","attic","east",4],"tray":{},"papers":[],"rooms":{'
		+ '"center":{"kind":"dungeon","furniture":[{"id":"starter_bed","x":1,"y":0}]},"west":{"furniture":[{"id":"tea_table","x":3,"y":2}]},'
		+ '"east":{"kind":7,"wall":"green_ferns","floor":"green_ferns","furniture":[{"id":"wooden_chair","x":40,"y":2},{"id":"bookshelf","x":5,"y":1}]}}}}'
	)
	same(SaveManager.load_game(), true)
	var cottage := GameState.cottage
	same([cottage.wings, cottage.rooms.keys(), cottage.active_id], [["east"] as Array[String], ["center", "east"] as Array[String], "center"])
	same([cottage.rooms["center"].kind, cottage.rooms["east"].kind, cottage.tray], [&"bedroom", &"bedroom", {&"wooden_chair": 1} as Dictionary[StringName, int]])
	same([cottage.rooms["east"].wall, cottage.rooms["east"].floor, cottage.rooms["east"].room.places.size()], [&"green_ferns", &"warm_plank", 1])
	GameState.start_new_game()


func answers_of(world: HomeWorld) -> Array[Button]:
	var all: Array[Button] = []
	all.assign(world._popup.find_children("*", "Button", true, false))
	return all


func test_she_builds_a_room_and_walks_there_and_back() -> void:
	var spot := ready_for_wings()
	GameState.rescued.clear()
	var academy := GameState.academy
	var world := open_home()
	same([world._kind_sign.text, world._door_signs["west"].text, world._door_signs["east"].text], ["Bedroom", "+ Room", "+ Room"])
	for sign: Button in [world._kind_sign] + world._door_signs.values():
		var size_on_screen := sign.get_global_transform_with_canvas().get_scale() * sign.size
		same([sign.text, size_on_screen.x > 63.9 and size_on_screen.y > 63.9], [sign.text, true])
	# What is missing comes one thing at a time.
	var here := spot.moved
	for case: Array in [
		["Rescue the Badgers first to build a wing.", func() -> void: pass],
		["Move buildings to make room.", func() -> void: GameState.rescued.assign([&"badgers"]); academy.move(spot, -here)],
		["Gather a few more materials first.", func() -> void: academy.move(spot, here); academy.bricks = 24],
	]:
		case[1].call()
		tap_room(world, Vector2(13.5, 4))
		pass_home(world, 5)
		var words := world._popup.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
		same([case[0], case[0] in words, "25 Bricks" in words, "2 Stomp Stones" in words, answers_of(world)[0].disabled], [case[0], true, true, true, true])
		answers_of(world)[1].pressed.emit()
		same(world._popup, null)
	academy.bricks = 100
	world._door_signs["east"].pressed.emit()
	pass_home(world, 5)
	same(answers_of(world)[0].disabled, false)
	answers_of(world)[0].pressed.emit()
	same([world._popup, GameState.cottage.active_id, world._kind_sign.text, world._views.size(), world._shadows.size(), world._door_signs.size()], [null, "east", "Living Area", 0, 0, 0])
	same([world._room == GameState.cottage.room, world._floppy.walker == world._room.walker], [true, true])
	# Nothing of the room before is left.
	await get_tree().process_frame
	# Only the wall, the floor, the edge and the mat, and the shell in front.
	same([world._flat.get_child_count(), world._front.get_child_count(), world._hung.get_child_count(), world._shade.get_child_count()], [4, 1, 0, 0])
	world._kind_sign.pressed.emit()
	same(answers_of(world).map(func(answer: Button) -> String: return answer.text), ["Bedroom", "Kitchen", "Living Area", "Dressing Room"])
	answers_of(world)[1].pressed.emit()
	same([world._kind_sign.text, GameState.cottage.rooms["east"].kind], ["Kitchen", &"kitchen"])
	world._start_decorating()
	pass_home(world, 1)
	same([world._kind_sign.visible, world._tray != null], [false, true])
	world._stop_decorating()
	# Its doormat leads to the first room and not outside.
	tap_room(world, Vector2(0.5, 4))
	pass_home(world, 5)
	same([_events, GameState.cottage.active_id, world._door_signs["east"].text, world._views.size()], [[] as Array[String], "center", "Kitchen", 3])
	await get_tree().process_frame
	same([world._flat.get_child_count(), world._front.get_child_count(), world._shade.get_child_count()], [4, 3, 2])
	# Leaving from a side room, she comes in by the front door again.
	world._go_to_room("east")
	world.free()
	world = open_home()
	same([GameState.cottage.active_id, world._room.walker.position], ["center", Vector2(7, 5.5)])
	world.free()
	GameState.start_new_game()


# Moving them with a finger


func open_academy() -> AcademyWorld:
	GameState.asked.append("academy")
	var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
	add_child(world)
	return world


func touch(world: AcademyWorld, at: Vector2, pressed: bool, finger := 0, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	event.canceled = canceled
	event.index = finger
	world._input(event)
	if pressed:
		world._unhandled_input(event)


func pull(world: AcademyWorld, at: Vector2, finger := 0) -> void:
	var event := InputEventScreenDrag.new()
	event.position = at
	event.index = finger
	world._input(event)


## Where a tile of the world is on the screen now.
func on_screen(world: AcademyWorld, tile: Vector2) -> Vector2:
	return (tile * AcademyWorld.TILE - world._camera.position) * world._world.scale + world.get_viewport_rect().size / 2


## Puts the view over this tile, so a finger can take hold of what is there.
func look_at_tile(world: AcademyWorld, tile: Vector2) -> void:
	world._camera.target = world._camera.inside(tile * AcademyWorld.TILE)
	world._camera.position = world._camera.target
	world._camera.force_update_scroll()


## A few frames of whatever moves by itself.
func pass_frames(world: AcademyWorld, count: int) -> void:
	for i in count:
		world._process(1 / 60.0)
		world._move._process(1 / 60.0)
		world._camera._process(1 / 60.0)
		world._hud._process(1 / 60.0)


## Takes hold of a place as she would, and takes it this many tiles away. The finger stays down.
func drag_place(world: AcademyWorld, one: Academy.Spot, by: Vector2i) -> void:
	look_at_tile(world, one.data.foot)
	var view := world._view(one)
	world._move.settle()
	world._move.take(on_screen(world, one.data.foot), view)
	look_at_tile(world, one.data.foot + Vector2(by))
	pull(world, on_screen(world, one.data.foot + Vector2(by)))


func test_every_place_can_be_moved_with_a_finger() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	for one in academy.spots:
		if one.data.job != BuildingData.Job.LATER:
			one.stage = Academy.Stage.BUILT
	var world := open_academy()
	var count := func() -> Array[int]: return [world._things.get_child_count(), world._flat.get_child_count(), world._effects.get_child_count(), world._shown.values()[0].nodes.size(), world._shown.values()[0].still.size(), world._shown.values()[0].shadows._feet.size() + world._shown.values()[0].shadows._buildings.size()]
	var clean := func() -> void:
		for node: Node in world._things.get_children() + world._flat.get_children() + world._effects.get_children():
			if node.is_queued_for_deletion() or node is Burst:
				node.free()
	var before: Array[int] = count.call()
	world._start_moving()
	var moves := 0
	for one in movable(academy):
		var by := somewhere_else(academy, one, 6)
		var foot := one.data.foot
		var bubble := world._view(one).bubble
		drag_place(world, one, by)
		same([one.data.id, world._move._fit, one.data.foot], [one.data.id, Academy.Fit.FITS, foot])
		touch(world, on_screen(world, foot + Vector2(by)), false)
		moves += 1
		same([one.data.id, one.data.foot, world._move._moves.size()], [one.data.id, foot + Vector2(by), moves])
		same([bubble.is_queued_for_deletion(), world._view(one).position, world._view(one).modulate.a], [true, one.data.foot * AcademyWorld.TILE, 1.0])
		if one.data.keeper_at:
			same(world._view(one)._keeper.position, one.data.keeper_at * AcademyWorld.TILE)
		# Nothing is left behind, and nothing is missing.
		clean.call()
		same([one.data.id, count.call()], [one.data.id, before])
	same(shut_ways(academy), [] as Array[StringName])
	# Every one of them goes back, the last one first.
	while world._move.can_undo():
		world._move.undo()
		moves -= 1
		same(world._move._moves.size(), moves)
	same(moves, 0)
	for one in academy.spots:
		same([one.data.id, one.moved, world._view(one).position], [one.data.id, Vector2i.ZERO, one.first.foot * AcademyWorld.TILE])
	clean.call()
	same(count.call(), before)
	world.free()
	GameState.start_new_game()


func test_a_place_let_go_on_amber_goes_back() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var world := open_academy()
	world._start_moving()
	var plot := academy.spot(&"plot_1")
	var door := Vector2i(academy.spot(&"library").data.door)
	var hints := world._hud.hints
	for way: Array in [
		[academy.spot(&"library").space().get_center() - plot.space().position, Academy.Fit.NO_ROOM, "Something is in the way"],
		[door - plot.space().position, Academy.Fit.BLOCKS_THE_WAY, "Floppy and her friends need to get past"],
	]:
		drag_place(world, plot, way[0])
		same(world._move._fit, way[1])
		touch(world, world._move._finger, false)
		same([hints._words.text, plot.moved, world._move.can_undo()], [way[2], Vector2i.ZERO, false])
		world._move.settle()
		same(world._view(plot).position, plot.data.foot * AcademyWorld.TILE)
	# On a good spot, but the finger is over a button, taken away, or in another app.
	var by := somewhere_else(academy, plot, 6)
	world._hud._process(0)
	for how in 4:
		drag_place(world, plot, by)
		same(world._move._fit, Academy.Fit.FITS)
		match how:
			0: touch(world, world._hud._done.get_global_rect().get_center(), false)
			1: touch(world, world._move._finger, false, 0, true)
			2: world.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			3: EventBus.page_hidden.emit()
		same([how, plot.moved, world._move._is_held], [how, Vector2i.ZERO, false])
		world._move.settle()
	# Only the first finger counts.
	drag_place(world, plot, by)
	pull(world, Vector2(5, 5), 1)
	touch(world, Vector2(5, 5), false, 1)
	same([world._move._by, world._move._is_held], [by, true])
	# Done in the middle of it puts it back too.
	world._stop_moving()
	same([plot.moved, world._view(plot).position], [Vector2i.ZERO, plot.data.foot * AcademyWorld.TILE])
	# The gates belong to the land.
	world._start_moving()
	world._move.take(Vector2(300, 300), world._view(academy.spot(&"east_gate")))
	same([hints._words.text, world._move._view], ["This one stays here for now", null])
	world.free()
	GameState.start_new_game()


func test_a_place_crosses_the_whole_map_in_one_drag() -> void:
	GameState.start_new_game()
	var world := open_academy()
	var hall := GameState.academy.spot(&"hall")
	world._start_moving()
	look_at_tile(world, hall.data.foot)
	world._move.take(on_screen(world, hall.data.foot), world._view(hall))
	var screen := world.get_viewport_rect().size
	# Holding still never moves the view, however near the edge.
	var from := world._camera.position
	pass_frames(world, 10)
	same(world._camera.position.distance_to(from) < 1, true)
	for corner: Vector2 in [Vector2(2, 2), screen - Vector2(2, 2)]:
		pull(world, corner)
		pass_frames(world, 400)
		var seen := Rect2(world._camera.position - screen / world._world.scale / 2, screen / world._world.scale)
		var edge := seen.position if corner.x < 9 else seen.end
		same(edge.distance_to(world._camera.bounds.position if corner.x < 9 else world._camera.bounds.end) < 2, true)
		# It doesn't go on pushing beyond the edge.
		same(world._camera.target, world._camera.inside(world._camera.target))
	same(world._move._fit, Academy.Fit.NO_ROOM)
	touch(world, screen / 2, false)
	world._move.settle()
	# The ground stays under the finger.
	world._move.take(screen / 2, null)
	from = world._camera.position
	pull(world, screen / 2 + Vector2(100, 50))
	same(world._camera.position.is_equal_approx(from - Vector2(100, 50) / world._world.scale), true)
	touch(world, screen / 2 + Vector2(100, 50), false)
	same(hall.moved, Vector2i.ZERO)
	world._stop_moving()
	pass_frames(world, 300)
	same(world._camera.target, world._floppy.position + Vector2(0, -140))
	world.free()
	GameState.start_new_game()


func test_walking_and_panels_wait_while_she_moves_things() -> void:
	GameState.start_new_game()
	GameState.joystick = true
	var academy := GameState.academy
	var bed := academy.spot(&"moss_bed_1")
	bed.is_planted = true
	bed.left = 0
	academy.stars = 5
	academy.walker.position = bed.data.door
	var world := open_academy()
	academy.walker.go_to(Catalog.map.start)
	world._open_orders(academy.spot(&"order_board"))
	world._start_moving()
	var stood := academy.walker.position
	same([world._panel, academy.walker.is_running()], [null, false])
	Input.action_press(&"walk_right")
	var act := InputEventAction.new()
	act.action = &"act"
	act.pressed = true
	world._unhandled_input(act)
	look_at_tile(world, bed.data.foot)
	touch(world, on_screen(world, Vector2(bed.space().get_center())), true)
	same(world._move._view, world._view(bed))
	pass_frames(world, 30)
	touch(world, on_screen(world, Vector2(bed.space().get_center())), false)
	pass_frames(world, 30)
	world._view(bed)._process(0.1)
	same([academy.walker.position, bed.is_planted, world._popup, world._panel], [stood, true, null, null])
	same([world._hud._joystick.visible, world._hud._gear.visible, world._hud._act.visible, world._arrow.visible, world._view(bed).bubble.visible], [false, false, false, false, false])
	same([world._hud._move.visible, world._hud._undo.visible, world._hud._undo.disabled, world._hud._done.visible], [false, true, true, true])
	for button: Button in [world._hud._move, world._hud._undo, world._hud._done]:
		same(button.size.x >= 92 and button.size.y >= 92, true)
	world._stop_moving()
	pass_frames(world, 1)
	# And then the news comes.
	same([Input.is_action_pressed(&"walk_right"), world._hud._joystick.visible, world._hud._gear.visible, world._popup != null], [false, true, true, true])
	world.free()
	GameState.joystick = false
	GameState.start_new_game()


func test_people_step_aside_for_a_place() -> void:
	GameState.start_new_game()
	GameState.rescued.append(Catalog.expeditions()[0].family)
	var academy := GameState.academy
	var dorm := academy.spot(&"dorm_1")
	dorm.stage = Academy.Stage.BUILT
	var world := open_academy()
	var people: Array[StudentView] = []
	for node: Node in world._things.get_children():
		if node is StudentView:
			people.append(node)
	same(people.size() > dorm.data.students.size(), true)
	world._start_moving()
	var by := somewhere_else(academy, dorm, 8)
	var under := Vector2(dorm.space().get_center() + by)
	for i in people.size():
		people[i].walker.position = under + Vector2(i * 0.3, 0)
		if i == 0:
			people[i].walker.go_to(Catalog.map.start)
	drag_place(world, dorm, by)
	touch(world, world._move._finger, false)
	same(dorm.moved, by)
	for one in people:
		same([one.walker.is_open(one.walker.position), academy.walker.can_reach(one.walker.position)], [true, true])
		# They walk there, and don't jump.
		same((one.walker.position + one._aside).distance_to(under) < 2, true)
		if one._dorm:
			same(one._home, dorm.data.door)
	same([people[0].walker.is_running(), people[0].walker.goal()], [true, Catalog.map.start])
	people[0].walker.advance(500)
	same(people[0].walker.position, Catalog.map.start)
	same(academy.way_near(academy.walker.position), academy.walker.position)
	world.free()
	GameState.start_new_game()


func test_a_moved_place_is_saved_at_once() -> void:
	GameState.start_new_game()
	SaveManager.save_game()
	var world := open_academy()
	var plot := GameState.academy.spot(&"plot_1")
	var by := somewhere_else(GameState.academy, plot, 6)
	world._start_moving()
	drag_place(world, plot, by)
	touch(world, world._move._finger, false)
	world.free()
	SaveManager.load_game()
	same(GameState.academy.spot(&"plot_1").moved, by)
	world = open_academy()
	same(world._view(GameState.academy.spot(&"plot_1")).position, GameState.academy.spot(&"plot_1").data.foot * AcademyWorld.TILE)
	world.free()
	GameState.start_new_game()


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


## Does what finishes a task, as far as the Quest Book can tell.
func finish_quest(number: int) -> void:
	var academy := GameState.academy
	match number:
		1:
			academy.add(&"glow_moss", 2)
			academy.send(0)
		2: academy.spot(&"dorm_1").stage = Academy.Stage.BUILT
		3:
			var foray := set_out_on_a_foray()
			shut_portal(foray, foray.pylons[0])
			GameState.leave_foray()
		4:
			GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
			GameState.expedition.ended.emit()
		5: academy.spot(&"library").stage = Academy.Stage.BUILT
		6: mend_bridge(academy)


## Hears every story that is waiting, as "1" before a task and "1 done" after it.
func hear_stories() -> Array[String]:
	var heard: Array[String] = []
	var story := GameState.next_story()
	while story and heard.size() < 20:
		heard.append("%d%s" % [story.quest.number, " done" if story.is_end else ""])
		GameState.remember_story(story)
		story = GameState.next_story()
	return heard


func quests_done() -> Array:
	return Catalog.quests().map(GameState.is_quest_done)


## Answers whoever is talking, until nobody is. Returns who talked.
func hear_out(world: MapWorld) -> Array[String]:
	var answers: Array[String] = []
	while world._popup and answers.size() < 20:
		var answer: Button = world._popup.find_children("*", "Button", true, false)[0]
		answers.append(answer.text)
		answer.pressed.emit()
	return answers


func test_every_quest_is_complete_and_fits_its_bubbles() -> void:
	var font: Font = load("res://data/theme.tres").default_font
	same(Catalog.quests().map(func(quest: QuestData) -> int: return quest.number), [1, 2, 3, 4, 5, 6])
	var spoken: Array[String] = []
	spoken.assign(Array(AcademyWorld.PROLOGUE))
	for quest in Catalog.quests():
		same([quest.title.is_empty(), quest.book.is_empty(), quest.picture != null, quest.frame < quest.frames], [false, false, true, true])
		same([quest.id, GameState.academy.spot(quest.place) != null], [quest.id, true])
		same([quest.id, quest.before.size() in range(1, 5), quest.after.size() in range(1, 5)], [quest.id, true, true])
		for line in quest.before + quest.after:
			spoken.append(GameState.quest_words(quest, line))
	for line in spoken:
		same([line, OrdersPanel.FACES.has(QuestData.speaker(line)), "{" in line], [line, true, false])
		var words := QuestData.words(line)
		var tall := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, ChoicePopup.SPEECH.x, 32).y
		same([line, words.length() <= 120, tall <= ChoicePopup.SPEECH.y], [line, true, true])


func test_each_quest_tells_why_before_and_what_changed_after() -> void:
	GameState.start_new_game()
	same([quests_done(), GameState.current_quest().number, hear_stories()], [[false, false, false, false, false, false], 1, ["1"] as Array[String]])
	for number in range(1, 7):
		same(GameState.is_quest_done(Catalog.quests()[number - 1]), false)
		finish_quest(number)
		same(GameState.is_quest_done(Catalog.quests()[number - 1]), true)
		var heard: Array[String] = ["%d done" % number]
		if number < 6:
			heard.append(str(number + 1))
		same(hear_stories(), heard)
		same(hear_stories(), [] as Array[String])
	same(GameState.current_quest(), null)
	GameState.start_new_game()


func test_quests_count_in_any_order() -> void:
	GameState.start_new_game()
	hear_stories()
	for number: int in [6, 5, 3, 2]:
		finish_quest(number)
		# Only how it ended. The first task is still the next one.
		same([hear_stories(), GameState.current_quest().number], [["%d done" % number] as Array[String], 1])
	SaveManager.save_game()
	same([SaveManager.load_game(), quests_done(), hear_stories()], [true, [false, true, true, false, true, true], [] as Array[String]])
	finish_quest(1)
	same(hear_stories(), ["1 done", "4"] as Array[String])
	finish_quest(4)
	same([hear_stories(), GameState.current_quest()], [["4 done"] as Array[String], null])
	GameState.start_new_game()


func test_a_quest_shows_where_to_go_and_what_is_missing() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	var quests := Catalog.quests()
	var goes := func(number: int) -> StringName: return GameState.quest_place(quests[number - 1]).data.id
	same([1, 2, 3, 4, 5, 6].map(goes), [&"order_board", &"order_board", &"portal", &"portal", &"order_board", &"portal"])
	same("5 more Academy stars" in QuestPanel.help_for(quests[4]), true)
	academy.stars = 5
	same("60 more Bricks" in QuestPanel.help_for(quests[4]), true)
	academy.bricks = 60
	same([goes.call(2), goes.call(5)], [&"dorm_1", &"library"])
	same("enough Bricks" in QuestPanel.help_for(quests[4]), true)
	# While it is being built, nobody asks for it any more.
	finish_quest(1)
	academy.rebuild(academy.spot(&"dorm_1"))
	same([hear_stories(), goes.call(2)], [["1 done"] as Array[String], &"dorm_1"])
	academy.finish_timers()
	same(hear_stories(), ["2 done", "3"] as Array[String])
	GameState.start_new_game()


func test_an_older_save_opens_with_its_quests_ticked_and_nothing_to_hear() -> void:
	GameState.start_new_game()
	for number: int in [1, 2, 4, 5]:
		finish_quest(number)
	GameState.names["family:badgers"] = "Bramble"
	GameState.asked.assign(["academy", "dorm_1", "library"])
	SaveManager.save_game()
	same([SaveManager.load_game(), quests_done()], [true, [true, true, false, true, true, false]])
	# Only the task she hasn't done.
	same(hear_stories(), ["3"] as Array[String])
	same(GameState.quest_words(Catalog.quests()[3], Catalog.quests()[3].after[2]), "olivia: Then welcome home, Bramble family. There is always room at this table.")
	GameState.start_new_game()


func test_a_story_that_was_cut_short_is_told_again() -> void:
	GameState.start_new_game()
	var world := open_academy()
	world._tell_news()
	world._popup.find_children("*", "Button", true, false)[0].pressed.emit()
	same([world._popup != null, "quest:supplies" in GameState.asked], [true, false])
	SaveManager.save_game()
	world.free()
	SaveManager.load_game()
	world = open_academy()
	world._tell_news()
	same(hear_out(world), ["Next", "Next", "Next", "Let's go!"] as Array[String])
	SaveManager.load_game()
	same("quest:supplies" in GameState.asked, true)
	world.free()
	GameState.start_new_game()


func test_the_quest_book_leads_the_way_and_reads_again() -> void:
	GameState.start_new_game()
	hear_stories()
	var world := open_academy()
	var hall := GameState.academy.spot(&"hall")
	GameState.academy.walker.position = hall.data.door
	world._open_hall(hall)
	for row: Button in world._panel._rows.values():
		var inside: Control = row.get_child(0)
		same(inside.get_combined_minimum_size().x <= QuestPanel.ROW.x + inside.offset_right - inside.offset_left, true)
	# News waits while she reads.
	finish_quest(1)
	world._tell_news()
	same(world._popup, null)
	var book: QuestPanel = world._panel
	book.chosen = Catalog.quests()[2]
	book._press()
	world._teach()
	same([world._panel, world.guide.data.id, world._arrow.visible], [null, &"portal", true])
	GameState.academy.walker.position = world.guide.data.door
	world._teach()
	same(world.guide, null)
	GameState.academy.walker.position = hall.data.door
	world._open_hall(hall)
	book = world._panel
	book.chosen = Catalog.quests()[0]
	book._press()
	same(hear_out(world).size(), 6)
	same([(world._panel as QuestPanel).chosen.number, hear_stories()], [1, ["1 done", "2"] as Array[String]])
	world.free()
	GameState.start_new_game()


## The bridge's task: where "Show me" goes, and the green line.
func bridge_help() -> Array:
	var quest := Catalog.quests()[5]
	return [GameState.quest_place(quest).data.id, QuestPanel.help_for(quest)]


func test_the_bridge_task_leads_to_what_it_needs_next() -> void:
	# Also before the other tasks are done, and whatever she has.
	GameState.start_new_game()
	GameState.academy.bricks = 200
	same(GameState.current_quest().number, 1)
	same(bridge_help(), [&"portal", "Bring a family home first. They will help you mend it."])
	var bridge := bridge_game(28, 2)
	var academy := GameState.academy
	var has_some := [&"west_bridge", "You have something for the bridge. Every bit helps!"]
	same(bridge_help(), has_some)
	for i in 3:
		academy.give(bridge, Academy.BRICKS)
	same(bridge_help(), has_some)
	for i in 2:
		academy.give(bridge, &"stomp_stone")
	same(bridge_help(), [&"order_board", "You need 12 more Bricks from orders."])
	academy.bricks = 11
	for i in 2:
		academy.give(bridge, Academy.BRICKS)
	same(bridge_help(), [&"order_board", "You need 1 more Brick from orders."])
	academy.bricks = 1
	academy.give(bridge, Academy.BRICKS)
	same(bridge_help(), [&"portal", "You need 2 more Stomp Stones from Badger Hollow."])
	academy.add(&"stomp_stone")
	same(bridge_help(), has_some)
	academy.give(bridge, &"stomp_stone")
	same(bridge_help(), [&"portal", "You need 1 more Stomp Stone from Badger Hollow."])
	academy.add(&"stomp_stone")
	academy.give(bridge, &"stomp_stone")
	same(bridge_help(), [&"west_bridge", "Cakey and Cakey are building it right now!"])
	GameState.start_new_game()


## The bridge game with tasks 1 to 5 done and told.
func bridge_task(bricks: int, stones: int) -> Academy.Spot:
	var bridge := bridge_game(bricks, stones)
	GameState.asked.append(GameState.PORTAL_SHUT)
	GameState.academy.sent = 1
	for id: StringName in [&"dorm_1", &"library"]:
		GameState.academy.spot(id).stage = Academy.Stage.BUILT
		GameState.asked.append(String(id))
	for quest in Catalog.quests():
		if quest.number < 6:
			GameState._mark_quest(quest, true)
	return bridge


## Gives the bridge everything, so mending starts.
func give_it_all(bridge: Academy.Spot) -> void:
	for i in 4:
		GameState.academy.give(bridge, Academy.BRICKS)
		GameState.academy.give(bridge, &"stomp_stone")


## How often each of the bridge's friends is seen now, wherever they are.
func seen(world: AcademyWorld) -> Array[int]:
	var count: Array[int] = []
	for picture in GameState.academy.spot(&"west_bridge").data.friends:
		var times := 0
		for node in world._things.get_children():
			if node.is_queued_for_deletion() or not (node as Node2D).visible:
				continue
			var person: Person = node if node is Person else (node as StudentView)._picture if node is StudentView else null
			if person and person.texture == picture:
				times += 1
		count.append(times)
	return count


func at_the_bridge(world: AcademyWorld) -> int:
	return world._view(GameState.academy.spot(&"west_bridge"))._friends.filter(func(one: Person) -> bool: return one.visible).size()


## One frame of whoever is at the Academy, without waiting for it.
func look_again(world: AcademyWorld) -> void:
	for node in world._things.get_children() + world._views.values():
		if node is SpotView or node is StudentView:
			node._process(0)


const ONCE: Array[int] = [1, 1, 1, 1, 1, 1, 1]
## Olivia is inside the Hall, and Mushy inside his Café.
const TWO_INSIDE: Array[int] = [0, 0, 1, 1, 1, 1, 1]


func test_friends_gather_at_the_bridge_and_are_never_seen_twice() -> void:
	var bridge := bridge_task(40, 4)
	var world := open_academy()
	same([at_the_bridge(world), seen(world)], [0, TWO_INSIDE])
	give_it_all(bridge)
	look_again(world)
	var view := world._view(bridge)
	same([bridge.stage, at_the_bridge(world), seen(world)], [Academy.Stage.SCAFFOLD, 7, ONCE])
	same(view._builders.map(func(one: Person) -> bool: return one.visible), [true, true])
	# Near the south end, and nobody on the way onto it or on top of somebody else.
	for i in view._friends.size():
		var at := view._friends[i].position / AcademyWorld.TILE
		same([i, at.x > 4 and at.x < 21, at.y > 31 and at.y < 34, at.x < 10.5 or at.x > 14.5], [i, true, true, true])
		for other in i:
			same([i, other, at.distance_to(view._friends[other].position / AcademyWorld.TILE) > 1.4], [i, other, true])
	# The library makes Olivia anew when it is moved, and the café doesn't bring Mushy.
	world._redraw(GameState.academy.spot(&"library"))
	world._redraw(GameState.academy.spot(&"cafe"))
	same(seen(world), ONCE)
	# Still there when it is mended, until she has heard the end.
	wait_for(GameState.academy, 10.2)
	look_again(world)
	same([bridge.stage, at_the_bridge(world), seen(world)], [Academy.Stage.BUILT, 7, ONCE])
	same(GameState.academy.walker.can_reach(Vector2(12.5, 20.5)), true)
	world._tell_news()
	same(hear_out(world), ["Next", "Next", "Next", "Next"] as Array[String])
	look_again(world)
	same([at_the_bridge(world), seen(world), GameState.next_story(), GameState.is_quest_done(Catalog.quests()[5])], [0, TWO_INSIDE, null, true])
	# "Read again" tells all of it.
	var hall := GameState.academy.spot(&"hall")
	GameState.academy.walker.position = hall.data.door
	world._open_hall(hall, Catalog.quests()[5])
	(world._panel as QuestPanel)._press()
	same(hear_out(world).size(), 8)
	world.free()
	GameState.start_new_game()


func test_friends_step_aside_for_a_building_near_the_bridge() -> void:
	var bridge := bridge_task(40, 4)
	var world := open_academy()
	give_it_all(bridge)
	look_again(world)
	var academy := GameState.academy
	var plot := academy.spot(&"plot_1")
	var view := world._view(bridge)
	var stood := view._friends[4].position / AcademyWorld.TILE
	same(academy.move(plot, Vector2i(stood) - plot.data.footprint.position), true)
	world._on_stood(plot, true)
	for friend in view._friends:
		same(academy.walker.is_open(friend.position / AcademyWorld.TILE), true)
	same(view._friends[4].position / AcademyWorld.TILE != stood, true)
	world.free()
	GameState.start_new_game()


func test_closing_the_game_while_the_bridge_is_mended_loses_nothing() -> void:
	var bridge := bridge_task(40, 4)
	same(hear_stories(), ["6"] as Array[String])
	give_it_all(bridge)
	wait_for(GameState.academy, 4)
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	var world := open_academy()
	same([at_the_bridge(world), seen(world), GameState.next_story()], [7, ONCE, null])
	wait_for(GameState.academy, 7)
	# Between two bubbles.
	world._tell_news()
	world._popup.find_children("*", "Button", true, false)[0].pressed.emit()
	SaveManager.save_game()
	world.free()
	same(SaveManager.load_game(), true)
	world = open_academy()
	same([at_the_bridge(world), seen(world)], [7, ONCE])
	world._tell_news()
	same(hear_out(world).size(), 4)
	SaveManager.save_game()
	world.free()
	same([SaveManager.load_game(), GameState.gathering(), hear_stories()], [true, null, [] as Array[String]])
	GameState.start_new_game()


## A game from before this task: version 12, with tasks 1 to 5 told.
func write_save_12(bridge: String) -> void:
	_write_save(
		'{"academy":{"at":[48.0,34.0],"basket":{},"bricks":15,"places":{"dorm_1":{"left":0.0,"stage":2},"library":{"left":0.0,"stage":2},"west_bridge":%s},"sent":9,"stars":9},' % bridge
		+ '"asked":["academy","portal_shut","dorm_1","library","level:2","quest:supplies","quest:supplies:done","quest:warm_beds","quest:warm_beds:done",'
		+ '"quest:shut_portal","quest:shut_portal:done","quest:badgers_home","quest:badgers_home:done","quest:lost_book","quest:lost_book:done"],'
		+ '"battle":{},"friends":[],"kinds":["twinkle"],"names":{},"rescued":["badgers"],"save_version":12,"skills":[]}'
	)
	same(SaveManager.load_game(), true)


func test_a_version_12_save_finds_the_bridge_in_the_quest_book() -> void:
	write_save_12('{"given":{},"left":0.0,"stage":0}')
	same([quests_done(), hear_stories(), GameState.gathering()], [[true, true, true, true, true, false], ["6"] as Array[String], null])
	# The cottage waits for Bricks, as in every save from before it could be mended.
	same(GameState.academy.is_open(GameState.academy.spot(&"cottage")), true)
	write_save_12('{"given":{"bricks":20.0,"stomp_stone":2.0},"left":0.0,"stage":0}')
	same([GameState.academy.spot(&"west_bridge").given, GameState.academy.bricks, hear_stories()], [{&"bricks": 20, &"stomp_stone": 2}, 15, ["6"] as Array[String]])
	write_save_12('{"given":{"bricks":40.0,"stomp_stone":4.0},"left":0.0,"stage":2}')
	same([quests_done(), GameState.gathering().data.id, hear_stories(), GameState.gathering()], [[true, true, true, true, true, true], &"west_bridge", ["6 done"] as Array[String], null])
	SaveManager.save_game()
	same([SaveManager.load_game(), hear_stories()], [true, [] as Array[String]])
	GameState.start_new_game()


func test_the_arrow_lets_go_of_a_bridge_mended_on_the_way() -> void:
	var bridge := bridge_task(40, 4)
	give_it_all(bridge)
	var world := open_academy()
	world.guide = GameState.quest_place(Catalog.quests()[5])
	world._teach()
	same(world.guide, bridge)
	wait_for(GameState.academy, 10.2)
	world._teach()
	same(world.guide, null)
	world.free()
	GameState.start_new_game()


func test_six_tasks_fit_the_page_with_the_longest_words() -> void:
	bridge_task(0, 0)
	var advice: Array[String] = ["Every order you send brings Academy stars. More of them open more buildings!", "Next we could rebuild the Greenhouse. That takes 100 Bricks."]
	var cases: Array[Callable] = []
	for quest in Catalog.quests():
		cases.append(func() -> QuestPanel: return QuestPanel.new(GameState.academy.spot(&"hall"), advice[0], quest))
	# Nothing done yet, so every task has its green line.
	for is_new: bool in [false, true]:
		if is_new:
			GameState.start_new_game()
		for make in cases:
			await _check_page(make.call())
	# All done, with only what Olivia says next.
	bridge_task(0, 0)
	finish_quest(6)
	for words in advice:
		await _check_page(QuestPanel.new(GameState.academy.spot(&"hall"), words))
	GameState.start_new_game()


func _check_page(book: QuestPanel) -> void:
	add_child(book)
	for i in 3:
		await get_tree().process_frame
	var about := book.chosen.id if book.chosen else &"none"
	same([about, book._rows.size(), book.position.y + book.size.y <= PaperPopup.DESIGN_SIZE.y, book.size.x], [about, 6, true, SidePanel.AREA.size.x])
	for button: Button in book.find_children("*", "Button", true, false):
		same([about, button.text, button.size.x >= 64 and button.size.y >= 64], [about, button.text, true])
	book.free()


func test_what_comes_later_cannot_be_rebuilt_yet() -> void:
	var academy := make_academy()
	academy.bricks = 999
	same([academy.rebuild(academy.spot(&"mill")), academy.bricks], [false, 999])


func test_academy_stars_bring_levels_that_open_buildings() -> void:
	var academy := make_academy()
	academy.bricks = 999
	same([academy.level(), academy.next_level_at(), academy.next_to_rebuild().data.id], [1, 5, &"dorm_1"])
	same([academy.rebuild(academy.spot(&"greenhouse")), academy.rebuild(academy.spot(&"observatory"))], [false, true])
	academy.stars = 5
	same([academy.level(), academy.next_level_at(), academy.rebuild(academy.spot(&"greenhouse"))], [2, 15, true])
	same(academy.rebuild(academy.spot(&"dorm_2")), false)
	academy.stars = 40
	same([academy.level(), academy.next_level_at(), academy.rebuild(academy.spot(&"dorm_2"))], [3, 0, true])


func test_the_greenhouse_grows_once_it_stands() -> void:
	var academy := make_academy()
	var house := academy.spot(&"greenhouse")
	same(academy.plant(house), false)
	house.stage = Academy.Stage.BUILT
	same(academy.plant(house), true)
	wait_for(academy, 30.1)
	same([academy.collect(house), academy.count(&"glow_moss")], [true, 4])


func test_some_harvests_are_golden_and_give_double() -> void:
	var academy := Academy.new(Catalog.academy)
	same([academy.data.golden_chance, academy.data.golden_times], [0.1, 2])
	academy.random.seed = 4
	var told: Array[bool] = []
	academy.collected.connect(func(_spot: Academy.Spot, _item: ItemData, _count: int, is_golden: bool) -> void: told.append(is_golden))
	for id: StringName in [&"moss_bed_1", &"moss_bed_2", &"greenhouse", &"sap_tree"]:
		var spot := academy.spot(id)
		spot.stage = Academy.Stage.BUILT
		told.clear()
		for i in 1000:
			var had := academy.count(spot.data.grows)
			academy.plant(spot)
			spot.left = 0
			academy.collect(spot)
			same(academy.count(spot.data.grows) - had, spot.data.harvest * (2 if told[i] else 1))
		var golden := told.count(true)
		# About one in ten, but never Star Sap.
		same([id, golden > 60 and golden < 140, golden == 0], [id, id != &"sap_tree", id == &"sap_tree"])


func test_sydney_makes_a_glow_gear() -> void:
	var academy := make_academy()
	var shop := academy.spot(&"library")
	var gear := Catalog.recipe(&"glow_gear")
	academy.add(&"dino_pebble")
	academy.add(&"star_sap")
	same(academy.make(shop, gear), false)
	shop.stage = Academy.Stage.BUILT
	same([academy.make(shop, gear), academy.count(&"dino_pebble")], [true, 0])
	wait_for(academy, 40.1)
	same([academy.collect(shop), academy.count(&"glow_gear")], [true, 1])


func test_a_decoration_is_paid_for_once() -> void:
	var academy := make_academy()
	var here := academy.spot(&"plot_1")
	var there := academy.spot(&"plot_2")
	var lamp := Catalog.decoration(&"lamp")
	same(academy.decorate(here, lamp), false)
	academy.bricks = lamp.cost + Catalog.decoration(&"flowers").cost
	same([academy.decorate(here, lamp), academy.decorate(here, lamp)], [true, false])
	same([academy.decorate(here, Catalog.decoration(&"flowers")), academy.bricks, academy.spare], [true, 0, {&"lamp": 1}])
	same([academy.decorate(there, lamp), there.decoration, academy.spare.size()], [true, &"lamp", 0])
	academy.clear_plot(there)
	same([there.decoration, academy.spare], [&"", {&"lamp": 1}])
	same(academy.decorate(academy.spot(&"cafe"), lamp), false)


func test_buildings_help_in_every_battle() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	for id: StringName in [&"library", &"greenhouse"]:
		academy.spot(id).stage = Academy.Stage.SCAFFOLD
	# The battle that waits for its first wave gets it as soon as they stand.
	academy.finish_timers()
	same([GameState.battle.stardust, GameState.battle.lights, GameState.battle.most_lights], [250, 21, 21])
	SaveManager.save_game()
	SaveManager.load_game()
	same([GameState.battle.stardust, GameState.battle.lights, GameState.battle.most_lights], [250, 21, 21])
	GameState.battle.call_wave()
	GameState.battle.retry()
	same(GameState.battle.lights, 21)
	GameState.start_battle(GameState.battle.map)
	same([GameState.battle.stardust, GameState.battle.lights], [250, 21])


func test_a_new_kind_is_invited_after_winning_its_map() -> void:
	GameState.start_new_game()
	var prism := Catalog.familiar(&"mariposa")
	GameState.academy.bricks = 40
	same(GameState.invite(prism), false)
	GameState.map_stars[&"clover_path"] = 1
	same([GameState.invite(prism), GameState.academy.bricks, GameState.invite(prism)], [true, 10, false])
	same(GameState.kinds, [&"twinkle", &"mariposa"] as Array[StringName])
	same(GameState.kinds_to_meet().size(), 2)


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
	# Nobody asks for a Glow Gear before Sydney can make one, or for what only Expeditions bring.
	for i in 300:
		academy.swap(2)
		same(academy.orders[2].needs.has(&"glow_gear") or academy.orders[2].needs.has(&"stomp_stone"), false)
	academy.spot(&"library").stage = Academy.Stage.BUILT
	academy.home = [&"badgers"]
	var asked := {}
	for i in 300:
		academy.swap(2)
		asked.merge(academy.orders[2].needs)
	# Nor for what takes a better Café or Greenhouse. A tart needs both, or nobody has the berries for it.
	same(asked.size(), Catalog.items().size() - TIER_2_ITEMS.size())
	academy.spot(&"cafe").tier = 2
	same(wanted_of_tier_2(academy), [&"star_sap_tea"])
	academy.spot(&"cafe").tier = 1
	academy.spot(&"greenhouse").stage = Academy.Stage.BUILT
	same(wanted_of_tier_2(academy), [])
	academy.spot(&"greenhouse").tier = 2
	same(wanted_of_tier_2(academy), [&"moon_berry"])
	academy.spot(&"cafe").tier = 2
	same(wanted_of_tier_2(academy), TIER_2_ITEMS)


## What 400 orders ask for that takes a better building, sorted by name.
func wanted_of_tier_2(academy: Academy) -> Array:
	var asked := {}
	for i in 400:
		academy.swap(2)
		asked.merge(academy.orders[2].needs)
	return TIER_2_ITEMS.filter(func(item: StringName) -> bool: return asked.has(item))


func test_every_friend_has_a_reason_for_everything_and_it_fits_the_card() -> void:
	GameState.start_new_game()
	GameState.rescued.append(&"badgers")
	GameState.academy.home.assign(GameState.rescued)
	# As wide as a name can get.
	GameState.names["family:badgers"] = "W".repeat(GameState.NAME_LENGTH)
	var academy := GameState.academy
	var font: Font = load("res://data/theme.tres").default_font
	var friends := Academy.FRIENDS + Academy.FAMILIES
	var lines := {}
	for item in Catalog.items():
		same([item.id, item.reasons.size()], [item.id, friends.size()])
		for friend in friends:
			var reason: String = academy._order(friend, {item.id: 1}).reason()
			same([reason, reason.is_empty(), reason.length() <= 100], [reason, false, true])
			lines[reason] = true
			var tall := font.get_multiline_string_size(reason, HORIZONTAL_ALIGNMENT_CENTER, SidePanel.COLUMN - 20, OrdersPanel.REASON_SIZE).y
			same([reason, tall <= 2 * font.get_height(OrdersPanel.REASON_SIZE) + 1], [reason, true])
	same(lines.size(), 70)
	# The whole panel, with the fullest cards there can be. Three different friends ask at a time.
	for i in friends.size():
		for slot in 3:
			academy.orders[slot] = academy._order(friends[(i + slot) % friends.size()], {&"thorn_timber": 2, &"stomp_stone": 2})
		var panel := OrdersPanel.new(academy.spot(&"order_board"))
		panel.theme = load("res://data/theme.tres")
		add_child(panel)
		# Containers lay out in the next frame, and once more when words turn out taller.
		for frame in 3:
			await get_tree().process_frame
		var least := panel.size
		same([friends[i], least.y <= SidePanel.AREA.size.y, least.x <= SidePanel.AREA.size.x, least], [friends[i], true, true, least])
		var words: Array = panel.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
		for order in academy.orders:
			same([order.reason() in words, OrdersPanel.name_of(order.from) in words], [true, true])
		for button: Button in panel.find_children("*", "Button", true, false):
			same(button.size.x >= 64 and button.size.y >= 64, true)
		panel.free()
	GameState.start_new_game()


func test_badgers_only_ask_once_they_are_home() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	for i in 300:
		academy.swap(1)
		same(academy.orders[1].from == &"badgers", false)
	GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
	GameState.expedition.ended.emit()
	same(academy.home, [&"badgers"] as Array[StringName])
	var asked := 0
	for i in 300:
		academy.swap(1)
		asked += int(academy.orders[1].from == &"badgers")
	same(asked > 0, true)
	same(OrdersPanel.name_of(&"badgers"), "The Badger family")
	GameState.names["family:badgers"] = "Bramble"
	same([OrdersPanel.name_of(&"badgers"), OrdersPanel.name_of(&"mushy")], ["The Bramble family", "Mushy"])
	GameState.start_new_game()
	same(GameState.academy.home.is_empty(), true)


func test_a_waiting_badger_order_and_its_line_survive_closing_the_game() -> void:
	GameState.start_new_game()
	GameState.rescued.append(&"badgers")
	GameState.academy.home.assign(GameState.rescued)
	var academy := GameState.academy
	# Every pair, however it was put together.
	for one in Catalog.items():
		for other in Catalog.items():
			if one == other:
				continue
			academy.orders[1] = academy._order(&"badgers", {one.id: 1, other.id: 2})
			var before := academy.orders[1]
			academy.from_save(JSON.parse_string(JSON.stringify(academy.to_save(), "", true)))
			var after := academy.orders[1]
			same([after.from, after.needs.keys(), after.needs, after.reason()], [&"badgers", before.needs.keys(), before.needs, before.reason()])
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	same(GameState.academy.orders[1].from, &"badgers")
	# In a game without them home, somebody else asks instead.
	GameState.rescued.clear()
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	same([GameState.academy.orders.size(), GameState.academy.orders.any(func(order: Academy.Order) -> bool: return order.from == &"badgers")], [3, false])
	GameState.start_new_game()


func test_academy_timers_wait_while_the_game_is_closed() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.plant(academy.spot(&"moss_bed_1"))
	academy.add(&"glow_moss", 5)
	academy.make(academy.spot(&"cafe"), Catalog.recipe(&"moss_muffin"))
	academy.bricks = 25
	academy.stars = 4
	academy.rebuild(academy.spot(&"dorm_1"))
	academy.spot(&"plot_3").decoration = &"lamp"
	academy.spare[&"table"] = 2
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
	same([academy.spot(&"plot_3").decoration, academy.spare], [&"lamp", {&"table": 2}])
	same(academy.orders.map(func(order: Academy.Order) -> Dictionary: return order.needs), wanted)
	same([GameState.place_name(academy.spot(&"dorm_1").data), GameState.joystick], ["Acorn House", true])
	wait_for(academy, 26)
	same([academy.spot(&"moss_bed_1").is_ripe(), academy.spot(&"cafe").ready.size(), academy.spot(&"dorm_1").stage], [true, 1, Academy.Stage.BUILT])


# Saving


func test_everything_comes_back_after_saving() -> void:
	GameState.start_new_game()
	var friend := Lumari.new(Catalog.familiar(&"mariposa"), Lumari.Rarity.EPIC)
	friend.own_name = "Zippy"
	friend.shimmer = Catalog.weather(&"frostglow")
	GameState.friends.append(friend)
	GameState.kinds.append(&"mariposa")
	GameState.skills.append(&"word_of_truth")
	GameState.map_stars[&"clover_path"] = 2
	GameState.moved_bricks = 7
	GameState.names["stardust"] = "Sparkles"
	GameState.asked.append("stardust")
	GameState.found.append("mariposa:2")
	GameState.defeated[&"pip_raptor"] = 31
	GameState.best_wave = 22
	GameState.lesson = 3
	var battle := GameState.battle
	battle.stardust = 432
	battle.wave = 3
	battle.lights = 14
	battle.retried = true
	battle._glows[2] = Lumari.Rarity.RARE
	battle.build(Catalog.familiar(&"mariposa"), 2)
	battle.grow(battle.tower_at(2))
	battle.tower_at(2).shimmer = Catalog.weather(&"starfall")
	SaveManager.save_game()
	GameState.start_new_game()
	same(SaveManager.load_game(), true)
	friend = GameState.friends[0]
	same([friend.kind.id, friend.rarity, friend.own_name, friend.shimmer.id], [&"mariposa", Lumari.Rarity.EPIC, "Zippy", &"frostglow"])
	same(GameState.kinds, [&"twinkle", &"mariposa"] as Array[StringName])
	same([GameState.map_stars[&"clover_path"], GameState.moved_bricks, GameState.lesson, GameState.best_wave], [2, 7, 3, 22])
	same([GameState.name_of("stardust"), GameState.name_of("nook"), GameState.asked], ["Sparkles", "Cozy Nook", ["stardust"] as Array[String]])
	same(GameState.found, ["mariposa:2", "mariposa:1"] as Array[String])
	same(GameState.defeated[&"pip_raptor"], 31)
	battle = GameState.battle
	same([battle.wave, battle.lights, battle.stardust, battle.retried, battle.knows(&"word_of_truth")], [3, 14, 432 - 90 - 130, true, true])
	var tower := battle.tower_at(2)
	same([tower.kind.id, tower.tier, tower.glow, tower.shimmer.id, tower.spent, tower.can_fight()], [&"mariposa", 2, Lumari.Rarity.RARE, &"starfall", 220, true])


func test_saving_in_a_wave_goes_back_to_when_it_began() -> void:
	GameState.start_new_game()
	var battle := GameState.battle
	battle.build(Catalog.familiar(&"twinkle"), 0)
	battle.call_wave()
	battle._take_off(battle.arrive(Catalog.enemy(&"stomposaur")), 500)
	battle.build(Catalog.familiar(&"twinkle"), 1)
	battle.lights = 5
	SaveManager.save_game()
	SaveManager.load_game()
	battle = GameState.battle
	same([battle.wave, battle.lights, battle.stardust, battle.towers.size(), battle.is_calm()], [0, 20, 140, 1, true])
	same([GameState.defeated[&"stomposaur"], battle.retried], [1, false])


func test_closing_the_game_at_the_end_never_leaves_her_stuck() -> void:
	for won: bool in [true, false]:
		GameState.start_new_game()
		GameState.battle.call_wave()
		GameState.battle._end(won)
		SaveManager.save_game()
		same(SaveManager.load_game(), true)
		var battle := GameState.battle
		same([battle.wave, battle.stardust, battle.can_call(), battle.is_over, battle.retried], [0, 200 if won else 260, true, false, not won])


func test_a_muddled_battle_is_tidied() -> void:
	var battle := make_battle()
	battle.load_from({
		"wave": 99.0, "lights": 0.0, "stardust": -4.0, "glows": [9.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"towers": [7, {"kind": "who", "stone": 1.0}, {"kind": "twinkle", "stone": 9.0}, {"kind": "twinkle", "stone": 0.0, "tier": 8.0}, {"kind": "grizzla", "stone": 0.0}],
	})
	same([battle.wave, battle.lights, battle.stardust, battle.towers.size()], [4, 1, 0, 1])
	same([battle.towers[0].tier, battle.towers[0].glow], [3, Lumari.Rarity.LEGENDARY])


func test_a_muddled_academy_save_is_tidied() -> void:
	var academy := make_academy()
	academy.from_save({
		"bricks": -5.0, "basket": {"who": 3.0, "glow_moss": 2.0, "star_sap": -1.0}, "orders": [7, {"from": "who", "needs": {"glow_moss": 1.0}}],
		"places": {"mill": {"stage": 2.0}, "dorm_1": {"stage": 9.0}, "moss_bed_1": {"planted": true, "left": 900.0}, "cafe": {"queue": ["who", "moss_muffin"], "left": 99.0}},
	})
	same([academy.bricks, academy.basket, academy.orders.size()], [0, {&"glow_moss": 2}, 3])
	same([academy.spot(&"mill").stage, academy.spot(&"dorm_1").stage], [Academy.Stage.CRACKED, Academy.Stage.BUILT])
	same([academy.spot(&"moss_bed_1").left, academy.spot(&"cafe").queue.size(), academy.spot(&"cafe").left], [30.0, 1, 20.0])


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
	same([GameState.academy.bricks, GameState.friends.size(), GameState.battle.stardust, GameState.moved_bricks], [3, 0, 200, -1])


## From the first Floppy's Grove, before Glow Weather. Never change this text either.
func test_a_version_3_save_turns_its_lumari_into_friends() -> void:
	_write_save(
		'{"asked":["nook","stardust"],"best_wave":31,"defeated":{"pip_raptor":40},"eggs":[1,-2],"found":["twinkle:0","twinkle:1"],'
		+ '"guard_mode":false,"kinds":["twinkle","mariposa"],"lesson":6,"lumari":['
		+ '{"kind":"twinkle","level":2,"name":"","rarity":0,"stone":0},{"kind":"twinkle","level":1,"name":"Zippy","rarity":1,"stone":-1}],'
		+ '"names":{"nook":"Sunny Hollow"},"open_stones":4,"promised":[],"save_version":3,"skills":["bunny_hop"],"stardust":321,"wave":4}'
	)
	same(SaveManager.load_game(), true)
	var friends := GameState.friends
	# Her two, and the two eggs that were waiting, the last one from the Dragon.
	same([friends.size(), friends[1].own_name, friends[1].rarity, friends[3].rarity >= Lumari.Rarity.EPIC], [4, "Zippy", Lumari.Rarity.RARE, true])
	same(friends.map(func(one: Lumari) -> WeatherData: return one.shimmer), [null, null, null, null])
	# 321 Stardust, a level for 40 and a stone for 300.
	same([GameState.moved_bricks, GameState.academy.bricks], [13, 13])
	same([GameState.name_of("nook"), GameState.kinds, GameState.skills], ["Sunny Hollow", [&"twinkle", &"mariposa"] as Array[StringName], [&"bunny_hop"] as Array[StringName]])
	same([GameState.battle.wave, GameState.battle.stardust, GameState.defeated[&"pip_raptor"], GameState.best_wave], [0, 200, 40, 31])


## From the build with Glow Weather, before the Academy. Never change this text: it stands for saves already on iPads.
func test_a_version_4_save_keeps_its_shimmers_and_finds_a_cracked_academy() -> void:
	_write_save(
		'{"asked":["nook","stardust","stars"],"best_wave":44,"defeated":{"pip_raptor":90},"eggs":[{"luck":1,"shimmer":"starlit"}],'
		+ '"found":["twinkle:0"],"guard_mode":false,"kinds":["twinkle"],"lesson":6,"lumari":['
		+ '{"kind":"twinkle","level":3,"name":"Zippy","rarity":0,"shimmer":"starlit","stone":0}],'
		+ '"names":{"nook":"Sunny Hollow"},"open_stones":4,"promised":[],"save_version":4,"skills":["bunny_hop"],"stardust":512,"wave":7}'
	)
	same(SaveManager.load_game(), true)
	same([GameState.friends[0].own_name, GameState.friends[0].shimmer, GameState.friends[1].shimmer], ["Zippy", Catalog.shimmer(&"starlit"), Catalog.shimmer(&"starlit")])
	var academy := GameState.academy
	# 512 Stardust, levels for 140 and a stone for 300.
	same([academy.bricks, academy.basket.size(), academy.orders.size(), academy.spot(&"dorm_1").stage], [19, 0, 3, Academy.Stage.CRACKED])
	same(academy.orders[0].needs, Catalog.academy.first_needs)


## From the build with the Academy, before the battle maps. Never change this text either.
func test_a_version_5_save_keeps_every_name_glow_and_shimmer() -> void:
	_write_save(
		'{"academy":{"basket":{"dino_pebble":2,"glow_moss":3},"bricks":12,"orders":[{"from":"mushy","needs":{"glow_moss":2}}],'
		+ '"places":{"dorm_1":{"stage":2}},"sent":4,"stars":6},"asked":["nook","stardust","kind:pip_raptor","academy"],"best_wave":51,'
		+ '"defeated":{"ember":2,"pip_raptor":120},"eggs":[{"luck":0,"shimmer":"frostlit"},{"luck":-2,"shimmer":""}],'
		+ '"found":["twinkle:0","mariposa:3","mariposa:prismatic"],"guard_mode":true,"joystick":true,"kinds":["twinkle","mariposa","unicorn"],"lesson":6,"lumari":['
		+ '{"kind":"twinkle","level":5,"name":"Zippy","rarity":2,"shimmer":"starlit","stone":0},'
		+ '{"kind":"mariposa","level":1,"name":"Lady Wing","rarity":3,"shimmer":"","stone":-1}],'
		+ '"names":{"dorm_1":"Acorn House","kind:pip_raptor":"Zoomy","nook":"Sunny Hollow","stardust":"Moonbeams"},"open_stones":6,'
		+ '"promised":["unicorn"],"save_version":5,"skills":["bunny_hop","word_of_truth"],"stardust":9000,"wave":12}'
	)
	same(SaveManager.load_game(), true)
	var friends := GameState.friends
	same(friends.map(func(one: Lumari) -> String: return one.display_name()).slice(0, 2), ["Zippy", "Lady Wing"])
	same([friends[0].looks(), friends[1].looks()], ["Starlit Epic", "Legendary"])
	# The egg that was waiting is the kind she had been promised.
	same([friends.size(), friends[2].kind.id, friends[2].shimmer.id, friends[3].rarity >= Lumari.Rarity.EPIC], [4, &"unicorn", &"frostglow", true])
	same("mariposa:3" in GameState.found and "unicorn:frostlit" in GameState.found, true)
	same([GameState.moved_bricks, GameState.academy.bricks], [100, 112])
	var academy := GameState.academy
	same([academy.stars, academy.sent, academy.count(&"glow_moss"), academy.count(&"dino_pebble")], [6, 4, 3, 2])
	same([academy.spot(&"dorm_1").stage, GameState.place_name(academy.spot(&"dorm_1").data)], [Academy.Stage.BUILT, "Acorn House"])
	same([GameState.kind_name(Catalog.enemy(&"pip_raptor")), GameState.name_of("stardust"), GameState.joystick], ["Zoomy", "Moonbeams", true])
	same(GameState.skills, [&"bunny_hop", &"word_of_truth"] as Array[StringName])
	same([GameState.lesson, GameState.defeated[&"ember"]], [0, 2])
	SaveManager.save_game()
	same(JSON.parse_string(FileAccess.get_file_as_string(SaveManager.path))["save_version"], float(SaveManager.SAVE_VERSION))
	same(SaveManager.load_game(), true)
	same([GameState.friends.size(), GameState.academy.bricks], [4, 112])


func test_a_version_6_save_keeps_its_battle_and_opens_more_buildings() -> void:
	_write_save(
		'{"academy":{"basket":{"glow_moss":3},"bricks":70,"places":{"dorm_1":{"left":0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"library":{"left":0,"planted":false,"queue":[],"ready":[],"stage":0}},"sent":7,"stars":8},"asked":["academy","dorm_1"],'
		+ '"battle":{"beaten":4,"glows":[0,-1,-1,-1,-1,-1],"lights":18,"map":"clover_path","retried":false,"scooped":0,"stardust":77,'
		+ '"towers":[{"kind":"twinkle","shimmer":"","spent":60,"stone":0,"tier":1}],"wave":2},"best_wave":9,"defeated":{},"found":[],'
		+ '"friends":[],"joystick":false,"kinds":["twinkle"],"lesson":3,"map_stars":{"clover_path":2},"moved_bricks":-1,'
		+ '"names":{"dorm_1":"Acorn House"},"save_version":6,"skills":[]}'
	)
	same(SaveManager.load_game(), true)
	var academy := GameState.academy
	same([academy.bricks, academy.stars, academy.level(), academy.spare.size(), academy.count(&"glow_moss")], [70, 8, 2, 0, 3])
	same([academy.spot(&"dorm_1").stage, GameState.place_name(academy.spot(&"dorm_1").data)], [Academy.Stage.BUILT, "Acorn House"])
	same([GameState.battle.wave, GameState.battle.stardust, GameState.battle.lights, GameState.battle.towers.size()], [2, 77, 18, 1])
	same(academy.rebuild(academy.spot(&"library")), true)


func test_what_no_longer_fits_is_left_out() -> void:
	_write_save(
		'{"save_version":3,"stardust":5,"skills":["flying"],"kinds":["who"],"defeated":{"who":3},'
		+ '"lumari":[{"kind":"who"},{"kind":"twinkle","stone":0,"level":99},7]}'
	)
	same(SaveManager.load_game(), true)
	same([GameState.friends.size(), GameState.kinds], [1, [&"twinkle"] as Array[StringName]])
	same(GameState.skills.size() + GameState.defeated.size(), 0)


func test_an_unreadable_save_starts_a_new_game_and_is_kept() -> void:
	for text: String in ["{oops", "[]", '{"save_version":1}', '{"save_version":3}', '{"save_version":3,"lumari":[],"stardust":[]}', '{"save_version":6}']:
		GameState.start_new_game()
		_write_save(text)
		same(SaveManager.load_game(), false)
		same([GameState.battle.wave, GameState.battle.stardust], [0, 200])
		same(FileAccess.get_file_as_string(SaveManager.path + ".unreadable"), text)

# Expeditions


## The two who always come along.
func pair() -> Array[HeroData]:
	return Catalog.heroes().filter(func(hero: HeroData) -> bool: return hero.id in [&"floppy", &"gregory"])


## Both heroes and every dinosaur, with luck that is the same each time.
func make_expedition(dinosaurs := true) -> Expedition:
	var balance: BalanceData = Catalog.balance.duplicate()
	balance.pebble_chance = 0
	var expedition := Expedition.new(balance, Catalog.expedition(&"badger_hollow"), pair())
	expedition.random.seed = 7
	expedition.helps_themselves = false
	if not dinosaurs:
		expedition.beasts.clear()
	return expedition


## One awake dinosaur beside the heroes.
func meet(expedition: Expedition, kind: StringName, away := Vector2(1, 0)) -> Expedition.Beast:
	expedition._add_beast(Catalog.enemy(kind), expedition.heroes[0].walker.position + away)
	var beast: Expedition.Beast = expedition.beasts.back()
	beast.mood = Expedition.Mood.CHASE
	return beast


func pass_time(expedition: Expedition, seconds: float) -> void:
	for i in roundi(seconds / STEP):
		expedition.step(STEP)


func test_every_expedition_is_complete_and_can_be_walked() -> void:
	same(Catalog.heroes().map(func(hero: HeroData) -> StringName: return hero.id), [&"floppy", &"gregory", &"sydney"])
	for hero in Catalog.heroes():
		same(hero.portrait != null and hero.skill_icon != null and hero.puff > 0 and hero.reach > 0, true)
		same([ResourceLoader.exists(hero.cast_path), ResourceLoader.exists(hero.magic_path)], [true, true])
		same([hero.cast_times.size(), hero.magic_times.size(), hero.skill_words.is_empty()], [9, 9, false])
		same(Sounds.FILES.has(hero.skill_sound), true)
		same([hero.magic_colors.size(), hero.throw_picture != null, hero.dizzy_picture != null], [3, true, true])
		# The strongest picture of the magic comes just as the spell lands.
		var since_start := hero.skill_lands_sec - hero.magic_starts_sec
		same([SpellView.frame_at(hero.magic_times, since_start - 0.02), SpellView.frame_at(hero.magic_times, since_start + 0.02)], [4, 5])
	for map in Catalog.expeditions():
		var width := map.rows[0].length()
		same(Array(map.rows).all(func(row: String) -> bool: return row.length() == width), true)
		same([map.places("S").size(), map.places("H").size(), map.crates.size()], [1, 1, map.places("C").size()])
		same(map.members.is_empty() or map.family_name.is_empty(), false)
		for item in map.crates:
			same(Catalog.item(item) != null, true)
		var expedition := Expedition.new(Catalog.balance, map, Catalog.heroes())
		var walker := expedition.heroes[0].walker
		same(walker.can_reach(expedition.door()), true)
		for stop: Expedition.Stop in expedition.lanterns + expedition.crates:
			same(walker.can_reach(expedition._beside(stop.at, walker.position, 0)), true)
		for beast in expedition.beasts:
			same([beast.kind.expedition_blight > 0, beast.kind.warn_sec > 0, beast.kind.circle > 0], [true, true, true])
			same(walker.can_reach(beast.home), true)
		# The family can stroll about the Academy.
		var visitor := GameState.academy.make_walker()
		visitor.position = Catalog.map.start
		for i in map.members.size():
			same(visitor.can_reach(map.home + Vector2(-2.2 + 4.2 * i, 0.7)), true)


func test_heroes_throw_smoothly_between_two_throws() -> void:
	for hero in Catalog.heroes():
		var rig := PuppetRig.of(hero.id)
		for view in rig.views:
			for piece: PuppetRig.Piece in rig.views[view]:
				same(rig.sheet.cells.has(piece.name), true)
		var starts := HeroPose.throw_starts(hero.throw)
		var ends := HeroPose.throw_ends(hero.throw)
		# There is time to wind up again before the next one.
		same(ends - starts <= hero.every_sec + 0.001, true)
		# No jump from one picture to the next, even on a slow screen.
		var last := HeroPose.throw(hero.throw, starts)
		var at := starts
		while at < ends:
			at += 1.0 / 240
			var pose := HeroPose.throw(hero.throw, at)
			for joint in HeroPose.COUNT:
				same(absf(pose[joint] - last[joint]) < 25, true)
			last = pose


func test_heroes_wind_up_at_whoever_they_send_magic_at() -> void:
	var expedition := make_expedition(false)
	expedition.beasts.clear()
	var hero := expedition.heroes[0]
	same(expedition.aim_of(hero), null)
	var near := meet(expedition, &"pip_raptor", Vector2(1, 0))
	var far := meet(expedition, &"pip_raptor", Vector2(1.5, 0))
	same(expedition.aim_of(hero), near)
	expedition.focus = far
	same(expedition.aim_of(hero), far)


func test_a_tap_moves_everyone_and_a_chosen_hero_goes_alone() -> void:
	var expedition := make_expedition(false)
	var gregory := expedition.heroes[1]
	expedition.go(Vector2(7.5, 9.5))
	pass_time(expedition, 3)
	same(expedition.heroes.all(func(hero: Expedition.Member) -> bool: return hero.walker.position.distance_to(Vector2(7.5, 9.5)) < 2), true)
	var stayed := gregory.walker.position
	expedition.go(Vector2(4.5, 9.5), expedition.heroes[0])
	pass_time(expedition, 2)
	same([expedition.heroes[0].walker.position, gregory.walker.position], [Vector2(4.5, 9.5), stayed])


func test_heroes_help_while_they_walk() -> void:
	var expedition := make_expedition(false)
	var beast := meet(expedition, &"stomposaur", Vector2(2, 0))
	expedition.go(Vector2(8.5, 9.5), expedition.heroes[0])
	expedition.step(STEP)
	same([expedition.heroes[0].walker.is_running(), beast.blight < beast.kind.expedition_blight], [true, true])


func test_a_bump_only_reaches_who_is_still_in_the_circle() -> void:
	var expedition := make_expedition(false)
	var beast := meet(expedition, &"stomposaur")
	var floppy := expedition.heroes[0]
	var gregory := expedition.heroes[1]
	gregory.walker.position = floppy.walker.position + Vector2(0, 0.4)
	beast.mood = Expedition.Mood.WARN
	beast.aim = floppy.walker.position
	floppy.walker.position += Vector2(3, 0)
	expedition._bump(beast)
	same([floppy.puff, gregory.puff], [100.0, 190.0 - 22 * 0.6])
	expedition.is_gentle = false
	expedition._bump(beast)
	same(gregory.puff, 190.0 - 22 * 0.6 - 22)


func test_only_two_get_ready_to_bump() -> void:
	var expedition := make_expedition(false)
	for i in 6:
		meet(expedition, &"shellback", Vector2.from_angle(i) * 1.2)
	var most := 0
	for i in 200:
		expedition.step(STEP)
		most = maxi(most, expedition.beasts.filter(func(beast: Expedition.Beast) -> bool: return beast.mood == Expedition.Mood.WARN).size())
	same(most, 2)


func test_a_group_wakes_together_and_turns_back_far_from_home() -> void:
	var expedition := make_expedition()
	pass_time(expedition, 1)
	same(expedition.is_busy(), false)
	var group := expedition.beasts.filter(func(beast: Expedition.Beast) -> bool: return beast.group == 0)
	expedition.heroes[0].walker.position = group[0].home - Vector2(4, 0)
	expedition.step(STEP)
	same(group.all(func(beast: Expedition.Beast) -> bool: return beast.mood == Expedition.Mood.CHASE), true)
	same(expedition.beasts.any(func(beast: Expedition.Beast) -> bool: return beast.group > 0 and beast.mood != Expedition.Mood.REST), false)
	var far: Expedition.Beast = expedition.beasts.back()
	far.walker.position = far.home - Vector2(Expedition.GIVES_UP + 1, 0)
	far.mood = Expedition.Mood.CHASE
	expedition._chase(far, STEP)
	same([far.mood, far.walker.goal()], [Expedition.Mood.REST, far.home])


func test_both_skills_do_what_they_say_and_wait() -> void:
	var expedition := make_expedition(false)
	var beast := meet(expedition, &"shellback", Vector2(1.5, 0))
	var from := beast.walker.position
	same(expedition.use_at(expedition.heroes[0], Vector2.ZERO), true)
	# Held from the tap, and nothing more until the magic lands.
	same([beast.blight, beast.mood, beast.walker.position], [320.0, Expedition.Mood.DAZED, from])
	# So that only the spell takes Blight off.
	for hero in expedition.heroes:
		hero.cooldown = 99
	pass_time(expedition, 0.55)
	same([beast.blight, beast.mood, beast.walker.position.x > from.x + 1], [280.0, Expedition.Mood.DAZED, true])
	same(expedition.use_at(expedition.heroes[0], Vector2.ZERO), false)
	beast.walker.position = expedition.heroes[1].walker.position + Vector2(1, 0)
	same(expedition.use_at(expedition.heroes[1], beast.walker.position), true)
	pass_time(expedition, 0.55)
	same([beast.blight, beast.left > 2.9], [260.0, true])
	expedition.beasts.clear()
	pass_time(expedition, 14.1)
	same([expedition.can_use(expedition.heroes[0]), expedition.can_use(expedition.heroes[1])], [true, false])


func test_a_spell_lands_once_even_from_a_dizzy_hero_and_not_after_starting_again() -> void:
	var expedition := make_expedition(false)
	var floppy := expedition.heroes[0]
	var beast := meet(expedition, &"shellback", Vector2(1.5, 0))
	expedition.skill_landed.connect(func(_hero: Expedition.Member) -> void: _events.append("landed"))
	for hero in expedition.heroes:
		hero.cooldown = 99
	expedition.press_skill(floppy)
	expedition.go(floppy.walker.position - Vector2(0.4, 0), floppy)
	var stood := floppy.walker.position
	expedition.step(STEP)
	same(floppy.walker.position, stood)
	floppy.is_dizzy = true
	pass_time(expedition, 1)
	same([_events, beast.blight], [["landed"] as Array[String], 280.0])
	floppy.is_dizzy = false
	floppy.skill_left = 0
	expedition.press_skill(floppy)
	expedition._start_again()
	pass_time(expedition, 1)
	same([_events.size(), floppy.cast_left], [1, 0.0])


func test_a_lantern_gives_puff_back_and_is_where_they_start_again() -> void:
	var expedition := make_expedition()
	var floppy := expedition.heroes[0]
	expedition.beasts = expedition.beasts.filter(func(beast: Expedition.Beast) -> bool: return beast.group > 0)
	var others := expedition.beasts.size()
	floppy.walker.position = expedition.lanterns[0].at + Vector2(1, 0)
	expedition.heroes[1].is_dizzy = false
	floppy.puff = 10
	expedition.lanterns[0].progress = 0.999
	expedition.step(STEP)
	same([expedition.lit(), floppy.puff >= 60.0], [1, true])
	expedition.beasts[0].blight = 1
	for hero in expedition.heroes:
		hero.walker.position = Vector2(15.5, 9.5)
		hero.is_dizzy = true
	expedition.beasts[0].mood = Expedition.Mood.CHASE
	expedition.step(STEP)
	same([expedition.times_started_again, expedition.beasts.size(), expedition.beasts[0].share()], [1, others, 1.0])
	same(expedition.heroes.all(func(hero: Expedition.Member) -> bool: return hero.share() == 1 and hero.walker.position.distance_to(expedition.lanterns[0].at) < 2), true)


func test_a_dizzy_hero_gets_up_once_it_is_calm() -> void:
	var expedition := make_expedition(false)
	var beast := meet(expedition, &"shellback", Vector2(8, 0))
	expedition.heroes[0].is_dizzy = true
	expedition.step(STEP)
	same(expedition.heroes[0].is_dizzy, true)
	expedition.beasts.erase(beast)
	expedition.step(STEP)
	same([expedition.heroes[0].is_dizzy, expedition.heroes[0].puff], [false, 40.0])


func test_the_hideout_opens_when_every_lantern_is_lit() -> void:
	var expedition := make_expedition(false)
	expedition.heroes[0].walker.position = expedition.door()
	expedition.step(STEP)
	same(expedition.is_over, false)
	for lantern in expedition.lanterns:
		lantern.done = true
	expedition.step(STEP)
	same(expedition.is_over, true)


func test_a_family_comes_home_once_and_a_replay_pays_less() -> void:
	GameState.start_new_game()
	var map := Catalog.expedition(&"badger_hollow")
	for pays: int in [map.first_bricks, map.again_bricks]:
		var before := GameState.academy.bricks
		GameState.start_expedition(map)
		var expedition := GameState.expedition
		expedition.beasts.clear()
		expedition.heroes[0].walker.position = expedition._beside(expedition.crates[0].at, Vector2.ZERO, 0)
		expedition.step(STEP)
		for lantern in expedition.lanterns:
			lantern.done = true
		expedition.heroes[0].walker.position = expedition.door()
		expedition.step(STEP)
		same(GameState.academy.bricks - before, pays)
	same([GameState.rescued, GameState.academy.count(map.crates[0]), GameState.is_on_expedition()], [[&"badgers"] as Array[StringName], 4, false])


func test_friends_ask_for_materials_after_a_rescue() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.sent = 20
	same(academy._is_wanted(Catalog.item(&"stomp_stone")), false)
	academy.home = [&"badgers"]
	same(academy._is_wanted(Catalog.item(&"stomp_stone")), true)


func test_an_expedition_goes_on_from_its_last_lantern_after_saving() -> void:
	GameState.start_new_game()
	GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
	var expedition := GameState.expedition
	expedition.lanterns[0].done = true
	expedition._last_lantern = 0
	expedition.crates[1].done = true
	expedition.beasts.remove_at(0)
	var left := expedition.beasts.map(func(beast: Expedition.Beast) -> int: return beast.index)
	GameState.gentle = false
	GameState.rescued.append(&"badgers")
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	var back := GameState.expedition
	same([back.lit(), back.crates[0].done, back.crates[1].done, back.is_gentle], [1, false, true, false])
	same(back.beasts.map(func(beast: Expedition.Beast) -> int: return beast.index), left)
	same(back.heroes[0].walker.position.distance_to(back.lanterns[0].at) < 2, true)
	same([GameState.rescued, GameState.academy.home], [[&"badgers"] as Array[StringName], [&"badgers"] as Array[StringName]])
	GameState.start_new_game()
	same([GameState.expedition, GameState.gentle], [null, true])


func test_a_muddled_expedition_is_tidied() -> void:
	_write_save('{"save_version":8,"friends":[],"expedition":{"map":"badger_hollow","lanterns":"x","last":9,"crates":[7,"a"],"beaten":{}},"rescued":["who",3],"gentle":"no"}')
	same(SaveManager.load_game(), true)
	same([GameState.expedition.lit(), GameState.rescued.size(), GameState.gentle], [0, 0, true])
	_write_save('{"save_version":8,"friends":[],"expedition":{"map":"nowhere"}}')
	same([SaveManager.load_game(), GameState.expedition], [true, null])


func test_pretend_players_always_bring_the_family_home() -> void:
	var player: GDScript = load("res://tests/expedition_balance.gd")
	var one: Node = player.new()
	for map in Catalog.expeditions():
		for number in 3:
			var expedition := Expedition.new(Catalog.balance, map, Catalog.heroes())
			expedition.random.seed = number
			var random := RandomNumberGenerator.new()
			random.seed = number
			one._play(expedition, "slow", random)
			same([expedition.is_over, expedition.seconds < 240], [true, true])
	one.free()


# Seal-Light Forays


## A Foray where everything stays where it is, for the rules. The game's own are made by ForayGenerator.
func plain_clearing() -> ExpeditionData:
	var map := ExpeditionData.new()
	map.rows = PackedStringArray([
		"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		"TTTT.....TTTT......TTTT....TTTT",
		"T.........................b...T",
		"T....b......P:....o...........T",
		"T..........::::...............T",
		"T.....:::::::::...............T",
		"T..S:::::...:::::.......::::..T",
		"T:::::.......:::::::::::::P...T",
		"T::.....o........:::::::::::..T",
		"T....................:::......T",
		"T......~~~~....b..............T",
		"T.b....~~~~.........o......b..T",
		"TTT..........TTT.......TTT...TT",
		"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
	])
	# As far from the top as in the game.
	map.rows.insert(0, map.rows[0])
	map.waves = PackedStringArray([
		"2 pip_raptor, wait 4, 3 pip_raptor, wait 4, 3 pip_raptor", "3 pip_raptor, wait 4, 3 pip_raptor, wait 4, 4 pip_raptor",
	])
	return map


## Its heroes stand beside the first portal.
func make_foray() -> Expedition:
	var balance: BalanceData = Catalog.balance.duplicate()
	balance.pebble_chance = 0
	var foray := Expedition.new(balance, plain_clearing(), pair())
	foray.random.seed = 7
	foray.helps_themselves = false
	stand_by(foray, foray.pylons[0])
	foray.portal_swirled.connect(func(_p: WardPylon, _k: EnemyData, count: int) -> void: _events.append("swirl %d" % count))
	foray.stepped_out.connect(func(_b: Expedition.Beast, _p: WardPylon) -> void: _events.append("out"))
	foray.portal_shut.connect(func(_p: WardPylon) -> void: _events.append("shut"))
	foray.ended.connect(func() -> void: _events.append("won"))
	foray.retreated.connect(func() -> void: _events.append("retreat"))
	return foray


func stand_by(foray: Expedition, pylon: WardPylon) -> void:
	for i in foray.heroes.size():
		foray.heroes[i].walker.stop()
		foray.heroes[i].walker.position = foray._open_beside(pylon.at)[i]


## Heroes far away, at the start of the path.
func keep_away(foray: Expedition) -> void:
	for hero in foray.heroes:
		hero.walker.stop()
		hero.walker.position = Vector2(1.5, 12.5)


func test_every_clearing_has_room_for_every_tier() -> void:
	var balance := Catalog.forays
	for file in ResourceLoader.list_directory("res://data/forays"):
		if file.begins_with("clearing"):
			same([file, load("res://data/forays/" + file) in balance.clearings], [file, true])
	for clearing in balance.clearings:
		same([clearing.size(), clearing.places("S").size(), clearing.has_hideout()], [Vector2i(31, 16), 1, false])
		same(Array(clearing.rows).all(func(row: String) -> bool: return row.length() == 31), true)
		var spots := clearing.places(ExpeditionData.SPARE_PORTAL)
		var beds := clearing.places(ExpeditionData.SPARE_DINOSAUR)
		same([spots.size() >= 5, clearing.places(ExpeditionData.SPARE_CRATE).size() >= 3, beds.size() >= 6], [true, true, true])
		# With something on every spare spot at once, all can still be reached.
		var full: ExpeditionData = clearing.duplicate()
		# A plain duplicate() would write in the clearing itself.
		full.rows = clearing.rows.duplicate()
		for i in full.rows.size():
			full.rows[i] = full.rows[i].replace(ExpeditionData.SPARE_PORTAL, "P").replace(ExpeditionData.SPARE_CRATE, "C")
		full.waves.resize(spots.size())
		var foray := Expedition.new(Catalog.balance, full, Catalog.heroes())
		for at in full.places("P") + full.places("C"):
			same([clearing.id, at, foray._open_beside(at).filter(foray.heroes[0].walker.can_reach).size() > 3], [clearing.id, at, true])
		for at in beds:
			same([clearing.id, at, foray.heroes[0].walker.can_reach(at)], [clearing.id, at, true])
			# Nobody wakes before she takes a step.
			same(at.distance_to(clearing.start()) > Catalog.balance.wake_reach + 1, true)


func test_two_hundred_forays_of_every_tier_can_be_played() -> void:
	var balance := Catalog.forays
	var kinds: Array[Array] = [["p"], ["p", "s"], ["p", "s", "k"]]
	var portals: Array[Array] = [[2], [3], [3, 4]]
	var bricks: Array[int] = [10, 12, 15]
	var crates: Array[Array] = [[], [&"stomp_stone", &"thorn_timber"], [&"stomp_stone", &"thorn_timber"]]
	for tier in [1, 2, 3]:
		var counts := {}
		var looks := {}
		for number in 200:
			var map := ForayGenerator.make(tier, number)
			var wrong: Array[String] = []
			var at := map.places("P")
			counts[at.size()] = true
			looks[map.rows] = true
			var held := map.crates.duplicate()
			held.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
			if held != crates[tier - 1] or map.places("C").size() != held.size() or (held and map.crate_count != 2):
				wrong.append("crates")
			if map.again_bricks != bricks[tier - 1] or map.waves.size() != at.size() or not map.is_foray():
				wrong.append("numbers")
			for i in at.size():
				if at[i].distance_to(map.start()) < balance.least_from_start:
					wrong.append("near the start")
				for j in i:
					if at[i].distance_to(at[j]) < balance.least_between_portals:
						wrong.append("near each other")
			for row in map.rows:
				for letter in ExpeditionData.SPARE:
					if letter in row:
						wrong.append("spare spot left")
			for letter in ExpeditionData.DINOSAURS:
				if letter not in kinds[tier - 1] and map.places(letter):
					wrong.append("resting " + letter)
			var foray := Expedition.new(Catalog.balance, map, Catalog.heroes())
			var walker := foray.heroes[0].walker
			if foray.beasts.size() != balance.tier(tier).resting.size() or not foray.beasts.all(func(beast: Expedition.Beast) -> bool: return walker.can_reach(beast.home)):
				wrong.append("resting dinosaurs")
			for crate in foray.crates:
				if not foray._open_beside(crate.at).any(walker.can_reach):
					wrong.append("crate out of reach")
			for pylon in foray.pylons:
				var tiles := foray._open_beside(pylon.at)
				if tiles.size() <= 3 or not tiles.all(walker.can_reach):
					wrong.append("portal out of reach")
			same([tier, number, wrong], [tier, number, [] as Array[String]])
		var seen := counts.keys()
		seen.sort()
		same([seen, looks.size() > 20], [portals[tier - 1], true])
		# Everyone in its lines belongs to this tier, and has time to step out.
		var lines := balance.tier(tier).waves
		same(lines.size() >= balance.tier(tier).most_portals, true)
		var made := ExpeditionData.new()
		made.waves = lines
		made.build_sec = balance.tier(tier).build_sec
		var allowed: Array = kinds[tier - 1].map(func(letter: String) -> StringName: return ExpeditionData.DINOSAURS[letter])
		for i in lines.size():
			var written := 0
			for part in lines[i].split(","):
				var words := part.strip_edges().split(" ")
				if words[0] != "wait":
					written += int(words[0])
					same([words[1], StringName(words[1]) in allowed], [words[1], true])
			var pylon := WardPylon.new(made, i, Vector2.ZERO)
			pylon.place(Vector2.ONE, Catalog.balance.group_gap_sec)
			same([tier, i, pylon._arrivals.size()], [tier, i, written])


func test_the_same_seed_makes_the_same_foray() -> void:
	for tier in [1, 2, 3]:
		for number in 20:
			var one := ForayGenerator.make(tier, number)
			var other := ForayGenerator.make(tier, number)
			same([one.rows, one.waves, one.crates], [other.rows, other.waves, other.crates])
	# The clearing itself is never written in.
	same(Catalog.forays.clearings.all(func(map: ExpeditionData) -> bool: return map.places("P").is_empty() and map.places(ExpeditionData.SPARE_PORTAL).size() >= 5), true)


func test_tiers_open_with_the_badgers_and_clover_path() -> void:
	var gates := func() -> Array: return [1, 2, 3].map(GameState.foray_tier_open)
	for case: Array in [
		['[]', '{}', [true, false, false]],
		['["badgers"]', '{}', [true, true, false]],
		['[]', '{"clover_path":3}', [true, false, false]],
		['["badgers"]', '{"clover_path":1}', [true, true, true]],
	]:
		# From the build before tiers. Never change this text: it stands for saves already on iPads.
		_write_save('{"academy":{"bricks":41},"asked":["academy","portal_shut"],"friends":[],"kinds":["twinkle"],"map_stars":%s,"rescued":%s,"save_version":13}' % [case[1], case[0]])
		same([SaveManager.load_game(), GameState.academy.bricks, gates.call()], [true, 41, case[2]])
	same(SaveManager.SAVE_VERSION, 18)
	GameState.start_new_game()
	same(gates.call(), [true, false, false])


func test_the_portal_circle_asks_which_foray() -> void:
	for is_open: bool in [false, true]:
		GameState.start_new_game()
		GameState.asked.append("academy")
		if is_open:
			GameState.rescued.append(&"badgers")
			GameState.map_stars[&"clover_path"] = 1
		var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
		add_child(world)
		if world._popup:
			world._popup.close()
		world.expedition_pressed.connect(func() -> void: _events.append("off"))
		world._choose_foray()
		await get_tree().process_frame
		var buttons := world._popup.find_children("*", "Button", true, false)
		same(buttons.map(func(one: Button) -> String: return one.text), ["Gentle Drift (I)", "Stirring Rift (II)", "Heavy Breach (III)", "Not now"])
		same(buttons.map(func(one: Button) -> bool: return one.disabled), [false, not is_open, not is_open, false])
		same(buttons.all(func(one: Button) -> bool: return one.size.x >= 64 and one.size.y >= 64), true)
		var words := world._popup.find_children("*", "Label", true, false).map(func(one: Label) -> String: return one.text)
		same(["Opens when the Badgers are home" in words, "Opens when Clover Path is defended" in words], [not is_open, not is_open])
		same(world._popup._page.size.y < PaperPopup.DESIGN_SIZE.y - 40, true)
		buttons[3].pressed.emit()
		same([world._popup, GameState.expedition, _events.size()], [null, null, 0])
		if is_open:
			world._choose_foray()
			world._popup.find_children("*", "Button", true, false)[2].pressed.emit()
			same([GameState.foray_tier, GameState.expedition.map.display_name, _events], [3, "Heavy Breach", ["off"] as Array[String]])
		world.free()
	GameState.start_new_game()


func test_the_rescue_card_follows_the_rescue() -> void:
	GameState.start_new_game()
	var hollow := Catalog.expedition(&"badger_hollow")
	var card := func() -> Array: return [GameState.portal_rescue_map().id, GameState.rescue_card_state(hollow)]
	same(card.call(), [&"badger_hollow", GameState.RescueCardState.READY])
	same([GameState.rescue_card_state(null), GameState.resume_or_start_rescue(null)], [GameState.RescueCardState.HOME_SAFE, false])
	same([GameState.resume_or_start_rescue(hollow), GameState.expedition.map], [true, hollow])
	var rescue := GameState.expedition
	same(card.call(), [&"badger_hollow", GameState.RescueCardState.IN_PROGRESS])
	# It is the same one again, not a new one, also from behind a Foray.
	same([GameState.resume_or_start_rescue(hollow), GameState.expedition == rescue], [true, true])
	GameState.start_foray(1, 7)
	same(card.call(), [&"badger_hollow", GameState.RescueCardState.IN_PROGRESS])
	same([GameState.resume_or_start_rescue(hollow), GameState.expedition == rescue, GameState.waiting_rescue], [true, true, null])
	# A Foray she left behind is no rescue.
	GameState.start_new_game()
	GameState.start_foray(1, 7)
	same(card.call(), [&"badger_hollow", GameState.RescueCardState.READY])
	same([GameState.resume_or_start_rescue(hollow), GameState.expedition.map], [true, hollow])
	# The family is home.
	GameState.expedition.is_over = true
	GameState.expedition.ended.emit()
	var over := GameState.expedition
	same(card.call(), [&"badger_hollow", GameState.RescueCardState.HOME_SAFE])
	same([GameState.resume_or_start_rescue(hollow), GameState.expedition == over], [false, true])
	GameState.start_new_game()


func test_a_finished_rescue_only_leads_home() -> void:
	GameState.start_new_game()
	GameState.asked.append("expedition")
	GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
	var world: ExpeditionWorld = load("res://scenes/expedition_world.tscn").instantiate()
	add_child(world)
	world.academy_pressed.connect(func() -> void: _events.append("home"))
	world._show_result()
	var buttons := world._popup.find_children("*", "Button", true, false)
	same(buttons.map(func(one: Button) -> String: return one.text), ["Go home"])
	buttons[0].pressed.emit()
	same(_events, ["home"] as Array[String])
	world.free()
	GameState.start_new_game()


func test_an_older_save_with_the_badgers_home_is_home_safe() -> void:
	# From the build before the cards. Never change this text: it stands for saves already on iPads.
	_write_save('{"academy":{"bricks":41},"asked":["academy"],"friends":[],"kinds":["twinkle"],"rescued":["badgers"],"save_version":14}')
	same(SaveManager.load_game(), true)
	var map := GameState.portal_rescue_map()
	same([map.id, GameState.rescue_card_state(map)], [&"badger_hollow", GameState.RescueCardState.HOME_SAFE])
	same([GameState.resume_or_start_rescue(map), GameState.expedition], [false, null])
	GameState.start_new_game()


func test_the_portal_circle_shows_three_cards() -> void:
	var hollow := Catalog.expedition(&"badger_hollow")
	for state: GameState.RescueCardState in GameState.RescueCardState.values():
		GameState.start_new_game()
		GameState.asked.append("academy")
		_events.clear()
		match state:
			GameState.RescueCardState.IN_PROGRESS:
				GameState.start_expedition(hollow)
				GameState.start_foray(1, 7)
			GameState.RescueCardState.HOME_SAFE: GameState.rescued.append(&"badgers")
		var world: AcademyWorld = load("res://scenes/academy_world.tscn").instantiate()
		add_child(world)
		if world._popup:
			world._popup.close()
		world.expedition_pressed.connect(func() -> void: _events.append("off"))
		world.grove_pressed.connect(func() -> void: _events.append("battle"))
		var open := func() -> Array[Node]:
			world._open_portal()
			return world._popup.find_children("*", "Button", true, false)
		var buttons: Array[Node] = open.call()
		await get_tree().process_frame
		# The X, then the three cards.
		same(buttons.map(func(one: Button) -> bool: return one.disabled), [false, false, state == GameState.RescueCardState.HOME_SAFE, false])
		same(buttons.all(func(one: Button) -> bool: return one.size.x >= 72 and one.size.y >= 72), true)
		same(world._popup._page.size.x < PaperPopup.DESIGN_SIZE.x - 40 and world._popup._page.size.y < PaperPopup.DESIGN_SIZE.y - 40, true)
		for card: Button in buttons.slice(1, 4):
			same(card.get_child(0).get_combined_minimum_size().y <= card.size.y - 16, true)
		var words := buttons[2].find_children("*", "Label", true, false).map(func(one: Label) -> String: return one.text)
		same([words[0], words[2]], ["Badger Hollow", ["Rescue", "Back to Rescue!", "Home Safe!"][state]])
		buttons[0].pressed.emit()
		same([world._popup, _events.size()], [null, 0])
		open.call()[3].pressed.emit()
		same([world._popup, _events], [null, ["battle"] as Array[String]])
		open.call()[1].pressed.emit()
		same([world._popup is ChoicePopup, _events.size()], [true, 1])
		world._popup.close()
		if state != GameState.RescueCardState.HOME_SAFE:
			open.call()[2].pressed.emit()
			same([world._popup, _events.back(), GameState.expedition.map], [null, "off", hollow])
		world.free()
	GameState.start_new_game()


# Sydney joins


## A new game where her Workshop and Library is mended.
func let_sydney_join() -> void:
	GameState.start_new_game()
	GameState.asked.assign(["academy", "library"])
	GameState.debug(&"sydney")


func ids(team: Array) -> Array:
	return team.map(func(one: Variant) -> StringName: return one.id if one is HeroData else one.data.id)


## Everyone, beside dinosaurs a test sends in, with nothing done by itself.
func make_trio() -> Expedition:
	var balance: BalanceData = Catalog.balance.duplicate()
	balance.pebble_chance = 0
	var expedition := Expedition.new(balance, Catalog.expedition(&"badger_hollow"), Catalog.heroes())
	expedition.helps_themselves = false
	expedition.beasts.clear()
	for hero in expedition.heroes:
		hero.cooldown = 99
		hero.partner_left = 99
	return expedition


func test_sydney_joins_once_her_workshop_is_mended() -> void:
	GameState.start_new_game()
	var sydney := Catalog.heroes()[2]
	same([GameState.hero_open(sydney), ids(GameState.squad()), GameState.next_hello()], [false, [&"floppy", &"gregory"], null])
	GameState.academy.spot(&"library").stage = Academy.Stage.SCAFFOLD
	same(GameState.hero_open(sydney), false)
	let_sydney_join()
	same([GameState.hero_open(sydney), ids(GameState.squad()), GameState.next_hello()], [true, [&"floppy", &"gregory", &"sydney"], sydney])
	same("Sydney and Mariposa will come along on Forays, rescues and Clover Path!" in Catalog.building(&"library").news, true)
	GameState.start_foray(1, 7)
	same(ids(GameState.expedition.heroes), [&"floppy", &"gregory", &"sydney"])
	# Someone she left at home when she still could comes along again, and the save keeps its shape.
	GameState.stay_home.assign([&"sydney"])
	SaveManager.save_game()
	GameState.start_new_game()
	same([SaveManager.load_game(), GameState.stay_home, ids(GameState.squad())], [true, [&"sydney"] as Array[StringName], [&"floppy", &"gregory", &"sydney"]])
	GameState.start_foray(1, 7)
	same(ids(GameState.expedition.heroes), [&"floppy", &"gregory", &"sydney"])
	GameState.start_new_game()


func test_a_rescue_goes_on_with_whoever_comes_along_now() -> void:
	GameState.start_new_game()
	var hollow := Catalog.expedition(&"badger_hollow")
	GameState.start_expedition(hollow)
	var rescue := GameState.expedition
	var gregory := rescue.heroes[1]
	gregory.puff = 12
	GameState.debug(&"sydney")
	same([GameState.resume_or_start_rescue(hollow), GameState.expedition == rescue, ids(rescue.heroes)], [true, true, [&"floppy", &"gregory", &"sydney"]])
	same([rescue.heroes[1] == gregory, gregory.puff, rescue.heroes[2].walker.position.distance_to(rescue.heroes[0].walker.position) < 2], [true, 12.0, true])
	GameState.start_new_game()


func test_a_version_15_save_opens_with_and_without_sydney() -> void:
	# From the build before Sydney joined. Never change this text: it stands for saves already on iPads.
	for stage: int in [0, 2]:
		_write_save(
			'{"academy":{"bricks":41,"places":{"library":{"left":0.0,"stage":%d}},"stars":9},"asked":["academy","library"],"friends":[],"gentle":false,' % stage
			+ '"expedition":{"beaten":[0,1],"crates":[],"lanterns":[0],"last":0,"map":"badger_hollow"},"battle":{"lights":18,"map":"clover_path","stardust":77,"towers":[],"wave":2},'
			+ '"kinds":["twinkle"],"music":false,"rescued":[],"save_version":15}'
		)
		same([SaveManager.load_game(), GameState.academy.bricks, GameState.music, GameState.gentle], [true, 41, false, false])
		same([GameState.battle.wave, GameState.battle.stardust, GameState.expedition.lit()], [2, 77, 1])
		same([GameState.stay_home.is_empty(), GameState.next_hello() != null, GameState.expedition.heroes.size()], [true, stage == 2, 3 if stage == 2 else 2])
	same(OlderSaves.migrate({"save_version": 15.0, "music": false}, 18), {"save_version": 18.0, "academy": {"wishes": {}}, "music": false, "stay_home": []})
	# Strangers and those who always come can't stay at home.
	_write_save('{"academy":{"places":{"library":{"left":0.0,"stage":2}}},"friends":[],"save_version":17,"stay_home":["floppy","who","sydney","sydney",7]}')
	same([SaveManager.load_game(), GameState.stay_home], [true, [&"sydney"] as Array[StringName]])
	GameState.start_new_game()


## Awake, and going nowhere.
func meet_at(expedition: Expedition, at: Vector2) -> Expedition.Beast:
	var beast := meet(expedition, &"shellback")
	beast.walker.position = at
	beast.mood = Expedition.Mood.TIRED
	beast.left = 99
	return beast


func test_prism_light_wears_blight_and_gives_puff_back_where_she_taps() -> void:
	var expedition := make_trio()
	var floppy := expedition.heroes[0]
	var gregory := expedition.heroes[1]
	var sydney := expedition.heroes[2]
	var at := sydney.walker.position
	var point := at + Vector2(4.9, 0)
	var beasts: Array[Expedition.Beast] = []
	for away: float in [0.0, 1.4, 1.6]:
		beasts.append(meet_at(expedition, point + Vector2(away, 0)))
	floppy.walker.position = point + Vector2(0, 1.9)
	floppy.puff = 30
	gregory.walker.position = point + Vector2(0, -1.9)
	gregory.is_dizzy = true
	gregory.puff = 0
	sydney.puff = 20
	expedition.mended.connect(func(hero: Expedition.Member) -> void: _events.append(String(hero.data.id)))
	expedition.hero_up.connect(func(hero: Expedition.Member) -> void: _events.append("up " + hero.data.id))
	same([expedition.use_at(sydney, at + Vector2(5.1, 0)), sydney.skill_left], [false, 0.0])
	same([expedition.use_at(sydney, point), sydney.skill_at, sydney.skill_left], [true, point, 16.0])
	pass_time(expedition, 0.4)
	same([floppy.puff, beasts[0].blight], [30.0, 320.0])
	pass_time(expedition, 0.15)
	same(beasts.map(func(one: Expedition.Beast) -> float: return one.blight), [295.0, 295.0, 320.0])
	# She stops nobody.
	same(beasts.all(func(one: Expedition.Beast) -> bool: return one.mood == Expedition.Mood.TIRED), true)
	same([floppy.puff, gregory.is_dizzy, gregory.puff, sydney.puff], [70.0, false, gregory.data.puff / 2, 20.0])
	same(_events, ["floppy", "up gregory", "gregory"] as Array[String])


func test_frost_stomp_lands_where_she_taps() -> void:
	var expedition := make_trio()
	var gregory := expedition.heroes[1]
	var point := gregory.walker.position + Vector2(2.4, 0)
	var near := meet_at(expedition, point + Vector2(1.9, 0))
	var far := meet_at(expedition, point - Vector2(2.1, 0))
	same(expedition.use_at(gregory, gregory.walker.position + Vector2(2.6, 0)), false)
	same([expedition.use_at(gregory, point), gregory.skill_left], [true, 16.0])
	near.left = 0
	pass_time(expedition, 0.55)
	same([near.blight, near.mood, near.left > 2.9], [300.0, Expedition.Mood.DAZED, true])
	same([far.blight, far.mood], [320.0, Expedition.Mood.TIRED])


func test_gregory_casts_by_himself_where_most_are_but_not_while_she_aims() -> void:
	var expedition := make_trio()
	var gregory := expedition.heroes[1]
	var at := gregory.walker.position
	expedition.helps_themselves = true
	expedition.heroes[0].walker.position = at + Vector2(0, 0.5)
	for away: Vector2 in [Vector2(2.4, 0), Vector2(3.6, 0)]:
		var beast := meet(expedition, &"shellback")
		beast.walker.position = at + away
		beast.think_left = 99
		beast.target = gregory
	expedition.press_skill(gregory)
	expedition.step(STEP)
	same([expedition.aiming == gregory, gregory.skill_left], [true, 0.0])
	expedition.press_skill(gregory)
	expedition.step(STEP)
	same([expedition.aiming, gregory.skill_left, gregory.skill_at.x > at.x + 1.5], [null, 16.0, true])


func test_aiming_slows_the_game_and_stopping_spends_nothing() -> void:
	var expedition := make_trio()
	var gregory := expedition.heroes[1]
	var sydney := expedition.heroes[2]
	var at := sydney.walker.position
	# With no dinosaur in sight too.
	expedition.press_skill(sydney)
	same([expedition.aiming == sydney, expedition.pace(), sydney.skill_left], [true, 0.5, 0.0])
	# The button again.
	expedition.press_skill(sydney)
	same([expedition.aiming, expedition.pace(), sydney.skill_left], [null, 1.0, 0.0])
	# Outside the ring.
	expedition.press_skill(sydney)
	same([expedition.aim_at(at + Vector2(5.1, 0)), expedition.aiming, sydney.skill_left], [false, null, 0.0])
	# Six seconds, which are three of the slowed game.
	expedition.press_skill(sydney)
	pass_time(expedition, 2.9)
	same(expedition.aiming == sydney, true)
	pass_time(expedition, 0.2)
	same([expedition.aiming, sydney.skill_left], [null, 0.0])
	# Another button aims that spell instead.
	expedition.press_skill(sydney)
	expedition.press_skill(gregory)
	same(expedition.aiming == gregory, true)
	gregory.is_dizzy = true
	meet_at(expedition, at + Vector2(0, 9))
	expedition.step(STEP)
	same([expedition.aiming, gregory.skill_left], [null, 0.0])
	expedition.press_skill(gregory)
	same(expedition.aiming, null)
	# Floppy only shouts, and at once.
	expedition.press_skill(expedition.heroes[0])
	same([expedition.aiming, expedition.heroes[0].skill_left], [null, 14.0])
	expedition.press_skill(sydney)
	same([expedition.aim_at(at + Vector2(4.9, 0)), expedition.aiming, sydney.skill_left], [true, null, 16.0])
	expedition.press_skill(sydney)
	same(expedition.aiming, null)


func test_she_aims_with_her_finger_and_nobody_walks() -> void:
	let_sydney_join()
	var foray := set_out_on_a_foray()
	var world: ExpeditionWorld = load("res://scenes/expedition_world.tscn").instantiate()
	add_child(world)
	await get_tree().process_frame
	var sydney := foray.heroes[2]
	var on_screen := func(away: Vector2) -> Vector2:
		return world._world.get_global_transform_with_canvas() * ((sydney.walker.position + away) * ExpeditionWorld.TILE)
	var press := func(away: Vector2, pressed: bool, canceled := false) -> void:
		var event := InputEventScreenTouch.new()
		event.position = on_screen.call(away)
		event.pressed = pressed
		event.canceled = canceled
		world._unhandled_input(event)
	var button := world._hud._skills[sydney]
	same(button.disabled, false)
	button.pressed.emit()
	await get_tree().process_frame
	same([world._aim != null, Engine.time_scale], [true, 0.5])
	# Outside the ring, then a finger the iPad took away, which casts nothing and goes on aiming.
	press.call(Vector2(5.5, 0), true)
	press.call(Vector2(5.5, 0), false)
	same([foray.aiming, sydney.skill_left], [null, 0.0])
	await get_tree().process_frame
	same([world._aim, Engine.time_scale], [null, 1.0])
	button.pressed.emit()
	await get_tree().process_frame
	press.call(Vector2(1, 0), true)
	press.call(Vector2(1, 0), false, true)
	same([foray.aiming == sydney, sydney.skill_left], [true, 0.0])
	press.call(Vector2(3, 0), true)
	same(sydney.skill_left, 0.0)
	press.call(Vector2(3, 0), false)
	same([foray.aiming, sydney.skill_left, sydney.skill_at.distance_to(sydney.walker.position + Vector2(3, 0)) < 0.1], [null, 16.0, true])
	same(foray.heroes.any(func(hero: Expedition.Member) -> bool: return hero.walker.is_running()), false)
	# A popup stops the aiming, and leaving never leaves the game slow.
	sydney.skill_left = 0
	button.pressed.emit()
	await get_tree().process_frame
	world._ask_to_leave()
	await get_tree().process_frame
	same([foray.aiming, Engine.time_scale], [null, 1.0])
	world._popup.close()
	await get_tree().process_frame
	button.pressed.emit()
	await get_tree().process_frame
	world.free()
	same(Engine.time_scale, 1.0)
	GameState.start_new_game()


func test_mariposa_gives_puff_to_the_most_tired_in_reach() -> void:
	var expedition := make_trio()
	var floppy := expedition.heroes[0]
	var gregory := expedition.heroes[1]
	var sydney := expedition.heroes[2]
	# Someone awake far away, so nobody rests.
	var beast := meet_at(expedition, sydney.walker.position + Vector2(4.5, 0))
	expedition.partner_sent.connect(func(hero: Expedition.Member, friend: Expedition.Member) -> void: _events.append("%s %s" % [hero.data.id, friend.data.id]))
	var mend := func() -> String:
		_events.clear()
		sydney.partner_left = 0
		expedition.step(STEP)
		return _events[0] if _events else ""
	same([mend.call(), sydney.partner_left], ["", 0.0])
	# The smallest share, not the least puff.
	floppy.puff = 90
	gregory.puff = 95
	same([mend.call(), gregory.puff, floppy.puff, sydney.partner_left], ["sydney gregory", 101.0, 90.0, 2.0])
	same(beast.blight, 320.0)
	gregory.is_dizzy = true
	same([mend.call(), floppy.puff], ["sydney floppy", 96.0])
	same([mend.call(), floppy.puff], ["sydney floppy", 100.0])
	floppy.puff = 10
	floppy.walker.position = sydney.walker.position + Vector2(0, 5.1)
	sydney.puff = 60
	same([mend.call(), sydney.puff], ["sydney sydney", 66.0])
	sydney.is_dizzy = true
	same(mend.call(), "")
	# Sydney reaches further than Floppy, and than any dinosaur bumps.
	same(sydney.data.reach > floppy.data.reach, true)
	for kind in Catalog.enemies():
		same(sydney.data.reach > kind.circle + Expedition.TOUCH, true)


# Three heroes on Clover Path


## Floppy, Gregory and Sydney, far from the path and from each other.
func make_squad_battle() -> Battle:
	var battle := make_battle()
	battle.balance.squad_blight = 0
	battle.bring(Catalog.heroes())
	battle.heroes[1].position = Vector2(6.5, 11)
	battle.heroes[2].position = Vector2(4, 11)
	battle.partner_sent.connect(func(_hero: Hero, friend: Hero) -> void: _events.append("mends " + friend.data.id))
	battle.skill_landed.connect(func(hero: Hero) -> void: _events.append("casts " + hero.data.id))
	battle.mended.connect(func(hero: Hero) -> void: _events.append("mended " + hero.data.id))
	return battle


## They are there, but send no sparkles and give no puff by themselves.
func hush(battle: Battle) -> void:
	for hero in battle.heroes:
		hero.cooldown = 999
		hero.partner_left = 999


func who_came(battle: Battle) -> Array:
	return battle.heroes.map(func(hero: Hero) -> StringName: return hero.data.id)


func open_grove() -> GroveWorld:
	GameState.asked.append("stardust")
	var world: GroveWorld = load("res://scenes/grove_world.tscn").instantiate()
	add_child(world)
	world.set_process(false)
	return world


func test_everyone_who_can_comes_to_clover_path_until_a_wave_is_called() -> void:
	GameState.start_new_game()
	same(who_came(GameState.battle), [&"floppy", &"gregory"])
	var gregory := GameState.battle.heroes[1]
	GameState.academy.spot(&"library").stage = Academy.Stage.BUILT
	# Nobody stays at home any more.
	GameState.stay_home.assign([&"sydney"])
	GameState.update_squad()
	same([who_came(GameState.battle), GameState.battle.heroes[1] == gregory], [[&"floppy", &"gregory", &"sydney"], true])
	GameState.start_new_game()
	GameState.battle.call_wave()
	GameState.academy.spot(&"library").stage = Academy.Stage.BUILT
	GameState.update_squad()
	same(who_came(GameState.battle), [&"floppy", &"gregory"])
	# The first wave tried again is still the same battle.
	GameState.battle._end(false)
	GameState.battle.retry()
	GameState.update_squad()
	same([GameState.battle.wave, who_came(GameState.battle)], [0, [&"floppy", &"gregory"]])
	GameState.start_battle(GameState.battle.map)
	same(who_came(GameState.battle), [&"floppy", &"gregory", &"sydney"])
	GameState.start_new_game()


func test_closing_the_game_or_a_retry_keeps_the_squad() -> void:
	for squad: Array in [[&"floppy"], [&"floppy", &"gregory"], [&"floppy", &"gregory", &"sydney"]]:
		let_sydney_join()
		GameState.start_battle(GameState.battle.map)
		GameState.battle.bring(Catalog.heroes().slice(0, squad.size()))
		GameState.battle.wave = 1
		GameState.battle.call_wave()
		SaveManager.save_game()
		same([SaveManager.load_game(), GameState.battle.wave, who_came(GameState.battle)], [true, 1, squad])
		GameState.update_squad()
		same(who_came(GameState.battle), squad)
		GameState.battle.call_wave()
		for hero in GameState.battle.heroes:
			hero.grip.puff = 1
			hero.grip.dizzy_left = 3
		GameState.battle._end(false)
		# Closed while the card is up.
		SaveManager.save_game()
		GameState.battle.retry()
		same([who_came(GameState.battle), GameState.battle.heroes.all(func(hero: Hero) -> bool: return not hero.is_dizzy() and hero.grip.share() == 1)], [squad, true])
		same([SaveManager.load_game(), who_came(GameState.battle)], [true, squad])
	for odd: Variant in [["who", 7.0, null], "sydney", 7.0, null]:
		GameState.battle.load_from({"wave": 1.0, "lights": 9.0, "squad": odd})
		same(who_came(GameState.battle), [&"floppy"])
	GameState.start_new_game()


func test_older_battles_carry_on_with_floppy_alone() -> void:
	# From the builds before friends came to Clover Path. Never change this text: it stands for saves already on iPads.
	for version: int in [15, 16]:
		_write_save(
			'{"academy":{"bricks":41,"places":{"library":{"left":0.0,"stage":2}},"stars":9},"asked":["academy","library","hello:sydney"],"friends":[],'
			+ '"battle":{"beaten":31,"glows":[0,2,-1,-1,-1,-1,-1,-1],"lights":18,"map":"clover_path","retried":false,"scooped":12,"stardust":77,'
			+ '"towers":[{"kind":"twinkle","shimmer":"","spent":150,"stone":0,"tier":2},{"kind":"twinkle","shimmer":"","spent":60,"stone":1,"tier":1}],"wave":2},'
			+ '"kinds":["twinkle"],"music":false,"rescued":[],"save_version":%d%s}' % [version, ',"stay_home":["sydney"]' if version == 16 else ""]
		)
		same([SaveManager.load_game(), ids(GameState.squad()), GameState.stay_home.is_empty()], [true, [&"floppy", &"gregory", &"sydney"], true])
		GameState.update_squad()
		var battle := GameState.battle
		same([who_came(battle), battle.wave, battle.stardust, battle.lights], [[&"floppy"], 2, 77, 18])
		same(battle.towers.map(func(tower: Tower) -> Array: return [tower.stone, tower.tier, tower.glow]), [[0, 2, 0], [1, 1, 2]])
		# And their dinosaurs are no harder.
		same(battle.arrive(Catalog.enemy(&"stomposaur")).blight, float(Catalog.enemy(&"stomposaur").base_blight))
	same(SaveManager.SAVE_VERSION, 18)
	same(OlderSaves.migrate({"save_version": 16.0, "battle": {"wave": 2.0}, "stay_home": ["sydney"]}, 18), {"save_version": 18.0, "academy": {"wishes": {}}, "battle": {"wave": 2.0, "squad": ["floppy"]}, "stay_home": []})
	same(OlderSaves.migrate({"save_version": 16.0, "battle": {}}, 18), {"save_version": 18.0, "academy": {"wishes": {}}, "battle": {}, "stay_home": []})
	GameState.start_new_game()


func test_each_friend_makes_the_dinosaurs_harder() -> void:
	var share := Catalog.balance.squad_blight
	same(share > 0, true)
	for friends in 3:
		var battle := make_battle()
		battle.bring(Catalog.heroes().slice(0, friends + 1))
		var one := battle.arrive(Catalog.enemy(&"thornback"))
		same([one.blight, one.most_blight], [900 * (1 + share * friends), 900 * (1 + share * friends)])


func test_friends_start_in_places_of_their_own() -> void:
	for map in Catalog.battle_maps():
		var battle := Battle.new(Catalog.balance, map, [])
		var floppy := battle.hero.position
		battle.bring(Catalog.heroes())
		var gregory := battle.heroes[1].position
		var sydney := battle.heroes[2].position
		var pylon := battle.curve.sample_baked(battle.curve.get_baked_length())
		same([battle.hero.position, gregory.distance_to(floppy) > 1, gregory.distance_to(floppy) < 2], [floppy, true, true])
		# He stands on the path, and nobody walks into her.
		same([battle.curve.get_closest_point(gregory).distance_to(gregory) < 0.01, battle.curve.get_closest_point(sydney).distance_to(sydney) > Catalog.balance.hold_reach], [true, true])
		same([battle.heroes[2].is_open(sydney), sydney.distance_to(pylon) < 2, sydney.distance_to(floppy) > 1, battle.hero.can_reach(sydney)], [true, true, true, true])
		# Mariposa flies beside her, and is on the screen too.
		same(sydney.x > 1 and sydney.x < PaperPopup.DESIGN_SIZE.x / BattleMapData.TILE - 1, true)
		var goal := battle.curve.sample_baked(battle.curve.get_baked_length() / 2)
		battle.heroes[2].go_to(goal)
		run(battle, 12)
		same(battle.heroes.map(func(hero: Hero) -> Vector2: return hero.position), [floppy, gregory, goal])


func test_gregory_holds_two_floppy_one_and_sydney_nobody() -> void:
	for case: Array in [[0, 1], [1, 2], [2, 0]]:
		var battle := make_squad_battle()
		hush(battle)
		for i in 3:
			stand(battle, &"stomposaur").blight = 9999
		battle.heroes[case[0]].position = battle.dinosaurs[0].position
		battle.step(STEP)
		same(battle.dinosaurs.filter(func(one: Battle.Dinosaur) -> bool: return one.is_held).size(), case[1])
		same(battle.heroes[case[0]].grip.share() < 1, true)


func test_dinosaurs_tire_sydney_until_she_sits_down() -> void:
	var battle := make_squad_battle()
	battle.hero_dizzy.connect(func(hero: Hero) -> void: _events.append("dizzy " + hero.data.id))
	hush(battle)
	var sydney := battle.heroes[2]
	var one := stand(battle, &"stomposaur")
	sydney.position = one.position + Vector2(0.5, 0)
	run(battle, 1)
	same(sydney.grip.puff, 70.0 - one.kind.tires)
	sydney.position = AWAY + Vector2(0, 1)
	run(battle, 8)
	same(sydney.grip.puff, 70.0)
	for kind in Catalog.enemies():
		if kind.flies():
			sydney.position = stand(battle, kind.id, 1).position
			run(battle, 0.5)
			same(sydney.grip.puff, 70.0)
	sydney.position = one.position
	sydney.grip.puff = 0.1
	sydney.go_to(battle.stones[1])
	battle.step(STEP)
	same([sydney.is_dizzy(), sydney.is_running(), battle.target_of(sydney), battle.can_use(sydney), _events], [true, false, null, false, ["dizzy sydney"] as Array[String]])
	sydney.position = AWAY + Vector2(0, 1)
	run(battle, 5.05)
	same([sydney.is_dizzy(), sydney.grip.puff], [false, 70.0])


func test_friends_send_sparkles_as_far_as_they_reach() -> void:
	for i: int in [1, 2]:
		var battle := make_squad_battle()
		var friend := battle.heroes[i]
		var one := stand(battle, &"thornback")
		friend.position = one.position + Vector2(friend.data.reach + 0.05, 0)
		same(battle.target_of(friend), null)
		friend.position = one.position + Vector2(friend.data.reach - 0.05, 0)
		same(battle.target_of(friend), one)
		run(battle, friend.data.every_sec + 0.35)
		same(one.blight, 900 - 2 * friend.data.power)
	var heroes := make_squad_battle().heroes
	same([heroes[2].data.reach > heroes[0].data.reach, heroes[0].data.reach > heroes[1].data.reach], [true, true])
	# Expeditions keep numbers of their own.
	same([Catalog.heroes()[2].reach, Catalog.heroes()[2].skill_reach], [5.0, 5.0])


func test_mariposa_gives_puff_back_on_clover_path() -> void:
	var battle := make_squad_battle()
	battle.balance.catch_breath_sec = 1e9
	var sydney := battle.heroes[2]
	run(battle, 2)
	same(_events, [] as Array[String])
	battle.hero.position = sydney.position + Vector2(3, 0)
	battle.heroes[1].position = sydney.position + Vector2(2, 0)
	battle.hero.grip.puff = 60
	battle.heroes[1].grip.puff = 95
	battle.step(STEP)
	# 95 of his 190 is a smaller share than 60 of her 100.
	same([_events, roundi(battle.heroes[1].grip.puff), roundi(battle.hero.grip.puff)], [["mends gregory"] as Array[String], 100, 60])
	battle.heroes[1].position = sydney.position + Vector2(3.8, 0)
	run(battle, 2)
	same([_events, roundi(battle.hero.grip.puff)], [["mends gregory", "mends floppy"] as Array[String], 65])
	battle.hero.grip.puff = 0
	battle.hero.grip.dizzy_left = 4
	sydney.grip.puff = 68
	run(battle, 2)
	same([_events[-1], roundi(sydney.grip.puff), battle.hero.is_dizzy()], ["mends sydney", 70, true])


func test_prism_light_on_clover_path() -> void:
	var battle := make_squad_battle()
	hush(battle)
	battle.balance.catch_breath_sec = 1e9
	var sydney := battle.heroes[2]
	var near := stand(battle, &"thornback")
	var far := stand(battle, &"thornback", 1)
	near.speed = 0.5
	var along := near.along
	sydney.position = near.position + Vector2(3, 0)
	battle.hero.position = near.position + Vector2(0, 1.2)
	battle.hero.grip.puff = 30
	battle.heroes[1].position = near.position + Vector2(0, -1.4)
	battle.heroes[1].grip.puff = 0
	battle.heroes[1].grip.dizzy_left = 4
	battle.press_skill(sydney)
	same([battle.aim_at(near.position), sydney.skill_left, battle.can_use(sydney)], [true, 16.0, false])
	run(battle, 0.4)
	same([_events, near.blight], [[] as Array[String], 900.0])
	run(battle, 0.15)
	same(_events, ["casts sydney", "mended floppy", "mended gregory"] as Array[String])
	same([near.blight, far.blight, roundi(battle.hero.grip.puff), battle.heroes[1].is_dizzy(), roundi(battle.heroes[1].grip.puff)], [900 - sydney.data.skill_power, 900.0, 70, false, 95])
	# Her light never stops anyone.
	same([near.along > along, near.slow_percent], [true, 0.0])


func test_frost_stomp_on_clover_path() -> void:
	var battle := make_squad_battle()
	hush(battle)
	var gregory := battle.heroes[1]
	var one := stand(battle, &"thornback")
	one.speed = 0.5
	var along := one.along
	gregory.position = one.position + Vector2(1.5, 0)
	gregory.go_to(battle.stones[1])
	battle.press_skill(gregory)
	same([battle.aim_at(one.position), gregory.skill_left], [true, 16.0])
	run(battle, 0.55)
	same([_events, one.blight, one.along], [["casts gregory"] as Array[String], 900 - gregory.data.skill_power, along])
	run(battle, 2.8)
	same(one.along, along)
	run(battle, 0.4)
	same([one.along > along, one.slow_percent], [true, 0.0])


func test_aiming_on_clover_path_and_stopping_spends_nothing() -> void:
	var battle := make_squad_battle()
	var gregory := battle.heroes[1]
	var sydney := battle.heroes[2]
	same([battle.pace(), battle.aim_at(sydney.position)], [1.0, false])
	battle.press_skill(sydney)
	same([battle.aiming == sydney, battle.pace()], [true, 0.5])
	# The button again.
	battle.press_skill(sydney)
	same([battle.aiming, sydney.skill_left], [null, 0.0])
	# Outside the ring.
	for hero: Hero in [gregory, sydney]:
		battle.press_skill(hero)
		same([battle.aim_at(hero.position + Vector2(hero.data.skill_reach + 0.05, 0)), battle.aiming, hero.skill_left, hero.cast_left], [false, null, 0.0, 0.0])
	# Six seconds, at half speed.
	battle.press_skill(sydney)
	run(battle, 2.9)
	same(battle.aiming == sydney, true)
	run(battle, 0.2)
	same([battle.aiming, sydney.skill_left], [null, 0.0])
	# Another button, and then he sits down dizzy.
	battle.press_skill(sydney)
	battle.press_skill(gregory)
	same(battle.aiming == gregory, true)
	gregory.grip.dizzy_left = 2
	battle.step(STEP)
	same([battle.aiming, gregory.skill_left], [null, 0.0])
	battle.press_skill(gregory)
	same(battle.aiming, null)
	# At the very edge of the ring.
	battle.press_skill(sydney)
	same([battle.aim_at(sydney.position + Vector2(3.74, 0)), battle.aiming, sydney.skill_left], [true, null, 16.0])
	battle.press_skill(sydney)
	same(battle.aiming, null)


func test_the_word_is_never_aimed_on_clover_path() -> void:
	var battle := make_squad_battle()
	battle.press_skill(battle.hero)
	same([battle.aiming, battle.hero.skill_left], [null, 0.0])
	battle.skills.append(&"word_of_truth")
	var one := stand(battle, &"thornback")
	battle.hero.position = one.position
	battle.press_skill(battle.hero)
	same([battle.aiming, battle.hero.skill_left, one.blight], [null, 20.0, 820.0])


func test_a_spell_on_its_way_is_gone_when_the_battle_ends() -> void:
	var battle := make_squad_battle()
	battle.call_wave()
	var sydney := battle.heroes[2]
	battle.press_skill(sydney)
	battle.aim_at(sydney.position)
	battle.press_skill(battle.heroes[1])
	battle._end(false)
	same([battle.aiming, battle.pace(), battle.can_use(battle.heroes[1])], [null, 1.0, false])
	battle.retry()
	run(battle, 0.4)
	same([_events.has("casts sydney"), sydney.skill_left], [false, 0.0])


func test_three_spell_buttons_fit_beside_the_word() -> void:
	let_sydney_join()
	GameState.skills.append(&"word_of_truth")
	var world := open_grove()
	var hud := world._hud
	await get_tree().process_frame
	var row: Array[Rect2] = []
	for id: StringName in [&"floppy", &"gregory", &"sydney"]:
		var button := hud._skills[id]
		# With nobody on the path only the Word is pale.
		same([id, button.visible, button.disabled], [id, true, id == &"floppy"])
		row.append(Rect2(button.position, button.size))
	# The longest thing the card ever says.
	var said := ""
	for kind in Catalog.familiars():
		for weather in Catalog.weathers():
			var words := "A %s is %s!" % [kind.display_name, weather.shimmer_name]
			said = words if words.length() > said.length() else said
	var shown := PaperPopup.picture(Catalog.familiar(&"grizzla").tier_textures[2], FamiliarData.POSES, 2.2)
	hud.show_card(PaperPopup.framed(shown, Color.WHITE, 6), said)
	await get_tree().process_frame
	var bubble := Rect2(world._bubble.position - WaveBubble.SIZE / 2, WaveBubble.SIZE)
	for i in 3:
		same([row[i].size.x >= 64 and row[i].size.y >= 64, Rect2(Vector2.ZERO, PaperPopup.DESIGN_SIZE).encloses(row[i])], [true, true])
		same([row[i].intersects(bubble), row[i].intersects(Rect2(hud._card.position, hud._card.size))], [false, false])
		for j in i:
			same(row[i].intersects(row[j]), false)
	var battle := GameState.battle
	hud._skills[&"sydney"].pressed.emit()
	same(battle.aiming == battle.heroes[2], true)
	battle.aim_at(battle.heroes[2].position)
	hud._process(0)
	same([hud._skills[&"sydney"].disabled, hud._waits[&"sydney"].text, hud._skills[&"gregory"].disabled], [true, "16", false])
	battle.bring([])
	hud._process(0)
	same(hud._skills.values().map(func(button: Button) -> bool: return button.visible), [true, false, false])
	world.free()
	GameState.start_new_game()


func test_a_tap_on_a_hero_and_one_on_the_ground_sends_them() -> void:
	let_sydney_join()
	var world := open_grove()
	var battle := GameState.battle
	var tile := GroveWorld.TILE
	var ground := battle.curve.sample_baked(battle.curve.get_baked_length() / 2)
	var runs := func() -> Array:
		var who := battle.heroes.map(func(hero: Hero) -> bool: return hero.is_running())
		for hero in battle.heroes:
			hero.stop()
		return who
	same(GroveWorld.HERO_AREA.size * world._world.scale >= Vector2(64, 64), true)
	# Without a tap on someone first, Floppy goes.
	world._tap(ground * tile)
	same([battle.hero.goal(), runs.call()], [ground, [true, false, false]])
	for i in 3:
		var hero := battle.heroes[i]
		var on_them := hero.position * tile + Vector2(0, -60)
		world._tap(on_them)
		same([world._picked == hero, world._rings[hero].is_chosen, runs.call()], [true, true, [false, false, false]])
		# A little beside the path is on it.
		world._tap((ground + Vector2(0.1, 0.1)) * tile)
		same([world._picked, battle.curve.get_closest_point(hero.goal()).distance_to(hero.goal()) < 0.01, runs.call()], [null, true, [i == 0, i == 1, i == 2]])
		# The one after that is for Floppy again.
		world._tap(ground * tile)
		same(runs.call(), [true, false, false])
		world._tap(on_them)
		world._tap(on_them)
		same([world._picked, runs.call()], [null, [false, false, false]])
	# Two who stand together: the next tap is for the one behind.
	battle.heroes[1].position = battle.hero.position + Vector2(0, 0.1)
	world._process(0)
	var both := battle.hero.position * tile + Vector2(0, -60)
	var picks: Array = []
	for i in 3:
		world._tap(both)
		picks.append(world._picked)
	same(picks, [battle.heroes[1], battle.hero, null])
	# A stone opens and forgets who was picked.
	world._tap(battle.heroes[2].position * tile + Vector2(0, -60))
	world._tap(battle.stones[1] * tile)
	same([world._picked, world._popup != null, runs.call()], [null, true, [false, false, false]])
	world.free()
	GameState.start_new_game()


func test_alone_every_tap_is_for_floppy() -> void:
	GameState.start_new_game()
	var world := open_grove()
	GameState.battle.bring([])
	world._show_heroes()
	var hero := GameState.battle.hero
	world._tap((hero.position + Vector2(0.4, -0.3)) * GroveWorld.TILE)
	same([world._rings.size(), world._picked, hero.is_running()], [0, null, true])
	world.free()
	GameState.start_new_game()


func test_she_aims_with_her_finger_on_clover_path() -> void:
	let_sydney_join()
	var world := open_grove()
	var battle := GameState.battle
	var sydney := battle.heroes[2]
	var press := func(away: Vector2, pressed: bool, canceled := false) -> void:
		var event := InputEventScreenTouch.new()
		event.position = world._world.get_global_transform_with_canvas() * ((sydney.position + away) * GroveWorld.TILE)
		event.pressed = pressed
		event.canceled = canceled
		world._unhandled_input(event)
	var button := world._hud._skills[&"sydney"]
	button.pressed.emit()
	world._process(0)
	same([world._aim != null, Engine.time_scale], [true, 0.5])
	press.call(Vector2(4, 0), true)
	press.call(Vector2(4, 0), false)
	world._process(0)
	same([battle.aiming, sydney.skill_left, world._aim, Engine.time_scale], [null, 0.0, null, 1.0])
	button.pressed.emit()
	world._process(0)
	# A finger the iPad took away casts nothing.
	press.call(Vector2(1, 0), true)
	press.call(Vector2(1, 0), false, true)
	same([battle.aiming == sydney, sydney.skill_left], [true, 0.0])
	press.call(Vector2(2, -1), true)
	press.call(Vector2(2, -1), false)
	same([battle.aiming, sydney.skill_left, sydney.skill_at.distance_to(sydney.position + Vector2(2, -1)) < 0.05], [null, 16.0, true])
	same(battle.heroes.any(func(hero: Hero) -> bool: return hero.is_running()), false)
	# A popup stops the aiming, and leaving never leaves the game slow.
	world._hud._skills[&"gregory"].pressed.emit()
	world._process(0)
	world._open_book()
	world._process(0)
	same([battle.aiming, Engine.time_scale], [null, 1.0])
	world._popup = null
	world._hud._skills[&"gregory"].pressed.emit()
	world._process(0)
	same(Engine.time_scale, 0.5)
	world.free()
	same(Engine.time_scale, 1.0)
	GameState.start_new_game()


func test_friends_show_what_they_do_on_clover_path() -> void:
	let_sydney_join()
	var world := open_grove()
	var battle := GameState.battle
	var one := stand(battle, &"thornback")
	battle.hero.position = one.position + Vector2(0, 1)
	battle.hero.grip.puff = 20
	battle.heroes[1].position = one.position + Vector2(1, 0)
	battle.heroes[2].position = one.position + Vector2(3, 0)
	world._process(STEP)
	same(world._heroes.values().map(func(view: FloppyView) -> bool: return view._is_throwing), [true, true, true])
	same([world._partners.size(), world._heroes[battle.heroes[2]].position], [1, battle.heroes[2].position * GroveWorld.TILE])
	await get_tree().process_frame
	same(world._heroes.values().map(func(view: FloppyView) -> bool: return view._puff.visible and view._puff.position.y > 0), [true, true, true])
	for i: int in [1, 2]:
		battle.press_skill(battle.heroes[i])
		same([battle.aim_at(one.position), world._heroes[battle.heroes[i]]._casting != null], [true, true])
	for i in 12:
		world._process(STEP)
	for words: Array in [["STOMP!", 1], ["PRISM!", 2], ["Puff back!", 0]]:
		var found := world._effects.get_children().filter(func(shown: Node) -> bool: return shown is Label and shown.text == words[0])
		same([words[0], found.size()], [words[0], 1])
		same(absf(found[0].position.x + found[0].size.x / 2 - world._heroes[battle.heroes[words[1]]].position.x) < 10, true)
	world.free()
	GameState.start_new_game()


func test_three_heroes_fit_on_the_screen() -> void:
	let_sydney_join()
	for is_foray: bool in [false, true]:
		if is_foray:
			set_out_on_a_foray()
		else:
			GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
		var hud := ExpeditionHud.new()
		add_child(hud)
		await get_tree().process_frame
		var areas: Array[Rect2] = []
		for one: Button in hud._portraits.values() + hud._skills.values() + [hud._place, hud._quest_book] + hud.page.get_children().filter(func(child: Node) -> bool: return child is Button and child.text == "Go Home"):
			areas.append(Rect2(one.position, one.size))
		same(areas.size(), 9 if is_foray else 8)
		for i in areas.size():
			same([i, Rect2(Vector2.ZERO, PaperPopup.DESIGN_SIZE).encloses(areas[i]), areas[i].size.x >= 64 and areas[i].size.y >= 64], [i, true, true])
			for j in i:
				same([i, j, areas[i].intersects(areas[j])], [i, j, false])
		hud.free()
	GameState.start_new_game()


func test_sydney_says_hello_once_and_then_comes_every_time() -> void:
	let_sydney_join()
	hear_stories()
	var world := open_academy()
	world._open_portal()
	same([world._popup is ChoicePopup, world._popup.find_children("*", "Label", true, false).any(func(one: Label) -> bool: return one.text == Catalog.heroes()[2].hello)], [true, true])
	world._popup.find_children("*", "Button", true, false)[0].pressed.emit()
	same([world._popup is PortalPicker, GameState.next_hello()], [true, null])
	# Three cards and the X, and nothing to tap on the faces.
	same(world._popup.find_children("*", "Button", true, false).size(), 4)
	var says := func(text: String) -> int:
		return world._popup.find_children("*", "Label", true, false).filter(func(one: Label) -> bool: return one.text == text).size()
	same([says.call("Coming along"), says.call("Joins when her Workshop and Library is mended")], [3, 0])
	world._popup.close()
	GameState.academy.spot(&"library").stage = Academy.Stage.SCAFFOLD
	world._open_portal()
	same([says.call("Coming along"), says.call("Joins when her Workshop and Library is mended")], [2, 1])
	world._popup.close()
	world._open_portal()
	same(world._popup is PortalPicker, true)
	world.free()
	GameState.start_new_game()


func test_the_card_paintings_load_only_when_asked() -> void:
	for one: String in ["foray", "rescue", "battle"]:
		var path := PortalPicker.PICTURE % one
		same([one, ResourceLoader.exists(path), ResourceLoader.has_cached(path)], [one, true, false])
		same(load(path).get_size(), Vector2(552, 414))


func test_crates_she_walked_past_open_on_a_win_but_not_on_a_retreat() -> void:
	for wins: bool in [true, false]:
		GameState.start_new_game()
		_events.clear()
		var foray := set_out_on_a_foray(3)
		foray.crate_opened.connect(func(_crate: Expedition.Stop) -> void: _events.append("crate"))
		foray.ended.connect(func() -> void: _events.append("won"))
		# One is opened on the way, and pays only once.
		foray._open_crate(foray.crates[0])
		for pylon in foray.pylons:
			if wins or pylon.index == 0:
				shut_portal(foray, pylon)
		foray.beasts.clear()
		if wins:
			foray.step(STEP)
		else:
			stand_by(foray, foray.pylons[1])
			foray.place(foray.pylons[1])
			foray.pylons[1].puff = 1
			var beast := meet(foray, &"pip_raptor")
			beast.aim = foray.pylons[1].stand
			foray._bump(beast)
		same([foray.is_over, foray.has_retreated], [true, not wins])
		same(_events, (["crate", "crate", "won"] if wins else ["crate"]) as Array[String])
		same(GameState.academy.count(foray.map.crates[0]), 2)
		same(GameState.academy.count(foray.map.crates[1]), 2 if wins else 0)
		same(GameState.foray_finds.size(), 2 if wins else 1)
	GameState.start_new_game()


func test_crates_are_hers_at_once_and_go_again_keeps_the_tier() -> void:
	GameState.start_new_game()
	GameState.asked.append("expedition")
	var foray := set_out_on_a_foray(3)
	for crate in foray.crates:
		foray.heroes[0].walker.position = foray._open_beside(crate.at)[0]
		foray.step(STEP)
	shut_portal(foray, foray.pylons[0])
	foray.pebble_found.emit(meet(foray, &"pip_raptor"))
	same(GameState.foray_finds, {foray.map.crates[0]: 2, foray.map.crates[1]: 2} as Dictionary[StringName, int])
	same([GameState.academy.count(&"stomp_stone"), GameState.academy.count(&"thorn_timber")], [2, 2])
	var world: ExpeditionWorld = load("res://scenes/expedition_world.tscn").instantiate()
	add_child(world)
	world._show_finds("Time to go home!", "Cakey and Cakey are safe in the hamper,\nand you keep everything you found.")
	await get_tree().process_frame
	var words := world._popup.find_children("*", "Label", true, false).map(func(one: Label) -> String: return one.text)
	for kind: String in ["Bricks", "Dino Pebble", "Stomp Stones", "Thorn Timber"]:
		same([kind, words.any(func(line: String) -> bool: return line.begins_with("+") and kind in line)], [kind, true])
	same(world._popup._page.size.y < PaperPopup.DESIGN_SIZE.y - 40, true)
	world._popup.find_children("*", "Button", true, false)[1].pressed.emit()
	same([GameState.foray_tier, GameState.expedition == foray, GameState.expedition.map.display_name], [3, false, "Heavy Breach"])
	same([GameState.foray_finds.is_empty(), GameState.foray_bricks, GameState.foray_pebbles], [true, 0, 0])
	world.free()
	# The game is closed in the middle of it.
	SaveManager.save_game()
	same([SaveManager.load_game(), GameState.expedition], [true, null])
	same([GameState.academy.count(&"stomp_stone"), GameState.academy.count(&"thorn_timber")], [2, 2])
	GameState.start_new_game()


func test_a_pylon_needs_a_hero_close_by_and_only_one_is_built_at_a_time() -> void:
	var foray := make_foray()
	var first := foray.pylons[0]
	var second := foray.pylons[1]
	same([foray.can_place(first), foray.can_place(second)], [true, false])
	foray.heroes[0].walker.position = first.at + Vector2(-3.1, 0)
	foray.heroes[1].is_dizzy = true
	same([foray.can_place(first), foray.place(first), first.stage], [false, false, WardPylon.Stage.OPEN])
	foray.heroes[0].walker.position = first.at + Vector2(-2.9, 0)
	same([foray.place(first), first.stage, first.puff], [true, WardPylon.Stage.BUILDING, 100.0])
	# Beside the portal, on their side of it.
	same(first.stand, first.at + Vector2(-1, 0))
	foray.heroes[0].walker.position = second.at + Vector2(-2, 0)
	same([foray.can_place(second), foray.can_place(first)], [false, false])
	first.shut()
	same([foray.can_place(second), foray.can_place(first)], [true, false])


func test_each_group_is_announced_before_it_steps_out() -> void:
	var foray := make_foray()
	var told: Array[float] = []
	var came: Array[float] = []
	foray.portal_swirled.connect(func(_p: WardPylon, _k: EnemyData, count: int) -> void:
		for i in count:
			told.append(foray.seconds + i * Catalog.enemy(&"pip_raptor").spacing_sec))
	foray.stepped_out.connect(func(_b: Expedition.Beast, _p: WardPylon) -> void: came.append(foray.seconds))
	pass_time(foray, 5)
	same(_events.size(), 0)
	foray.place(foray.pylons[0])
	foray.pylons[0].puff = INF
	pass_time(foray, 25.9)
	same([told.size(), came.size()], [8, 8])
	for i in came.size():
		same(absf(came[i] - told[i] - foray.map.swirl_sec) < STEP * 1.5, true)
	same(_events.has("shut"), false)
	pass_time(foray, 0.2)
	same(_events.back(), "shut")
	_events.clear()
	foray.beasts.clear()
	pass_time(foray, 20)
	same(_events.size(), 0)


func test_a_portal_never_swirls_for_someone_who_would_be_late() -> void:
	var map := plain_clearing()
	map.waves = PackedStringArray(["1 pip_raptor, wait 40, 2 pip_raptor"])
	var pylon := WardPylon.new(map, 0, Vector2.ZERO)
	pylon.place(Vector2.ONE, 2)
	pylon.seconds = 100
	same([pylon.take_groups().size(), pylon.take_arrivals().size()], [1, 1])


func test_a_foray_is_won_when_every_portal_is_shut_and_it_is_calm() -> void:
	var foray := make_foray()
	for pylon in foray.pylons:
		same([foray.next_goal(), foray.is_over], [pylon.at, false])
		stand_by(foray, pylon)
		same(foray.place(pylon), true)
		pylon.seconds = foray.map.build_sec
		foray.step(STEP)
		same([pylon.stage, pylon.share()], [WardPylon.Stage.SHUT, 1.0])
		if pylon == foray.pylons[0]:
			foray.step(STEP)
			same(foray.is_over, false)
			# One is still about when the last portal shuts.
			meet(foray, &"shellback", Vector2(3, 0))
	same([_events, foray.is_over], [["shut", "shut"] as Array[String], false])
	pass_time(foray, 1)
	same(foray.is_over, false)
	foray.beasts.clear()
	foray.step(STEP)
	same([_events.back(), foray.is_over, foray.has_retreated], ["won", true, false])


func test_dinosaurs_go_for_the_builders_unless_a_hero_is_in_the_way() -> void:
	var foray := make_foray()
	var pylon := foray.pylons[0]
	foray.place(pylon)
	keep_away(foray)
	foray._let_out(Catalog.enemy(&"pip_raptor"), pylon)
	var beast: Expedition.Beast = foray.beasts.back()
	foray._choose(beast)
	same([beast.wants_builders, beast.target], [true, null])
	var gregory := foray.heroes[1]
	gregory.walker.position = beast.walker.position + Vector2(1, 0)
	foray._choose(beast)
	same([beast.wants_builders, beast.target], [false, gregory])
	# Once the portal is shut, those who are left go for the heroes.
	keep_away(foray)
	foray._choose(beast)
	pylon.shut()
	foray._chase(beast, STEP)
	same([beast.wants_builders, beast.target != null], [false, true])


func test_dinosaurs_reach_the_builders_from_every_side_of_a_portal() -> void:
	for number in 8:
		var foray := make_foray()
		var pylon := foray.pylons[0]
		foray.place(pylon)
		keep_away(foray)
		pylon._groups.clear()
		pylon._arrivals.clear()
		foray._beast_count = number
		foray._let_out(Catalog.enemy(&"pip_raptor"), pylon)
		pass_time(foray, 8)
		same(pylon.puff < 100, true)


func test_a_bump_takes_puff_from_the_builders_and_the_next_ones_are_fresh() -> void:
	var foray := make_foray()
	var pylon := foray.pylons[0]
	foray.place(pylon)
	keep_away(foray)
	var beast := meet(foray, &"pip_raptor")
	beast.aim = pylon.stand
	foray._bump(beast)
	same([pylon.puff, foray.heroes[0].puff], [100 - 12 * 0.6, 100.0])
	foray.is_gentle = false
	foray._bump(beast)
	same(pylon.puff, 100 - 12 * 1.6)
	beast.aim = pylon.stand + Vector2(3, 0)
	foray._bump(beast)
	same(pylon.puff, 100 - 12 * 1.6)
	pylon.shut()
	stand_by(foray, foray.pylons[1])
	foray.place(foray.pylons[1])
	same(foray.pylons[1].puff_share(), 1.0)


func test_builders_nobody_helps_end_in_a_retreat() -> void:
	for is_dizzy: bool in [false, true]:
		_events.clear()
		var foray := make_foray()
		foray.balance.pebble_chance = 1
		foray.beaten.connect(func(_b: Expedition.Beast) -> void: _events.append("beaten"))
		foray.pebble_found.connect(func(_b: Expedition.Beast) -> void: _events.append("pebble"))
		foray.place(foray.pylons[0])
		# What is found is told right away, long before the end.
		foray._wear(meet(foray, &"pip_raptor"), 999)
		same(_events, ["beaten", "pebble"] as Array[String])
		keep_away(foray)
		for hero in foray.heroes:
			hero.is_dizzy = is_dizzy
		pass_time(foray, 60)
		same([foray.is_over, foray.has_retreated, foray.times_started_again], [true, true, 0])
		same([_events.back(), _events.count("retreat"), "won" in _events, "shut" in _events], ["retreat", 1, false, false])


func test_the_chimes_wake_dinosaurs_who_rest_close_by() -> void:
	var foray := make_foray()
	var pylon := foray.pylons[0]
	keep_away(foray)
	for far: float in [7, 12]:
		foray._add_beast(Catalog.enemy(&"pip_raptor"), pylon.at + Vector2(far, 2))
	pass_time(foray, 1)
	same(foray.is_busy(), false)
	stand_by(foray, pylon)
	foray.place(pylon)
	foray.step(STEP)
	same(foray.beasts.map(func(beast: Expedition.Beast) -> Expedition.Mood: return beast.mood), [Expedition.Mood.CHASE, Expedition.Mood.REST])


func test_someone_who_cut_a_corner_can_still_walk_on() -> void:
	var foray := make_foray()
	var walker := foray.heroes[0].walker
	# Just inside the portal's tile.
	walker.position = foray.pylons[0].at + Vector2(-0.4, 0.46)
	var to := Vector2(5.5, 7.5)
	same([walker.is_open(walker.position), walker.can_reach(to)], [false, true])
	foray.go(to, foray.heroes[0])
	pass_time(foray, 4)
	same(walker.position, to)


func test_a_pylon_never_stands_hidden_behind_its_portal() -> void:
	var foray := make_foray()
	var pylon := foray.pylons[0]
	foray.heroes[0].walker.position = pylon.at + Vector2(0, -2)
	foray.heroes[1].is_dizzy = true
	same([foray.placeable(), foray.place(pylon)], [pylon, true])
	same([pylon.stand.y < pylon.at.y, pylon.stand.x == pylon.at.x], [true, false])
	same(foray.placeable(), null)


## On a Foray from the Academy, with nobody about.
func set_out_on_a_foray(tier := 1, seed_number := 7) -> Expedition:
	GameState.start_foray(tier, seed_number)
	GameState.expedition.beasts.clear()
	return GameState.expedition


func shut_portal(foray: Expedition, pylon: WardPylon) -> void:
	stand_by(foray, pylon)
	foray.place(pylon)
	pylon.seconds = foray.map.build_sec
	foray.step(STEP)


func test_each_portal_pays_its_share_and_the_end_pays_nothing_more() -> void:
	GameState.start_new_game()
	var before := GameState.academy.bricks
	var foray := set_out_on_a_foray()
	shut_portal(foray, foray.pylons[0])
	same([GameState.academy.bricks - before, foray.is_over], [5, false])
	shut_portal(foray, foray.pylons[1])
	foray.step(STEP)
	same([GameState.academy.bricks - before, GameState.foray_bricks, foray.is_over], [10, 10, true])
	same([GameState.rescued.is_empty(), GameState.academy.home.is_empty()], [true, true])
	# The others pay all of theirs too, and 15 can't be shared fairly between 4.
	var shares := {}
	for tier: int in [2, 3]:
		for number in 10:
			foray = set_out_on_a_foray(tier, number)
			same([GameState.foray_bricks, GameState.foray_finds.size()], [0, 0])
			for pylon in foray.pylons:
				shut_portal(foray, pylon)
			same(GameState.foray_bricks, [12, 15][tier - 2])
			shares[foray.pylons.size()] = true
	same([shares.has(3), shares.has(4)], [true, true])


func test_a_retreat_or_going_home_early_keeps_what_was_found() -> void:
	for goes_home: bool in [true, false]:
		GameState.start_new_game()
		var before := GameState.academy.bricks
		var foray := set_out_on_a_foray()
		shut_portal(foray, foray.pylons[0])
		foray.pebble_found.emit(meet(foray, &"pip_raptor"))
		foray.beasts.clear()
		if not goes_home:
			stand_by(foray, foray.pylons[1])
			foray.place(foray.pylons[1])
			foray.pylons[1].puff = 1
			var beast := meet(foray, &"pip_raptor")
			beast.aim = foray.pylons[1].stand
			foray._bump(beast)
		same(foray.has_retreated, not goes_home)
		GameState.leave_foray()
		same([GameState.academy.bricks - before, GameState.academy.count(&"dino_pebble"), GameState.foray_pebbles], [5, 1, 1])
		same([GameState.expedition, GameState.is_on_expedition()], [null, false])


func test_an_unfinished_rescue_waits_during_a_foray() -> void:
	GameState.start_new_game()
	GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
	var rescue := GameState.expedition
	rescue.lanterns[0].done = true
	rescue._last_lantern = 0
	# Twice, as after "Go again".
	set_out_on_a_foray()
	var foray := set_out_on_a_foray()
	same([GameState.expedition == foray, GameState.unfinished_rescue() == rescue], [true, true])
	shut_portal(foray, foray.pylons[0])
	var bricks := GameState.academy.bricks
	GameState.leave_foray()
	same([GameState.expedition == rescue, GameState.waiting_rescue], [true, null])
	# The game is closed in the middle of a Foray.
	set_out_on_a_foray()
	SaveManager.save_game()
	same(SaveManager.load_game(), true)
	same([GameState.expedition.map.id, GameState.expedition.lit(), GameState.waiting_rescue], [&"badger_hollow", 1, null])
	same(GameState.academy.bricks, bricks)
	GameState.start_new_game()
	set_out_on_a_foray()
	SaveManager.save_game()
	same([SaveManager.load_game(), GameState.expedition], [true, null])


func test_pretend_players_shut_every_portal() -> void:
	var one: Node = load("res://tests/expedition_balance.gd").new()
	for tier in [1, 2, 3]:
		for number in 3:
			var foray: Expedition = one._play_one(ForayGenerator.make(tier, number), "gentle", "slow", number, number % 2 == 0)
			same([tier, number, foray.is_over, foray.has_retreated, foray.seconds < 300], [tier, number, true, false, true])
	one.free()


## From the build with garden plots, before Expeditions. Never change this text: it stands for saves already on iPads.
func test_a_version_7_save_keeps_everything_and_finds_nobody_rescued() -> void:
	_write_save(
		'{"academy":{"basket":{"dino_pebble":2,"glow_gear":1},"bricks":41,"orders":[],"places":{"dorm_1":{"decoration":"","left":0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"plot_1":{"decoration":"lamp","left":0,"planted":false,"queue":[],"ready":[],"stage":2}},"sent":9,"spare":{"flowers":1},"stars":12},"asked":["academy","dorm_1"],'
		+ '"battle":{"beaten":4,"glows":[0,-1,-1,-1,-1,-1],"lights":18,"map":"clover_path","retried":false,"scooped":0,"stardust":77,'
		+ '"towers":[],"wave":2},"best_wave":9,"defeated":{"pip_raptor":30},"found":["twinkle:0"],"friends":[],"joystick":true,"kinds":["twinkle","unicorn"],'
		+ '"lesson":5,"map_stars":{"clover_path":3},"moved_bricks":-1,"names":{"dorm_1":"Acorn House"},"save_version":7,"skills":[]}'
	)
	same(SaveManager.load_game(), true)
	var academy := GameState.academy
	same([academy.bricks, academy.stars, academy.count(&"glow_gear"), academy.spot(&"plot_1").decoration, academy.spare[&"flowers"]], [41, 12, 1, &"lamp", 1])
	same([GameState.kinds, GameState.map_stars[&"clover_path"], GameState.battle.wave], [[&"twinkle", &"unicorn"] as Array[StringName], 3, 2])
	same([GameState.expedition, GameState.rescued.size(), GameState.gentle, GameState.helps_themselves], [null, 0, true, true])


## Everything that could be, in saves from before the West Bridge and Floppy's Cottage could be mended.
func was_built(one: Academy.Spot) -> bool:
	return one.data.job not in [BuildingData.Job.LATER, BuildingData.Job.BRIDGE, BuildingData.Job.COTTAGE]


## From the last build with the small map, with everything there was built, named, planted and decorated. Never change this
## text: it stands for saves already on iPads.
func test_a_version_9_save_finds_everything_in_its_new_place() -> void:
	_write_save(
		'{"academy":{"basket":{"dino_pebble":3,"glow_moss":8,"star_sap":3,"thorn_timber":3},"bricks":123,"orders":[{"from":"mushy","needs":{"glow_moss":2}},{"from":"olivia","needs":{"glow_moss":3,'
		+ '"star_sap":2}},{"from":"fox","needs":{"star_sap":1}}],"places":{"alchemy":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"barn":{"decoration":"","left":0.0,'
		+ '"planted":false,"queue":[],"ready":[],"stage":0},"cafe":{"decoration":"","left":16.0,"planted":false,"queue":["moss_muffin","moss_muffin"],"ready":[],"stage":2},"cottage":{"decoration":"",'
		+ '"left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"crystal_bed":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"dorm_1":{"decoration":"","left":0.0,'
		+ '"planted":false,"queue":[],"ready":[],"stage":2},"dorm_2":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"greenhouse":{"decoration":"","left":14.0,'
		+ '"planted":true,"queue":[],"ready":[],"stage":2},"hall":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"library":{"decoration":"","left":0.0,"planted":false,'
		+ '"queue":[],"ready":["glow_gear"],"stage":2},"manor":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"market":{"decoration":"","left":0.0,"planted":false,'
		+ '"queue":[],"ready":[],"stage":0},"mill":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"moss_bed_1":{"decoration":"","left":14.0,"planted":true,"queue":[],'
		+ '"ready":[],"stage":2},"moss_bed_2":{"decoration":"","left":14.0,"planted":true,"queue":[],"ready":[],"stage":2},"observatory":{"decoration":"","left":0.0,"planted":false,"queue":[],'
		+ '"ready":[],"stage":2},"order_board":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"owl_post":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],'
		+ '"stage":0},"plot_1":{"decoration":"banner","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"plot_2":{"decoration":"blossom","left":0.0,"planted":false,"queue":[],"ready":[],'
		+ '"stage":2},"plot_3":{"decoration":"flowers","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"plot_4":{"decoration":"glowcaps","left":0.0,"planted":false,"queue":[],"ready":[],'
		+ '"stage":2},"plot_5":{"decoration":"lamp","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"plot_6":{"decoration":"table","left":0.0,"planted":false,"queue":[],"ready":[],'
		+ '"stage":2},"portal":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"sap_tree":{"decoration":"","left":29.0,"planted":true,"queue":[],"ready":[],"stage":2},'
		+ '"west_bridge":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0}},"sent":14,"spare":{"lamp":2},"stars":16},"asked":["academy","dorm_1","dorm_2","greenhouse",'
		+ '"observatory","library","level:2","level:3"],"battle":{"beaten":0,"glows":[-1,-1,-1,-1,-1,-1,-1,-1],"lights":20,"map":"clover_path","retried":false,"scooped":0,"stardust":200,"towers":[],'
		+ '"wave":0},"best_wave":0,"defeated":{},"expedition":{},"found":[],"friends":[],"gentle":true,"helps_themselves":true,"joystick":false,"kinds":["twinkle"],"lesson":0,"map_stars":{},'
		+ '"moved_bricks":-1,"names":{"dorm_1":"Acorn House","dorm_2":"Star Cottage","family:badgers":"The Stripes","stardust":"Sparkles"},"played_at":1798285170.82124,"rescued":["badgers"],'
		+ '"save_version":9,"skills":[]}'
	)
	same(SaveManager.load_game(), true)
	var academy := GameState.academy
	for one in academy.spots:
		same([one.data.id, one.stage == Academy.Stage.BUILT], [one.data.id, was_built(one)])
	same([academy.bricks, academy.stars, academy.sent, academy.basket], [123, 16, 14, {&"dino_pebble": 3, &"glow_moss": 8, &"star_sap": 3, &"thorn_timber": 3}])
	var stands: Array[StringName] = []
	for i in 6:
		stands.append(academy.spot(StringName("plot_%d" % (i + 1))).decoration)
	same([stands, academy.spare], [[&"banner", &"blossom", &"flowers", &"glowcaps", &"lamp", &"table"] as Array[StringName], {&"lamp": 2}])
	for id: StringName in [&"moss_bed_1", &"moss_bed_2", &"greenhouse", &"sap_tree"]:
		same([academy.spot(id).is_planted, academy.spot(id).left], [true, 29.0 if id == &"sap_tree" else 14.0])
	same([academy.spot(&"cafe").queue.size(), academy.spot(&"cafe").left, academy.spot(&"library").ready], [2, 16.0, [&"glow_gear"] as Array[StringName]])
	same([GameState.place_name(Catalog.building(&"dorm_1")), GameState.place_name(Catalog.building(&"dorm_2")), GameState.rescued], ["Acorn House", "Star Cottage", [&"badgers"] as Array[StringName]])
	same([academy.orders.size(), academy.orders[1].needs], [3, {&"glow_moss": 3, &"star_sap": 2}])
	# Nobody wrote down where she stood.
	same(academy.walker.position, Catalog.map.start)


## From the last build where every place stood still, with everything there was built, named, planted and decorated. Never
## change this text: it stands for saves already on iPads.
func test_a_version_10_save_opens_with_everything_where_it_was() -> void:
	_write_save(
		'{"academy":{"at":[83.4000015258789,56.5999984741211],"basket":{"dino_pebble":4,"glow_moss":4,"star_sap":4,"thorn_timber":4},"bricks":321,"orders":[{"from":"mushy",'
		+ '"needs":{"glow_moss":2}},{"from":"mouse","needs":{"star_sap":2}},{"from":"olivia","needs":{"glow_moss":2,"star_sap":1}}],"places":{"alchemy":{"decoration":"","left":0.0,"planted":false,'
		+ '"queue":[],"ready":[],"stage":0},"barn":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"cafe":{"decoration":"","left":9.0,"planted":false,'
		+ '"queue":["moss_muffin","moss_muffin"],"ready":[],"stage":2},"cottage":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"crystal_bed":{"decoration":"",'
		+ '"left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"dorm_1":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"dorm_2":{"decoration":"","left":0.0,'
		+ '"planted":false,"queue":[],"ready":[],"stage":2},"east_gate":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"greenhouse":{"decoration":"","left":12.0,'
		+ '"planted":true,"queue":[],"ready":[],"stage":2},"hall":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"library":{"decoration":"","left":9.0,'
		+ '"planted":false,"queue":["glow_gear","glow_gear"],"ready":["glow_gear"],"stage":2},"manor":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},'
		+ '"market":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"mill":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},'
		+ '"moss_bed_1":{"decoration":"","left":12.0,"planted":true,"queue":[],"ready":[],"stage":2},"moss_bed_2":{"decoration":"","left":12.0,"planted":true,"queue":[],"ready":[],"stage":2},'
		+ '"observatory":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"order_board":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"owl_post":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"plot_1":{"decoration":"flowers","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"plot_2":{"decoration":"lamp","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"plot_3":{"decoration":"glowcaps","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"plot_4":{"decoration":"banner","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"plot_5":{"decoration":"table","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"plot_6":{"decoration":"blossom","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"portal":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"sap_tree":{"decoration":"","left":12.0,"planted":true,"queue":[],"ready":[],"stage":2},"south_gate":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},'
		+ '"west_bridge":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0}},"sent":21,"spare":{"lamp":2},"stars":60},"asked":[],"battle":{"beaten":0,"glows":[-1,-1,-1,'
		+ '-1,-1,-1,-1,-1],"lights":20,"map":"clover_path","retried":false,"scooped":0,"stardust":200,"towers":[],"wave":0},"best_wave":0,"defeated":{},"expedition":{},"found":[],"friends":[],'
		+ '"gentle":true,"helps_themselves":true,"joystick":false,"kinds":["twinkle"],"lesson":0,"map_stars":{},"moved_bricks":-1,"names":{"dorm_1":"Acorn House","dorm_2":"Star Cottage"},'
		+ '"played_at":1798371152.41823,"rescued":["badgers"],"save_version":10,"skills":[]}'
	)
	same(SaveManager.load_game(), true)
	var academy := GameState.academy
	for one in academy.spots:
		same([one.data.id, one.stage == Academy.Stage.BUILT, one.moved, one.data.foot], [one.data.id, was_built(one), Vector2i.ZERO, Catalog.building(one.data.id).foot])
	same([academy.bricks, academy.stars, academy.sent, academy.spare], [321, 60, 21, {&"lamp": 2}])
	same(academy.basket, {&"dino_pebble": 4, &"glow_moss": 4, &"star_sap": 4, &"thorn_timber": 4})
	var stands: Array[StringName] = []
	for i in 6:
		stands.append(academy.spot(StringName("plot_%d" % (i + 1))).decoration)
	same(stands, [&"flowers", &"lamp", &"glowcaps", &"banner", &"table", &"blossom"] as Array[StringName])
	for id: StringName in [&"moss_bed_1", &"moss_bed_2", &"greenhouse", &"sap_tree"]:
		same([academy.spot(id).is_planted, academy.spot(id).left], [true, 12.0])
	same([academy.spot(&"cafe").queue.size(), academy.spot(&"cafe").left, academy.spot(&"library").ready], [2, 9.0, [&"glow_gear"] as Array[StringName]])
	same([GameState.names["dorm_1"], GameState.names["dorm_2"], GameState.rescued], ["Acorn House", "Star Cottage", [&"badgers"] as Array[StringName]])
	same([academy.orders.size(), academy.orders[2].needs, academy.walker.position], [3, {&"glow_moss": 2, &"star_sap": 1}, Vector2(83.4, 56.6)])
	# Orders from before there were reasons get theirs.
	same(academy.orders.map(func(order: Academy.Order) -> String: return order.reason()), [
		"Blight got into my herb pots! ALL of them! Glow Moss pulls it out, and then we get soup!",
		"We're mending lanterns, one for each friend who is still out in the woods.",
		"Blight is creeping up the Hall steps. Glow Moss will draw it out.",
	])


## From the last build where the West Bridge stayed cracked, with a plot on the road right where the bridge ends now. Never
## change this text: it stands for saves already on iPads.
func test_a_version_11_save_can_mend_the_bridge_and_loses_nothing() -> void:
	_write_save(
		'{"academy":{"at":[48.5,64.5],"basket":{"glow_moss":4,"stomp_stone":3,"thorn_timber":2},"bricks":95,"orders":[{"from":"badgers","needs":{"stomp_stone":2}},{"from":"mushy",'
		+ '"needs":{"glow_moss":2}},{"from":"fox","needs":{"star_sap":1}}],"places":{"alchemy":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},'
		+ '"barn":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"cafe":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"cottage":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"crystal_bed":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],'
		+ '"stage":0},"dorm_1":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"dorm_2":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],'
		+ '"stage":2},"east_gate":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"greenhouse":{"decoration":"","left":0.0,"planted":false,"queue":[],'
		+ '"ready":[],"stage":2},"hall":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"library":{"decoration":"","left":0.0,"planted":false,"queue":[],'
		+ '"ready":[],"stage":2},"manor":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"market":{"decoration":"","left":0.0,"planted":false,"queue":[],'
		+ '"ready":[],"stage":0},"mill":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"moss_bed_1":{"decoration":"","foot":[9.5,47.0],"left":12.0,'
		+ '"planted":true,"queue":[],"ready":[],"stage":2},"moss_bed_2":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"observatory":{"decoration":"",'
		+ '"left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"order_board":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"owl_post":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"plot_1":{"decoration":"flowers","foot":[10.5,31.0],"left":0.0,"planted":false,'
		+ '"queue":[],"ready":[],"stage":2},"plot_2":{"decoration":"lamp","foot":[40.5,64.0],"left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},'
		+ '"plot_3":{"decoration":"glowcaps","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"plot_4":{"decoration":"banner","left":0.0,"planted":false,"queue":[],"ready":[],'
		+ '"stage":2},"plot_5":{"decoration":"table","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"plot_6":{"decoration":"blossom","left":0.0,"planted":false,"queue":[],'
		+ '"ready":[],"stage":2},"portal":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":2},"sap_tree":{"decoration":"","left":0.0,"planted":false,"queue":[],'
		+ '"ready":[],"stage":2},"south_gate":{"decoration":"","left":0.0,"planted":false,"queue":[],"ready":[],"stage":0},"west_bridge":{"decoration":"","left":0.0,"planted":false,'
		+ '"queue":[],"ready":[],"stage":0}},"sent":21,"spare":{},"stars":60},"asked":[],"battle":{"beaten":0,"glows":[-1,-1,-1,-1,-1,-1,-1,-1],"lights":20,"map":"clover_path",'
		+ '"retried":false,"scooped":0,"stardust":200,"towers":[],"wave":0},"best_wave":0,"defeated":{},"expedition":{},"found":[],"friends":[],"gentle":true,"helps_themselves":true,'
		+ '"joystick":false,"kinds":["twinkle"],"lesson":0,"map_stars":{},"moved_bricks":-1,"names":{"dorm_1":"Acorn House","family:badgers":"The Stripes"},"played_at":1798457248.46906,'
		+ '"rescued":["badgers"],"save_version":11,"skills":[]}'
	)
	same(SaveManager.load_game(), true)
	var academy := GameState.academy
	var bridge := academy.spot(&"west_bridge")
	same([bridge.stage, bridge.given.is_empty(), academy.is_mendable(bridge)], [Academy.Stage.CRACKED, true, true])
	for one in academy.spots:
		same([one.data.id, one.stage == Academy.Stage.BUILT], [one.data.id, was_built(one)])
	# Only the plot in the way goes back, with what stands on it.
	var moved := {}
	for one in academy.spots:
		if one.moved:
			moved[one.data.id] = one.data.foot
	same(moved, {&"moss_bed_1": Vector2(9.5, 47), &"plot_2": Vector2(40.5, 64)})
	same([academy.spot(&"plot_1").decoration, academy.spot(&"plot_2").decoration, academy.spot(&"moss_bed_1").left], [&"flowers", &"lamp", 12.0])
	same([academy.bricks, academy.stars, academy.sent, academy.basket], [95, 60, 21, {&"glow_moss": 4, &"stomp_stone": 3, &"thorn_timber": 2}])
	same([GameState.names["family:badgers"], GameState.rescued, academy.walker.position], ["The Stripes", [&"badgers"] as Array[StringName], Vector2(48.5, 64.5)])
	same([academy.orders.size(), academy.orders[0].from, academy.orders[0].needs], [3, &"badgers", {&"stomp_stone": 2}])
	same([academy.give(bridge, Academy.BRICKS), academy.give(bridge, &"stomp_stone"), bridge.given], [true, true, {&"bricks": 10, &"stomp_stone": 1}])
	GameState.start_new_game()


func test_moved_places_are_where_she_left_them_and_only_in_that_game() -> void:
	var own_path := SaveManager.path
	for place in range(1, SaveManager.PLACES + 1):
		_set_aside(SaveManager.path_of(place))
	SaveManager.start_game(1)
	var bed := GameState.academy.spot(&"moss_bed_1")
	var old := bed.data.footprint
	same(GameState.academy.move(bed, somewhere_else(GameState.academy, bed, 6)), true)
	var new := bed.data.footprint
	GameState.academy.walker.position = Vector2(old.position) + Vector2.ONE * 0.5
	var is_walled := func() -> Array:
		var walker := GameState.academy.walker
		return [walker.is_open(Vector2(old.position) + Vector2.ONE * 0.5), walker.is_open(Vector2(new.position) + Vector2.ONE * 0.5)]
	SaveManager.leave_game()
	SaveManager.start_game(2)
	same([GameState.academy.spot(&"moss_bed_1").data.footprint, is_walled.call()], [old, [false, true]])
	# Looking at the other games for the title changes nothing in this one.
	same([SaveManager.games().size(), is_walled.call()], [2, [false, true]])
	SaveManager.leave_game()
	SaveManager.continue_game(1)
	same([GameState.academy.spot(&"moss_bed_1").data.footprint, is_walled.call()], [new, [true, false]])
	# She stood where the bed used to be, which only this game's ground allows.
	same(GameState.academy.walker.position, Vector2(old.position) + Vector2.ONE * 0.5)
	SaveManager.games()
	same(is_walled.call(), [true, false])
	SaveManager.path = own_path
	for place in range(1, SaveManager.PLACES + 1):
		_put_back(SaveManager.path_of(place))
	GameState.start_new_game()


func test_two_places_that_swapped_both_load() -> void:
	var one := Catalog.building(&"plot_1")
	var other := Catalog.building(&"plot_5")
	var academy := make_academy()
	academy.from_save({"places": {"plot_1": {"foot": _foot_at(one, other.footprint.position)}, "plot_5": {"foot": _foot_at(other, one.footprint.position)}}})
	same([academy.spot(&"plot_1").data.footprint, academy.spot(&"plot_5").data.footprint], [other.footprint, one.footprint])
	same(shut_ways(academy), [] as Array[StringName])


func test_a_muddled_spot_in_a_save_loses_nothing() -> void:
	var plot := Catalog.building(&"plot_1")
	var library_door := Vector2i(Catalog.building(&"library").door)
	# Nonsense, off the map, in the river, on the Hall, on a door, and on the plaza.
	for foot: Variant in ["here", [], [1.0], ["a", "b"], null, [1e30, -5.0], [-3.0, 40.0], _foot_at(plot, Vector2i(27, 40)), _foot_at(plot, Vector2i(48, 24)), _foot_at(plot, library_door), _foot_at(plot, Vector2i(Catalog.map.start))]:
		var academy := make_academy()
		academy.from_save({"bricks": 9.0, "places": {"plot_1": {"stage": 2.0, "decoration": "lamp", "foot": foot}}})
		same([foot, academy.spot(&"plot_1").moved, academy.spot(&"plot_1").decoration, academy.bricks], [foot, Vector2i.ZERO, &"lamp", 9])
		same(shut_ways(academy), [] as Array[StringName])
	# The land stays put whatever a save says.
	var fixed := make_academy()
	fixed.from_save({"places": {"east_gate": {"foot": [50.0, 64.0]}}})
	same(fixed.spot(&"east_gate").moved, Vector2i.ZERO)
	# Plot 1 can't stand in the river, so it goes home, and so does the plot that took its place. The third is left alone.
	var chain := make_academy()
	var fifth := Catalog.building(&"plot_5")
	var second := Catalog.building(&"plot_2")
	chain.from_save({"places": {
		"plot_1": {"foot": _foot_at(plot, Vector2i(27, 40)), "decoration": "lamp"},
		"plot_5": {"foot": _foot_at(fifth, plot.footprint.position), "decoration": "banner"},
		"plot_2": {"foot": _foot_at(second, Vector2i(40, 63)), "decoration": "table"},
	}})
	same([chain.spot(&"plot_1").moved, chain.spot(&"plot_5").moved, chain.spot(&"plot_2").data.footprint.position], [Vector2i.ZERO, Vector2i.ZERO, Vector2i(40, 63)])
	same([chain.spot(&"plot_1").decoration, chain.spot(&"plot_5").decoration, chain.spot(&"plot_2").decoration], [&"lamp", &"banner", &"table"])
	# Two on one spot: one of them stays.
	var both := make_academy()
	both.from_save({"places": {"plot_1": {"foot": _foot_at(plot, Vector2i(40, 63))}, "plot_2": {"foot": _foot_at(second, Vector2i(41, 63))}}})
	same(both.spots.filter(func(one: Academy.Spot) -> bool: return one.moved != Vector2i.ZERO).size(), 1)


## What a save holds for a place whose footprint begins at this tile.
func _foot_at(kind: BuildingData, tile: Vector2i) -> Array:
	var foot := kind.foot + Vector2(tile - kind.footprint.position)
	return [foot.x, foot.y]


func test_floppy_stands_where_she_left_off() -> void:
	GameState.start_new_game()
	GameState.academy.walker.position = Vector2(83.4, 56.6)
	SaveManager.save_game()
	GameState.start_new_game()
	same([SaveManager.load_game(), GameState.academy.walker.position], [true, Vector2(83.4, 56.6)])
	# In the river, behind the cracked bridge, in the brambles, off the map, and nonsense.
	for at: Variant in [[27.0, 40.0], [12.5, 18.5], [93.5, 32.5], [1e30, -5.0], [3.0], ["a", "b"], "plaza", null]:
		var academy := make_academy()
		academy.from_save({"at": at})
		same(academy.walker.position, Catalog.map.start)


## The game from before there were three places is the first one, and is still there after another is started.
func test_three_games_are_kept_side_by_side() -> void:
	var own_path := SaveManager.path
	for place in range(1, SaveManager.PLACES + 1):
		_set_aside(SaveManager.path_of(place))
	same([SaveManager.games().size(), SaveManager.free_place()], [0, 1])
	SaveManager.path = SaveManager.path_of(1)
	_write_save('{"save_version":8,"friends":[],"kinds":["twinkle"],"academy":{"bricks":41,"stars":8},"joystick":true}')
	same([SaveManager.games()[0].bricks, SaveManager.games()[0].level, SaveManager.free_place()], [41, 2, 2])

	SaveManager.start_game(2)
	same([GameState.academy.bricks, GameState.joystick], [0, false])
	GameState.academy.bricks = 7
	SaveManager.leave_game()
	GameState.academy.bricks = 99
	EventBus.progress_made.emit()
	same(SaveManager.games().map(func(game: SaveManager.SavedGame) -> Array: return [game.place, game.bricks]), [[2, 7], [1, 41]])

	SaveManager.continue_game(1)
	same([GameState.academy.bricks, GameState.joystick], [41, true])
	SaveManager.start_game(3)
	same([SaveManager.games().size(), SaveManager.free_place()], [3, 0])
	SaveManager.start_game(2)
	same(SaveManager.games().map(func(game: SaveManager.SavedGame) -> int: return game.bricks).max(), 41)
	for place in range(1, SaveManager.PLACES + 1):
		_put_back(SaveManager.path_of(place))
	SaveManager.path = own_path


func test_a_new_game_keeps_a_save_it_cannot_read() -> void:
	var own_path := SaveManager.path
	_set_aside(SaveManager.path_of(3))
	SaveManager.path = SaveManager.path_of(3)
	_write_save("{oops")
	same(SaveManager.games().filter(func(game: SaveManager.SavedGame) -> bool: return game.place == 3).size(), 0)
	SaveManager.start_game(3)
	same(FileAccess.get_file_as_string(SaveManager.path + ".unreadable"), "{oops")
	DirAccess.remove_absolute(SaveManager.path + ".unreadable")
	_put_back(SaveManager.path)
	SaveManager.path = own_path


func test_the_title_knows_day_from_night() -> void:
	var title: GDScript = load("res://scripts/title_screen.gd")
	same([5, 6, 17, 18, 0].map(func(hour: int) -> bool: return title.is_night(hour)), [true, false, false, true, true])
	var now := Time.get_unix_time_from_system()
	same([title.when(now, now), title.when(now - 86400, now), title.when(now - 3 * 86400, now), title.when(0, now)],
		["Played today", "Played yesterday", "Played 3 days ago", "Played before"])


func test_the_seventh_quick_tap_on_the_gear_opens_the_test_panel() -> void:
	GameState.start_new_game()
	DebugPopup._settings_taps.clear()
	for again in 2:
		same(range(7).map(func(_i: int) -> bool: return DebugPopup.record_settings_tap()), [false, false, false, false, false, false, true])
	# Slow taps are only taps.
	DebugPopup._settings_taps.assign(range(6).map(func(_i: int) -> int: return Time.get_ticks_msec() - DebugPopup.SETTINGS_WINDOW_MSEC - 1))
	same(DebugPopup.record_settings_tap(), false)
	GameState.asked.append("academy")
	GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
	for place: String in ["academy", "home", "expedition"]:
		DebugPopup._settings_taps.clear()
		var world: Node2D = load("res://scenes/%s_world.tscn" % place).instantiate()
		add_child(world)
		# Real taps in one place, so whatever is on top gets them.
		for tap in 7:
			await tap_at(world._hud.page.position + DebugPopup.GEAR_AREA.get_center())
			same([place, tap, world._popup is DebugPopup, world._popup != null], [place, tap, tap == 6, true])
		var bricks := GameState.academy.bricks
		world._popup._choose(&"materials")
		same([place, world._popup, GameState.academy.bricks - bricks], [place, null, 200])
		world.free()
	GameState.start_new_game()


func tap_at(point: Vector2) -> void:
	for is_down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = is_down
		click.position = point
		get_viewport().push_input(click, true)
	await get_tree().process_frame


func test_the_test_panel_gives_all_materials() -> void:
	GameState.start_new_game()
	var academy := GameState.academy
	academy.add(&"glow_moss", 3)
	var bricks := academy.bricks
	GameState.debug_add_materials()
	same(academy.bricks - bricks, 200)
	for item in Catalog.items():
		same([item.id, academy.count(item.id)], [item.id, 13 if item.id == &"glow_moss" else 10])
	GameState.start_new_game()


func test_the_test_panel_finishes_quests() -> void:
	GameState.start_new_game()
	for quest in Catalog.quests():
		same([GameState.current_quest(), GameState.debug_finish_quest(quest)], [quest, true])
		same([GameState.is_quest_done(quest), GameState.debug_finish_quest(quest)], [true, false])
	same([GameState.debug_finish_quest(null), GameState.debug_finish_all_quests(), hear_stories()], [false, 0, [] as Array[String]])
	SaveManager.save_game()
	same([SaveManager.load_game(), quests_done()], [true, [true, true, true, true, true, true]])
	GameState.start_new_game()
	finish_quest(2)
	same([GameState.debug_finish_all_quests(), GameState.current_quest()], [5, null])
	# The bridge can be crossed, not only looked at.
	var bridge := GameState.academy.spot(&"west_bridge")
	same([bridge.is_mended_bridge(), GameState.academy._ground.grid.is_point_solid(bridge.data.deck.get_center())], [true, false])
	GameState.start_new_game()


func test_the_test_panel_finishes_quests_while_the_academy_shows() -> void:
	GameState.start_new_game()
	var world := open_academy()
	world._debug(&"all_quests")
	same(GameState.current_quest(), null)
	world._debug(&"quest")
	world.free()
	GameState.start_new_game()


func test_the_quest_book_is_in_the_corner_away_from_battles() -> void:
	GameState.start_new_game()
	var huds: Array[CanvasLayer] = []
	for is_indoors: bool in [false, true]:
		var hud := AcademyHud.new()
		hud.is_indoors = is_indoors
		huds.append(hud)
		add_child(hud)
		hud.is_moving = true
		hud._process(0)
		same(hud._quest_book.visible, false)
		hud.is_moving = false
		hud._process(0)
	GameState.start_expedition(Catalog.expedition(&"badger_hollow"))
	huds.append(ExpeditionHud.new())
	add_child(huds[-1])
	set_out_on_a_foray()
	huds.append(ExpeditionHud.new())
	add_child(huds[-1])
	for hud in huds:
		var book: Button = hud._quest_book
		same([book.is_visible_in_tree(), book.size.x >= 64, book.size.y >= 64, book.position.x < 100, book.position.y < 200], [true, true, true, true, true])
		hud.free()
	GameState.start_new_game()


func test_the_quest_book_opens_anywhere() -> void:
	GameState.start_new_game()
	GameState.asked.append("academy")
	hear_stories()
	var world := open_academy()
	var walker := GameState.academy.walker
	walker.position = GameState.academy.spot(&"portal").data.door
	world._hud._quest_book.pressed.emit()
	# Far from Garland Hall it stays open until she walks on.
	world._look_around()
	same(world._panel is QuestPanel, true)
	walker.position = GameState.academy.spot(&"dorm_1").data.door
	world._look_around()
	same(world._panel, null)
	for is_open: bool in [true, false]:
		world._hud._quest_book.pressed.emit()
		same(world._panel is QuestPanel, is_open)
	world.free()
	set_out_on_a_foray()
	for place: String in ["home", "expedition"]:
		var other: Node2D = load("res://scenes/%s_world.tscn" % place).instantiate()
		add_child(other)
		other._hud._quest_book.pressed.emit()
		var book: QuestBookPopup = other._popup
		same([book.chosen.number, book._words.text, book._help.text], [1, Catalog.quests()[0].book, QuestPanel.help_for(Catalog.quests()[0])])
		same(book.get_child(1).get_combined_minimum_size().y <= PaperPopup.DESIGN_SIZE.y, true)
		book.close()
		same(other._popup, null)
		other.free()
	GameState.debug_finish_all_quests()
	var done := QuestBookPopup.new()
	same([done.chosen, done._words.text, done._help.visible], [null, QuestPanel.ALL_DONE, false])
	done.free()
	GameState.start_new_game()


## Tests never touch the saves of whoever runs them.
func _set_aside(file: String) -> void:
	if FileAccess.file_exists(file):
		DirAccess.rename_absolute(file, file + ".aside")


func _put_back(file: String) -> void:
	DirAccess.remove_absolute(file)
	if FileAccess.file_exists(file + ".aside"):
		DirAccess.rename_absolute(file + ".aside", file)


func _write_save(text: String) -> void:
	FileAccess.open(SaveManager.path, FileAccess.WRITE).store_string(text)


func _forget_saves() -> void:
	for path: String in [SaveManager.path, SaveManager.path + ".unreadable"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
