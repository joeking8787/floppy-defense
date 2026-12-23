extends Node
## What is true in the game right now. SaveManager stores it.

## Things she can name, with the name each one starts with. Kinds of dinosaur are "kind:<id>".
const DEFAULT_NAMES: Dictionary[String, String] = {"nook": "Cozy Nook", "stardust": "Stardust"}
const NAME_LENGTH := 16
## The most Stardust the friends rescued in the first version of the game are worth.
const MOST_THANKS := 200

var nook: Nook
var battle: Battle
## How far the first-time arrows have got.
var lesson := 0
## Only the names she has changed.
var names: Dictionary[String, String] = {}
## What has been asked already: "nook", "stardust" and "kind:<id>". Nothing is asked twice.
var asked: Array[String] = []
## Pages of the collection book she has filled, see Lumari.page().
var found: Array[String] = []
## Dinosaurs defeated, by kind.
var defeated: Dictionary[StringName, int] = {}
## The most dinosaurs defeated in one wave.
var best_wave := 0
## Made while the game was closed, waiting to be collected.
var away_gift := 0
## True when the player's device asks for less movement.
var calm := false


func _ready() -> void:
	calm = OS.has_feature("web") and JavaScriptBridge.eval("matchMedia('(prefers-reduced-motion: reduce)').matches", true)
	start_new_game()


func start_new_game() -> void:
	_start_empty()
	var first := Lumari.new(Catalog.familiar(Catalog.balance.first_familiar))
	first.stone = 0
	nook.lumari.append(first)
	found.append(first.page())
	nook.eggs.append(Nook.FIRST_LUCK)


func step(delta: float) -> void:
	nook.step(delta)
	battle.step(delta)


func name_of(thing: String) -> String:
	return names.get(thing, DEFAULT_NAMES.get(thing, ""))


func kind_name(kind: EnemyData) -> String:
	return names.get("kind:" + kind.id, kind.display_name)


func lumari_name(one: Lumari) -> String:
	return one.own_name if one.own_name else short_name(one.kind)


## "Princess Joy's Unicorn" doesn't fit on small labels.
func short_name(kind: FamiliarData) -> String:
	return kind.display_name.get_slice("'s ", kind.display_name.get_slice_count("'s ") - 1)


func hatch() -> Lumari:
	var hatched := nook.hatch()
	if hatched and hatched.page() not in found:
		found.append(hatched.page())
	return hatched


func welcome_back(seconds: float) -> void:
	var gift := nook.made_while_away(seconds)
	if gift > 0:
		away_gift += gift
		EventBus.came_back.emit(away_gift)


func collect_away_gift() -> void:
	nook.earn(away_gift)
	away_gift = 0


## A wave under way isn't stored: it starts again. What it already brought is.
func to_save() -> Dictionary:
	var on_the_ground := 0
	for drop in battle.drops:
		on_the_ground += drop.worth
	return {
		"stardust": nook.stardust + on_the_ground,
		"lumari": nook.lumari.map(func(one: Lumari) -> Dictionary: return one.to_save()),
		"eggs": nook.eggs,
		"kinds": nook.kinds,
		"skills": nook.skills,
		"promised": nook.promised,
		"open_stones": nook.open_stones,
		"wave": battle.wave,
		"guard_mode": battle.guard_mode,
		"lesson": lesson,
		"names": names,
		"asked": asked,
		"found": found,
		"defeated": defeated,
		"best_wave": best_wave,
		"away_gift": away_gift,
	}


## Reads whatever makes sense and leaves out the rest.
func from_save(saved: Dictionary) -> void:
	_start_empty()
	nook.stardust = int(saved.get("stardust", 0))
	for one: Variant in saved.get("lumari", []):
		var lumari := Lumari.from_save(one)
		if lumari:
			nook.lumari.append(lumari)
	for luck: float in saved.get("eggs", []):
		nook.eggs.append(int(luck))
	for id: String in saved.get("kinds", []):
		if Catalog.familiar(id) and id not in nook.kinds:
			nook.kinds.append(StringName(id))
	for id: String in saved.get("promised", []):
		if id in nook.kinds:
			nook.promised.append(StringName(id))
	for id: String in saved.get("skills", []):
		if Catalog.skill(id):
			nook.skills.append(StringName(id))
	nook.open_stones = clampi(int(saved.get("open_stones", 0)), nook.open_stones, Battle.STONES.size())
	var taken: Array[int] = []
	for one in nook.lumari:
		if one.stone in taken or one.stone >= nook.open_stones:
			one.stone = Lumari.RESTING
		elif one.stone >= 0:
			taken.append(one.stone)
	battle.wave = maxi(1, int(saved.get("wave", 1)))
	battle.guard_mode = saved.get("guard_mode") == true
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
	away_gift = int(saved.get("away_gift", 0))


func _start_empty() -> void:
	nook = Nook.new(Catalog.balance)
	battle = Battle.new(Catalog.balance, nook)
	names.clear()
	asked.clear()
	found.clear()
	defeated.clear()
	lesson = 0
	best_wave = 0
	away_gift = 0
	# Counted here, not by the scene, so closing the game a moment later loses nothing.
	battle.defeated.connect(
		func(dinosaur: Battle.Dinosaur) -> void:
			defeated[dinosaur.kind.id] = defeated.get(dinosaur.kind.id, 0) + 1
			best_wave = maxi(best_wave, battle.tally.defeated)
	)
