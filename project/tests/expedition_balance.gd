extends Node
## Pretend players on every Expedition and every tier of Forays, without Sydney and with her, to see how hard each one is.
## It fails when a result leaves its target, or when she makes a trip too short, and so do the checks on GitHub. A minute
## or two for each setting. Name a setting, a map, or a tier to play only that:
##   godot --headless --path project res://tests/expedition_balance.tscn -- gentle
##   godot --headless --path project res://tests/expedition_balance.tscn -- brave foray_3

const GAMES := 60
const STEP := 1 / 30.0
## Longest a pretend player keeps at it.
const MOST_SEC := 900.0
## What every map should be like. Everyone finishes every time. These are the lowest and highest share who never start
## again, then the fewest and most minutes in the middle. If a map is meant to be harder, change these too.
const TARGETS: Dictionary[String, Dictionary] = {
	"gentle": {
		"careful": [Vector2(90, 100), Vector2(1, 3)],
		"one group": [Vector2(90, 100), Vector2(1.5, 3)],
		"slow": [Vector2(90, 100), Vector2(1, 3)],
		"no skills": [Vector2(0, 100), Vector2(1, 3)],
	},
	# Brave has to be felt: a slow player starts again now and then.
	"brave": {
		"careful": [Vector2(60, 100), Vector2(1, 3)],
		"one group": [Vector2(65, 100), Vector2(1, 3)],
		"slow": [Vector2(35, 85), Vector2(1, 3)],
		"no skills": [Vector2(0, 100), Vector2(1, 3.5)],
	},
}
## For a Foray: the lowest and highest share who shut every portal, then the fewest minutes in the middle.
const FORAY_TARGETS: Dictionary[String, Dictionary] = {
	"gentle": {
		"careful": [Vector2(90, 100), 1],
		"one group": [Vector2(90, 100), 1],
		"slow": [Vector2(90, 100), 1],
		"no skills": [Vector2(90, 100), 1],
	},
	"brave": {
		"careful": [Vector2(70, 100), 1],
		"one group": [Vector2(70, 100), 1],
		"slow": [Vector2(75, 100), 1],
		# Without any skills nobody wins on Brave.
		"no skills": [Vector2(0, 100), 0],
	},
}
## The most minutes in the middle, from Tier I on.
const FORAY_MINUTES: Array[float] = [4, 4, 5]

## With Sydney the middle time is at least this share of what it is without her.
const LEAST_WITH_HER := 0.75

var _reports := 0
var _misses := 0


func _ready() -> void:
	var settings: Array[String] = TARGETS.keys()
	var places: Array[String] = []
	for map in Catalog.expeditions():
		places.append(String(map.id))
	for tier in range(1, Catalog.forays.tiers.size() + 1):
		places.append("foray_%d" % tier)
	var asked := OS.get_cmdline_user_args()
	for one in asked:
		if one not in settings and one not in places:
			printerr("Nothing is called %s. There are: %s" % [one, ", ".join(settings + places)])
			get_tree().quit(1)
			return
	var is_asked := func(one: String) -> bool: return one in asked
	if settings.any(is_asked):
		settings = settings.filter(is_asked)
	if places.any(is_asked):
		places = places.filter(is_asked)
	for place in places:
		for setting in settings:
			for player: String in TARGETS[setting]:
				var middles: Array[float] = []
				for with_her: bool in [false, true]:
					if place.begins_with("foray_"):
						middles.append(_report_foray(int(place.trim_prefix("foray_")), setting, player, with_her))
					else:
						middles.append(_report(Catalog.expedition(place), setting, player, with_her))
				# Losing early is short too, so only where the two can be compared.
				if player != "no skills":
					_expect("share of the time with Sydney", middles[1] / middles[0], Vector2(LEAST_WITH_HER, 10))
	print("%d results, %d outside their target" % [_reports, _misses])
	get_tree().quit(1 if _misses or _reports == 0 else 0)


func _report(map: ExpeditionData, setting: String, player: String, with_her: bool) -> float:
	var times: Array[float] = []
	var finished := 0
	var clean := 0
	for number in GAMES:
		var expedition := _play_one(map, setting, player, number, with_her)
		finished += int(expedition.is_over)
		clean += int(expedition.is_over and expedition.times_started_again == 0)
		times.append(expedition.seconds)
	times.sort()
	print("%s, %-6s, %-9s, %s: finished %3d%%, without starting again %3d%%, %d:%02d in the middle" % [
		map.display_name, setting, player, "three" if with_her else "two  ", finished * 100 / GAMES, clean * 100 / GAMES,
		int(times[GAMES / 2]) / 60, int(times[GAMES / 2]) % 60,
	])
	var target: Array = TARGETS[setting][player]
	_reports += 1
	_expect("finished, %", 100.0 * finished / GAMES, Vector2(100, 100))
	_expect("without starting again, %", 100.0 * clean / GAMES, target[0])
	# Three heroes are allowed to be quicker.
	var minutes: Vector2 = target[1]
	_expect("minutes", times[GAMES / 2] / 60, Vector2(minutes.x * (LEAST_WITH_HER if with_her else 1.0), minutes.y))
	return times[GAMES / 2]


## Another clearing in every game.
func _report_foray(tier: int, setting: String, player: String, with_her: bool) -> float:
	var times: Array[float] = []
	var won := 0
	for number in GAMES:
		var foray := _play_one(ForayGenerator.make(tier, number), setting, player, number, with_her)
		won += int(foray.is_over and not foray.has_retreated)
		times.append(foray.seconds)
	times.sort()
	var middle := times[GAMES / 2]
	print("%s, %-6s, %-9s, %s: shut every portal %3d%%, %d:%02d in the middle" % [
		Catalog.forays.tier(tier).display_name, setting, player, "three" if with_her else "two  ", won * 100 / GAMES, int(middle) / 60, int(middle) % 60,
	])
	var target: Array = FORAY_TARGETS[setting][player]
	_reports += 1
	_expect("shut every portal, %", 100.0 * won / GAMES, target[0])
	_expect("minutes", middle / 60, Vector2(target[1], FORAY_MINUTES[tier - 1]))
	return middle


func _play_one(map: ExpeditionData, setting: String, player: String, number: int, with_her: bool) -> Expedition:
	var expedition := Expedition.new(Catalog.balance, map, Catalog.heroes().filter(func(hero: HeroData) -> bool: return with_her or hero.opens_with.is_empty()))
	expedition.random.seed = number
	expedition.is_gentle = setting == "gentle"
	expedition.helps_themselves = player != "no skills"
	var random := RandomNumberGenerator.new()
	random.seed = number
	_play(expedition, player, random)
	return expedition


## On a friend who is dizzy or tired, or else on the nearest dinosaur. False when there is nothing to cast at.
func _aim(expedition: Expedition, hero: Expedition.Member) -> bool:
	for friend in expedition.heroes:
		if friend.share() < 0.5 and expedition.use_at(hero, friend.walker.position):
			return true
	var beast := expedition.nearest(hero.walker.position, hero.data.skill_reach)
	return beast != null and expedition.use_at(hero, beast.walker.position)


func _expect(what: String, result: float, target: Vector2) -> void:
	if result < target.x or result > target.y:
		_misses += 1
		printerr("    OUTSIDE ITS TARGET  %s: %.1f, wanted %s to %s" % [what, result, target.x, target.y])


## Walks from goal to goal, stops for dinosaurs, and may step out of a circle or tap the skill of someone who doesn't use it alone.
## At a portal they place a pylon, and stay by it while it is built.
func _play(expedition: Expedition, player: String, random: RandomNumberGenerator) -> void:
	var is_slow := player != "careful"
	var pause := 1.0
	var was_busy := false
	var noticed := {}
	while not expedition.is_over and expedition.seconds < MOST_SEC:
		expedition.step(STEP)
		var busy := expedition.is_busy()
		if busy and not was_busy:
			for hero in expedition.heroes:
				hero.walker.stop()
			pause = random.randf_range(1, 2)
		was_busy = busy
		pause -= STEP
		if not busy:
			noticed.clear()
			if pause <= 0 and not expedition.heroes.any(func(hero: Expedition.Member) -> bool: return hero.walker.is_running()):
				var near := expedition.pylons.filter(expedition.can_place)
				if near:
					expedition.place(near[0])
					continue
				expedition.go(expedition.next_goal())
				pause = random.randf_range(2, 5) if is_slow else 1.0
			continue
		if pause <= 0:
			pause = random.randf_range(2, 4) if is_slow else 0.8
			var floppy := expedition.heroes[0]
			if player != "no skills" and expedition.nearest(floppy.walker.position, floppy.data.skill_reach):
				expedition.use_at(floppy, floppy.walker.position)
			elif player != "no skills" and expedition.heroes.size() > 2 and _aim(expedition, expedition.heroes[2]):
				pass
			elif not expedition.nearest(floppy.walker.position, floppy.data.reach) and not floppy.is_dizzy:
				var far := expedition.nearest(floppy.walker.position, 30)
				if far:
					expedition.go(far.walker.position)
		if player in ["slow", "no skills"]:
			continue
		for beast in expedition.beasts:
			if beast.mood != Expedition.Mood.WARN:
				noticed.erase(beast)
			elif beast not in noticed:
				noticed[beast] = expedition.seconds + random.randf_range(0.3, 0.6 if player == "careful" else 1.2)
			elif noticed[beast] > 0 and expedition.seconds > noticed[beast]:
				noticed[beast] = -1.0
				for hero in expedition.standing():
					var is_in := hero.walker.position.distance_to(beast.aim) < beast.kind.circle
					if is_in and (player == "one group" or hero.data.pull >= 1):
						var away := (hero.walker.position - beast.walker.position).normalized()
						expedition.go(hero.walker.position + away * (beast.kind.circle + 0.8), null if player == "one group" else hero)
