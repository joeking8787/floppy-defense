extends Node
## Plays whole battles with pretend players, to see how hard each map is, with two heroes and with three. Every glow is
## Common, because no map may depend on luck. Run it after changing a number. It fails when a result leaves its target,
## and so do the checks on GitHub, which run "good". The battles are shared out over the computer's cores.
##   godot --headless --path project res://tests/balance.tscn -- good
## Add 1, 2 or 3 to play with only that many heroes. Floppy alone is only for battles from older saves, so she has no target.

const BATTLES := 20
const STEP := 0.05
## A player who still hasn't won by now has given up.
const MOST_TRIES := 12
const SQUADS: Array[int] = [2, 3]
## The kinds of Lumari they build, and whether the whole Academy is mended.
const PLANS: Array[Array] = [[[&"twinkle"], false], [[&"twinkle", &"mariposa", &"grizzla"], false], [[&"twinkle", &"mariposa"], true]]
## They send someone who holds nobody this far down the path from the first dinosaur, in tiles.
const HELPER_BEHIND := 2.5
## They aim a spell when it catches this many, or a Dragon.
const WORTH_A_SPELL := 2
## Seconds between looks at the grove, how far off a tap can land in tiles, and how many towers they build at most.
## "still" never moves Floppy, grows nothing and stops building after three.
const PLAYERS: Dictionary[String, Vector3] = {"good": Vector3(1.0, 0.2, 9), "clumsy": Vector3(4.0, 0.8, 4), "still": Vector3(1.0, 0, 3)}
## What every map should be like, with any Lumari: the lowest and highest share of battles won and of
## those won with 3 stars, the most retries, and the fewest and most minutes. If a map is meant to be harder, change these too.
const TARGETS: Dictionary[String, Dictionary] = {
	"good": {"won": Vector2(100, 100), "three_stars": Vector2(60, 90), "retries": 0.5, "minutes": Vector2(4.5, 8)},
	"clumsy": {"won": Vector2(100, 100), "three_stars": Vector2(10, 50), "retries": 1.0, "minutes": Vector2(4.5, 9)},
	# Standing still never wins: she has to play.
	"still": {"won": Vector2(0, 0), "three_stars": Vector2(0, 0), "retries": INF, "minutes": Vector2(0, INF)},
}

var _reports := 0
var _misses := 0


## One battle to play, and how it went.
class Game:
	var battle: Battle
	var random := RandomNumberGenerator.new()
	var tries := 0
	var seconds := 0.0
	var lost_on := {}


func _ready() -> void:
	var balance := Catalog.balance
	balance.glow_luck = Vector4(1, 0, 0, 0)
	balance.most_common_start = 100
	var players: Array[String] = []
	var squads: Array[int] = []
	for asked in OS.get_cmdline_user_args():
		if asked in PLAYERS:
			players.append(asked)
		elif asked in ["1", "2", "3"]:
			squads.append(int(asked))
		else:
			printerr("No player is called %s. There are: %s" % [asked, ", ".join(PLAYERS.keys())])
			get_tree().quit(1)
			return
	for map in Catalog.battle_maps():
		for player: String in players if players else PLAYERS.keys():
			for squad in squads if squads else SQUADS:
				var stars := 0.0
				var retries := 0.0
				for plan: Array in PLANS:
					var kinds: Array[StringName] = []
					kinds.assign(plan[0])
					var result := _report(map, player, kinds, plan[1], squad)
					stars += result.x
					retries += result.y
				stars /= PLANS.size()
				retries /= PLANS.size()
				# How many stars and retries hangs on the towers she has, so all of them count together.
				print("    together: 3 stars %.0f%%, %.2f retries" % [stars, retries])
				if squad > 1:
					_expect("won with 3 stars, %", stars, TARGETS[player]["three_stars"])
					_expect("retries", retries, Vector2(0, TARGETS[player]["retries"]))
	print("%d results, %d outside their target" % [_reports, _misses])
	get_tree().quit(1 if _misses or _reports == 0 else 0)


## Returns the share won with 3 stars, and the retries for each battle.
func _report(map: BattleMapData, player: String, kinds: Array[StringName], with_academy: bool, squad: int) -> Vector2:
	var games: Array[Game] = []
	for i in BATTLES:
		var game := Game.new()
		game.random.seed = i
		game.battle = Battle.new(Catalog.balance, map, [] as Array[StringName])
		if with_academy:
			var all := Catalog.buildings()
			game.battle.add_head_start(
				all.reduce(func(sum: int, one: BuildingData) -> int: return sum + one.battle_stardust, 0),
				all.reduce(func(sum: int, one: BuildingData) -> int: return sum + one.battle_lights, 0)
			)
		game.battle.bring(Catalog.heroes().slice(0, squad))
		game.battle.random.seed = i
		game.battle.pebble_random.seed = i
		games.append(game)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(i: int) -> void: _play_until_won(games[i], player, kinds), BATTLES, -1, true))
	var stars := [0, 0, 0, 0]
	var won := 0
	var tries := 0
	var lights := 0
	var seconds := 0.0
	var lost_on := {}
	for game in games:
		tries += game.tries
		seconds += game.seconds
		for wave: int in game.lost_on:
			lost_on[wave] = lost_on.get(wave, 0) + game.lost_on[wave]
		if game.battle.has_won:
			won += 1
			stars[game.battle.stars()] += 1
			lights += game.battle.lights
	print("%s, %s, %d heroes, %d kinds%s: won %d%%. 3 stars %d%%, 2 stars %d%%, 1 star %d%%. %.1f lights left, %.1f retries, %.1f minutes. Lost on waves %s" % [
		map.display_name, player, squad, kinds.size(), " and the whole Academy" if with_academy else "", 100 * won / BATTLES, 100 * stars[3] / BATTLES, 100 * stars[2] / BATTLES, 100 * stars[1] / BATTLES,
		float(lights) / maxi(1, won), float(tries) / BATTLES, seconds / 60 / BATTLES, lost_on
	])
	_reports += 1
	var result := Vector2(100.0 * stars[3], tries) / BATTLES
	if squad == 1:
		return result
	var target := TARGETS[player]
	_expect("battles won, %", 100.0 * won / BATTLES, target["won"])
	_expect("minutes", seconds / 60 / BATTLES, target["minutes"])
	return result


func _play_until_won(game: Game, player: String, kinds: Array[StringName]) -> void:
	for retry in MOST_TRIES:
		game.seconds += _play(game, PLAYERS[player], player == "still", kinds)
		if game.battle.has_won:
			return
		game.lost_on[game.battle.wave] = game.lost_on.get(game.battle.wave, 0) + 1
		game.tries += 1
		game.battle.retry()


func _expect(what: String, result: float, target: Vector2) -> void:
	if result < target.x or result > target.y:
		_misses += 1
		printerr("    OUTSIDE ITS TARGET  %s: %.1f, wanted %s to %s" % [what, result, target.x, target.y])


func _play(game: Game, player: Vector3, is_still: bool, kinds: Array[StringName]) -> float:
	var battle := game.battle
	var next_look := 0.0
	var time := 0.0
	while not battle.is_over:
		time += STEP
		next_look -= STEP
		if next_look <= 0:
			next_look = player.x * game.random.randf_range(0.7, 1.3)
			_shop(battle, int(player.z), not is_still, kinds)
			# Everyone takes a breath between waves.
			if battle.can_call() and battle.is_calm():
				battle.call_wave()
			if not is_still:
				battle.hero.go_to(_wanted(battle) + _slip(game, player))
				for friend in battle.heroes.slice(1):
					friend.go_to((_wanted_second(battle, friend) if friend.grip.room else _wanted_behind(battle, friend)) + _slip(game, player))
					_cast(battle, friend, _slip(game, player))
		battle.step(STEP)
	return time


## How far off a tap lands.
func _slip(game: Game, player: Vector3) -> Vector2:
	return Vector2.from_angle(game.random.randf() * TAU) * game.random.randf() * player.y


## In the way of whoever is closest to the Ward Pylon, unless she is holding someone already.
func _wanted(battle: Battle) -> Vector2:
	var walking := battle.in_reach(Vector2.ZERO, INF, false)
	if battle.hero.grip.held:
		return battle.hero.position
	if walking:
		return battle.curve.sample_baked(walking[0].along + walking[0].speed)
	return battle.drops[0].position if battle.drops else battle.hero.position


## In the way of the first one nobody holds, behind the one Floppy goes for.
func _wanted_second(battle: Battle, friend: Hero) -> Vector2:
	if friend.grip.held:
		return friend.position
	var free := battle.in_reach(Vector2.ZERO, INF, false).filter(func(one: Battle.Dinosaur) -> bool: return not one.is_held)
	if free.is_empty():
		return friend.position
	var next: Battle.Dinosaur = free[0 if battle.hero.grip.held else mini(1, free.size() - 1)]
	return battle.curve.sample_baked(next.along + next.speed)


## Where their magic reaches whoever is closest to the Ward Pylon, but nobody walks past them yet.
func _wanted_behind(battle: Battle, friend: Hero) -> Vector2:
	var walking := battle.in_reach(Vector2.ZERO, INF)
	return battle.curve.sample_baked(walking[0].along + HELPER_BEHIND) if walking else friend.position


## Aims where most dinosaurs are, or at a dizzy friend.
func _cast(battle: Battle, one: Hero, slip: Vector2) -> void:
	if not battle.can_use(one):
		return
	var best := 0
	var at := Vector2.INF
	for middle in battle.in_reach(one.position, one.data.skill_reach):
		var caught := battle.in_reach(middle.position, one.data.skill_spread).size() + (WORTH_A_SPELL if middle.kind.is_boss else 0)
		if caught > best:
			best = caught
			at = middle.position
	if best < WORTH_A_SPELL:
		at = Vector2.INF
	if one.data.skill_mend > 0:
		for friend in battle.heroes:
			if friend.is_dizzy() and friend.position.distance_to(one.position) <= one.data.skill_reach:
				at = friend.position
	if at.is_finite():
		battle.press_skill(one)
		battle.aim_at(at + slip)


func _shop(battle: Battle, most_towers: int, grows: bool, kinds: Array[StringName]) -> void:
	for stone in battle.stones.size():
		if battle.towers.size() < most_towers and not battle.tower_at(stone):
			battle.build(Catalog.familiar(kinds[stone % kinds.size()]), stone)
	if grows and battle.towers.size() == mini(most_towers, battle.stones.size()):
		for tower in battle.towers:
			battle.grow(tower)
