extends Node
## Plays whole battles with pretend players, to see how hard each map is. Every glow is Common, because no map may
## depend on luck. Each battle is also played with Sydney, who may help but not make it too easy. Run it after changing a number. It fails when a result leaves its target, and so do the checks on
## GitHub, which run "good". About 15 seconds for each player:
##   godot --headless --path project res://tests/balance.tscn -- good

const BATTLES := 20
const STEP := 0.05
## A player who still hasn't won by now has given up.
const MOST_TRIES := 12
## With Sydney the share of battles good players win with 3 stars may be this many times what it is without her.
const MOST_HELP := 1.25
## They send Sydney this far down the path from the first dinosaur, in tiles.
const HELPER_BEHIND := 2.5
## Seconds between looks at the grove, how far off a tap can land in tiles, and how many towers they build at most.
## "still" never moves Floppy, grows nothing and stops building after three.
const PLAYERS: Dictionary[String, Vector3] = {"good": Vector3(1.0, 0.2, 9), "clumsy": Vector3(4.0, 0.8, 4), "still": Vector3(1.0, 0, 3)}
## What every map should be like, with any Lumari: the lowest and highest share of battles won, the smallest share won
## with 3 stars, the most retries, and the fewest and most minutes. If a map is meant to be harder, change these too.
const TARGETS: Dictionary[String, Dictionary] = {
	"good": {"won": Vector2(100, 100), "three_stars": 80, "retries": 0.5, "minutes": Vector2(4.5, 8)},
	"clumsy": {"won": Vector2(100, 100), "three_stars": 0, "retries": 1.0, "minutes": Vector2(4.5, 9)},
	# Standing still never wins: she has to play.
	"still": {"won": Vector2(0, 0), "three_stars": 0, "retries": INF, "minutes": Vector2(0, INF)},
}

var _random := RandomNumberGenerator.new()
var _reports := 0
var _misses := 0


func _ready() -> void:
	var balance := Catalog.balance
	balance.glow_luck = Vector4(1, 0, 0, 0)
	balance.most_common_start = 100
	var asked := OS.get_cmdline_user_args()
	for player in asked:
		if player not in PLAYERS:
			printerr("No player is called %s. There are: %s" % [player, ", ".join(PLAYERS.keys())])
			get_tree().quit(1)
			return
	for map in Catalog.battle_maps():
		for player: String in asked if asked else PackedStringArray(PLAYERS.keys()):
			for plan: Array in [[[&"twinkle"], false], [[&"twinkle", &"mariposa", &"grizzla"], false], [[&"twinkle", &"mariposa"], true]]:
				var kinds: Array[StringName] = []
				kinds.assign(plan[0])
				var alone := _report(map, player, kinds, plan[1])
				var helped := _report(map, player, kinds, plan[1], true)
				if player == "good":
					_expect("won with 3 stars with Sydney, %", helped, Vector2(0, alone * MOST_HELP))
	print("%d results, %d outside their target" % [_reports, _misses])
	get_tree().quit(1 if _misses or _reports == 0 else 0)


## Returns the share of battles won with 3 stars.
func _report(map: BattleMapData, player: String, kinds: Array[StringName], with_academy: bool, with_sydney := false) -> float:
	var stars := [0, 0, 0, 0]
	var won := 0
	var tries := 0
	var lights := 0
	var seconds := 0.0
	var lost_on := {}
	for i in BATTLES:
		_random.seed = i
		var battle := Battle.new(Catalog.balance, map, [] as Array[StringName])
		if with_academy:
			var all := Catalog.buildings()
			battle.add_head_start(
				all.reduce(func(sum: int, one: BuildingData) -> int: return sum + one.battle_stardust, 0),
				all.reduce(func(sum: int, one: BuildingData) -> int: return sum + one.battle_lights, 0)
			)
		if with_sydney:
			for who in Catalog.heroes():
				if who.id == Catalog.balance.helper:
					battle.bring(who)
		battle.random.seed = i
		battle.pebble_random.seed = i
		for retry in MOST_TRIES:
			seconds += _play(battle, PLAYERS[player], player == "still", kinds)
			if battle.has_won:
				break
			lost_on[battle.wave] = lost_on.get(battle.wave, 0) + 1
			tries += 1
			battle.retry()
		if battle.has_won:
			won += 1
			stars[battle.stars()] += 1
			lights += battle.lights
	print("%s, %s, %d kinds%s%s: won %d%%. 3 stars %d%%, 2 stars %d%%, 1 star %d%%. %.1f lights left, %.1f retries, %.1f minutes. Lost on waves %s" % [
		map.display_name, player, kinds.size(), " and the whole Academy" if with_academy else "", " with Sydney" if with_sydney else "", 100 * won / BATTLES, 100 * stars[3] / BATTLES, 100 * stars[2] / BATTLES, 100 * stars[1] / BATTLES,
		float(lights) / maxi(1, won), float(tries) / BATTLES, seconds / 60 / BATTLES, lost_on
	])
	var target := TARGETS[player]
	_reports += 1
	_expect("battles won, %", 100.0 * won / BATTLES, target["won"])
	_expect("won with 3 stars, %", 100.0 * stars[3] / BATTLES, Vector2(target["three_stars"], 100))
	_expect("retries", float(tries) / BATTLES, Vector2(0, target["retries"]))
	_expect("minutes", seconds / 60 / BATTLES, target["minutes"])
	return 100.0 * stars[3] / BATTLES


func _expect(what: String, result: float, target: Vector2) -> void:
	if result < target.x or result > target.y:
		_misses += 1
		printerr("    OUTSIDE ITS TARGET  %s: %.1f, wanted %s to %s" % [what, result, target.x, target.y])


func _play(battle: Battle, player: Vector3, is_still: bool, kinds: Array[StringName]) -> float:
	var next_look := 0.0
	var time := 0.0
	while not battle.is_over:
		time += STEP
		next_look -= STEP
		if next_look <= 0:
			next_look = player.x * _random.randf_range(0.7, 1.3)
			_shop(battle, int(player.z), not is_still, kinds)
			# Everyone takes a breath between waves.
			if battle.can_call() and battle.is_calm():
				battle.call_wave()
			if not is_still:
				battle.hero.go_to(_wanted(battle) + Vector2.from_angle(_random.randf() * TAU) * _random.randf() * player.y)
				if battle.helper:
					battle.helper.go_to(_helper_wanted(battle) + Vector2.from_angle(_random.randf() * TAU) * _random.randf() * player.y)
					battle.prism_flash()
		battle.step(STEP)
	return time


## In the way of whoever is closest to the Ward Pylon, unless she is holding someone already.
func _wanted(battle: Battle) -> Vector2:
	var walking := battle.in_reach(Vector2.ZERO, INF, false)
	if battle.hero.grip.held:
		return battle.hero.position
	if walking:
		return battle.curve.sample_baked(walking[0].along + walking[0].speed)
	return battle.drops[0].position if battle.drops else battle.hero.position


## Where her magic reaches whoever is closest to the Ward Pylon, but they don't walk past her yet.
func _helper_wanted(battle: Battle) -> Vector2:
	var walking := battle.in_reach(Vector2.ZERO, INF)
	return battle.curve.sample_baked(walking[0].along + HELPER_BEHIND) if walking else battle.helper.position


func _shop(battle: Battle, most_towers: int, grows: bool, kinds: Array[StringName]) -> void:
	for stone in battle.stones.size():
		if battle.towers.size() < most_towers and not battle.tower_at(stone):
			battle.build(Catalog.familiar(kinds[stone % kinds.size()]), stone)
	if grows and battle.towers.size() == mini(most_towers, battle.stones.size()):
		for tower in battle.towers:
			battle.grow(tower)
