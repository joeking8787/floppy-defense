class_name ForayGenerator
## Makes the map of one Foray: picks a clearing, and which of its spare spots are used this time.
## The same tier and seed always make the same Foray.


static func make(tier_number: int, seed_number: int) -> ExpeditionData:
	var balance := Catalog.forays
	var tier := balance.tier(tier_number)
	var random := RandomNumberGenerator.new()
	random.seed = seed_number
	var clearing := balance.clearings[random.randi_range(0, balance.clearings.size() - 1)]
	var map: ExpeditionData = clearing.duplicate()
	map.display_name = tier.display_name
	map.number = tier_number
	map.build_sec = tier.build_sec
	map.again_bricks = tier.bricks
	map.crate_count = tier.crate_count

	var chosen: Dictionary[Vector2i, String] = {}
	var portals := _portals(clearing, random.randi_range(tier.fewest_portals, tier.most_portals), random)
	for at in portals:
		chosen[at] = "P"
	map.waves = tier.waves.slice(0, portals.size())
	var items := tier.crates.duplicate()
	_shuffle(items, random)
	map.crates = items
	for at in _spots(clearing, ExpeditionData.SPARE_CRATE, random).slice(0, items.size()):
		chosen[at] = "C"
	var beds := _spots(clearing, ExpeditionData.SPARE_DINOSAUR, random)
	for i in tier.resting.size():
		chosen[beds[i]] = ExpeditionData.DINOSAURS.find_key(tier.resting[i])
	map.rows = _write(clearing.rows, chosen)
	return map


## Spots that are far enough from the start and from each other.
static func _portals(clearing: ExpeditionData, count: int, random: RandomNumberGenerator) -> Array[Vector2i]:
	var start := Vector2i(clearing.start())
	var spots := _spots(clearing, ExpeditionData.SPARE_PORTAL, random).filter(
		func(at: Vector2i) -> bool: return Vector2(at).distance_to(start) >= Catalog.forays.least_from_start
	)
	var chosen: Array[Vector2i] = []
	if not _choose_apart(spots, count, chosen):
		push_error("The clearing %s has no room for %d portals" % [clearing.id, count])
	return chosen


## Adds spots to `chosen` until there are enough. Goes back a step when the ones it took leave no room for the rest.
static func _choose_apart(spots: Array[Vector2i], count: int, chosen: Array[Vector2i]) -> bool:
	if chosen.size() == count:
		return true
	for i in spots.size():
		var at := spots[i]
		if chosen.any(func(other: Vector2i) -> bool: return Vector2(at).distance_to(other) < Catalog.forays.least_between_portals):
			continue
		chosen.append(at)
		if _choose_apart(spots.slice(i + 1), count, chosen):
			return true
		chosen.pop_back()
	return false


## Every spot with this letter, in a new order each time.
static func _spots(clearing: ExpeditionData, letter: String, random: RandomNumberGenerator) -> Array[Vector2i]:
	var all: Array[Vector2i] = []
	for middle in clearing.places(letter):
		all.append(Vector2i(middle))
	_shuffle(all, random)
	return all


## Array.shuffle() can't be given a seed of its own.
static func _shuffle(all: Array, random: RandomNumberGenerator) -> void:
	for i in range(all.size() - 1, 0, -1):
		var other := random.randi_range(0, i)
		var kept: Variant = all[i]
		all[i] = all[other]
		all[other] = kept


## Spare spots nobody uses become grass.
static func _write(rows: PackedStringArray, chosen: Dictionary[Vector2i, String]) -> PackedStringArray:
	var written := PackedStringArray()
	for y in rows.size():
		var row := ""
		for x in rows[y].length():
			var letter := rows[y][x]
			row += chosen.get(Vector2i(x, y), "." if letter in ExpeditionData.SPARE else letter)
		written.append(row)
	return written
