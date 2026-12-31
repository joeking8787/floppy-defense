class_name Expedition
extends RefCounted
## The rules of one Expedition, with no drawing in them. Signals say what happened so the scene can show it.
##
## The heroes go where she taps and help by themselves with whatever is near. Lanterns light when someone stands by
## them. When all are lit the hideout opens and the family comes home. If everyone is dizzy, the squad starts again
## at the last lantern, and dinosaurs that were beaten stay beaten. Nothing here runs on a clock.
##
## On a Foray there are Blight Portals instead of a hideout. A hero places a Ward Pylon beside one, and everyone keeps
## its builders safe until the portal shuts. If the builders run out of puff, it ends in a retreat.

signal dinosaur_woke(beast: Beast)
signal sparkle_sent(hero: Member, beast: Beast)
## The Lumari who flies with a hero gives a friend puff back.
signal partner_sent(hero: Member, friend: Member)
## A spell gave this hero puff back.
signal mended(hero: Member)
signal warned(beast: Beast)
signal bumped(beast: Beast)
signal beaten(beast: Beast)
signal pebble_found(beast: Beast)
## A hero starts to cast. The dinosaurs near them are held until the magic lands.
signal skill_used(hero: Member)
signal skill_landed(hero: Member)
signal hero_dizzy(hero: Member)
signal hero_up(hero: Member)
signal lantern_lit(lantern: Stop)
signal crate_opened(crate: Stop)
signal pylon_placed(pylon: WardPylon)
## Dinosaurs of this kind step out in a moment.
signal portal_swirled(pylon: WardPylon, kind: EnemyData, count: int)
signal stepped_out(beast: Beast, pylon: WardPylon)
signal builders_bumped(pylon: WardPylon)
signal portal_shut(pylon: WardPylon)
signal started_again
## It is won.
signal ended
## The builders ran out of puff, so everyone goes home. Never comes together with `ended`.
signal retreated

enum Mood { REST, CHASE, WARN, TIRED, DAZED }

const LOOK_AHEAD := 10
const THINK_SEC := 0.4
const TOUCH := 1.4
## Dinosaurs turn back this far from home, so she can always run away.
const GIVES_UP := 13.0
## Heroes who stand idle step up to a dinosaur this close.
const STEP_UP := 5.5
## Where the others stand, seen from the first.
const PLACES: Array[Vector2] = [Vector2.ZERO, Vector2(-1.3, 0.9), Vector2(-1.3, -0.9), Vector2(-2.4, 0)]


## A hero on this Expedition.
class Member:
	var data: HeroData
	var walker := Walker.new()
	var puff := 0.0
	var cooldown := 0.0
	var skill_left := 0.0
	## Seconds until the magic lands, while they cast.
	var cast_left := 0.0
	## The middle of the spell they cast last.
	var skill_at := Vector2.ZERO
	## Seconds until their partner can mend again.
	var partner_left := 0.0
	var is_dizzy := false

	func share() -> float:
		return puff / data.puff


class Beast:
	var kind: EnemyData
	## Its place in the map, which is how a save remembers it.
	var index := 0
	var home: Vector2
	var group := 0
	var walker := Walker.new()
	var blight := 0.0
	var mood := Mood.REST
	## Seconds until the mood changes.
	var left := 0.0
	var think_left := 0.0
	## The middle of its circle while it warns.
	var aim: Vector2
	## The hero it goes for. Empty while it goes for the builders.
	var target: Member
	var wants_builders := false

	func share() -> float:
		return blight / kind.expedition_blight


## A lantern or a crate.
class Stop:
	var at: Vector2
	var index := 0
	var done := false
	## From 0 to 1, for a lantern being lit.
	var progress := 0.0


var balance: BalanceData
var map: ExpeditionData
var heroes: Array[Member] = []
var beasts: Array[Beast] = []
var lanterns: Array[Stop] = []
var crates: Array[Stop] = []
var pylons: Array[WardPylon] = []
## The dinosaur she asked everyone to help with, or null.
var focus: Beast
## The hero whose spell she is aiming, or null.
var aiming: Member
## Set by the scene from her settings.
var is_gentle := true
var helps_themselves := true
var is_over := false
var has_retreated := false
var seconds := 0.0
var times_started_again := 0
var random := RandomNumberGenerator.new()

var _grid: AStarGrid2D
## How many dinosaurs there were at first.
var _beast_count := 0
var _last_lantern := -1
## Seconds of the slowed game until she has thought about it for too long.
var _aim_left := 0.0


func _init(balance_data: BalanceData, map_data: ExpeditionData, team: Array[HeroData]) -> void:
	balance = balance_data
	map = map_data
	_grid = Walker.make_grid(Rect2i(Vector2i.ZERO, map.size()), 1.0, Vector2(0.5, 0.5))
	for patch in map.solid():
		_grid.fill_solid_region(patch.intersection(_grid.region))
	for at in map.places("L"):
		lanterns.append(_make_stop(at, lanterns.size()))
	for at in map.places("C"):
		crates.append(_make_stop(at, crates.size()))
	for at in map.places("P"):
		pylons.append(WardPylon.new(map, pylons.size(), at))
	for letter in ExpeditionData.DINOSAURS:
		for at in map.places(letter):
			_add_beast(Catalog.enemy(ExpeditionData.DINOSAURS[letter]), at)
	for data in team:
		heroes.append(_make_hero(data))
	_gather_at(map.start())


func step(delta: float) -> void:
	if is_over:
		return
	seconds += delta
	_aim_left -= delta
	if aiming and (_aim_left <= 0 or not can_use(aiming)):
		aiming = null
	var busy := is_busy()
	for hero in heroes:
		_step_hero(hero, delta, busy)
	# A copy, because beaten ones leave the list.
	for beast: Beast in beasts.duplicate():
		if beast.blight > 0:
			_step_beast(beast, delta)
		if is_over:
			return
	# While a pylon is being built, the builders are all that counts.
	if standing().is_empty() and not building():
		_start_again()
		return
	_step_pylon(delta)
	_step_stops(delta)


# Asking


## Heroes who aren't dizzy.
func standing() -> Array[Member]:
	return heroes.filter(func(hero: Member) -> bool: return not hero.is_dizzy)


func is_busy() -> bool:
	return beasts.any(func(beast: Beast) -> bool: return beast.mood != Mood.REST)


func lit() -> int:
	return lanterns.filter(func(lantern: Stop) -> bool: return lantern.done).size()


func is_hideout_open() -> bool:
	return lit() == lanterns.size() and are_portals_shut()


## How many portals are shut.
func shut() -> int:
	return pylons.filter(func(pylon: WardPylon) -> bool: return pylon.stage == WardPylon.Stage.SHUT).size()


func are_portals_shut() -> bool:
	return shut() == pylons.size()


## The pylon being built now, or null. There is never more than one.
func building() -> WardPylon:
	for pylon in pylons:
		if pylon.is_building():
			return pylon
	return null


func can_place(pylon: WardPylon) -> bool:
	return not is_over and pylon.stage == WardPylon.Stage.OPEN and not building() and _is_someone_near(pylon.at, map.placing_reach)


## The portal where she can place a pylon now, or null.
func placeable() -> WardPylon:
	for pylon in pylons:
		if can_place(pylon):
			return pylon
	return null


func nearest(at: Vector2, reach: float, only_awake := true) -> Beast:
	var best: Beast
	for beast in beasts:
		if only_awake and beast.mood == Mood.REST:
			continue
		var far := beast.walker.position.distance_to(at)
		if far <= reach:
			best = beast
			reach = far
	return best


## Who a hero sends magic at: the one she asked for if it is close enough, or the nearest.
func aim_of(hero: Member) -> Beast:
	var at := hero.walker.position
	if focus and focus.walker.position.distance_to(at) <= hero.data.reach:
		return focus
	return nearest(at, hero.data.reach)


## How far from its middle a spell reaches.
func skill_width(hero: Member) -> float:
	return hero.data.skill_spread if hero.data.skill_aimed else hero.data.skill_reach


func is_in_cast_range(hero: Member, point: Vector2) -> bool:
	return hero.walker.position.distance_to(point) <= hero.data.skill_reach


## Whoever in this hero's reach has the smallest share of their puff left, or null when nobody needs any.
func most_tired(hero: Member) -> Member:
	var best: Member
	for friend in standing():
		if friend.puff >= friend.data.puff or friend.walker.position.distance_to(hero.walker.position) > hero.data.reach:
			continue
		if not best or friend.share() < best.share():
			best = friend
	return best


## How fast the game should go: slower while she aims.
func pace() -> float:
	return balance.aim_pace if aiming else 1.0


## Where she should go next: the first dark lantern, then the first portal that isn't shut, then the hideout.
func next_goal() -> Vector2:
	for lantern in lanterns:
		if not lantern.done:
			return lantern.at
	for pylon in pylons:
		if pylon.stage != WardPylon.Stage.SHUT:
			return pylon.at
	return door() if map.has_hideout() else map.start()


## In front of the hideout.
func door() -> Vector2:
	return map.hideout() + Vector2(0, 1.4)


# Orders


## Sends everyone, or only one of them.
func go(to: Vector2, only: Member = null) -> void:
	focus = null
	if only:
		if not only.is_dizzy:
			only.walker.go_to(to)
		return
	var up := standing()
	# The one who draws dinosaurs goes in front.
	up.sort_custom(func(a: Member, b: Member) -> bool: return a.data.pull < b.data.pull)
	var from := up[0].walker.position if up else to
	var ahead := Vector2.RIGHT if from.is_equal_approx(to) else (to - from).normalized()
	for i in up.size():
		var at := to + PLACES[i % PLACES.size()].rotated(ahead.angle())
		up[i].walker.go_to(at if up[i].walker.is_open(at) else _beside(to, from, i))


## An open place next to something solid, on the side they come from, and a different one for each.
func _beside(to: Vector2, from: Vector2, number: int) -> Vector2:
	var side := (from - to).angle()
	for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4, -2.4, PI]:
		var at := to + Vector2.from_angle(side + turn) * 1.3
		if heroes[0].walker.is_open(at):
			if number <= 0:
				return at
			number -= 1
	return to


## Everyone helps with this one.
func help_with(beast: Beast) -> void:
	focus = beast
	for hero in standing():
		_step_up_to(hero, beast)


func can_use(hero: Member) -> bool:
	return not is_over and not hero.is_dizzy and hero.skill_left <= 0


## A tap on a spell's button. One that isn't aimed goes off at once. For the others she aims next, or no longer.
func press_skill(hero: Member) -> void:
	if not hero.data.skill_aimed:
		use_at(hero, hero.walker.position)
	elif aiming == hero:
		aiming = null
	elif can_use(hero):
		aiming = hero
		_aim_left = balance.aim_sec * balance.aim_pace


## She taps where the spell she aims should land. Out of its range she only stops aiming, and nothing is spent.
func aim_at(point: Vector2) -> bool:
	var hero := aiming
	aiming = null
	return hero != null and use_at(hero, point)


## Casts at this point, or all round the hero if the spell isn't aimed. False when it can't go there now.
func use_at(hero: Member, point: Vector2) -> bool:
	if not can_use(hero) or (hero.data.skill_aimed and not is_in_cast_range(hero, point)):
		return false
	if aiming == hero:
		aiming = null
	hero.skill_left = hero.data.skill_wait_sec
	hero.cast_left = hero.data.skill_lands_sec
	hero.skill_at = point if hero.data.skill_aimed else hero.walker.position
	if hero.data.skill_daze_sec > 0:
		for beast in in_skill_reach(hero):
			_daze(beast, hero.data.skill_lands_sec + hero.data.skill_daze_sec)
	skill_used.emit(hero)
	return true


## Stands a pylon beside a portal, on the side of the closest hero.
func place(pylon: WardPylon) -> bool:
	if not can_place(pylon):
		return false
	var up := standing()
	up.sort_custom(func(a: Member, b: Member) -> bool: return a.walker.position.distance_to(pylon.at) < b.walker.position.distance_to(pylon.at))
	var from := up[0].walker.position
	var tiles := _open_beside(pylon.at)
	# Not on someone's toes, and not right behind the portal, where she couldn't see the builders.
	var free := tiles.filter(func(tile: Vector2) -> bool: return tile != pylon.at + Vector2.UP and not up.any(func(hero: Member) -> bool: return hero.walker.position.distance_to(tile) < 0.5))
	if free:
		tiles.assign(free)
	tiles.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(from) < b.distance_to(from))
	pylon.place(tiles[0], balance.group_gap_sec)
	pylon_placed.emit(pylon)
	return true


## The magic arrives, even if the hero became dizzy on the way.
func _land(hero: Member) -> void:
	skill_landed.emit(hero)
	for beast in in_skill_reach(hero):
		if hero.data.skill_daze_sec > 0:
			_daze(beast, hero.data.skill_daze_sec)
		if hero.data.skill == HeroData.Skill.WORD:
			var far := beast.walker.position - hero.walker.position
			beast.walker.push((far if far else Vector2.RIGHT).normalized(), 1.5)
			beast.walker.push(Vector2.ZERO, 0)
		_wear(beast, hero.data.skill_power)
	if hero.data.skill_mend > 0:
		for friend in heroes:
			if friend.walker.position.distance_to(hero.skill_at) <= hero.data.skill_mend_spread:
				_mend(friend, hero.data)


func _mend(friend: Member, spell: HeroData) -> void:
	if friend.is_dizzy:
		_get_up(friend, spell.skill_mend_up_share)
	elif friend.puff < friend.data.puff:
		_give_puff(friend, spell.skill_mend)
	else:
		return
	mended.emit(friend)


## Everyone the spell reaches from where it landed.
func in_skill_reach(hero: Member) -> Array[Beast]:
	return beasts.filter(
		func(beast: Beast) -> bool: return beast.walker.position.distance_to(hero.skill_at) <= skill_width(hero)
	)


## Never shortens a longer daze.
func _daze(beast: Beast, seconds_long: float) -> void:
	beast.left = maxf(seconds_long, beast.left if beast.mood == Mood.DAZED else 0.0)
	beast.mood = Mood.DAZED
	beast.walker.stop()


# Heroes


func _step_hero(hero: Member, delta: float, busy: bool) -> void:
	var is_casting := hero.cast_left > 0
	if is_casting:
		hero.cast_left -= delta
		if hero.cast_left <= 0:
			_land(hero)
	if hero.is_dizzy:
		if not busy:
			_get_up(hero, balance.get_up_share)
		return
	# Their sparkles go on while they cast, but they stand still.
	if not is_casting:
		hero.walker.advance(hero.data.tiles_per_sec * delta)
	hero.skill_left = maxf(0, hero.skill_left - delta)
	hero.cooldown = maxf(0, hero.cooldown - delta)
	hero.partner_left = maxf(0, hero.partner_left - delta)
	if not busy:
		_give_puff(hero, hero.data.puff * balance.calm_breath * delta)
	var at := hero.walker.position
	var beast := aim_of(hero)
	if beast and hero.cooldown <= 0:
		hero.cooldown = hero.data.every_sec
		sparkle_sent.emit(hero, beast)
		_wear(beast, hero.data.power)
	elif not beast and not hero.walker.is_running():
		var next := focus if focus else nearest(at, STEP_UP) if hero.data.steps_up else null
		if next:
			_step_up_to(hero, next)
	if hero.data.partner_picture and hero.partner_left <= 0:
		var friend := most_tired(hero)
		if friend:
			hero.partner_left = hero.data.partner_every_sec
			partner_sent.emit(hero, friend)
			_give_puff(friend, hero.data.partner_mend)
	# Not while she looks for a better place for it.
	if helps_themselves and hero.data.steps_up and hero.skill_left <= 0 and aiming != hero:
		_cast_if_worth_it(hero)


func _step_up_to(hero: Member, beast: Beast) -> void:
	var from := beast.walker.position
	var aside := hero.walker.position - from
	hero.walker.go_to(from + aside.limit_length(hero.data.reach * 0.75))


## Casts on the dinosaur with the most others around it, if that catches two or one that is about to bump.
func _cast_if_worth_it(hero: Member) -> void:
	var awake := beasts.filter(func(beast: Beast) -> bool: return beast.mood in [Mood.CHASE, Mood.WARN])
	var best := 1
	var best_at := Vector2.INF
	for middle: Beast in awake:
		var at := middle.walker.position
		if not is_in_cast_range(hero, at):
			continue
		var worth := 0
		for beast: Beast in awake:
			if beast.walker.position.distance_to(at) <= skill_width(hero):
				worth += 2 if beast.mood == Mood.WARN else 1
		if worth > best:
			best = worth
			best_at = at
	if best_at != Vector2.INF:
		use_at(hero, best_at)


func _give_puff(hero: Member, puff: float) -> void:
	hero.puff = minf(hero.data.puff, hero.puff + puff)


func _get_up(hero: Member, share: float) -> void:
	hero.is_dizzy = false
	hero.puff = hero.data.puff * share
	hero_up.emit(hero)


# Dinosaurs


func _step_beast(beast: Beast, delta: float) -> void:
	beast.left -= delta
	match beast.mood:
		Mood.REST:
			if beast.walker.is_running():
				beast.walker.advance(beast.kind.chase_speed * delta)
			if standing().any(func(hero: Member) -> bool: return hero.walker.position.distance_to(beast.walker.position) < balance.wake_reach):
				_wake(beast.group)
		Mood.CHASE:
			_chase(beast, delta)
		Mood.WARN:
			if beast.left <= 0:
				_bump(beast)
		_:
			if beast.left <= 0:
				beast.mood = Mood.CHASE


func _wake(group: int) -> void:
	for beast in beasts:
		if beast.group == group and beast.mood == Mood.REST:
			_wake_one(beast)


func _wake_one(beast: Beast) -> void:
	beast.mood = Mood.CHASE
	# Not all in the same moment.
	beast.think_left = random.randf_range(0, THINK_SEC)
	dinosaur_woke.emit(beast)


func _chase(beast: Beast, delta: float) -> void:
	if beast.walker.position.distance_to(beast.home) > GIVES_UP:
		beast.mood = Mood.REST
		beast.target = null
		beast.wants_builders = false
		beast.walker.go_to(beast.home)
		return
	beast.think_left -= delta
	if beast.think_left <= 0 or not _is_after_someone(beast):
		beast.think_left = THINK_SEC
		_choose(beast)
		if _is_after_someone(beast):
			# Each comes from its own side, so they don't stand inside each other.
			var goal := _quarry(beast) + Vector2.from_angle(beast.index * 2.4) * 0.7
			# That side can be inside a tree or a portal, and the way to it might end too far from them.
			if not beast.walker.is_open(goal):
				goal = _quarry(beast)
			beast.walker.go_to(goal)
	if not _is_after_someone(beast):
		return
	if beast.walker.position.distance_to(_quarry(beast)) > TOUCH:
		beast.walker.advance(beast.kind.chase_speed * delta)
	elif beasts.filter(func(other: Beast) -> bool: return other.mood == Mood.WARN).size() < balance.most_bumping:
		beast.mood = Mood.WARN
		beast.left = beast.kind.warn_sec
		beast.aim = _quarry(beast)
		beast.walker.stop()
		warned.emit(beast)


func _is_after_someone(beast: Beast) -> bool:
	if beast.wants_builders:
		return building() != null
	return beast.target != null and not beast.target.is_dizzy


## Where the one it goes for stands.
func _quarry(beast: Beast) -> Vector2:
	return building().stand if beast.wants_builders else beast.target.walker.position


## Goes for the closest hero or the builders. Whoever pulls more seems closer.
func _choose(beast: Beast) -> void:
	beast.target = null
	beast.wants_builders = false
	var least := INF
	for hero in standing():
		var far := hero.walker.position.distance_to(beast.walker.position) * hero.data.pull
		if far < least:
			least = far
			beast.target = hero
	var pylon := building()
	if pylon and pylon.stand.distance_to(beast.walker.position) * map.builder_pull < least:
		beast.target = null
		beast.wants_builders = true


func _bump(beast: Beast) -> void:
	beast.mood = Mood.TIRED
	beast.left = balance.bump_rest_sec
	bumped.emit(beast)
	var power := beast.kind.bump * (balance.gentle_share if is_gentle else 1.0)
	for hero in standing():
		if hero.walker.position.distance_to(beast.aim) > beast.kind.circle:
			continue
		hero.puff -= power
		if hero.puff <= 0:
			hero.puff = 0
			hero.is_dizzy = true
			hero.walker.stop()
			hero_dizzy.emit(hero)
	var pylon := building()
	if pylon and pylon.stand.distance_to(beast.aim) <= beast.kind.circle:
		pylon.puff = maxf(0, pylon.puff - power)
		builders_bumped.emit(pylon)
		if pylon.puff <= 0:
			is_over = true
			has_retreated = true
			retreated.emit()


func _wear(beast: Beast, power: float) -> void:
	if beast.blight <= 0:
		return
	if beast.mood == Mood.REST:
		_wake(beast.group)
	beast.blight -= power
	if beast.blight > 0:
		return
	beasts.erase(beast)
	if focus == beast:
		focus = null
	beaten.emit(beast)
	if random.randf() < balance.pebble_chance:
		pebble_found.emit(beast)


# Ward Pylons


func _step_pylon(delta: float) -> void:
	var pylon := building()
	if not pylon:
		return
	pylon.seconds += delta
	if pylon.is_built():
		pylon.shut()
		portal_shut.emit(pylon)
		return
	# The chimes go on all the time, so one that turned back comes again.
	for beast in beasts:
		if beast.mood == Mood.REST and beast.walker.position.distance_to(pylon.stand) <= map.chime_reach:
			_wake_one(beast)
	for group in pylon.take_groups():
		portal_swirled.emit(pylon, group.kind, group.count)
	for kind in pylon.take_arrivals():
		_let_out(kind, pylon)


## Each steps out on another side of the portal.
func _let_out(kind: EnemyData, pylon: WardPylon) -> void:
	var tiles := _open_beside(pylon.at)
	if tiles.size() > 1:
		tiles.erase(pylon.stand)
	_add_beast(kind, tiles[_beast_count % tiles.size()])
	var beast: Beast = beasts.back()
	beast.mood = Mood.CHASE
	stepped_out.emit(beast, pylon)


## The middle of every open tile around this one.
func _open_beside(at: Vector2) -> Array[Vector2]:
	var tiles: Array[Vector2] = []
	for i in 8:
		var tile := at + Vector2.from_angle(i * TAU / 8).round()
		if heroes[0].walker.is_open(tile):
			tiles.append(tile)
	return tiles


# Places


func _step_stops(delta: float) -> void:
	for crate in crates:
		if not crate.done and _is_someone_near(crate.at, balance.crate_reach):
			_open_crate(crate)
	for lantern in lanterns:
		if lantern.done:
			continue
		if _is_someone_near(lantern.at, balance.lantern_reach):
			lantern.progress = minf(1, lantern.progress + delta / balance.lantern_sec)
		if lantern.progress >= 1:
			lantern.done = true
			_last_lantern = lantern.index
			for hero in standing():
				_give_puff(hero, hero.data.puff * balance.lantern_puff)
			lantern_lit.emit(lantern)
	if not is_hideout_open() or is_busy():
		return
	if not map.has_hideout() or _is_someone_near(door(), balance.lantern_reach):
		is_over = true
		# A Foray ends wherever she is, so she can't walk to the crates that are left.
		if map.is_foray():
			for crate in crates:
				if not crate.done:
					_open_crate(crate)
		ended.emit()


func _open_crate(crate: Stop) -> void:
	crate.done = true
	crate_opened.emit(crate)


func _is_someone_near(at: Vector2, reach: float) -> bool:
	return standing().any(func(hero: Member) -> bool: return hero.walker.position.distance_to(at) <= reach)


## Everyone rested at the last lantern. Dinosaurs who are left go home with all their blight.
func _start_again() -> void:
	times_started_again += 1
	focus = null
	aiming = null
	for hero in heroes:
		hero.is_dizzy = false
		hero.puff = hero.data.puff
		hero.skill_left = 0
		hero.cast_left = 0
	_gather_at(_restart_point())
	for beast in beasts:
		beast.mood = Mood.REST
		beast.blight = beast.kind.expedition_blight
		beast.target = null
		beast.wants_builders = false
		beast.walker.stop()
		beast.walker.position = beast.home
	started_again.emit()


func _restart_point() -> Vector2:
	return map.start() if _last_lantern < 0 else lanterns[_last_lantern].at


func _gather_at(point: Vector2) -> void:
	for i in heroes.size():
		var walker := heroes[i].walker
		walker.stop()
		walker.position = point
		for turn in 8:
			# Beside the lantern, not in it.
			var at := point + Vector2(0, 1.1 + 0.2 * (turn / 4)).rotated((turn + i * 3) * TAU / 8)
			if walker.is_open(at):
				walker.position = at
				break


func _make_hero(data: HeroData) -> Member:
	var hero := Member.new()
	hero.data = data
	hero.puff = data.puff
	_put_on_grid(hero.walker)
	return hero


## From now on this is who comes along. Those who are here already stay as they are, and the others arrive beside the first.
func bring(team: Array[HeroData]) -> void:
	var were := heroes
	heroes = []
	for data in team:
		var here := were.filter(func(hero: Member) -> bool: return hero.data == data)
		if here:
			heroes.append(here[0])
			continue
		var hero := _make_hero(data)
		var first := were[0].walker.position
		hero.walker.position = first
		for turn in 8:
			var at := first + Vector2.from_angle(turn * TAU / 8)
			if hero.walker.is_open(at) and were[0].walker.can_reach(at):
				hero.walker.position = at
				break
		heroes.append(hero)
	for beast in beasts:
		if beast.target not in heroes:
			beast.target = null


func _make_stop(at: Vector2, index: int) -> Stop:
	var stop := Stop.new()
	stop.at = at
	stop.index = index
	return stop


func _add_beast(kind: EnemyData, at: Vector2) -> void:
	var beast := Beast.new()
	beast.kind = kind
	beast.index = _beast_count
	_beast_count += 1
	beast.home = at
	beast.blight = kind.expedition_blight
	_put_on_grid(beast.walker)
	beast.walker.position = at
	# It belongs to the nearest lantern or portal, or to the hideout after the last one.
	var least := at.distance_to(map.hideout()) if map.has_hideout() else INF
	beast.group = lanterns.size()
	for lantern in lanterns:
		if lantern.at.distance_to(at) < least:
			least = lantern.at.distance_to(at)
			beast.group = lantern.index
	for pylon in pylons:
		if pylon.at.distance_to(at) < least:
			least = pylon.at.distance_to(at)
			beast.group = lanterns.size() + 1 + pylon.index
	beasts.append(beast)


func _put_on_grid(walker: Walker) -> void:
	walker._grid = _grid
	walker._look_ahead = LOOK_AHEAD


# Saving


func to_save() -> Dictionary:
	var left := beasts.map(func(beast: Beast) -> int: return beast.index)
	return {
		"map": map.id,
		"lanterns": _done(lanterns),
		"last": _last_lantern,
		"crates": _done(crates),
		"beaten": range(_beast_count).filter(func(index: int) -> bool: return index not in left),
	}


## Goes on from the last lantern. Reads whatever makes sense and leaves out the rest.
func load_from(saved: Dictionary) -> void:
	_mark(lanterns, saved.get("lanterns"))
	_mark(crates, saved.get("crates"))
	var last := int(saved["last"]) if saved.get("last") is float else -1
	_last_lantern = last if last >= 0 and last < lanterns.size() and lanterns[last].done else -1
	if saved.get("beaten") is Array:
		var gone: Array = saved["beaten"]
		beasts = beasts.filter(func(beast: Beast) -> bool: return float(beast.index) not in gone)
	_gather_at(_restart_point())


func _done(stops: Array[Stop]) -> Array:
	return stops.filter(func(stop: Stop) -> bool: return stop.done).map(func(stop: Stop) -> int: return stop.index)


func _mark(stops: Array[Stop], saved: Variant) -> void:
	if saved is not Array:
		return
	for stop in stops:
		if float(stop.index) in saved:
			stop.done = true
			stop.progress = 1
