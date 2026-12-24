class_name Battle
extends RefCounted
## The rules of a wave, with no drawing in them. Signals say what happened so the scene can show it.
##
## Dinosaurs follow a fixed path of tiles from the portal to the Glow Lantern. Lumari on tower stones and
## Floppy take the Blight off them, and they crumble into dust and drop Stardust. If the Lantern goes out it's
## game over: the same wave starts again, and she keeps everything she earned.

signal dinosaur_arrived(dinosaur: Dinosaur)
## `lumari` is null when it was Floppy's Twinkle.
signal sparkle_sent(lumari: Lumari, dinosaur: Dinosaur)
signal sparkle_landed(dinosaur: Dinosaur)
signal defeated(dinosaur: Dinosaur)
signal reached_lantern(dinosaur: Dinosaur)
signal stardust_dropped(drop: Drop)
## `caught` is false when it was still on the ground as the wave ended.
signal stardust_landed(drop: Drop, worth: int, caught: bool)
## Nobody scooped it up in time.
signal stardust_faded(drop: Drop)
signal pebble_found
signal egg_popped
signal fire_breathed(dragon: Dinosaur, lumari: Lumari)
signal word_spoken
signal bumped
## `lumari` is null when no Lumari on a stone could use its shimmer, and it burst into Stardust.
signal star_caught(star: Weather.Star, lumari: Lumari)
signal wave_ended(tally: Tally)

const COLS := 8
const ROWS := 6
## From just inside the portal to the Glow Lantern.
const PATH: Array[Vector2i] = [
	Vector2i(8, 1), Vector2i(7, 1), Vector2i(6, 1), Vector2i(5, 1), Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4),
	Vector2i(4, 4), Vector2i(3, 4), Vector2i(3, 3), Vector2i(3, 2), Vector2i(3, 1), Vector2i(2, 1), Vector2i(1, 1),
	Vector2i(1, 2), Vector2i(1, 3), Vector2i(0, 3), Vector2i(-1, 3),
]
## In the order they open.
const STONES: Array[Vector2i] = [
	Vector2i(4, 2), Vector2i(2, 2), Vector2i(6, 2), Vector2i(4, 5), Vector2i(2, 4), Vector2i(6, 4)
]
const EPSILON := 1e-6


class Dinosaur:
	var kind: EnemyData
	## Tiles walked from the portal.
	var along := 0.0
	var speed := 1.0
	var blight := 0.0
	var max_blight := 0.0
	var slow_percent := 0.0
	var slow_left := 0.0
	var fire_left := 0.0

	func position() -> Vector2:
		var i := clampi(int(along), 0, PATH.size() - 2)
		return Vector2(PATH[i]).lerp(PATH[i + 1], along - i)


## Stardust on the ground, or a Dino Pebble for the Academy, which is worth no Stardust.
class Drop:
	var position: Vector2
	var is_pebble := false
	var worth := 0
	var left := 0.0


class Sparkle:
	var dinosaur: Dinosaur
	var power := 0.0
	var slow_percent := 0.0
	var slow_duration := 0.0
	var left := 0.0


## What a wave brought.
class Tally:
	var wave := 0
	var defeated := 0
	var dropped := 0
	## What Floppy picked up.
	var scooped := 0
	## What the resting Lumari added to that.
	var cheer := 0
	var eggs := 0
	var pebbles := 0
	var bonus := 0
	var stars := 0
	var stars_caught := 0
	## Who got a new shimmer from a star.
	var shimmering: Array[Lumari] = []
	## False when the Glow Lantern went out: game over.
	var lasted := false
	var boss_beaten := false


class Arrival:
	var at := 0.0
	var kind: EnemyData


var balance: BalanceData
var nook: Nook
var hero := Hero.new()
var dinosaurs: Array[Dinosaur] = []
var drops: Array[Drop] = []
var tally := Tally.new()
var random := RandomNumberGenerator.new()
## Pebbles have their own luck, so they never change what else a wave brings.
var pebble_random := RandomNumberGenerator.new()
var weather: Weather

## The wave being fought, or the next one between waves.
var wave := 1
var running := false
var time_left := 0.0
var lights := 0
## Floppy stays near the spot she was sent to and guards it, instead of only going where she is told.
var guard_mode := false

var _elapsed := 0.0
var _arrivals: Array[Arrival] = []
var _sparkles: Array[Sparkle] = []


func _init(with_balance: BalanceData, with_nook: Nook) -> void:
	balance = with_balance
	nook = with_nook
	lights = balance.lantern_lights
	weather = Weather.new(balance, random)
	weather.star_fell.connect(_count_star)
	for stone in STONES:
		hero.block(Rect2(Vector2(stone) - Vector2(0.4, 0.4), Vector2(0.8, 0.8)))


func step(delta: float) -> void:
	hero.step(delta, balance.hero_speed * (balance.hop_speed if knows(&"bunny_hop") else 1.0))
	if not running:
		return
	_elapsed += delta
	time_left -= delta
	_let_in()
	_walk(delta)
	_guard_post()
	_bump()
	_send_sparkles(delta)
	_land_sparkles(delta)
	_collect(delta)
	weather.step(delta, hero.position, nook.open_stones)
	_catch_stars()
	if lights <= 0:
		_end(false)
	elif time_left <= EPSILON:
		_end(true)


func knows(skill: StringName) -> bool:
	return skill in nook.skills


# Waves


func is_boss_wave(number := wave) -> bool:
	return number % balance.waves_per_round == 0


## 1 to waves_per_round.
func wave_in_round(number := wave) -> int:
	return (number - 1) % balance.waves_per_round + 1


func round_number(number := wave) -> int:
	return (number - 1) / balance.waves_per_round + 1


func length(number := wave) -> float:
	return balance.boss_wave_sec if is_boss_wave(number) else balance.wave_sec


func start_wave() -> void:
	if running:
		return
	running = true
	_elapsed = 0
	time_left = length()
	lights = balance.lantern_lights
	tally = Tally.new()
	tally.wave = wave
	_arrivals = plan_wave()
	weather.plan(wave, is_boss_wave())
	for one in nook.lumari:
		one.cooldown = 0
		one.asleep_left = 0


## Who comes and when, worked out before the wave starts.
func plan_wave() -> Array[Arrival]:
	var plan: Array[Arrival] = []
	var usual: Array[EnemyData] = []
	for kind in Catalog.enemies():
		if kind.first_wave > wave:
			continue
		if kind.is_boss:
			if is_boss_wave():
				_plan(plan, kind, 2)
		elif kind.once_per_wave:
			if not is_boss_wave():
				_plan(plan, kind, length() * 0.45)
		else:
			usual.append(kind)
	var pace := maxf(0.4, 1 - balance.wave_pace_growth * (wave_in_round() - 1))
	if is_boss_wave():
		pace *= balance.boss_wave_gap
	var at := 0.5
	var packs := 0
	# Nobody sets out so late that they'd barely be seen.
	while at < length() - 5:
		var kind := _pick(usual)
		# Someone new shows up early in their first wave.
		if packs == 1:
			for new_kind in usual:
				if new_kind.first_wave == wave:
					kind = new_kind
		for i in kind.pack_size:
			_plan(plan, kind, at + i * balance.pack_spacing_sec)
		at += kind.pack_gap_sec * pace
		packs += 1
	plan.sort_custom(func(a: Arrival, b: Arrival) -> bool: return a.at < b.at)
	return plan


func arrive(kind: EnemyData) -> Dinosaur:
	var dinosaur := Dinosaur.new()
	dinosaur.kind = kind
	dinosaur.speed = kind.tiles_per_sec
	dinosaur.max_blight = kind.base_blight * (1 + balance.round_blight_growth * (round_number() - 1))
	if not kind.is_boss:
		dinosaur.speed *= 1 + balance.wave_speed_growth * (wave_in_round() - 1)
		dinosaur.max_blight *= 1 + balance.wave_blight_growth * (wave_in_round() - 1)
	dinosaur.blight = dinosaur.max_blight
	dinosaur.fire_left = kind.fire_every_sec
	dinosaurs.append(dinosaur)
	dinosaur_arrived.emit(dinosaur)
	return dinosaur


func _plan(plan: Array[Arrival], kind: EnemyData, at: float) -> void:
	var arrival := Arrival.new()
	arrival.kind = kind
	arrival.at = at
	plan.append(arrival)


func _pick(kinds: Array[EnemyData]) -> EnemyData:
	var weights := PackedFloat32Array()
	for kind in kinds:
		weights.append(kind.likelihood)
	return kinds[random.rand_weighted(weights)]


func _let_in() -> void:
	while _arrivals and _arrivals[0].at <= _elapsed:
		arrive(_arrivals.pop_front().kind)


func _end(lasted: bool) -> void:
	running = false
	tally.lasted = lasted
	# She had no time left to reach these.
	for drop in drops:
		_land(drop, false)
	drops.clear()
	weather.stop()
	_sparkles.clear()
	_arrivals.clear()
	# The rest run back through the portal.
	dinosaurs.clear()
	tally.cheer = roundi(tally.scooped * nook.cheer())
	if tally.cheer:
		nook.earn(tally.cheer)
	if lasted:
		tally.bonus = balance.lasted_bonus
		nook.earn(tally.bonus)
		_add_egg()
		wave += 1
	wave_ended.emit(tally)


# Dinosaurs


func _walk(delta: float) -> void:
	for dinosaur: Dinosaur in dinosaurs.duplicate():
		dinosaur.along += dinosaur.speed * (1 - dinosaur.slow_percent) * delta
		dinosaur.slow_left -= delta
		if dinosaur.slow_left <= 0:
			dinosaur.slow_percent = 0
		if dinosaur.kind.fire_every_sec > 0:
			dinosaur.fire_left -= delta
			if dinosaur.fire_left <= 0:
				dinosaur.fire_left += dinosaur.kind.fire_every_sec
				_breathe_fire(dinosaur)
		if dinosaur.along >= PATH.size() - 1:
			dinosaurs.erase(dinosaur)
			lights = maxi(0, lights - dinosaur.kind.lights_dimmed)
			reached_lantern.emit(dinosaur)


func _breathe_fire(dragon: Dinosaur) -> void:
	var awake := nook.guards().filter(func(one: Lumari) -> bool: return one.asleep_left <= 0)
	if awake.is_empty():
		return
	awake.sort_custom(
		func(a: Lumari, b: Lumari) -> bool:
			return dragon.position().distance_to(STONES[a.stone]) < dragon.position().distance_to(STONES[b.stone])
	)
	awake[0].asleep_left = balance.fire_sleep_sec
	fire_breathed.emit(dragon, awake[0])


func _defeat(dinosaur: Dinosaur) -> void:
	dinosaurs.erase(dinosaur)
	tally.defeated += 1
	defeated.emit(dinosaur)
	var worth := dinosaur.kind.stardust_dropped
	var pieces := ceili(float(worth) / balance.drop_size) if worth < balance.drop_size * 8 else 8
	for i in pieces:
		var drop := Drop.new()
		drop.worth = worth * (i + 1) / pieces - worth * i / pieces
		drop.left = balance.drop_sec
		drop.position = dinosaur.position()
		if pieces > 1:
			drop.position += Vector2.from_angle(TAU * i / pieces + random.randf()) * random.randf_range(0.3, 0.7)
		drops.append(drop)
		stardust_dropped.emit(drop)
	if pebble_random.randf() < balance.pebble_chance:
		_drop_pebble(dinosaur.position())
	_fill_meter(worth)
	if dinosaur.kind.is_boss:
		tally.boss_beaten = true
		_pop_egg(Nook.BOSS_LUCK)
		time_left = minf(time_left, balance.after_boss_sec)
		_arrivals.clear()


func _drop_pebble(at: Vector2) -> void:
	var pebble := Drop.new()
	pebble.is_pebble = true
	pebble.left = balance.drop_sec
	pebble.position = at + Vector2.from_angle(pebble_random.randf() * TAU) * 0.4
	drops.append(pebble)
	stardust_dropped.emit(pebble)


# Eggs


## How full the egg meter is, 0 to 1.
func meter() -> float:
	return float(tally.dropped % balance.stardust_per_egg) / balance.stardust_per_egg


func _fill_meter(worth: int) -> void:
	var before := tally.dropped / balance.stardust_per_egg
	tally.dropped += worth
	for i in tally.dropped / balance.stardust_per_egg - before:
		_add_egg()


## Each egg in the same wave can be luckier than the one before.
func _add_egg() -> void:
	_pop_egg(mini(tally.eggs / balance.eggs_per_luck, balance.egg_luck.size() - 1))


## Popping during weather, it may keep a little of that glow.
func _pop_egg(luck: int) -> void:
	var glows := weather.kind != null and random.randf() < balance.shimmer_egg_chance
	nook.add_egg(luck, weather.kind if glows else null)
	tally.eggs += 1
	egg_popped.emit()


# Stardust on the ground: it only counts when Floppy scoops it up


func _collect(delta: float) -> void:
	for drop: Drop in drops.duplicate():
		drop.left -= delta
		var caught := drop.position.distance_to(hero.position) <= balance.collect_reach and hero.dizzy_left <= 0
		if caught:
			drops.erase(drop)
			_land(drop, true)
		elif drop.left <= 0:
			drops.erase(drop)
			stardust_faded.emit(drop)


func _land(drop: Drop, caught: bool) -> void:
	if drop.is_pebble:
		tally.pebbles += 1
		pebble_found.emit()
		stardust_landed.emit(drop, 0, caught)
		return
	var worth := roundi(drop.worth * balance.pick_up_bonus) if caught else drop.worth
	tally.scooped += worth
	nook.earn(worth)
	stardust_landed.emit(drop, worth, caught)


# Wishing stars


func _count_star(_star: Weather.Star) -> void:
	tally.stars += 1


func _catch_stars() -> void:
	if hero.dizzy_left > 0:
		return
	for star: Weather.Star in weather.stars.duplicate():
		if star.has_landed() and star.position.distance_to(hero.position) <= balance.collect_reach:
			weather.stars.erase(star)
			_catch(star)


func _catch(star: Weather.Star) -> void:
	tally.stars_caught += 1
	var lucky := _closest_for(star)
	if lucky:
		lucky.take(star.kind)
		if lucky not in tally.shimmering:
			tally.shimmering.append(lucky)
	else:
		tally.scooped += balance.star_burst_stardust
		nook.earn(balance.star_burst_stardust)
	star_caught.emit(star, lucky)


## The Lumari on the nearest stone that this star would make stronger, or null.
func _closest_for(star: Weather.Star) -> Lumari:
	var closest: Lumari
	var least := INF
	for one in nook.guards():
		var far := star.position.distance_to(STONES[one.stone])
		if one.can_take(star.kind) and far < least:
			closest = one
			least = far
	return closest


# Fighting


func _guard_post() -> void:
	if not guard_mode or not hero.post.is_finite() or hero.dizzy_left > 0:
		return
	var close := _in_reach(hero.post, balance.guard_reach)
	if close:
		# Near enough to reach it, without running right into it.
		var aim := close[0].position()
		if hero.position.distance_to(aim) > balance.hero_reach * 0.7:
			hero.go_to(aim)
		else:
			hero.stop()
	elif hero.goal().distance_to(hero.post) > 0.1:
		hero.go_to(hero.post)


func _bump() -> void:
	if hero.dizzy_left > 0 or hero.steady_left > 0:
		return
	for dinosaur in dinosaurs:
		if dinosaur.kind.bumps and dinosaur.position().distance_to(hero.position) < balance.bump_reach:
			hero.dizzy_left = balance.dizzy_sec
			hero.steady_left = balance.dizzy_sec + balance.steady_sec
			hero.stop()
			bumped.emit()
			return


func can_speak_word() -> bool:
	return running and knows(&"word_of_truth") and hero.word_left <= 0 and hero.dizzy_left <= 0


## A ring of light: everyone close loses Blight and is pushed back, and every sleeping Lumari wakes.
func speak_word() -> bool:
	if not can_speak_word():
		return false
	hero.word_left = balance.word_recharge_sec
	word_spoken.emit()
	for one in nook.guards():
		one.asleep_left = 0
	for dinosaur in _in_reach(hero.position, balance.word_reach):
		dinosaur.along = maxf(0, dinosaur.along - balance.word_push)
		_take_off(dinosaur, balance.word_power)
	return true


## Those within reach that are out of the portal, closest to the Lantern first. A reach of 0 is everywhere.
func _in_reach(center: Vector2, reach: float) -> Array[Dinosaur]:
	var found := dinosaurs.filter(
		func(dinosaur: Dinosaur) -> bool:
			return dinosaur.along > 0.6 and (reach == 0 or dinosaur.position().distance_to(center) <= reach)
	)
	found.sort_custom(func(a: Dinosaur, b: Dinosaur) -> bool: return a.along > b.along)
	return found


func _send_sparkles(delta: float) -> void:
	for one in nook.guards():
		if one.asleep_left > 0:
			one.asleep_left -= delta
			continue
		one.cooldown = maxf(0, one.cooldown - delta)
		if one.cooldown > EPSILON:
			continue
		var close := _in_reach(STONES[one.stone], one.kind.reach)
		if close.is_empty():
			continue
		one.cooldown = one.kind.attack_interval
		for i in one.kind.target_count:
			_send(one, close[i % close.size()], one.power())
	if hero.cooldown > EPSILON or hero.dizzy_left > 0:
		return
	var near := _in_reach(hero.position, balance.hero_reach)
	if near.is_empty():
		return
	near.sort_custom(
		func(a: Dinosaur, b: Dinosaur) -> bool:
			return a.position().distance_squared_to(hero.position) < b.position().distance_squared_to(hero.position)
	)
	hero.cooldown = balance.hero_interval
	for i in 2 if knows(&"twinkle_twins") else 1:
		_send(null, near[i % near.size()], balance.hero_power)


func _send(one: Lumari, dinosaur: Dinosaur, power: float) -> void:
	var sparkle := Sparkle.new()
	sparkle.dinosaur = dinosaur
	sparkle.power = power
	if one:
		sparkle.slow_percent = one.kind.slow_percent
		sparkle.slow_duration = one.kind.slow_duration
		if one.shimmer and one.shimmer.slow_percent > sparkle.slow_percent:
			sparkle.slow_percent = one.shimmer.slow_percent
			sparkle.slow_duration = one.shimmer.slow_duration
	sparkle.left = balance.sparkle_flight_sec
	_sparkles.append(sparkle)
	sparkle_sent.emit(one, dinosaur)


func _land_sparkles(delta: float) -> void:
	for sparkle in _sparkles:
		sparkle.left -= delta
		if sparkle.left > EPSILON or sparkle.dinosaur not in dinosaurs:
			continue
		# A light frost never undoes a heavier one.
		if sparkle.slow_percent > 0 and sparkle.slow_percent >= sparkle.dinosaur.slow_percent:
			sparkle.dinosaur.slow_percent = sparkle.slow_percent
			sparkle.dinosaur.slow_left = sparkle.slow_duration
		_take_off(sparkle.dinosaur, sparkle.power)
	_sparkles = _sparkles.filter(func(sparkle: Sparkle) -> bool: return sparkle.left > EPSILON)


func _take_off(dinosaur: Dinosaur, power: float) -> void:
	dinosaur.blight = maxf(0, dinosaur.blight - power)
	sparkle_landed.emit(dinosaur)
	if dinosaur.blight <= 0:
		_defeat(dinosaur)
