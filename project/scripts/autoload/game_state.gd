extends Node
## What is true in the game right now. SaveManager stores it.

## Things she can name, with the name each one starts with. Kinds of dinosaur are "kind:<id>".
const DEFAULT_NAMES: Dictionary[String, String] = {"nook": "Cozy Nook", "stardust": "Stardust"}
const NAME_LENGTH := 16
## What the grove sends to the Academy.
const PEBBLE := &"dino_pebble"

## The battle she is in, or about to start.
var battle: Battle
var academy: Academy
## The Expedition or Foray she is on, or null. A Foray is never saved.
var expedition: Expedition
## The rescue she is in the middle of while she is on a Foray, or null.
var waiting_rescue: Expedition
## Families who live at the Academy now.
var rescued: Array[StringName] = []
## What the last Expedition she finished paid.
var expedition_bricks := 0
## What this Foray has paid so far. She has it already.
var foray_bricks := 0
var foray_pebbles := 0
## What the last portal paid.
var portal_bricks := 0
## Dinosaurs on Expeditions bump softly.
var gentle := true
## Friends use their skills by themselves.
var helps_themselves := true
## Lumari she hatched before the battle maps. They live in the Book.
var friends: Array[Lumari] = []
## Kinds she can put on a tower stone.
var kinds: Array[StringName] = []
## What Floppy has learned.
var skills: Array[StringName] = []
## The most stars she has won on each map.
var map_stars: Dictionary[StringName, int] = {}
## Bricks her older game was worth, until she has been told, or -1. See OlderSaves.
var moved_bricks := -1
## What the last battle she won paid.
var won_bricks := 0
## Walk at the Academy with a joystick instead of by tapping.
var joystick := false
## How far the first-time arrows have got.
var lesson := 0
## Only the names she has changed.
var names: Dictionary[String, String] = {}
## What has been asked or told already: "stardust", "kind:<id>", "stars", "academy" and the ids of buildings.
## Nothing comes up twice.
var asked: Array[String] = []
## Pages of the Lumari Book she has filled, see Lumari.glow_page() and Lumari.shimmer_page().
var found: Array[String] = []
## Dinosaurs defeated, by kind.
var defeated: Dictionary[StringName, int] = {}
## The most dinosaurs defeated in one wave.
var best_wave := 0
## True when the player's device asks for less movement.
var calm := false


func _ready() -> void:
	calm = OS.has_feature("web") and JavaScriptBridge.eval("matchMedia('(prefers-reduced-motion: reduce)').matches", true)
	start_new_game()


func start_new_game() -> void:
	academy = Academy.new(Catalog.academy)
	academy.built.connect(_on_built)
	expedition = null
	waiting_rescue = null
	rescued.clear()
	gentle = true
	helps_themselves = true
	joystick = false
	friends.clear()
	kinds.clear()
	skills.clear()
	map_stars.clear()
	names.clear()
	asked.clear()
	found.clear()
	defeated.clear()
	moved_bricks = -1
	lesson = 0
	best_wave = 0
	for kind in Catalog.familiars():
		if kind.starts_open:
			kinds.append(kind.id)
	start_battle(Catalog.battle_maps()[0])


func start_battle(map: BattleMapData) -> void:
	battle = Battle.new(Catalog.balance, map, skills)
	battle.add_head_start(academy.battle_stardust(), academy.battle_lights())
	# Counted here, not by the scene, so closing the game a moment later loses nothing.
	battle.defeated.connect(
		func(dinosaur: Battle.Dinosaur) -> void:
			defeated[dinosaur.kind.id] = defeated.get(dinosaur.kind.id, 0) + 1
			best_wave = maxi(best_wave, battle.beaten_in_wave)
	)
	battle.pebble_found.connect(func() -> void: academy.add(PEBBLE))
	battle.tower_hatched.connect(func(tower: Tower) -> void: _file(Lumari.glow_page(tower.kind, tower.glow)))
	battle.star_caught.connect(
		func(_star: Weather.Star, tower: Tower) -> void:
			if tower:
				_file(Lumari.shimmer_page(tower.kind, tower.shimmer))
	)
	battle.ended.connect(
		func(won: bool) -> void:
			if won:
				won_bricks = _worth_of_win()
				academy.bricks += won_bricks
				map_stars[battle.map.id] = maxi(map_stars.get(battle.map.id, 0), battle.stars())
	)


func start_expedition(map: ExpeditionData) -> void:
	waiting_rescue = null
	_set_out(map)
	expedition.ended.connect(
		func() -> void:
			expedition_bricks = map.again_bricks if map.family in rescued else map.first_bricks
			academy.bricks += expedition_bricks
			if map.family not in rescued:
				rescued.append(map.family)
			academy.has_rescued = true
	)


## A rescue she is in the middle of waits until leave_foray().
func start_foray(map: ExpeditionData) -> void:
	waiting_rescue = unfinished_rescue()
	_set_out(map)
	foray_bricks = 0
	foray_pebbles = 0
	expedition.pebble_found.connect(func(_beast: Expedition.Beast) -> void: foray_pebbles += 1)
	expedition.portal_shut.connect(
		func(_pylon: WardPylon) -> void:
			# Together the shares are always the whole, whatever the number of portals.
			var all := expedition.pylons.size()
			var shut := expedition.shut()
			portal_bricks = map.again_bricks * shut / all - map.again_bricks * (shut - 1) / all
			foray_bricks += portal_bricks
			academy.bricks += portal_bricks
	)


## Back to the rescue she was in the middle of, if there is one.
func leave_foray() -> void:
	expedition = waiting_rescue
	waiting_rescue = null


## The rescue she can go back to, or null.
func unfinished_rescue() -> Expedition:
	var rescue := waiting_rescue if expedition and expedition.map.is_foray() else expedition
	return rescue if rescue and not rescue.is_over else null


func is_on_expedition() -> bool:
	return unfinished_rescue() != null


func _set_out(map: ExpeditionData) -> void:
	expedition = Expedition.new(Catalog.balance, map, Catalog.heroes())
	expedition.is_gentle = gentle
	expedition.helps_themselves = helps_themselves
	# Paid here and right away, so closing the game a moment later loses nothing.
	expedition.beaten.connect(func(beast: Expedition.Beast) -> void: defeated[beast.kind.id] = defeated.get(beast.kind.id, 0) + 1)
	expedition.pebble_found.connect(func(_beast: Expedition.Beast) -> void: academy.add(PEBBLE))
	expedition.crate_opened.connect(func(crate: Expedition.Stop) -> void: academy.add(map.crates[crate.index], map.crate_count))


func family_name(map: ExpeditionData) -> String:
	return names.get("family:" + map.family, map.family_name)


## Bricks for each star she didn't have yet, or a little for winning again.
func _worth_of_win() -> int:
	var new_stars := battle.stars() - int(map_stars.get(battle.map.id, 0))
	return new_stars * Catalog.balance.bricks_per_star if new_stars > 0 else Catalog.balance.bricks_for_win


## A battle that waits for its first wave gets what the new building gives right away.
func _on_built(place: Academy.Spot) -> void:
	if battle.wave == 0 and not battle.is_over:
		battle.add_head_start(place.data.battle_stardust, place.data.battle_lights)


## Kinds of Lumari the Observatory knows about, hers or not. A kind whose map doesn't exist yet stays a secret.
func kinds_to_meet() -> Array[FamiliarData]:
	return Catalog.familiars().filter(func(kind: FamiliarData) -> bool: return kind.id in kinds or Catalog.battle_map(kind.opens_after) != null)


func can_invite(kind: FamiliarData) -> bool:
	return kind.id not in kinds and map_stars.has(kind.opens_after) and academy.bricks >= kind.invite_price


## From now on this kind can hatch on tower stones.
func invite(kind: FamiliarData) -> bool:
	if not can_invite(kind):
		return false
	academy.bricks -= kind.invite_price
	kinds.append(kind.id)
	return true


func name_of(thing: String) -> String:
	return names.get(thing, DEFAULT_NAMES.get(thing, ""))


func place_name(place: BuildingData) -> String:
	return names.get(String(place.id), place.display_name)


func kind_name(kind: EnemyData) -> String:
	return names.get("kind:" + kind.id, kind.display_name)


func to_save() -> Dictionary:
	var pebbles := battle.drops.filter(func(drop: Battle.Drop) -> bool: return drop.is_pebble).size()
	var academy_saved := academy.to_save()
	if pebbles:
		academy_saved["basket"] = academy.basket.duplicate()
		academy_saved["basket"][PEBBLE] = academy.count(PEBBLE) + pebbles
	return {
		"friends": friends.map(func(one: Lumari) -> Dictionary: return one.to_save()),
		"kinds": kinds,
		"skills": skills,
		"map_stars": map_stars,
		"battle": battle.to_save(),
		"moved_bricks": moved_bricks,
		"lesson": lesson,
		"names": names,
		"asked": asked,
		"found": found,
		"defeated": defeated,
		"best_wave": best_wave,
		"academy": academy_saved,
		"expedition": unfinished_rescue().to_save() if is_on_expedition() else {},
		"rescued": rescued,
		"gentle": gentle,
		"helps_themselves": helps_themselves,
		"joystick": joystick,
	}


## Reads whatever makes sense and leaves out the rest.
func from_save(saved: Dictionary) -> void:
	start_new_game()
	for one: Variant in saved.get("friends", []):
		var friend := Lumari.from_save(one)
		if friend:
			friends.append(friend)
	for id: String in saved.get("kinds", []):
		if Catalog.familiar(id) and id not in kinds:
			kinds.append(StringName(id))
	for id: String in saved.get("skills", []):
		if Catalog.skill(id) and id not in skills:
			skills.append(StringName(id))
	var stars: Dictionary = saved.get("map_stars", {})
	for id: String in stars:
		if Catalog.battle_map(id):
			map_stars[StringName(id)] = clampi(int(stars[id]), 0, 3)
	moved_bricks = int(saved.get("moved_bricks", -1))
	lesson = int(saved.get("lesson", 0))
	var saved_names: Dictionary = saved.get("names", {})
	for thing: String in saved_names:
		names[thing] = str(saved_names[thing])
	asked.assign(saved.get("asked", []))
	found.assign(saved.get("found", []))
	var counts: Dictionary = saved.get("defeated", {})
	for id: String in counts:
		if Catalog.enemy(id):
			defeated[StringName(id)] = int(counts[id])
	best_wave = int(saved.get("best_wave", 0))
	for map in Catalog.expeditions():
		if String(map.family) in saved.get("rescued", []):
			rescued.append(map.family)
	gentle = saved["gentle"] if saved.get("gentle") is bool else true
	helps_themselves = saved["helps_themselves"] if saved.get("helps_themselves") is bool else true
	academy.has_rescued = not rescued.is_empty()
	academy.from_save(saved.get("academy", {}))
	var journey: Dictionary = saved.get("expedition", {})
	var where := Catalog.expedition(StringName(str(journey.get("map"))))
	if where:
		start_expedition(where)
		expedition.load_from(journey)
	joystick = saved.get("joystick") == true
	var begun: Dictionary = saved.get("battle", {})
	var map := Catalog.battle_map(str(begun.get("map")))
	if map:
		start_battle(map)
		battle.load_from(begun)


## Fills a page of the Lumari Book.
func _file(page: String) -> void:
	if page not in found:
		found.append(page)
