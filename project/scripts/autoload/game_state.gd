extends Node
## What is true in the game right now. SaveManager stores it.

## Things she can name, with the name each one starts with. Kinds of dinosaur are "kind:<id>".
const DEFAULT_NAMES: Dictionary[String, String] = {"nook": "Cozy Nook", "stardust": "Stardust"}
const NAME_LENGTH := 16
## What the grove sends to the Academy.
const PEBBLE := &"dino_pebble"
## The most Stardust the friends rescued in the first version of the game are worth.
const MOST_THANKS := 200

var nook: Nook
var battle: Battle
var academy: Academy
## Walk at the Academy with a joystick instead of by tapping.
var joystick := false
## How far the first-time arrows have got.
var lesson := 0
## Only the names she has changed.
var names: Dictionary[String, String] = {}
## What has been asked or told already: "nook", "stardust", "kind:<id>", "stars",
## "academy" and the ids of buildings. Nothing comes up twice.
var asked: Array[String] = []
## Pages of the collection book she has filled, see Lumari.page() and Lumari.shimmer_page().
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
	_start_empty()
	var first := Lumari.new(Catalog.familiar(Catalog.balance.first_familiar))
	first.stone = 0
	nook.lumari.append(first)
	_file(first)
	nook.add_egg(Nook.FIRST_LUCK)


func name_of(thing: String) -> String:
	return names.get(thing, DEFAULT_NAMES.get(thing, ""))


func place_name(place: BuildingData) -> String:
	return names.get(String(place.id), place.display_name)


func kind_name(kind: EnemyData) -> String:
	return names.get("kind:" + kind.id, kind.display_name)


func lumari_name(one: Lumari) -> String:
	return one.own_name if one.own_name else short_name(one.kind)


## "Princess Joy's Unicorn" doesn't fit on small labels.
func short_name(kind: FamiliarData) -> String:
	return kind.display_name.get_slice("'s ", kind.display_name.get_slice_count("'s ") - 1)


func hatch() -> Lumari:
	var hatched := nook.hatch()
	if hatched:
		_file(hatched)
	return hatched


## "Starlit Rare Twinkle"
func full_name(one: Lumari) -> String:
	var words := "%s %s" % [one.rarity_name(), short_name(one.kind)]
	return "%s %s" % [one.shimmer.shimmer_name, words] if one.shimmer else words


## A wave under way isn't stored: it starts again. What it already brought is.
func to_save() -> Dictionary:
	var on_the_ground := 0
	var pebbles := 0
	for drop in battle.drops:
		on_the_ground += drop.worth
		pebbles += int(drop.is_pebble)
	var academy_saved := academy.to_save()
	if pebbles:
		academy_saved["basket"] = academy.basket.duplicate()
		academy_saved["basket"][PEBBLE] = academy.count(PEBBLE) + pebbles
	return {
		"stardust": nook.stardust + on_the_ground,
		"lumari": nook.lumari.map(func(one: Lumari) -> Dictionary: return one.to_save()),
		"eggs": nook.eggs.map(func(egg: Nook.Egg) -> Dictionary: return egg.to_save()),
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
		"academy": academy_saved,
		"joystick": joystick,
	}


## Reads whatever makes sense and leaves out the rest.
func from_save(saved: Dictionary) -> void:
	_start_empty()
	nook.stardust = int(saved.get("stardust", 0))
	for one: Variant in saved.get("lumari", []):
		var lumari := Lumari.from_save(one)
		if lumari:
			nook.lumari.append(lumari)
	for egg: Variant in saved.get("eggs", []):
		if egg is Dictionary:
			nook.add_egg(int(egg.get("luck", 0)), Catalog.shimmer(str(egg.get("shimmer", ""))))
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
	academy.from_save(saved.get("academy", {}))
	joystick = saved.get("joystick") == true


## Fills this Lumari's pages in the collection book.
func _file(one: Lumari) -> void:
	for page: String in [one.page(), one.shimmer_page()]:
		if page and page not in found:
			found.append(page)


func _start_empty() -> void:
	nook = Nook.new(Catalog.balance)
	battle = Battle.new(Catalog.balance, nook)
	academy = Academy.new(Catalog.academy)
	names.clear()
	asked.clear()
	found.clear()
	defeated.clear()
	lesson = 0
	best_wave = 0
	# Counted here, not by the scene, so closing the game a moment later loses nothing.
	battle.defeated.connect(
		func(dinosaur: Battle.Dinosaur) -> void:
			defeated[dinosaur.kind.id] = defeated.get(dinosaur.kind.id, 0) + 1
			best_wave = maxi(best_wave, battle.tally.defeated)
	)
	battle.pebble_found.connect(func() -> void: academy.add(PEBBLE))
	battle.star_caught.connect(
		func(_star: Weather.Star, lucky: Lumari) -> void:
			if lucky:
				_file(lucky)
	)
