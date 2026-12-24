extends Node
## Pretend players on every Expedition, to see how hard each one is.
##   godot --headless --path project res://tests/expedition_balance.tscn

const GAMES := 60
const STEP := 1 / 30.0
## Longest a pretend player keeps at it.
const MOST_SEC := 900.0


func _ready() -> void:
	for map in Catalog.expeditions():
		for gentle: bool in [true, false]:
			for player: String in ["careful", "one group", "slow", "no skills"]:
				_report(map, gentle, player)
	get_tree().quit()


func _report(map: ExpeditionData, gentle: bool, player: String) -> void:
	var times: Array[float] = []
	var finished := 0
	var clean := 0
	for number in GAMES:
		var expedition := Expedition.new(Catalog.balance, map, Catalog.heroes())
		expedition.random.seed = number
		expedition.is_gentle = gentle
		expedition.helps_themselves = player != "no skills"
		var random := RandomNumberGenerator.new()
		random.seed = number
		_play(expedition, player, random)
		finished += int(expedition.is_over)
		clean += int(expedition.is_over and expedition.times_started_again == 0)
		times.append(expedition.seconds)
	times.sort()
	print("%s, %-6s, %-9s: finished %3d%%, without starting again %3d%%, %d:%02d in the middle" % [
		map.display_name, "gentle" if gentle else "brave", player, finished * 100 / GAMES, clean * 100 / GAMES,
		int(times[GAMES / 2]) / 60, int(times[GAMES / 2]) % 60,
	])


## Walks from goal to goal, stops for dinosaurs, and may step out of a circle or use Floppy's skill.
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
