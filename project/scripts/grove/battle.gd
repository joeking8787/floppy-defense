class_name Battle
extends RefCounted
## The rules of one battle, with no drawing in them. Signals say what happened so the scene can show it.
##
## Dinosaurs follow the path from the portal to the Ward Pylon. Towers and Floppy take the Blight off them, and
## they crumble into dust and drop Stardust, which pays for more towers. A wave only comes when she calls it. If the
## pylon goes dark she can try the same wave again, with everything as it was when that wave began.

signal wave_called(bonus: int)
signal dinosaur_arrived(dinosaur: Dinosaur)
## Nobody is left on the path, and the next wave waits for her.
signal wave_cleared
signal tower_hatched(tower: Tower)
signal tower_grew(tower: Tower)
signal tower_left(tower: Tower, refund: int)
signal sparkle_sent(tower: Tower, dinosaur: Dinosaur)
## The same from Floppy or a friend.
signal hero_sent(hero: Hero, dinosaur: Dinosaur)
signal sparkle_landed(dinosaur: Dinosaur)
signal burst(at: Vector2, tower: Tower)
signal defeated(dinosaur: Dinosaur)
signal reached_pylon(dinosaur: Dinosaur)
signal stardust_dropped(drop: Drop)
## `caught` is false when it flew to the total by itself.
signal stardust_landed(drop: Drop, worth: int, caught: bool)
signal pebble_found
signal fire_breathed(dragon: Dinosaur, tower: Tower)
signal word_spoken
## The Lumari who flies with a hero gives this friend puff back.
signal partner_sent(hero: Hero, friend: Hero)
## A hero starts to cast at their `skill_at`, and a moment later the magic lands there.
signal skill_used(hero: Hero)
signal skill_landed(hero: Hero)
## A spell gave puff back.
signal mended(hero: Hero)
signal hero_dizzy(hero: Hero)
signal out_of_puff(tower: Tower)
## `tower` is null when no tower could use its shimmer, and it burst into Stardust.
signal star_caught(star: Weather.Star, tower: Tower)
signal ended(won: bool)

const EPSILON := 1e-6
## They can't be touched until they are this far out of the portal.
const PORTAL_DEPTH := 0.6


class Dinosaur:
	var kind: EnemyData
	## Tiles walked from the portal.
	var along := 0.0
	var position := Vector2.ZERO
	var speed := 1.0
	var blight := 0.0
	## What they came with.
	var most_blight := 1.0
	var slow_percent := 0.0
	var slow_left := 0.0
	var fire_left := 0.0
	var is_held := false

	func is_out() -> bool:
		return along > PORTAL_DEPTH


## Stardust on the ground, or a Dino Pebble for the Academy, which is worth no Stardust.
class Drop:
	var position: Vector2
	var is_pebble := false
	var worth := 0
	var left := 0.0


class Sparkle:
	var dinosaur: Dinosaur
	## Where it is going, in case the dinosaur is gone by then.
	var aim: Vector2
	var tower: Tower
	var power := 0.0
	var left := 0.0


class Arrival:
	var at := 0.0
	var kind: EnemyData


var balance: BalanceData
var map: BattleMapData
var curve: Curve2D
var stones: PackedVector2Array
## What Floppy has learned.
var skills: Array[StringName]
## Floppy, always the first of the heroes.
var hero: Hero
var heroes: Array[Hero] = []
## The hero whose spell she is aiming, or null.
var aiming: Hero
var weather: Weather
var random := RandomNumberGenerator.new()
## Pebbles have their own luck, so they never change what else a wave brings.
var pebble_random := RandomNumberGenerator.new()

var stardust := 0
var lights := 0
## The Ward Pylon's 20, and what the Academy adds.
var most_lights := 0
var towers: Array[Tower] = []
var dinosaurs: Array[Dinosaur] = []
var drops: Array[Drop] = []
## How many waves she has called.
var wave := 0
## Until calling the next wave pays nothing extra.
var early_left := 0.0
var retried := false
var is_over := false
var has_won := false

# For the card at the end.
var beaten := 0
var scooped := 0
var stars_seen := 0
var stars_caught := 0
## Dinosaurs beaten since the last wave was called.
var beaten_in_wave := 0

## The glow each stone has given, or -1. It keeps that glow all battle, so sending a Lumari home and hatching
## another is no way to look for gold.
var _glows: Array[int] = []
var _arrivals: Array[Arrival] = []
var _sparkles: Array[Sparkle] = []
var _elapsed := 0.0
var _aim_left := 0.0
## Where heroes can walk.
var _ground: AStarGrid2D
## How everything stood when the last wave was called.
var _wave_start := {}
var _was_calm := true


func _init(with_balance: BalanceData, on_map: BattleMapData, with_skills: Array[StringName]) -> void:
	balance = with_balance
	map = on_map
	skills = with_skills
	curve = map.curve()
	stones = map.stones_in_tiles()
	_ground = Hero.ground(curve, stones)
	hero = Hero.new(balance, curve, _ground, _floppy())
	heroes = [hero]
	stardust = map.purse
	most_lights = balance.pylon_lights
	lights = most_lights
	_glows.resize(stones.size())
	_glows.fill(-1)
	weather = Weather.new(balance, random, curve, stones)
	weather.star_fell.connect(func(_star: Weather.Star) -> void: stars_seen += 1)


## What the Academy gives a battle that hasn't begun.
func add_head_start(more_stardust: int, more_lights: int) -> void:
	stardust += more_stardust
	most_lights += more_lights
	lights += more_lights


## These friends come with Floppy, and nobody else. Whoever is there already stays where they are.
func bring(friends: Array[HeroData]) -> void:
	var came: Array[Hero] = [hero]
	for numbers in balance.friends:
		for who in friends:
			if who.id == numbers.id:
				var there := who_is(who.id)
				came.append(there if there else Hero.new(balance, curve, _ground, numbers.fit(who), numbers.holds, numbers.starts_ahead))
	heroes = came


## Null when they didn't come.
func who_is(id: StringName) -> Hero:
	for one in heroes:
		if one.data.id == id:
			return one
	return null


func _floppy() -> HeroData:
	var floppy: HeroData = Catalog.heroes()[0].duplicate()
	floppy.puff = balance.hero_puff
	floppy.tiles_per_sec = balance.hero_speed
	floppy.reach = balance.hero_reach
	floppy.power = balance.hero_power
	floppy.every_sec = balance.hero_interval
	floppy.skill_reach = balance.word_reach
	floppy.skill_power = balance.word_power
	floppy.skill_wait_sec = balance.word_recharge_sec
	return floppy


func step(delta: float) -> void:
	for one in heroes:
		one.step(delta, one.data.tiles_per_sec * (balance.hop_speed if one == hero and knows(&"bunny_hop") else 1.0))
	_aim_left -= delta
	if aiming and (_aim_left <= 0 or not can_use(aiming)):
		aiming = null
	if is_over:
		return
	_elapsed += delta
	early_left = maxf(0, early_left - delta) if can_call() else early_left
	_let_in()
	_hold(delta)
	_walk(delta)
	_send_sparkles(delta)
	_cast(delta)
	_mend()
	_land_sparkles(delta)
	_collect(delta)
	weather.step(delta, hero.position)
	_catch_stars()
	if lights <= 0:
		_end(false)
	elif is_calm() and not _was_calm:
		if wave == map.waves.size():
			_end(true)
		else:
			_was_calm = true
			wave_cleared.emit()


func knows(skill: StringName) -> bool:
	return skill in skills


# Waves


## Nothing is on its way, on the path or on the ground.
func is_calm() -> bool:
	return dinosaurs.is_empty() and _arrivals.is_empty() and drops.is_empty()


## The next wave can come once the one before has come out of the portal.
func can_call() -> bool:
	return not is_over and _arrivals.is_empty() and wave < map.waves.size()


## What calling right now pays. The first wave pays nothing extra, so she can take her time building.
func early_bonus() -> int:
	return roundi(balance.early_stardust * early_left / balance.early_sec) if wave else 0


func call_wave() -> bool:
	if not can_call():
		return false
	var bonus := early_bonus()
	stardust += bonus
	_wave_start = _snapshot()
	_arrivals = plan_wave(wave)
	wave += 1
	early_left = balance.early_sec
	beaten_in_wave = 0
	_elapsed = 0
	_was_calm = false
	var has_boss := _arrivals.any(func(arrival: Arrival) -> bool: return arrival.kind.is_boss)
	# Weather still going on from the wave before is left to finish.
	if not weather.kind:
		weather.plan(wave, has_boss)
	wave_called.emit(bonus)
	return true


## Who comes in a wave and when, counting waves from 0. See BattleMapData.waves.
func plan_wave(index: int) -> Array[Arrival]:
	var plan: Array[Arrival] = []
	var at := 0.5
	for part in map.waves[index].split(",", false):
		var words := part.strip_edges().split(" ", false)
		if words[0] == "wait":
			at += float(words[1])
			continue
		var kind := Catalog.enemy(words[1])
		for i in int(words[0]):
			var arrival := Arrival.new()
			arrival.kind = kind
			arrival.at = at
			plan.append(arrival)
			at += kind.spacing_sec
		at += balance.group_gap_sec
	return plan


## How many of each kind the next wave brings, for the bubble.
func next_wave() -> Dictionary[EnemyData, int]:
	var counts: Dictionary[EnemyData, int] = {}
	for arrival in plan_wave(wave):
		counts[arrival.kind] = counts.get(arrival.kind, 0) + 1
	return counts


func arrive(kind: EnemyData) -> Dinosaur:
	var dinosaur := Dinosaur.new()
	dinosaur.kind = kind
	dinosaur.speed = kind.tiles_per_sec
	dinosaur.blight = kind.base_blight * (1 + balance.squad_blight * (heroes.size() - 1))
	dinosaur.most_blight = dinosaur.blight
	dinosaur.fire_left = kind.fire_every_sec
	dinosaur.position = curve.sample_baked(0)
	dinosaurs.append(dinosaur)
	_was_calm = false
	dinosaur_arrived.emit(dinosaur)
	return dinosaur


func _let_in() -> void:
	while _arrivals and _arrivals[0].at <= _elapsed:
		arrive(_arrivals.pop_front().kind)


# How it ends


func stars() -> int:
	if retried or lights < balance.two_star_lights:
		return 1
	return 3 if lights >= balance.three_star_lights else 2


func _end(won: bool) -> void:
	is_over = true
	has_won = won
	if won:
		# What is left pours into the Ward Pylon. The next battle has a purse of its own.
		stardust = 0
	weather.stop()
	aiming = null
	for one in heroes:
		one.grip.let_go()
		one.cast_left = 0
	_sparkles.clear()
	_arrivals.clear()
	# The rest run back through the portal.
	dinosaurs.clear()
	# A pebble still on the ground is hers.
	for drop in drops:
		if drop.is_pebble:
			pebble_found.emit()
	drops.clear()
	ended.emit(won)


## Goes back to when the last wave was called, with enough light to go on.
func retry() -> void:
	load_from(_to_retry())
	for one in heroes:
		one.grip.rest()
		if one != hero:
			one.skill_left = 0


func _to_retry() -> Dictionary:
	var again := _wave_start.duplicate()
	again["lights"] = maxi(balance.retry_lights, _wave_start["lights"])
	# A little more each time, so there is always a way to win.
	again["stardust"] = _wave_start["stardust"] + balance.retry_stardust
	again["retried"] = true
	return again


func _snapshot() -> Dictionary:
	return {
		"map": String(map.id),
		"wave": wave,
		"stardust": stardust,
		"lights": lights,
		"glows": _glows.duplicate(),
		"towers": towers.map(func(tower: Tower) -> Dictionary: return tower.to_save()),
		"retried": retried,
		"beaten": beaten,
		"scooped": scooped,
		"squad": heroes.map(func(one: Hero) -> String: return String(one.data.id)),
	}


## Empty when there is nothing to come back to. A wave under way isn't stored: it starts again.
func to_save() -> Dictionary:
	if is_over:
		return {} if has_won else _to_retry()
	return _snapshot() if is_calm() else _wave_start


## Reads whatever makes sense and leaves out the rest.
func load_from(saved: Dictionary) -> void:
	is_over = false
	has_won = false
	dinosaurs.clear()
	drops.clear()
	_sparkles.clear()
	_arrivals.clear()
	weather.stop()
	early_left = 0
	_was_calm = true
	wave = clampi(int(saved.get("wave", 0)), 0, map.waves.size() - 1)
	stardust = maxi(0, int(saved.get("stardust", 0)))
	lights = clampi(int(saved.get("lights", 0)), 1, most_lights)
	retried = saved.get("retried") == true
	beaten = int(saved.get("beaten", 0))
	scooped = int(saved.get("scooped", 0))
	var squad: Array = saved["squad"] if saved.get("squad") is Array else []
	bring(Catalog.heroes().filter(func(who: HeroData) -> bool: return String(who.id) in squad))
	var glows: Array = saved.get("glows", [])
	for i in mini(glows.size(), stones.size()):
		_glows[i] = clampi(int(glows[i]), -1, Lumari.Rarity.LEGENDARY)
	towers.clear()
	for one: Variant in saved.get("towers", []):
		if one is not Dictionary:
			continue
		var kind := Catalog.familiar(str(one.get("kind")))
		var stone := int(one.get("stone", -1))
		if not kind or stone < 0 or stone >= stones.size() or tower_at(stone):
			continue
		var tower := _make_tower(kind, stone)
		tower.tier = clampi(int(one.get("tier", 1)), 1, kind.tier_prices.size())
		tower.spent = maxi(0, int(one.get("spent", 0)))
		tower.shimmer = Catalog.shimmer(str(one.get("shimmer", "")))


# Towers


func tower_at(stone: int) -> Tower:
	for tower in towers:
		if tower.stone == stone:
			return tower
	return null


## Opens a portal-egg on an empty stone. Whether she has opened this kind is not checked here.
func build(kind: FamiliarData, stone: int) -> bool:
	if is_over or tower_at(stone) or stardust < kind.tier_prices[0]:
		return false
	stardust -= kind.tier_prices[0]
	var tower := _make_tower(kind, stone)
	tower.spent = kind.tier_prices[0]
	tower.hatching_left = balance.hatch_sec
	tower_hatched.emit(tower)
	return true


func grow(tower: Tower) -> bool:
	var price := tower.grow_price()
	if is_over or price == 0 or stardust < price:
		return false
	stardust -= price
	tower.spent += price
	tower.tier += 1
	tower_grew.emit(tower)
	return true


func send_home(tower: Tower) -> void:
	if tower.grip:
		tower.grip.let_go()
	towers.erase(tower)
	stardust += tower.refund()
	tower_left.emit(tower, tower.refund())


func _make_tower(kind: FamiliarData, stone: int) -> Tower:
	if _glows[stone] < 0:
		_glows[stone] = _roll_glow()
	var tower := Tower.new(kind, stone, _glows[stone] as Lumari.Rarity)
	if tower.grip:
		tower.grip.at = curve.get_closest_point(stones[stone])
	towers.append(tower)
	return tower


func _roll_glow() -> int:
	var luck := balance.glow_luck
	var known := _glows.filter(func(glow: int) -> bool: return glow >= 0)
	if known.size() >= balance.most_common_start and known.max() == Lumari.Rarity.COMMON:
		luck.x = 0
	return random.rand_weighted(PackedFloat32Array([luck.x, luck.y, luck.z, luck.w]))


# Dinosaurs


func _hold(delta: float) -> void:
	for one in heroes:
		if one.grip.room == 0:
			_tire(one, delta)
		elif one.grip.step(delta, dinosaurs, not one.is_running(), balance):
			one.stop()
			hero_dizzy.emit(one)
	for tower in towers:
		if tower.grip and tower.grip.step(delta, dinosaurs, tower.hatching_left <= 0 and tower.asleep_left <= 0, balance):
			out_of_puff.emit(tower)


## Someone who holds nobody never stops a dinosaur, but every one that walks past close by tires them.
func _tire(one: Hero, delta: float) -> void:
	var close := in_reach(one.position, balance.hold_reach, false)
	if one.is_dizzy() or close.is_empty():
		one.grip.step(delta, dinosaurs, false, balance)
		return
	for dinosaur in close:
		one.grip.puff -= dinosaur.kind.tires * delta
	if one.grip.puff <= 0:
		one.grip.puff = 0
		one.grip.dizzy_left = balance.dizzy_sec
		one.stop()
		hero_dizzy.emit(one)


func _walk(delta: float) -> void:
	for dinosaur: Dinosaur in dinosaurs.duplicate():
		if not dinosaur.is_held:
			dinosaur.along += dinosaur.speed * (1 - dinosaur.slow_percent) * delta
		dinosaur.position = curve.sample_baked(dinosaur.along)
		dinosaur.slow_left -= delta
		if dinosaur.slow_left <= 0:
			dinosaur.slow_percent = 0
		if dinosaur.kind.fire_every_sec > 0:
			dinosaur.fire_left -= delta
			if dinosaur.fire_left <= 0:
				dinosaur.fire_left += dinosaur.kind.fire_every_sec
				_breathe_fire(dinosaur)
		if dinosaur.along >= curve.get_baked_length():
			dinosaurs.erase(dinosaur)
			lights = maxi(0, lights - dinosaur.kind.lights_dimmed)
			reached_pylon.emit(dinosaur)


func _breathe_fire(dragon: Dinosaur) -> void:
	var closest: Tower
	var least := INF
	for tower in towers:
		var far := dragon.position.distance_to(stones[tower.stone])
		if tower.hatching_left <= 0 and tower.asleep_left <= 0 and far < least:
			closest = tower
			least = far
	if closest:
		closest.asleep_left = balance.fire_sleep_sec
		fire_breathed.emit(dragon, closest)


func _defeat(dinosaur: Dinosaur) -> void:
	dinosaurs.erase(dinosaur)
	beaten += 1
	beaten_in_wave += 1
	defeated.emit(dinosaur)
	var worth := dinosaur.kind.stardust_dropped
	var pieces := clampi(ceili(float(worth) / balance.drop_size), 1, 8)
	for i in pieces:
		var drop := Drop.new()
		drop.worth = worth * (i + 1) / pieces - worth * i / pieces
		drop.left = balance.drop_sec
		drop.position = dinosaur.position
		if pieces > 1:
			drop.position += Vector2.from_angle(TAU * i / pieces + random.randf()) * random.randf_range(0.4, 0.9)
		drops.append(drop)
		stardust_dropped.emit(drop)
	if pebble_random.randf() < balance.pebble_chance:
		_drop_pebble(dinosaur.position)


func _drop_pebble(at: Vector2) -> void:
	var pebble := Drop.new()
	pebble.is_pebble = true
	pebble.left = balance.drop_sec
	pebble.position = at + Vector2.from_angle(pebble_random.randf() * TAU) * 0.5
	drops.append(pebble)
	stardust_dropped.emit(pebble)


# Stardust on the ground flies to the total by itself, and is worth more when Floppy scoops it up first


func _collect(delta: float) -> void:
	for drop: Drop in drops.duplicate():
		drop.left -= delta
		var caught := drop.position.distance_to(hero.position) <= balance.collect_reach and not hero.is_dizzy()
		if not caught and drop.left > 0:
			continue
		drops.erase(drop)
		if drop.is_pebble:
			pebble_found.emit()
			stardust_landed.emit(drop, 0, caught)
			continue
		var worth := ceili(drop.worth * balance.pick_up_bonus) if caught else drop.worth
		if caught:
			scooped += worth
		stardust += worth
		stardust_landed.emit(drop, worth, caught)


# Wishing stars


func _catch_stars() -> void:
	if hero.is_dizzy():
		return
	for star: Weather.Star in weather.stars.duplicate():
		if star.has_landed() and star.position.distance_to(hero.position) <= balance.collect_reach:
			weather.stars.erase(star)
			_catch(star)


func _catch(star: Weather.Star) -> void:
	stars_caught += 1
	var lucky := _closest_without_shimmer(star.position)
	if lucky:
		lucky.shimmer = star.kind
	else:
		stardust += balance.star_burst_stardust
	star_caught.emit(star, lucky)


func _closest_without_shimmer(to: Vector2) -> Tower:
	var closest: Tower
	var least := INF
	for tower in towers:
		var far := to.distance_to(stones[tower.stone])
		if not tower.shimmer and far < least:
			closest = tower
			least = far
	return closest


# Fighting


func can_speak_word() -> bool:
	return not is_over and dinosaurs and knows(&"word_of_truth") and hero.skill_left <= 0 and not hero.is_dizzy()


## A ring of light: everyone close loses Blight and is pushed back, and every sleeping Lumari wakes.
func speak_word() -> bool:
	if not can_speak_word():
		return false
	hero.skill_left = hero.data.skill_wait_sec
	word_spoken.emit()
	for tower in towers:
		tower.asleep_left = 0
	for dinosaur in in_reach(hero.position, balance.word_reach):
		dinosaur.along = maxf(0, dinosaur.along - balance.word_push)
		dinosaur.position = curve.sample_baked(dinosaur.along)
		_take_off(dinosaur, balance.word_power)
	return true


## Those within reach that are out of the portal, closest to the Ward Pylon first.
func in_reach(center: Vector2, reach: float, with_flyers := true) -> Array[Dinosaur]:
	var found := dinosaurs.filter(
		func(dinosaur: Dinosaur) -> bool:
			return dinosaur.is_out() and dinosaur.position.distance_to(center) <= reach and (with_flyers or not dinosaur.kind.flies())
	)
	found.sort_custom(func(a: Dinosaur, b: Dinosaur) -> bool: return a.along > b.along)
	return found


func _send_sparkles(delta: float) -> void:
	for tower in towers:
		tower.hatching_left = maxf(0, tower.hatching_left - delta)
		tower.asleep_left = maxf(0, tower.asleep_left - delta)
		tower.cooldown = maxf(0, tower.cooldown - delta)
		if not tower.can_fight() or tower.cooldown > EPSILON:
			continue
		var close := in_reach(stones[tower.stone], tower.kind.reach, tower.kind.reaches_flyers)
		if close.is_empty():
			continue
		tower.cooldown = tower.kind.attack_interval
		for i in tower.kind.target_count:
			_send(tower, close[i % close.size()], tower.power())
	for one in heroes:
		if one.cooldown > EPSILON or one.is_dizzy():
			continue
		var near := in_reach(one.position, one.data.reach)
		if near.is_empty():
			continue
		near.sort_custom(_is_closer.bind(one))
		one.cooldown = one.data.every_sec
		for i in 2 if one == hero and knows(&"twinkle_twins") else 1:
			_add_sparkle(null, near[i % near.size()], one.data.power)
			hero_sent.emit(one, near[i % near.size()])


## The closest dinosaur a hero's sparkles or their spell can reach, or null.
func target_of(one: Hero, for_skill := false) -> Dinosaur:
	if one.is_dizzy():
		return null
	var near := in_reach(one.position, one.data.skill_reach if for_skill else one.data.reach)
	return null if near.is_empty() else near.reduce(func(best: Dinosaur, next: Dinosaur) -> Dinosaur: return next if _is_closer(next, best, one) else best)


func _is_closer(a: Dinosaur, b: Dinosaur, one: Hero) -> bool:
	return a.position.distance_squared_to(one.position) < b.position.distance_squared_to(one.position)


# Spells. Floppy's is the Word, and her friends' are aimed as on an Expedition


## How fast the game should go: slower while she aims.
func pace() -> float:
	return balance.aim_pace if aiming else 1.0


func can_use(one: Hero) -> bool:
	return can_speak_word() if one == hero else not is_over and not one.is_dizzy() and one.skill_left <= 0


## A tap on a spell's button. The Word goes off at once. For the others she aims next, or no longer.
func press_skill(one: Hero) -> void:
	if one == hero:
		speak_word()
	elif aiming == one:
		aiming = null
	elif can_use(one):
		aiming = one
		_aim_left = balance.aim_sec * balance.aim_pace


## She taps where the spell she aims should land. Out of its range she only stops aiming, and nothing is spent.
func aim_at(point: Vector2) -> bool:
	var one := aiming
	aiming = null
	if not one or not can_use(one) or one.position.distance_to(point) > one.data.skill_reach:
		return false
	one.skill_left = one.data.skill_wait_sec
	one.cast_left = one.data.skill_lands_sec
	one.skill_at = point
	_stop_those_near(one, one.data.skill_lands_sec + one.data.skill_daze_sec)
	skill_used.emit(one)
	return true


func in_skill_reach(one: Hero) -> Array[Dinosaur]:
	return in_reach(one.skill_at, one.data.skill_spread)


## The magic arrives, even if the hero became dizzy on the way.
func _cast(delta: float) -> void:
	for one in heroes:
		if one.cast_left <= 0:
			continue
		one.cast_left -= delta
		if one.cast_left > EPSILON:
			continue
		one.cast_left = 0
		skill_landed.emit(one)
		_stop_those_near(one, one.data.skill_daze_sec)
		for dinosaur in in_skill_reach(one):
			_take_off(dinosaur, one.data.skill_power)
		if one.data.skill_mend > 0:
			for friend in heroes:
				if friend.position.distance_to(one.skill_at) <= one.data.skill_mend_spread:
					_give_back(friend, one.data)


func _stop_those_near(one: Hero, seconds: float) -> void:
	if one.data.skill_daze_sec > 0:
		for dinosaur in in_skill_reach(one):
			_slow(dinosaur, 1.0, seconds)


func _give_back(friend: Hero, spell: HeroData) -> void:
	if friend.is_dizzy():
		friend.grip.get_up(spell.skill_mend_up_share)
	elif friend.grip.puff < friend.grip.most_puff:
		friend.grip.give(spell.skill_mend)
	else:
		return
	mended.emit(friend)


## A Lumari who flies with a hero gives puff to whoever in that hero's reach has the smallest share left.
func _mend() -> void:
	for one in heroes:
		if one.data.partner_mend <= 0 or one.partner_left > EPSILON or one.is_dizzy():
			continue
		var friend := most_tired(one)
		if friend:
			one.partner_left = one.data.partner_every_sec
			friend.grip.give(one.data.partner_mend)
			partner_sent.emit(one, friend)


## Null when nobody in reach needs any.
func most_tired(near: Hero) -> Hero:
	var best: Hero
	for friend in heroes:
		if friend.is_dizzy() or friend.grip.puff >= friend.grip.most_puff or friend.position.distance_to(near.position) > near.data.reach:
			continue
		if not best or friend.grip.share() < best.grip.share():
			best = friend
	return best


func _send(tower: Tower, dinosaur: Dinosaur, power: float) -> void:
	_add_sparkle(tower, dinosaur, power)
	sparkle_sent.emit(tower, dinosaur)


func _add_sparkle(tower: Tower, dinosaur: Dinosaur, power: float) -> void:
	var sparkle := Sparkle.new()
	sparkle.dinosaur = dinosaur
	sparkle.aim = dinosaur.position
	sparkle.tower = tower
	sparkle.power = power
	sparkle.left = balance.sparkle_flight_sec
	_sparkles.append(sparkle)


func _land_sparkles(delta: float) -> void:
	for sparkle in _sparkles:
		sparkle.left -= delta
		if sparkle.left > EPSILON:
			continue
		var is_there := sparkle.dinosaur in dinosaurs
		if is_there:
			sparkle.aim = sparkle.dinosaur.position
		if sparkle.tower and sparkle.tower.kind.burst_reach:
			burst.emit(sparkle.aim, sparkle.tower)
			for dinosaur in in_reach(sparkle.aim, sparkle.tower.kind.burst_reach, sparkle.tower.kind.reaches_flyers):
				_touch(sparkle, dinosaur)
		elif is_there:
			_touch(sparkle, sparkle.dinosaur)
	_sparkles = _sparkles.filter(func(sparkle: Sparkle) -> bool: return sparkle.left > EPSILON)


func _touch(sparkle: Sparkle, dinosaur: Dinosaur) -> void:
	var goes_through := false
	if sparkle.tower:
		goes_through = sparkle.tower.kind.goes_through_shells
		_slow(dinosaur, sparkle.tower.kind.slow_percent, sparkle.tower.kind.slow_duration)
		if sparkle.tower.shimmer:
			_slow(dinosaur, sparkle.tower.shimmer.slow_percent, sparkle.tower.shimmer.slow_duration)
	_take_off(dinosaur, sparkle.power * (0.5 if dinosaur.kind.hard_shell and not goes_through else 1.0))


## A light frost never undoes a heavier one.
func _slow(dinosaur: Dinosaur, percent: float, seconds: float) -> void:
	if percent > 0 and percent >= dinosaur.slow_percent:
		dinosaur.slow_percent = percent
		dinosaur.slow_left = seconds


func _take_off(dinosaur: Dinosaur, power: float) -> void:
	dinosaur.blight = maxf(0, dinosaur.blight - power)
	sparkle_landed.emit(dinosaur)
	if dinosaur.blight <= 0:
		_defeat(dinosaur)
