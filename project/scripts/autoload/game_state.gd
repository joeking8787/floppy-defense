extends Node
## What is true in the game right now. SaveManager stores it.

## What the Portal Circle's rescue card can say.
enum RescueCardState { READY, IN_PROGRESS, HOME_SAFE }

## Things she can name, with the name each one starts with. Kinds of dinosaur are "kind:<id>".
const DEFAULT_NAMES: Dictionary[String, String] = {"nook": "Cozy Nook", "stardust": "Stardust"}
const NAME_LENGTH := 16
## In `asked` once she has shut a Blight Portal.
const PORTAL_SHUT := "portal_shut"
## What the grove sends to the Academy.
const PEBBLE := &"dino_pebble"

## The battle she is in, or about to start.
var battle: Battle
var academy: Academy
## Her own rooms, and what she has for them.
var cottage: Cottage
## The Expedition or Foray she is on, or null. A Foray is never saved.
var expedition: Expedition
## The rescue she is in the middle of while she is on a Foray, or null.
var waiting_rescue: Expedition
## Families who live at the Academy now.
var rescued: Array[StringName] = []
## What the last Expedition she finished paid.
var expedition_bricks := 0
## The tier of the Foray she is on, or was on last. Not saved.
var foray_tier := 1
## What this Foray has paid so far. She has it already.
var foray_bricks := 0
var foray_pebbles := 0
## What was in its crates, by item.
var foray_finds: Dictionary[StringName, int] = {}
## What the last portal paid.
var portal_bricks := 0
## Dinosaurs on Expeditions bump softly.
var gentle := true
## Friends use their skills by themselves.
var helps_themselves := true
## Heroes she leaves at home. Only those who once had to join can be, see HeroData.opens_with.
var stay_home: Array[StringName] = []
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
var music := true
## How far the first-time arrows have got.
var lesson := 0
## Only the names she has changed.
var names: Dictionary[String, String] = {}
## What has been asked or told already: "stardust", "kind:<id>", "stars", "academy", the ids of buildings, 
## "hello:<hero>", and "quest:<id>" and "quest:<id>:done" for what comes before and after a task in the Quest Book.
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
	cottage = Cottage.new(Catalog.room, academy)
	expedition = null
	waiting_rescue = null
	rescued.clear()
	gentle = true
	helps_themselves = true
	joystick = false
	music = true
	stay_home.clear()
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
	academy.set_cottage_wings(cottage.wing_reach())


## Builds a wing and pays for it. When anything is in the way, nothing is paid.
func add_cottage_wing(wing: String) -> Academy.Fit:
	var local_wing := Cottage.wing_local_rect(wing)
	if not local_wing.has_area() or wing in cottage.wings:
		return Academy.Fit.NO_ROOM
	var fit := academy.can_fit_cottage_wing(local_wing)
	if fit != Academy.Fit.FITS:
		return fit
	if not cottage.add_wing(wing, &"badgers" in rescued):
		return Academy.Fit.NO_ROOM
	academy.set_cottage_wings(cottage.wing_reach())
	EventBus.progress_made.emit()
	return Academy.Fit.FITS


func start_battle(map: BattleMapData) -> void:
	battle = Battle.new(Catalog.balance, map, skills)
	battle.add_head_start(academy.battle_stardust(), academy.battle_lights())
	update_helper()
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


## Brings Sydney, or leaves her at home, as things are now. Once a wave was called the battle keeps whoever it had.
func update_helper() -> void:
	if battle.wave > 0 or battle.retried:
		return
	var coming := squad().filter(func(hero: HeroData) -> bool: return hero.id == battle.balance.helper)
	battle.bring(coming[0] if coming else null)


func start_expedition(map: ExpeditionData) -> void:
	waiting_rescue = null
	_set_out(map)
	expedition.ended.connect(
		func() -> void:
			expedition_bricks = map.again_bricks if map.family in rescued else map.first_bricks
			academy.bricks += expedition_bricks
			if map.family not in rescued:
				rescued.append(map.family)
			academy.home.assign(rescued)
	)


## Higher tiers open with what she has done at home. Tiers count from 1.
func foray_tier_open(tier: int) -> bool:
	match tier:
		1: return true
		2: return &"badgers" in rescued
		3: return map_stars.has(&"clover_path") and foray_tier_open(2)
	return false


## Another clearing each time, unless a test asks for a seed. A rescue she is in the middle of waits until leave_foray().
func start_foray(tier: int, seed_number := randi()) -> void:
	waiting_rescue = unfinished_rescue()
	foray_tier = tier
	var map := ForayGenerator.make(tier, seed_number)
	_set_out(map)
	foray_bricks = 0
	foray_pebbles = 0
	foray_finds.clear()
	expedition.pebble_found.connect(func(_beast: Expedition.Beast) -> void: foray_pebbles += 1)
	expedition.crate_opened.connect(
		func(crate: Expedition.Stop) -> void:
			var item := map.crates[crate.index]
			foray_finds[item] = foray_finds.get(item, 0) + map.crate_count
	)
	expedition.portal_shut.connect(
		func(_pylon: WardPylon) -> void:
			# Together the shares are always the whole, whatever the number of portals.
			var all := expedition.pylons.size()
			var shut := expedition.shut()
			portal_bricks = map.again_bricks * shut / all - map.again_bricks * (shut - 1) / all
			foray_bricks += portal_bricks
			academy.bricks += portal_bricks
			if PORTAL_SHUT not in asked:
				asked.append(PORTAL_SHUT)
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


## The rescue on the Portal Circle's card: the one she is in the middle of, else the first family who isn't home yet,
## else the last one, which is then Home Safe. Null only when there are no rescues at all.
func portal_rescue_map() -> ExpeditionData:
	var active := unfinished_rescue()
	if active:
		return active.map
	var missions := Catalog.expeditions()
	for mission in missions:
		if mission.family not in rescued:
			return mission
	return missions.back()


func rescue_card_state(map: ExpeditionData) -> RescueCardState:
	if not map:
		return RescueCardState.HOME_SAFE
	var active := unfinished_rescue()
	if active and active.map == map:
		return RescueCardState.IN_PROGRESS
	return RescueCardState.HOME_SAFE if map.family in rescued else RescueCardState.READY


## Back to the rescue she is in the middle of, even from behind a Foray, or a new one. False when that family is
## already home: a finished rescue never starts over.
func resume_or_start_rescue(map: ExpeditionData) -> bool:
	if rescue_card_state(map) == RescueCardState.HOME_SAFE:
		return false
	var active := unfinished_rescue()
	if not active:
		start_expedition(map)
	elif expedition != active:
		leave_foray()
	# Someone may have joined, or stayed home, since she was there last.
	expedition.bring(squad())
	return true


## True once they can come along. It never closes again.
func hero_open(hero: HeroData) -> bool:
	return hero.opens_with.is_empty() or academy.spot(hero.opens_with).stage == Academy.Stage.BUILT


## Who comes along, Floppy first.
func squad() -> Array[HeroData]:
	return Catalog.heroes().filter(func(hero: HeroData) -> bool: return hero_open(hero) and hero.id not in stay_home)


## Takes someone along or leaves them at home. Nothing happens for those who always come, or can't yet.
func take_along(hero: HeroData, comes: bool) -> void:
	if hero.opens_with.is_empty() or not hero_open(hero):
		return
	stay_home.erase(hero.id)
	if not comes:
		stay_home.append(hero.id)


## Whoever can come along now and hasn't said hello yet, or null.
func next_hello() -> HeroData:
	for hero in Catalog.heroes():
		if hero.hello and hero_open(hero) and hello_id(hero) not in asked:
			return hero
	return null


## What stands in `asked` once they have said hello.
func hello_id(hero: HeroData) -> String:
	return "hello:%s" % hero.id


func _set_out(map: ExpeditionData) -> void:
	expedition = Expedition.new(Catalog.balance, map, squad())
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


# Olivia's Quest Book


## What her friends say before a task, or after it.
class QuestStory:
	var quest: QuestData
	var is_end := false

	func _init(about: QuestData, after: bool) -> void:
		quest = about
		is_end = after

	func lines() -> PackedStringArray:
		return quest.after if is_end else quest.before


## A finished task stays finished, whatever the order she does them in.
func is_quest_done(quest: QuestData) -> bool:
	match quest.goal:
		QuestData.Goal.SEND_ORDER: return academy.sent > 0
		QuestData.Goal.BUILD: return academy.spot(quest.target).stage == Academy.Stage.BUILT
		QuestData.Goal.SHUT_PORTAL: return PORTAL_SHUT in asked
		QuestData.Goal.RESCUE: return quest.target in rescued
		QuestData.Goal.MEND: return academy.spot(quest.target).is_mended_bridge()
	return false


## The first one that isn't done, or null when all are.
func current_quest() -> QuestData:
	for quest in Catalog.quests():
		if not is_quest_done(quest):
			return quest
	return null


## Where to go for a task: the Order Board while Bricks or Academy stars are missing for its building.
## A bridge takes whatever she has, and what it still needs comes from the Order Board or the Portal Circle.
func quest_place(quest: QuestData) -> Academy.Spot:
	if quest.goal == QuestData.Goal.BUILD:
		var building := academy.spot(quest.target)
		if building.stage == Academy.Stage.CRACKED and not academy.can_rebuild(building):
			return academy.spot(&"order_board")
	if quest.goal == QuestData.Goal.MEND:
		var bridge := academy.spot(quest.target)
		if academy.is_for_later(bridge):
			return academy.spot(&"portal")
		if bridge.stage == Academy.Stage.CRACKED and not academy.can_give(bridge):
			return academy.spot(&"order_board" if bridge.still_needs(Academy.BRICKS) > 0 else &"portal")
	return academy.spot(quest.place)


## What she hasn't been told yet, or null. The ends of finished tasks come first.
func next_story() -> QuestStory:
	for quest in Catalog.quests():
		if is_quest_done(quest) and "quest:%s:done" % quest.id not in asked:
			return QuestStory.new(quest, true)
	var current := current_quest()
	if not current or "quest:%s" % current.id in asked:
		return null
	# Too late to ask for it while it is being built. She hears the end in a moment.
	if current.goal in [QuestData.Goal.BUILD, QuestData.Goal.MEND] and academy.spot(current.target).stage == Academy.Stage.SCAFFOLD:
		return null
	return QuestStory.new(current, false)


## The bridge her friends stand beside now, or null. They come when mending starts and stay until she has heard how it ended.
func gathering() -> Academy.Spot:
	for quest in Catalog.quests():
		if quest.goal != QuestData.Goal.MEND:
			continue
		var bridge := academy.spot(quest.target)
		if bridge.stage == Academy.Stage.SCAFFOLD or bridge.is_mended_bridge() and "quest:%s:done" % quest.id not in asked:
			return bridge
	return null


## Whoever has this picture is at the bridge now, so not in their usual place.
func is_gathered(picture: Texture2D) -> bool:
	var bridge := gathering()
	return bridge != null and picture in bridge.data.friends


func remember_story(story: QuestStory) -> void:
	_mark_quest(story.quest, story.is_end)


## Whoever knows how a task ended needn't hear how it began.
func _mark_quest(quest: QuestData, with_end: bool) -> void:
	var told: Array[String] = ["quest:%s" % quest.id]
	if with_end:
		told.append("quest:%s:done" % quest.id)
	for one in told:
		if one not in asked:
			asked.append(one)


## In a game from before the Quest Book, what she has already done needs no telling.
func _skip_old_stories() -> void:
	if asked.any(func(told: String) -> bool: return told.begins_with("quest:")):
		return
	for quest in Catalog.quests():
		if is_quest_done(quest):
			_mark_quest(quest, true)


## With the name she gave the family of this task.
func quest_words(quest: QuestData, line: String) -> String:
	for map in Catalog.expeditions():
		if map.family == quest.target:
			line = line.replace("{family}", family_name(map))
	return line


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
		"home": cottage.to_save(),
		"expedition": unfinished_rescue().to_save() if is_on_expedition() else {},
		"rescued": rescued,
		"gentle": gentle,
		"helps_themselves": helps_themselves,
		"joystick": joystick,
		"music": music,
		"stay_home": stay_home,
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
	academy.home.assign(rescued)
	academy.from_save(saved.get("academy", {}))
	if saved.get("home") is Dictionary:
		cottage.from_save(saved["home"])
		academy.set_cottage_wings(cottage.wing_reach())
	# After the buildings, which say who has joined.
	for hero in Catalog.heroes():
		if String(hero.id) in saved.get("stay_home", []):
			take_along(hero, false)
	var journey: Dictionary = saved.get("expedition", {})
	var where := Catalog.expedition(StringName(str(journey.get("map"))))
	if where:
		start_expedition(where)
		expedition.load_from(journey)
	joystick = saved.get("joystick") == true
	music = saved.get("music") != false
	var begun: Dictionary = saved.get("battle", {})
	var map := Catalog.battle_map(str(begun.get("map")))
	if map:
		start_battle(map)
		battle.load_from(begun)
	_skip_old_stories()


## Fills a page of the Lumari Book.
func _file(page: String) -> void:
	if page not in found:
		found.append(page)


# For the test panel


## What the test panel can do wherever she is. The rest needs the Academy on screen.
func debug(what: StringName) -> void:
	match what:
		&"bricks": academy.bricks += 200
		&"pebbles": academy.add(PEBBLE, 5)
		&"stars": academy.stars += 5
		&"timers": academy.finish_timers()
		&"materials": debug_add_materials()
		&"quest": debug_finish_quest(current_quest())
		&"all_quests": debug_finish_all_quests()
		&"sydney":
			if academy.spot(&"library").stage != Academy.Stage.BUILT:
				_debug_build(academy.spot(&"library"))
	EventBus.progress_made.emit()


func debug_add_materials(each := 10) -> void:
	academy.bricks += 200
	for item in Catalog.items():
		academy.add(item.id, each)
	EventBus.progress_made.emit()


## Makes a task's goal true, with nothing left to tell about it. False when there was nothing to do.
func debug_finish_quest(quest: QuestData) -> bool:
	if not quest or is_quest_done(quest):
		return false
	match quest.goal:
		QuestData.Goal.SEND_ORDER:
			academy.sent += 1
		QuestData.Goal.BUILD:
			var building := academy.spot(quest.target)
			if building.data.level > 0:
				academy.stars = maxi(academy.stars, academy.data.level_stars[building.data.level - 1])
			_debug_build(building)
		QuestData.Goal.SHUT_PORTAL:
			asked.append(PORTAL_SHUT)
		QuestData.Goal.RESCUE:
			rescued.append(quest.target)
			academy.home.assign(rescued)
		QuestData.Goal.MEND:
			var bridge := academy.spot(quest.target)
			bridge.given.assign(bridge.data.needs)
			_debug_build(bridge)
	_mark_quest(quest, true)
	EventBus.progress_made.emit()
	return true


## How many it finished.
func debug_finish_all_quests() -> int:
	return Catalog.quests().filter(debug_finish_quest).size()


## The builders are done at once. The Academy finishes it as always, so a mended bridge can be walked on.
func _debug_build(place: Academy.Spot) -> void:
	place.stage = Academy.Stage.SCAFFOLD
	place.left = 0
	academy.step(0)
