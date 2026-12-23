extends Node
## What is true in the game right now. SaveManager stores it.

## Things she can name, with the name each one starts with. Kinds of friend are "kind:<id>".
const DEFAULT_NAMES: Dictionary[String, String] = {
	"grove": "Floppy's Grove", "nook": "Cozy Nook", "stardust": "Stardust"
}
const NAME_LENGTH := 14

var field: Field
var nook: Nook
var shop: Shop
## Portal-eggs Floppy is carrying, by Familiar id.
var basket: Array[StringName] = []
## The rescued friend in Floppy's arms, or null.
var carried: Friend
## Friends rescued, ever.
var welcomed := 0
## How far the first-time arrows have got.
var lesson := 0
## Only the names she has changed.
var names: Dictionary[String, String] = {}
## Kinds of friend she has met and had the chance to name.
var met: Array[StringName] = []
## Made while the game was closed, waiting to be collected.
var away_gift := 0
## True when the player's device asks for less movement.
var calm := false


func _ready() -> void:
	calm = OS.has_feature("web") and JavaScriptBridge.eval("matchMedia('(prefers-reduced-motion: reduce)').matches", true)
	start_new_game()


func start_new_game() -> void:
	_start_empty()
	nook.nests[0].friend = Friend.new(Catalog.enemy(Catalog.balance.first_friend))


func step(delta: float) -> void:
	field.step(delta)
	nook.step(delta)
	shop.step(delta)


func name_of(thing: String) -> String:
	return names.get(thing, DEFAULT_NAMES.get(thing, ""))


func kind_name(kind: EnemyData) -> String:
	return names.get("kind:" + kind.id, kind.display_name)


func friend_name(friend: Friend) -> String:
	return friend.own_name if friend.own_name else kind_name(friend.kind)


func familiar_name(familiar: Field.Planted) -> String:
	return familiar.own_name if familiar.own_name else familiar.data.display_name


## Buys and plants need this: the first egg of all hatches sooner.
func hatch_sec(data: FamiliarData) -> float:
	return Catalog.balance.first_hatch_sec if field.familiars.is_empty() else data.hatch_sec


func welcome_back(seconds: float) -> void:
	var gift := nook.made_while_away(seconds)
	if gift > 0:
		away_gift += gift
		EventBus.came_back.emit(away_gift)


func collect_away_gift() -> void:
	nook.earn(away_gift)
	away_gift = 0


func to_save() -> Dictionary:
	var waiting := field.bubbles.map(
		func(bubble: Field.Bubble) -> Dictionary:
			return {"friend": bubble.friend.to_save(), "x": bubble.position.x, "y": bubble.position.y}
	)
	if carried:
		waiting.append({"friend": carried.to_save(), "x": 0.0, "y": 0.0})
	return {
		"welcomed": welcomed,
		"stardust": nook.stardust,
		"away_gift": away_gift,
		"wave": field.wave,
		"lesson": lesson,
		"names": names,
		"met": met,
		"basket": basket,
		"stock": shop.stock,
		"restock_left": shop.restock_left,
		"hedges": field.hedges.map(func(space: Vector2i) -> Array: return [space.x, space.y]),
		"familiars": field.familiars.map(_familiar_to_save),
		"nests": nook.nests.map(_nest_to_save),
		"bubbles": waiting,
	}


## Reads whatever makes sense and leaves out the rest.
func from_save(saved: Dictionary) -> void:
	_start_empty()
	welcomed = int(saved.get("welcomed", 0))
	lesson = int(saved.get("lesson", 0))
	nook.stardust = int(saved.get("stardust", nook.stardust))
	away_gift = int(saved.get("away_gift", 0))
	field.wave = maxi(1, int(saved.get("wave", 1)))
	shop.restock_left = float(saved.get("restock_left", shop.restock_left))
	var saved_names: Dictionary = saved.get("names", {})
	for thing: String in saved_names:
		names[thing] = str(saved_names[thing])
	for id: String in saved.get("met", []):
		met.append(StringName(id))
	for id: String in saved.get("basket", []):
		if Catalog.familiar(id):
			basket.append(StringName(id))
	var stock: Dictionary = saved.get("stock", {})
	for id: String in stock:
		if Catalog.familiar(id):
			shop.stock[StringName(id)] = int(stock[id])
	for space: Array in saved.get("hedges", []):
		if not field.add_hedge(Vector2i(int(space[0]), int(space[1]))):
			nook.stardust += Catalog.balance.hedge_price
	for familiar: Dictionary in saved.get("familiars", []):
		_familiar_from_save(familiar)
	var nests: Array = saved.get("nests", [])
	for i in nests.size():
		if i >= nook.nests.size():
			nook.nests.append(Nook.Nest.new())
		var nest := nook.nests[i]
		nest.friend = Friend.from_save(nests[i].get("friend"))
		nest.heap = float(nests[i].get("heap", 0.0))
		nest.dim = nests[i].get("dim") == true
	for bubble: Dictionary in saved.get("bubbles", []):
		var friend := Friend.from_save(bubble.get("friend"))
		if friend:
			field.add_bubble(friend, Vector2(float(bubble.get("x", 0)), float(bubble.get("y", 0))))


func _start_empty() -> void:
	field = Field.new(Catalog.balance)
	nook = Nook.new(Catalog.balance)
	shop = Shop.new(Catalog.balance)
	basket.clear()
	names.clear()
	met.clear()
	carried = null
	welcomed = 0
	lesson = 0
	away_gift = 0
	# Counted here, not by the scene, so closing the game a moment later loses nothing.
	field.cleansed.connect(func(_walker: Field.Walker, _bubble: Field.Bubble) -> void: welcomed += 1)
	field.floated_home.connect(func(bubble: Field.Bubble) -> void: nook.earn(nook.bubble_gift(bubble.friend)))
	field.wave_finished.connect(
		func(number: int, safe: bool) -> void:
			if safe:
				nook.earn(Catalog.balance.safe_wave_bonus * number)
	)


func _familiar_to_save(familiar: Field.Planted) -> Dictionary:
	return {
		"kind": String(familiar.data.id),
		"col": familiar.space.x,
		"row": familiar.space.y,
		"name": familiar.own_name,
		"hatch_left": familiar.hatch_left,
		"hatch_sec": familiar.hatch_sec,
	}


## A Familiar whose space can't be used any more goes back in the basket as an egg.
func _familiar_from_save(saved: Dictionary) -> void:
	var data := Catalog.familiar(str(saved.get("kind")))
	if not data:
		return
	var space := Vector2i(int(saved.get("col", -1)), int(saved.get("row", -1)))
	var familiar := field.plant(data, space, float(saved.get("hatch_sec", 0.0)))
	if not familiar:
		basket.append(data.id)
		return
	familiar.hatch_left = float(saved.get("hatch_left", 0.0))
	familiar.own_name = str(saved.get("name", ""))


func _nest_to_save(nest: Nook.Nest) -> Dictionary:
	var friend: Variant = nest.friend.to_save() if nest.friend else null
	return {"friend": friend, "heap": nest.heap, "dim": nest.dim}
