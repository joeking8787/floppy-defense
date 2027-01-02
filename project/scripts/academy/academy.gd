class_name Academy
extends RefCounted
## The rules of Garland Academy, with no drawing in them: growing, making, sending orders and rebuilding.
##
## Every timer is stored as the seconds it has left and only moves in `step`, so nothing happens while the game
## is closed. There are no deadlines, and the basket is never full.

signal planted(spot: Spot)
signal ripened(spot: Spot)
signal collected(spot: Spot, item: ItemData, count: int, is_golden: bool)
signal made(spot: Spot, item: ItemData)
signal order_sent(order: Order, slot: int)
signal scaffolded(spot: Spot)
signal built(spot: Spot)
signal gave(spot: Spot, what: StringName, count: int)
signal decorated(spot: Spot)
signal wish_gave(wish: WishData, what: StringName, count: int)
signal wish_completed(wish: WishData)

enum Stage { CRACKED, SCAFFOLD, BUILT }
## Whether a place could stand somewhere, and if not, why.
enum Fit { FITS, NO_ROOM, BLOCKS_THE_WAY }

## Stands for Bricks among the things a bridge needs. The rest are items.
const BRICKS := &"bricks"
## Who asks for things. The rest are students.
const FRIENDS: Array[StringName] = [&"olivia", &"sydney", &"mushy", &"gregory", &"fox", &"mouse"]
## Families who ask for things too, once they are home.
const FAMILIES: Array[StringName] = [&"badgers"]


## A place on the map, and what is going on there.
class Spot:
	## Its own copy, so the points on the map are where it stands now.
	var data: BuildingData
	## How many tiles from where the game first put it.
	var moved := Vector2i.ZERO
	var stage := Stage.CRACKED
	## How good it is. A wish that came true raises it, and nothing ever lowers it.
	var tier := 1
	## Seconds until the building stands, the plant is ripe, or the first thing in the queue is made.
	var left := 0.0
	var is_planted := false
	var queue: Array[RecipeData] = []
	## Made and waiting for her, one entry for each.
	var ready: Array[StringName] = []
	## What stands on a garden plot, or nothing.
	var decoration: StringName
	## What she has given to mend it so far.
	var given: Dictionary[StringName, int] = {}
	## The ground it takes up with what was built onto it, from the top left corner of its footprint. Empty when nothing was.
	var extra_reach := Rect2i()
	## The data file, which every game shares and nobody changes.
	var first: BuildingData

	func _init(kind: BuildingData) -> void:
		first = kind
		data = kind.duplicate()

	## Everything that belongs to it comes along. Counted from the data file, so nothing drifts.
	func stand(tiles_away: Vector2i) -> void:
		moved = tiles_away
		var by := Vector2(tiles_away)
		data.foot = first.foot + by
		data.door = first.door + by
		data.footprint.position = first.footprint.position + tiles_away
		data.room.position = first.room.position + tiles_away
		# These are only set where there is one.
		if first.keeper_at:
			data.keeper_at = first.keeper_at + by
		if first.sign_at:
			data.sign_at = first.sign_at + by

	## The ground it takes up. Nothing else may stand there.
	func space() -> Rect2i:
		if extra_reach.has_area():
			return Rect2i(data.footprint.position + extra_reach.position, extra_reach.size)
		return data.room if data.room.has_area() else data.footprint

	## What nobody can walk through now. A mended bridge only has its walls left.
	func walls() -> Array[Rect2i]:
		if not is_mended_bridge() and extra_reach.has_area():
			return [space()]
		var all := data.footprint
		if not is_mended_bridge():
			return [all]
		var left := Rect2i(all.position, Vector2i(data.deck.position.x - all.position.x, all.size.y))
		var right := Rect2i(data.deck.end.x, all.position.y, all.end.x - data.deck.end.x, all.size.y)
		return [left, right]

	## Only ground to walk on now, with nothing left to do there.
	func is_mended_bridge() -> bool:
		return data.job == BuildingData.Job.BRIDGE and stage == Stage.BUILT

	func still_needs(what: StringName) -> int:
		return data.needs[what] - given.get(what, 0)

	func has_all_it_needs() -> bool:
		return data.needs.keys().all(func(what: StringName) -> bool: return still_needs(what) <= 0)

	## Where she and whoever works there have to be able to walk.
	func ways() -> PackedVector2Array:
		return [data.door, data.keeper_at] if data.keeper_at else [data.door]

	func is_ripe() -> bool:
		return is_planted and left <= 0

	## 0 to 1.
	func growth() -> float:
		return 1 - left / data.grow_sec if is_planted else 0.0


class Order:
	var from: StringName
	## In the order of Catalog.items().
	var needs: Dictionary[StringName, int] = {}
	var bricks := 0
	var stars := 0

	## Why they ask, for the first thing on the card.
	func reason() -> String:
		return Catalog.item(needs.keys()[0]).reasons[from]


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
## Families who have come home. With one of them here, friends ask for what Expeditions bring.
var home: Array[StringName] = []
## By the id of a wish, once she gave something for it: {"given": how many of each, "done": whether it came true}.
var wishes: Dictionary[StringName, Dictionary] = {}
var random := RandomNumberGenerator.new()

var _ground := AcademyGround.new(Catalog.map)
## Where Floppy can walk now, or empty until somebody asks.
var _reached := PackedByteArray()


func _init(academy_data: AcademyData) -> void:
	data = academy_data
	for kind in Catalog.buildings():
		var spot := Spot.new(kind)
		if kind.starts_built:
			spot.stage = Stage.BUILT
		spots.append(spot)
	_lay_ground()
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
				if one.is_mended_bridge():
					_lay_ground()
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
	return AcademyWalker.new(_ground.grid)


## The place whose door she is standing at, or null. Nobody has a use for a mended bridge but to cross it.
func spot_at(point: Vector2) -> Spot:
	var closest: Spot
	var least := data.door_reach
	for one in spots:
		if one.is_mended_bridge():
			continue
		var far := one.data.door.distance_to(point)
		if far <= least:
			closest = one
			least = far
	return closest


# Moving places


## Whether a place could stand this many tiles from where it stands now. Quick enough to ask while she drags.
func fit(one: Spot, by: Vector2i) -> Fit:
	if one.data.is_fixed or not _has_room(one, by):
		return Fit.NO_ROOM
	return Fit.FITS if _keeps_ways_open(one, by) else Fit.BLOCKS_THE_WAY


func move(one: Spot, by: Vector2i) -> bool:
	if fit(one, by) != Fit.FITS:
		return false
	one.stand(one.moved + by)
	_lay_ground()
	return true


## Where it first stood the land is never in the way, whatever the map says, unless something was built onto it.
func _has_room(one: Spot, by := Vector2i.ZERO) -> bool:
	var space := one.space()
	space.position += by
	for other in spots:
		if other != one and space.intersects(other.space()):
			return false
	return one.moved + by == Vector2i.ZERO and not one.extra_reach.has_area() or _ground.is_free(space)


## This point if Floppy can walk there, or else the nearest tile where she can.
func way_near(point: Vector2) -> Vector2:
	_look_around()
	return point if _ground.is_in(_reached, point) else _ground.nearest(_reached, point)


func _look_around() -> void:
	if _reached.is_empty() or not _ground.is_in(_reached, walker.position):
		_reached = _ground.reach(walker.position, _footprints())


func _keeps_ways_open(one: Spot, by: Vector2i) -> bool:
	_look_around()
	var stood := one.moved
	one.stand(stood + by)
	var after := _ground.reach(walker.position, _footprints())
	var is_open := Array(one.ways()).all(func(point: Vector2) -> bool: return _ground.is_in(after, point))
	one.stand(stood)
	if not is_open:
		return false
	var others := _shared_ways()
	for other in spots:
		if other != one:
			others.append_array(other.ways())
	for point in others:
		if _ground.is_in(_reached, point) and not _ground.is_in(after, point):
			return false
	return true


## The plaza, and where families who came home stroll.
func _shared_ways() -> PackedVector2Array:
	var all := PackedVector2Array([Catalog.map.start])
	for mission in Catalog.expeditions():
		all.append(mission.home)
	return all


func _footprints() -> Array[Rect2i]:
	var all: Array[Rect2i] = []
	for one in spots:
		all.append_array(one.walls())
	return all


func _lay_ground() -> void:
	_ground.lay(_footprints())
	_reached.clear()


# The wings of Floppy's Cottage


## The ground the cottage takes up with its wings, from the top left corner of its footprint. They move with it.
func set_cottage_wings(local_reach: Rect2i) -> void:
	var cottage := spot(&"cottage")
	if not cottage:
		return
	cottage.extra_reach = local_reach
	_lay_ground()


## Would a wing fit here, counted the same way? The land is always looked at, even where the cottage first stood.
func can_fit_cottage_wing(local_wing: Rect2i) -> Fit:
	var cottage := spot(&"cottage")
	if not cottage:
		return Fit.NO_ROOM
	var wing := Rect2i(cottage.data.footprint.position + local_wing.position, local_wing.size)
	for other in spots:
		if other != cottage and wing.intersects(other.space()):
			return Fit.NO_ROOM
	if not _ground.is_free(wing):
		return Fit.NO_ROOM
	var before := cottage.extra_reach
	var base := before if before.has_area() else Rect2i(Vector2i.ZERO, cottage.data.footprint.size)
	# Look at the ways as they are now before the wing stands in them.
	_look_around()
	cottage.extra_reach = base.merge(local_wing)
	var is_open := _keeps_ways_open(cottage, Vector2i.ZERO)
	cottage.extra_reach = before
	return Fit.FITS if is_open else Fit.BLOCKS_THE_WAY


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


## The same with Bricks among the things it costs.
func can_afford(cost: Dictionary[StringName, int]) -> bool:
	return bricks >= cost.get(BRICKS, 0) and has_all(_items_of(cost))


## All of it, or nothing and false.
func spend(cost: Dictionary[StringName, int]) -> bool:
	if not can_afford(cost):
		return false
	bricks -= cost.get(BRICKS, 0)
	_take(_items_of(cost))
	return true


func _items_of(cost: Dictionary[StringName, int]) -> Dictionary[StringName, int]:
	var items := cost.duplicate()
	items.erase(BRICKS)
	return items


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
		# Decided here, once for all of it, so nothing has to be saved.
		var is_golden := one.data.can_be_golden and random.randf() < data.golden_chance
		var how_many := one.data.harvest * (data.golden_times if is_golden else 1)
		add(one.data.grows, how_many)
		collected.emit(one, Catalog.item(one.data.grows), how_many, is_golden)
		if one.data.second_grows and one.tier >= one.data.second_tier:
			var more := one.data.second_harvest * (data.golden_times if is_golden else 1)
			add(one.data.second_grows, more)
			collected.emit(one, Catalog.item(one.data.second_grows), more, is_golden)
		return true
	if one.ready.is_empty():
		return false
	var waiting := one.ready.duplicate()
	one.ready.clear()
	for item: StringName in waiting:
		add(item)
		collected.emit(one, Catalog.item(item), 1, false)
	return true


func can_make(one: Spot, recipe: RecipeData) -> bool:
	return one.stage == Stage.BUILT and recipe.min_tier <= one.tier and one.queue.size() < data.queue_slots and has_all(recipe.needs)


## What it can make as good as it is now.
func recipes(one: Spot) -> Array[RecipeData]:
	return Catalog.recipes(one.data.id).filter(func(recipe: RecipeData) -> bool: return recipe.min_tier <= one.tier)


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


## Everyone who can ask for things now.
func who_asks() -> Array[StringName]:
	return FRIENDS + FAMILIES.filter(func(family: StringName) -> bool: return family in home)


func _new_order() -> Order:
	var friends := who_asks()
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
	return item.wanted_after <= sent and (home or not item.from_expeditions) and _can_be_had(item)


## Where it is made stands and is good enough, and so for everything that goes into it.
func _can_be_had(item: ItemData) -> bool:
	if item.made_at:
		var place := spot(item.made_at)
		if place.stage != Stage.BUILT or place.tier < item.min_tier:
			return false
	var recipe := Catalog.recipe_for(item.id)
	return not recipe or recipe.needs.keys().all(func(part: StringName) -> bool: return _can_be_had(Catalog.item(part)))


func _order(from: StringName, needs: Dictionary[StringName, int]) -> Order:
	var order := Order.new()
	order.from = from
	# A save sorts them by name, so they are put in order here, for new and old ones alike.
	for item in Catalog.items():
		if item.id in needs:
			order.needs[item.id] = needs[item.id]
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
	return one.stage == Stage.CRACKED and one.data.job not in [BuildingData.Job.LATER, BuildingData.Job.BRIDGE] and level() >= one.data.level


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
	_send_builders(one)
	scaffolded.emit(one)
	return true


func _send_builders(one: Spot) -> void:
	one.stage = Stage.SCAFFOLD
	one.left = data.build_sec


# Mending a bridge bit by bit


## All she can do there is hear about it.
func is_for_later(one: Spot) -> bool:
	return one.data.job == BuildingData.Job.LATER or one.data.job == BuildingData.Job.BRIDGE and one.stage == Stage.CRACKED and home.is_empty()


## A cracked bridge takes what she brings once a family is home.
func is_mendable(one: Spot) -> bool:
	return one.data.job == BuildingData.Job.BRIDGE and one.stage == Stage.CRACKED and not home.is_empty()


## How many of these the next tap gives: never more than she has or it still needs.
func next_gift(one: Spot, what: StringName) -> int:
	if not is_mendable(one):
		return 0
	return _gift(one.data.gifts[what], what, one.still_needs(what))


func _gift(at_once: int, what: StringName, still_needed: int) -> int:
	return maxi(0, mini(at_once, mini(bricks if what == BRICKS else count(what), still_needed)))


func _hand_over(what: StringName, how_many: int) -> void:
	if what == BRICKS:
		bricks -= how_many
	else:
		_take({what: how_many})


func can_give(one: Spot) -> bool:
	return one.data.needs.keys().any(func(what: StringName) -> bool: return next_gift(one, what) > 0)


## What she gives stays given. The last gift brings the builders.
func give(one: Spot, what: StringName) -> bool:
	var gift := next_gift(one, what)
	if gift <= 0:
		return false
	_hand_over(what, gift)
	one.given[what] = one.given.get(what, 0) + gift
	var is_last := one.has_all_it_needs()
	if is_last:
		_send_builders(one)
	gave.emit(one, what, gift)
	if is_last:
		scaffolded.emit(one)
	return true


# Wishes of the keepers


## What the keeper of this place wishes for now, or null.
func active_wish(one: Spot) -> WishData:
	if one.stage != Stage.BUILT:
		return null
	for wish in Catalog.wishes_for(one.data.id):
		if not is_wish_done(wish) and one.tier >= wish.requires_tier and (not wish.requires_rescued or wish.requires_rescued in home):
			return wish
	return null


func is_wish_done(wish: WishData) -> bool:
	return wishes.has(wish.id) and wishes[wish.id]["done"]


func wish_given(wish: WishData, what: StringName) -> int:
	return wishes[wish.id]["given"].get(what, 0) if wishes.has(wish.id) else 0


func wish_still_needs(wish: WishData, what: StringName) -> int:
	return wish.needs[what] - wish_given(wish, what)


## How many of these the next tap gives: never more than she has or it still needs.
func next_wish_gift(wish: WishData, what: StringName) -> int:
	if active_wish(spot(wish.building)) != wish:
		return 0
	return _gift(wish.gifts[what], what, wish_still_needs(wish, what))


func can_give_wish(wish: WishData) -> bool:
	return wish.needs.keys().any(func(what: StringName) -> bool: return next_wish_gift(wish, what) > 0)


## What she gives stays given. The last gift makes it come true.
func give_wish(wish: WishData, what: StringName) -> bool:
	var gift := next_wish_gift(wish, what)
	if gift <= 0:
		return false
	_hand_over(what, gift)
	if not wishes.has(wish.id):
		wishes[wish.id] = _new_wish()
	wishes[wish.id]["given"][what] = wish_given(wish, what) + gift
	var is_last := _has_all_it_needs(wish)
	if is_last:
		_come_true(wish)
	wish_gave.emit(wish, what, gift)
	if is_last:
		wish_completed.emit(wish)
	return true


func _new_wish() -> Dictionary:
	var given: Dictionary[StringName, int] = {}
	return {"given": given, "done": false}


func _has_all_it_needs(wish: WishData) -> bool:
	return wish.needs.keys().all(func(what: StringName) -> bool: return wish_still_needs(wish, what) <= 0)


func _come_true(wish: WishData) -> void:
	wishes[wish.id]["done"] = true
	var place := spot(wish.building)
	place.tier = maxi(place.tier, wish.grants_tier)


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
			"tier": one.tier,
			"left": one.left,
			"planted": one.is_planted,
			"queue": one.queue.map(func(recipe: RecipeData) -> StringName: return recipe.id),
			"ready": one.ready,
			"decoration": one.decoration,
		}
		if one.data.needs:
			places[one.data.id]["given"] = one.given
		# One that never moved follows the data files.
		if one.moved:
			places[one.data.id]["foot"] = [one.data.foot.x, one.data.foot.y]
	return {
		"bricks": bricks,
		"stars": stars,
		"sent": sent,
		"basket": basket,
		"spare": spare,
		"places": places,
		"wishes": wishes,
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
		one.stand(_read_moved(one, place.get("foot") if place is Dictionary else null))
	_read_wishes(saved.get("wishes"))
	_send_muddled_home()
	_lay_ground()
	_read_where(saved.get("at"))
	orders.clear()
	var waiting: Variant = saved.get("orders")
	if waiting is Array:
		for order: Variant in waiting.slice(0, data.order_slots):
			var needs := _read_counts(order.get("needs") if order is Dictionary else null, Catalog.item)
			if needs and StringName(str(order.get("from"))) in who_asks():
				orders.append(_order(StringName(str(order["from"])), needs))
	fill_orders()


## How far from its first spot a place was left. Whether it fits there is only known once all of them stand.
func _read_moved(one: Spot, foot: Variant) -> Vector2i:
	if one.data.is_fixed or foot is not Array or foot.size() != 2 or foot[0] is not float or foot[1] is not float:
		return Vector2i.ZERO
	var where := Vector2(foot[0], foot[1])
	if not Rect2(Vector2.ZERO, Catalog.map.size()).has_point(where):
		return Vector2i.ZERO
	return Vector2i((where - one.first.foot).round())


## Places are looked at together, so two that swapped both stay. One that can't stand where the save says goes back
## where it began, and so does whatever stands there by now.
func _send_muddled_home() -> void:
	var one := _muddled()
	while one:
		one.stand(Vector2i.ZERO)
		one = _muddled()


## A moved place that has to go back, or null when all is well.
func _muddled() -> Spot:
	var away: Array[Spot] = spots.filter(func(one: Spot) -> bool: return one.moved != Vector2i.ZERO)
	if away.is_empty():
		return null
	var at_home: Array[Spot] = spots.filter(func(one: Spot) -> bool: return one.moved == Vector2i.ZERO)
	for one in away:
		if not _ground.is_free(one.space()) or at_home.any(func(other: Spot) -> bool: return other.space().intersects(one.space())):
			return one
	for one in away:
		if not _has_room(one):
			return one
	var shut := _shut_ways()
	if shut.is_empty():
		return null
	for one in away:
		if Array(shut).any(func(point: Vector2) -> bool: return one.data.footprint.has_point(Vector2i(point))):
			return one
	for one in away:
		if Array(one.ways()).any(func(point: Vector2) -> bool: return point in shut):
			return one
	return away[-1]


## What she could reach from the plaza if every place stood where it began, and can't as they stand now.
func _shut_ways() -> PackedVector2Array:
	var beginning: Array[Rect2i] = []
	for one in spots:
		# A bridge never moves, and once it is mended the way across counts from the beginning.
		if one.is_mended_bridge():
			beginning.append_array(one.walls())
		else:
			beginning.append(one.first.footprint)
	var before := _ground.reach(Catalog.map.start, beginning)
	var now := _ground.reach(Catalog.map.start, _footprints())
	var shut := PackedVector2Array()
	for point in _shared_ways():
		if not _ground.is_in(now, point):
			shut.append(point)
	for one in spots:
		var could := _ground.is_in(before, one.first.door)
		for point in one.ways():
			if could and not _ground.is_in(now, point):
				shut.append(point)
	return shut


## Where she stood, or the plaza if she couldn't have walked there.
func _read_where(at: Variant) -> void:
	walker.position = Catalog.map.start
	if at is Array and at.size() == 2 and at[0] is float and at[1] is float:
		var where := Vector2(at[0], at[1])
		if Rect2(Vector2.ZERO, Catalog.map.size()).has_point(where) and walker.can_reach(where):
			walker.position = where


## Never more than a wish needs. One that has everything came true, and then its place is as good as that.
func _read_wishes(saved: Variant) -> void:
	wishes.clear()
	for wish in Catalog.wishes():
		var read: Variant = saved.get(String(wish.id)) if saved is Dictionary else null
		if read is not Dictionary:
			continue
		var given := _read_counts(read.get("given"), func(what: StringName) -> bool: return wish.needs.has(what))
		var is_done: bool = read.get("done") is bool and read["done"]
		for what in wish.needs:
			if is_done:
				given[what] = wish.needs[what]
			elif given.get(what, 0) > 0:
				given[what] = mini(given[what], wish.needs[what])
			else:
				given.erase(what)
		if given.is_empty():
			continue
		wishes[wish.id] = {"given": given, "done": false}
		if _has_all_it_needs(wish):
			_come_true(wish)


func _read_place(one: Spot, place: Dictionary) -> void:
	var tier: Variant = place.get("tier")
	one.tier = maxi(1, int(tier)) if tier is float else 1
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
	_read_given(one, place.get("given"))


## Never more than it needs. Once the builders are there it has everything, and with everything they come.
func _read_given(one: Spot, given: Variant) -> void:
	if one.data.needs.is_empty():
		return
	one.given.clear()
	for what in one.data.needs:
		var count_given: Variant = given.get(String(what)) if given is Dictionary else null
		var most := one.data.needs[what]
		if one.stage != Stage.CRACKED:
			one.given[what] = most
		elif count_given is float and count_given >= 1:
			one.given[what] = int(minf(count_given, most))
	if one.stage == Stage.CRACKED and one.has_all_it_needs():
		_send_builders(one)


## `find` looks up an id, and gives null for one the game doesn't know.
func _read_counts(saved: Variant, find: Callable) -> Dictionary[StringName, int]:
	var read: Dictionary[StringName, int] = {}
	if saved is Dictionary:
		for id: Variant in saved:
			if find.call(StringName(str(id))) and saved[id] is float and saved[id] > 0:
				read[StringName(str(id))] = int(saved[id])
	return read
