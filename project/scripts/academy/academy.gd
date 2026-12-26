class_name Academy
extends RefCounted
## The rules of Garland Academy, with no drawing in them: growing, making, sending orders and rebuilding.
##
## Every timer is stored as the seconds it has left and only moves in `step`, so nothing happens while the game
## is closed. There are no deadlines, and the basket is never full.

signal planted(spot: Spot)
signal ripened(spot: Spot)
signal collected(spot: Spot, item: ItemData, count: int)
signal made(spot: Spot, item: ItemData)
signal order_sent(order: Order, slot: int)
signal scaffolded(spot: Spot)
signal built(spot: Spot)
signal decorated(spot: Spot)

enum Stage { CRACKED, SCAFFOLD, BUILT }

## Who asks for things. The rest are students.
const FRIENDS: Array[StringName] = [&"olivia", &"sydney", &"mushy", &"gregory", &"fox", &"mouse"]


## A place on the map, and what is going on there.
class Spot:
	var data: BuildingData
	var stage := Stage.CRACKED
	## Seconds until the building stands, the plant is ripe, or the first thing in the queue is made.
	var left := 0.0
	var is_planted := false
	var queue: Array[RecipeData] = []
	## Made and waiting for her, one entry for each.
	var ready: Array[StringName] = []
	## What stands on a garden plot, or nothing.
	var decoration: StringName

	func is_ripe() -> bool:
		return is_planted and left <= 0

	## 0 to 1.
	func growth() -> float:
		return 1 - left / data.grow_sec if is_planted else 0.0


class Order:
	var from: StringName
	var needs: Dictionary[StringName, int] = {}
	var bricks := 0
	var stars := 0


var data: AcademyData
var walker: Walker
var spots: Array[Spot] = []
var orders: Array[Order] = []
var bricks := 0
## Earned with every order and never spent. They raise the Academy's level.
var stars := 0
var sent := 0
var basket: Dictionary[StringName, int] = {}
## Decorations she has paid for that stand nowhere now.
var spare: Dictionary[StringName, int] = {}
## A family has come home, so friends ask for what Expeditions bring.
var has_rescued := false
var random := RandomNumberGenerator.new()


func _init(academy_data: AcademyData) -> void:
	data = academy_data
	for kind in Catalog.buildings():
		var spot := Spot.new()
		spot.data = kind
		if kind.starts_built:
			spot.stage = Stage.BUILT
		spots.append(spot)
	walker = make_walker()
	walker.position = Catalog.map.start
	fill_orders()


func spot(id: StringName) -> Spot:
	for one in spots:
		if one.data.id == id:
			return one
	return null


func step(delta: float) -> void:
	for one in spots:
		if one.stage == Stage.SCAFFOLD:
			one.left -= delta
			if one.left <= 0:
				one.left = 0
				one.stage = Stage.BUILT
				built.emit(one)
		elif one.is_planted and one.left > 0:
			one.left = maxf(0, one.left - delta)
			if one.left <= 0:
				ripened.emit(one)
		elif one.queue:
			one.left -= delta
			while one.queue and one.left <= 0:
				var recipe: RecipeData = one.queue.pop_front()
				one.ready.append(recipe.makes)
				one.left = one.left + one.queue[0].seconds if one.queue else 0.0
				made.emit(one, Catalog.item(recipe.makes))


# Walking


## Someone who can walk anywhere at the Academy that isn't blocked.
func make_walker() -> Walker:
	return AcademyWalker.new()


## The place whose door she is standing at, or null.
func spot_at(point: Vector2) -> Spot:
	var closest: Spot
	var least := data.door_reach
	for one in spots:
		var far := one.data.door.distance_to(point)
		if far <= least:
			closest = one
			least = far
	return closest


# The basket


func count(item: StringName) -> int:
	return basket.get(item, 0)


func add(item: StringName, how_many := 1) -> void:
	basket[item] = count(item) + how_many


func has_all(needs: Dictionary[StringName, int]) -> bool:
	for item in needs:
		if count(item) < needs[item]:
			return false
	return true


func _take(needs: Dictionary[StringName, int]) -> void:
	for item in needs:
		basket[item] -= needs[item]
		if basket[item] <= 0:
			basket.erase(item)


# Growing and making


func plant(one: Spot) -> bool:
	if one.data.job != BuildingData.Job.GROW or one.stage != Stage.BUILT or one.is_planted:
		return false
	one.is_planted = true
	one.left = one.data.grow_sec
	planted.emit(one)
	return true


## Picks what is ripe here, or takes what has been made.
func collect(one: Spot) -> bool:
	if one.is_ripe():
		one.is_planted = false
		add(one.data.grows, one.data.harvest)
		collected.emit(one, Catalog.item(one.data.grows), one.data.harvest)
		return true
	if one.ready.is_empty():
		return false
	var waiting := one.ready.duplicate()
	one.ready.clear()
	for item: StringName in waiting:
		add(item)
		collected.emit(one, Catalog.item(item), 1)
	return true


func can_make(one: Spot, recipe: RecipeData) -> bool:
	return one.stage == Stage.BUILT and one.queue.size() < data.queue_slots and has_all(recipe.needs)


func make(one: Spot, recipe: RecipeData) -> bool:
	if not can_make(one, recipe):
		return false
	_take(recipe.needs)
	if one.queue.is_empty():
		one.left = recipe.seconds
	one.queue.append(recipe)
	return true


# Orders


func can_send(slot: int) -> bool:
	return has_all(orders[slot].needs)


func send(slot: int) -> bool:
	if not can_send(slot):
		return false
	var order := orders[slot]
	_take(order.needs)
	bricks += order.bricks
	stars += order.stars
	sent += 1
	orders[slot] = _new_order()
	order_sent.emit(order, slot)
	return true


## Another order instead of this one, free and as often as she likes.
func swap(slot: int) -> void:
	orders[slot] = _new_order()


func fill_orders() -> void:
	while orders.size() < data.order_slots:
		if sent == 0 and orders.is_empty():
			orders.append(_order(data.first_from, data.first_needs))
		else:
			orders.append(_new_order())


func worth(needs: Dictionary[StringName, int]) -> int:
	var sum := data.order_bricks
	for item in needs:
		sum += Catalog.item(item).bricks * needs[item]
	return sum


func _new_order() -> Order:
	var friends: Array[StringName] = FRIENDS.duplicate()
	var asked: Array = []
	# The one it replaces counts too, so a swap always brings somebody new.
	for order in orders:
		friends.erase(order.from)
		asked.append(order.needs)
	var from := friends[random.randi_range(0, friends.size() - 1)]
	var needs: Dictionary[StringName, int] = {}
	for tries in 20:
		needs = _some_needs()
		if needs not in asked:
			break
	return _order(from, needs)


func _some_needs() -> Dictionary[StringName, int]:
	var kinds: Array[ItemData] = Catalog.items().filter(_is_wanted)
	var needs: Dictionary[StringName, int] = {}
	for i in 2 if random.randf() < data.two_things_chance else 1:
		var weights := PackedFloat32Array()
		for item in kinds:
			weights.append(item.likelihood)
		var item: ItemData = kinds.pop_at(random.rand_weighted(weights))
		needs[item.id] = random.randi_range(item.least_wanted, item.most_wanted)
	return needs


func _is_wanted(item: ItemData) -> bool:
	return item.wanted_after <= sent and (has_rescued or not item.from_expeditions) and (not item.made_at or spot(item.made_at).stage == Stage.BUILT)


func _order(from: StringName, needs: Dictionary[StringName, int]) -> Order:
	var order := Order.new()
	order.from = from
	order.needs = needs.duplicate()
	order.bricks = worth(needs)
	order.stars = data.order_stars * needs.size()
	return order


# Levels


func level() -> int:
	return data.level_stars.filter(func(needed: int) -> bool: return stars >= needed).size()


## How many stars the next level takes in all, or 0 on the last one.
func next_level_at() -> int:
	return data.level_stars[level()] if level() < data.level_stars.size() else 0


# Rebuilding


## Cracked for now, but her level lets her rebuild it.
func is_open(one: Spot) -> bool:
	return one.stage == Stage.CRACKED and one.data.job != BuildingData.Job.LATER and level() >= one.data.level


## The cheapest she could do next, or null.
func next_to_rebuild() -> Spot:
	var next: Spot
	for one in spots:
		if is_open(one) and (not next or one.data.build_cost < next.data.build_cost):
			next = one
	return next


func can_rebuild(one: Spot) -> bool:
	return is_open(one) and bricks >= one.data.build_cost


func rebuild(one: Spot) -> bool:
	if not can_rebuild(one):
		return false
	bricks -= one.data.build_cost
	one.stage = Stage.SCAFFOLD
	one.left = data.build_sec
	scaffolded.emit(one)
	return true


## What the buildings give every battle: extra Stardust to start with, and extra lights.
func battle_stardust() -> int:
	return _sum_built(func(kind: BuildingData) -> int: return kind.battle_stardust)


func battle_lights() -> int:
	return _sum_built(func(kind: BuildingData) -> int: return kind.battle_lights)


func _sum_built(number: Callable) -> int:
	var sum := 0
	for one in spots:
		if one.stage == Stage.BUILT:
			sum += number.call(one.data)
	return sum


# Decorating


func can_decorate(one: Spot, with: DecorationData) -> bool:
	return one.data.job == BuildingData.Job.PLOT and one.decoration != with.id and (spare.has(with.id) or bricks >= with.cost)


## Pays for it once. What stood there before is kept for another plot.
func decorate(one: Spot, with: DecorationData) -> bool:
	if not can_decorate(one, with):
		return false
	clear_plot(one)
	if spare.has(with.id):
		spare[with.id] -= 1
		if spare[with.id] == 0:
			spare.erase(with.id)
	else:
		bricks -= with.cost
	one.decoration = with.id
	decorated.emit(one)
	return true


func clear_plot(one: Spot) -> void:
	if one.decoration:
		spare[one.decoration] = spare.get(one.decoration, 0) + 1
		one.decoration = &""


# For the test panel


func finish_timers() -> void:
	for one in spots:
		if one.left > 0:
			one.left = 0.001
	step(0.002)


# Saving


func to_save() -> Dictionary:
	var places := {}
	for one in spots:
		places[one.data.id] = {
			"stage": one.stage,
			"left": one.left,
			"planted": one.is_planted,
			"queue": one.queue.map(func(recipe: RecipeData) -> StringName: return recipe.id),
			"ready": one.ready,
			"decoration": one.decoration,
		}
	return {
		"bricks": bricks,
		"stars": stars,
		"sent": sent,
		"basket": basket,
		"spare": spare,
		"places": places,
		"at": [walker.position.x, walker.position.y],
		"orders": orders.map(func(order: Order) -> Dictionary: return {"from": order.from, "needs": order.needs}),
	}


## Reads whatever makes sense and leaves out the rest.
func from_save(saved: Dictionary) -> void:
	bricks = maxi(0, int(saved.get("bricks", 0)))
	stars = maxi(0, int(saved.get("stars", 0)))
	sent = maxi(0, int(saved.get("sent", 0)))
	basket = _read_counts(saved.get("basket"), Catalog.item)
	spare = _read_counts(saved.get("spare"), Catalog.decoration)
	var places: Variant = saved.get("places")
	for one in spots:
		var place: Variant = places.get(String(one.data.id)) if places is Dictionary else null
		if place is Dictionary:
			_read_place(one, place)
	_read_where(saved.get("at"))
	orders.clear()
	var waiting: Variant = saved.get("orders")
	if waiting is Array:
		for order: Variant in waiting.slice(0, data.order_slots):
			var needs := _read_counts(order.get("needs") if order is Dictionary else null, Catalog.item)
			if needs and StringName(str(order.get("from"))) in FRIENDS:
				orders.append(_order(StringName(str(order["from"])), needs))
	fill_orders()


## Where she stood, or the plaza if she couldn't have walked there.
func _read_where(at: Variant) -> void:
	walker.position = Catalog.map.start
	if at is Array and at.size() == 2 and at[0] is float and at[1] is float:
		var where := Vector2(at[0], at[1])
		if Rect2(Vector2.ZERO, Catalog.map.size()).has_point(where) and walker.can_reach(where):
			walker.position = where


func _read_place(one: Spot, place: Dictionary) -> void:
	if not one.data.starts_built and one.data.job != BuildingData.Job.LATER:
		one.stage = clampi(int(place.get("stage", 0)), Stage.CRACKED, Stage.BUILT) as Stage
	if one.data.job == BuildingData.Job.PLOT and Catalog.decoration(StringName(str(place.get("decoration", "")))):
		one.decoration = StringName(place["decoration"])
	one.is_planted = one.data.job == BuildingData.Job.GROW and one.stage == Stage.BUILT and place.get("planted") == true
	if place.get("queue") is Array:
		for id: Variant in place["queue"].slice(0, data.queue_slots):
			var recipe := Catalog.recipe(StringName(str(id)))
			if recipe and recipe.building == one.data.id:
				one.queue.append(recipe)
	if place.get("ready") is Array:
		for item: Variant in place["ready"]:
			if Catalog.item(StringName(str(item))):
				one.ready.append(StringName(str(item)))
	var longest := 0.0
	if one.stage == Stage.SCAFFOLD:
		longest = data.build_sec
	elif one.is_planted:
		longest = one.data.grow_sec
	elif one.queue:
		longest = one.queue[0].seconds
	one.left = clampf(float(place.get("left", 0)), 0, longest)


## `find` looks up an id, and gives null for one the game doesn't know.
func _read_counts(saved: Variant, find: Callable) -> Dictionary[StringName, int]:
	var read: Dictionary[StringName, int] = {}
	if saved is Dictionary:
		for id: Variant in saved:
			if find.call(StringName(str(id))) and saved[id] is float and saved[id] > 0:
				read[StringName(str(id))] = int(saved[id])
	return read
