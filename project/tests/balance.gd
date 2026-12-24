extends Node
## Plays whole sessions with pretend players, with and without Glow Weather, to see how hard the Dragon is.
## Run it after changing a number. One player takes under a minute, and several can run side by side:
##   godot --headless --path project res://tests/balance.tscn -- good

const SESSIONS := 60
const STEP := 0.05
## A session stops here, however far it got.
const MOST_WAVES := 24
## How each player moves Floppy: seconds between taps, how far off a tap can land in tiles, and the share of
## wishing stars they notice.
const PLAYERS: Dictionary[String, Vector3] = {"good": Vector3(0.7, 0.2, 1), "clumsy": Vector3(2.2, 0.9, 0.5), "still": Vector3(1000, 0, 0)}

var _random := RandomNumberGenerator.new()


## How a session's fights with one Dragon went.
class Fight:
	var tries := 0
	var won := false
	var lights := 0
	var seconds := 0.0


func _ready() -> void:
	var balance: BalanceData = Catalog.balance
	var usual := balance.weather_first_wave
	var asked := OS.get_cmdline_user_args()
	for player: String in asked if asked else PackedStringArray(PLAYERS.keys()):
		for weather: bool in [false, true]:
			balance.weather_first_wave = usual if weather else MOST_WAVES * 100
			_report(player, weather)
	get_tree().quit()


func _report(player: String, weather: bool) -> void:
	var fights: Array[Array] = [[], []]
	var stars := 0
	var caught := 0
	for session in SESSIONS:
		_random.seed = session
		var battle := Battle.new(Catalog.balance, Nook.new(Catalog.balance))
		var nook := battle.nook
		battle.random.seed = session
		nook.random.seed = session
		var first := Lumari.new(Catalog.familiar(Catalog.balance.first_familiar))
		nook.lumari.append(first)
		nook.add_egg(Nook.FIRST_LUCK)
		var dragons: Array[Fight] = [Fight.new(), Fight.new()]
		for i in MOST_WAVES:
			if battle.wave > 10:
				break
			_shop(nook)
			var boss := battle.is_boss_wave()
			var fight := dragons[battle.round_number() - 1]
			_play(battle, PLAYERS[player], fight)
			stars += battle.tally.stars
			caught += battle.tally.stars_caught
			if boss:
				fight.tries += 1
				fight.won = battle.tally.boss_beaten
				fight.lights = battle.lights
		for i in 2:
			fights[i].append(dragons[i])
	print("%s, weather %s: %d of %d stars caught" % [player, "on" if weather else "off", caught, stars])
	for i in 2:
		var won := fights[i].filter(func(fight: Fight) -> bool: return fight.won)
		var on_try := func(tries: int) -> int:
			return roundi(100.0 * won.filter(func(fight: Fight) -> bool: return fight.tries == tries).size() / SESSIONS)
		var lights := 0
		var seconds := 0.0
		for fight: Fight in won:
			lights += fight.lights
			seconds += fight.seconds
		print("  Dragon %d: beaten on try 1 %d%%, try 2 %d%%, ever %d%%, after %.0f s with %.1f lights left" % [
			i + 1, on_try.call(1), on_try.call(2), roundi(100.0 * won.size() / SESSIONS),
			seconds / maxi(1, won.size()), float(lights) / maxi(1, won.size())
		])


func _play(battle: Battle, player: Vector3, fight: Fight) -> void:
	battle.hero.position = Vector2(4, 3)
	battle.start_wave()
	var next_tap := 0.0
	var time := 0.0
	while battle.running:
		time += STEP
		next_tap -= STEP
		if next_tap <= 0 and player.x < 1000:
			next_tap = player.x * _random.randf_range(0.7, 1.3)
			var off := Vector2.from_angle(_random.randf() * TAU) * _random.randf() * player.y
			battle.hero.go_to(_wanted(battle, player.z) + off)
		if battle.can_speak_word() and battle._in_reach(battle.hero.position, Catalog.balance.word_reach).size() >= 2:
			battle.speak_word()
		var boss_before := battle.tally.boss_beaten
		battle.step(STEP)
		if battle.tally.boss_beaten and not boss_before:
			fight.seconds = time


## Stars first, then whoever is close to the Lantern, then Stardust on the ground.
func _wanted(battle: Battle, notices: float) -> Vector2:
	for star in battle.weather.stars:
		# The same star is either noticed or not, however often this is asked.
		if absi(hash([star.position, battle.wave, battle.tally.stars_caught])) % 100 < notices * 100:
			return star.position
	var walking := battle._in_reach(Vector2.ZERO, 0)
	if walking and (walking[0].along > 9 or walking[0].kind.is_boss):
		# Beside it, so she isn't bumped.
		return walking[0].position() + Vector2(0, 1.2)
	if battle.drops:
		return battle.drops[0].position
	return walking[0].position() + Vector2(0, 1.2) if walking else battle.hero.position


## Hatches everything, puts the strongest on the stones and buys what Sydney would suggest.
func _shop(nook: Nook) -> void:
	for skill in Catalog.skills():
		if skill.id not in nook.skills:
			nook.learn(skill)
	for kind in Catalog.familiars():
		if kind.id not in nook.kinds:
			nook.open_kind(kind)
	while nook.eggs:
		nook.hatch()
	if nook.lumari.size() > nook.open_stones:
		nook.open_stone()
	for one in nook.lumari:
		nook.rest(one)
	var best := nook.lumari.duplicate()
	best.sort_custom(func(a: Lumari, b: Lumari) -> bool: return a.strength() > b.strength())
	for i in mini(nook.open_stones, best.size()):
		nook.place(best[i], i)
	var grew := true
	while grew:
		grew = false
		for one in nook.guards():
			var spares := nook.spares(one)
			spares.sort_custom(func(a: Lumari, b: Lumari) -> bool: return a.strength() < b.strength())
			grew = (spares and nook.join(one, spares[0])) or nook.level_up(one) or grew
