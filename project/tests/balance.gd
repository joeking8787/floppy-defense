extends Node
## Plays whole battles with pretend players, to see how hard each map is. Every glow is Common, because no map may
## depend on luck. Run it after changing a number. It takes well under a minute:
##   godot --headless --path project res://tests/balance.tscn -- good

const BATTLES := 20
const STEP := 0.05
## A player who still hasn't won by now has given up.
const MOST_TRIES := 12
## Seconds between looks at the grove, how far off a tap can land in tiles, and how many towers they build at most.
## "still" never moves Floppy, grows nothing and stops building after three.
const PLAYERS: Dictionary[String, Vector3] = {"good": Vector3(1.0, 0.2, 9), "clumsy": Vector3(4.0, 0.8, 4), "still": Vector3(1.0, 0, 3)}

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	var balance := Catalog.balance
	balance.glow_luck = Vector4(1, 0, 0, 0)
	balance.most_common_start = 100
	var asked := OS.get_cmdline_user_args()
	for map in Catalog.battle_maps():
		for player: String in asked if asked else PackedStringArray(PLAYERS.keys()):
			_report(map, player, [&"twinkle"])
			_report(map, player, [&"twinkle", &"mariposa", &"grizzla"])
			_report(map, player, [&"twinkle", &"mariposa"], true)
	get_tree().quit()


func _report(map: BattleMapData, player: String, kinds: Array[StringName], with_academy := false) -> void:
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
	print("%s, %s, %d kinds%s: won %d%%. 3 stars %d%%, 2 stars %d%%, 1 star %d%%. %.1f lights left, %.1f retries, %.1f minutes. Lost on waves %s" % [
		map.display_name, player, kinds.size(), " and the whole Academy" if with_academy else "", 100 * won / BATTLES, 100 * stars[3] / BATTLES, 100 * stars[2] / BATTLES, 100 * stars[1] / BATTLES,
		float(lights) / maxi(1, won), float(tries) / BATTLES, seconds / 60 / BATTLES, lost_on
	])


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
		battle.step(STEP)
	return time


## In the way of whoever is closest to the Lantern, unless she is holding someone already.
func _wanted(battle: Battle) -> Vector2:
	var walking := battle.in_reach(Vector2.ZERO, INF, false)
	if battle.hero.grip.held:
		return battle.hero.position
	if walking:
		return battle.curve.sample_baked(walking[0].along + walking[0].speed)
	return battle.drops[0].position if battle.drops else battle.hero.position


func _shop(battle: Battle, most_towers: int, grows: bool, kinds: Array[StringName]) -> void:
	for stone in battle.stones.size():
		if battle.towers.size() < most_towers and not battle.tower_at(stone):
			battle.build(Catalog.familiar(kinds[stone % kinds.size()]), stone)
	if grows and battle.towers.size() == mini(most_towers, battle.stones.size()):
		for tower in battle.towers:
			battle.grow(tower)
