class_name Nook
extends RefCounted
## The Cozy Nook: her Stardust, her Lumari, the eggs in the basket and everything Sydney's camp sells.

signal earned(amount: int)

## The luck of an egg is a step in BalanceData.egg_luck, or one of these.
const FIRST_LUCK := -1
const BOSS_LUCK := -2


## Waiting to hatch.
class Egg:
	var luck := 0
	## What it will hatch with, or null. Nobody knows until it opens.
	var shimmer: WeatherData

	func to_save() -> Dictionary:
		return {"luck": luck, "shimmer": String(shimmer.shimmer_id) if shimmer else ""}


var balance: BalanceData
var stardust := 0
var lumari: Array[Lumari] = []
var eggs: Array[Egg] = []
var kinds: Array[StringName] = []
var skills: Array[StringName] = []
var open_stones := 0
## Kinds she has just opened. The next eggs hatch these first, so nobody waits for what they paid for.
var promised: Array[StringName] = []
var random := RandomNumberGenerator.new()


func _init(with_balance: BalanceData) -> void:
	balance = with_balance
	stardust = balance.starting_stardust
	open_stones = balance.starting_stones
	for kind in Catalog.familiars():
		if kind.unlock_cost == 0:
			kinds.append(kind.id)


func earn(amount: int) -> void:
	stardust += amount
	earned.emit(amount)


func spend(amount: int) -> bool:
	if stardust < amount:
		return false
	stardust -= amount
	return true


## How much the resting ones' cheering adds to the Stardust Floppy scoops up herself. It earns nothing by
## itself, so everything at Sydney's camp has to be played for.
func cheer() -> float:
	var sum := 0.0
	for one in resting():
		sum += one.cheer()
	return minf(sum, balance.most_cheer)


# Eggs


func add_egg(luck: int, shimmer: WeatherData = null) -> void:
	var egg := Egg.new()
	egg.luck = luck
	egg.shimmer = shimmer
	eggs.append(egg)


func hatch() -> Lumari:
	if eggs.is_empty():
		return null
	var egg: Egg = eggs.pop_front()
	var kind: StringName = promised.pop_front() if promised else kinds[random.randi_range(0, kinds.size() - 1)]
	var hatched := Lumari.new(Catalog.familiar(kind), _roll_rarity(egg.luck))
	hatched.shimmer = egg.shimmer
	lumari.append(hatched)
	return hatched


func chances(luck: int) -> Vector4:
	if luck == FIRST_LUCK:
		return balance.first_egg_luck
	if luck == BOSS_LUCK:
		return balance.boss_egg_luck
	return balance.egg_luck[clampi(luck, 0, balance.egg_luck.size() - 1)]


func _roll_rarity(luck: int) -> Lumari.Rarity:
	var odds := chances(luck)
	var roll := random.randf()
	for rarity in 4:
		roll -= odds[rarity]
		if roll < 0:
			return rarity as Lumari.Rarity
	return odds.max_axis_index() as Lumari.Rarity


# Who guards what


func resting() -> Array[Lumari]:
	return lumari.filter(func(one: Lumari) -> bool: return one.stone == Lumari.RESTING)


func guards() -> Array[Lumari]:
	return lumari.filter(func(one: Lumari) -> bool: return one.stone != Lumari.RESTING)


func guard_of(stone: int) -> Lumari:
	for one in lumari:
		if one.stone == stone:
			return one
	return null


## Puts a Lumari on a stone. Whoever was there takes its old place.
func place(one: Lumari, stone: int) -> bool:
	if stone < 0 or stone >= open_stones:
		return false
	var other := guard_of(stone)
	if other:
		other.stone = one.stone
	one.stone = stone
	return true


func rest(one: Lumari) -> void:
	one.stone = Lumari.RESTING


func team_strength() -> float:
	var sum := 0.0
	for one in guards():
		sum += one.strength()
	return sum


# Growing


## The price of its next level, or 0 when it is fully grown.
func level_price(one: Lumari) -> int:
	return 0 if one.is_fully_grown() else balance.level_prices[one.level - 1]


func level_up(one: Lumari) -> bool:
	if one.is_fully_grown() or not spend(level_price(one)):
		return false
	one.level += 1
	return true


## Resting ones of the same kind that could join this one.
func spares(one: Lumari) -> Array[Lumari]:
	return resting().filter(func(other: Lumari) -> bool: return other != one and other.kind == one.kind)


## The spare becomes part of it, for a free level. Its shimmer passes over when that is the stronger one.
func join(one: Lumari, spare: Lumari) -> bool:
	if one.is_fully_grown() or spare not in spares(one):
		return false
	lumari.erase(spare)
	one.take(spare.shimmer)
	one.level += 1
	return true


# Sydney's camp


func open_kind(kind: FamiliarData) -> bool:
	if kind.id in kinds or not spend(kind.unlock_cost):
		return false
	kinds.append(kind.id)
	promised.append(kind.id)
	return true


func learn(skill: SkillData) -> bool:
	if skill.id in skills or not spend(skill.cost):
		return false
	skills.append(skill.id)
	return true


## The price of the next tower stone, or 0 when they are all open.
func stone_price() -> int:
	var bought := open_stones - balance.starting_stones
	return balance.stone_prices[bought] if bought < balance.stone_prices.size() else 0


func open_stone() -> bool:
	if stone_price() == 0 or not spend(stone_price()):
		return false
	open_stones += 1
	return true
