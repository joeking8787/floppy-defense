extends Node
## Pretend players on every Expedition and Foray, to see how hard each one is. It fails when a result leaves its target, and so
## do the checks on GitHub. Under a minute for each setting; name one to play only that:
##   godot --headless --path project res://tests/expedition_balance.tscn -- gentle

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
## For a Foray: the lowest and highest share who shut every portal, then the fewest and most minutes in the middle.
const FORAY_TARGETS: Dictionary[String, Dictionary] = {
	"gentle": {
		"careful": [Vector2(90, 100), Vector2(1, 4)],
		"one group": [Vector2(90, 100), Vector2(1, 4)],
		"slow": [Vector2(90, 100), Vector2(1, 4)],
		"no skills": [Vector2(90, 100), Vector2(1, 4)],
	},
	"brave": {
		"careful": [Vector2(70, 100), Vector2(1, 4)],
		"one group": [Vector2(70, 100), Vector2(1, 4)],
		"slow": [Vector2(75, 100), Vector2(1, 4)],
		# Without any skills nobody wins on Brave.
		"no skills": [Vector2(0, 100), Vector2(0, 4)],
	},
}
const FORAYS: Array[String] = ["res://data/forays/clearing.tres"]

var _reports := 0
var _misses := 0


func _ready() -> void:
	var asked := OS.get_cmdline_user_args()
	for setting in asked:
		if setting not in TARGETS:
			printerr("No setting is called %s. There are: %s" % [setting, ", ".join(TARGETS.keys())])
			get_tree().quit(1)
			return
	for map in Catalog.expeditions():
		for setting: String in asked if asked else PackedStringArray(TARGETS.keys()):
			for player: String in TARGETS[setting]:
				_report(map, setting, player)
	for path in FORAYS:
		for setting: String in asked if asked else PackedStringArray(FORAY_TARGETS.keys()):
			for player: String in FORAY_TARGETS[setting]:
				_report_foray(load(path), setting, player)
	print("%d results, %d outside their target" % [_reports, _misses])
	get_tree().quit(1 if _misses or _reports == 0 else 0)


func _report(map: ExpeditionData, setting: String, player: String) -> void:
	var times: Array[float] = []
	var finished := 0
	var clean := 0
	for number in GAMES:
		var expedition := _play_one(map, setting, player, number)
		finished += int(expedition.is_over)
		clean += int(expedition.is_over and expedition.times_started_again == 0)
		times.append(expedition.seconds)
	times.sort()
	print("%s, %-6s, %-9s: finished %3d%%, without starting again %3d%%, %d:%02d in the middle" % [
		map.display_name, setting, player, finished * 100 / GAMES, clean * 100 / GAMES,
		int(times[GAMES / 2]) / 60, int(times[GAMES / 2]) % 60,
	])
	var target: Array = TARGETS[setting][player]
	_reports += 1
	_expect("finished, %", 100.0 * finished / GAMES, Vector2(100, 100))
	_expect("without starting again, %", 100.0 * clean / GAMES, target[0])
	_expect("minutes", times[GAMES / 2] / 60, target[1])


func _report_foray(map: ExpeditionData, setting: String, player: String) -> void:
	var times: Array[float] = []
	var won := 0
	for number in GAMES:
		var foray := _play_one(map, setting, player, number)
		won += int(foray.is_over and not foray.has_retreated)
		times.append(foray.seconds)
	times.sort()
	var middle := times[GAMES / 2]
	print("%s, %-6s, %-9s: shut every portal %3d%%, %d:%02d in the middle" % [
		map.display_name, setting, player, won * 100 / GAMES, int(middle) / 60, int(middle) % 60,
	])
	var target: Array = FORAY_TARGETS[setting][player]
	_reports += 1
	_expect("shut every portal, %", 100.0 * won / GAMES, target[0])
	_expect("minutes", middle / 60, target[1])


func _play_one(map: ExpeditionData, setting: String, player: String, number: int) -> Expedition:
	var expedition := Expedition.new(Catalog.balance, map, Catalog.heroes())
	expedition.random.seed = number
	expedition.is_gentle = setting == "gentle"
	expedition.helps_themselves = player != "no skills"
	var random := RandomNumberGenerator.new()
	random.seed = number
	_play(expedition, player, random)
	return expedition


func _expect(what: String, result: float, target: Vector2) -> void:
	if result < target.x or result > target.y:
		_misses += 1
		printerr("    OUTSIDE ITS TARGET  %s: %.1f, wanted %s to %s" % [what, result, target.x, target.y])


## Walks from goal to goal, stops for dinosaurs, and may step out of a circle or use Floppy's skill.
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
				expedition.use(floppy)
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
