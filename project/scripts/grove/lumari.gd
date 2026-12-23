class_name Lumari
extends RefCounted
## One hatched Lumari: what it is, how strong it has grown and where it is.

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

const RARITY_NAMES: Array[String] = ["Common", "Rare", "Epic", "Legendary"]
const RARITY_COLORS: Array[Color] = [Color("7fd068"), Color("5fb0f0"), Color("b07cf0"), Color("ffc83d")]
const RESTING := -1

var kind: FamiliarData
var rarity := Rarity.COMMON
var level := 1
## The name she gave this one, or empty.
var own_name := ""
## The tower stone it guards, or RESTING.
var stone := RESTING

# Only used during a wave.
var cooldown := 0.0
var asleep_left := 0.0


func _init(of_kind: FamiliarData, with_rarity := Rarity.COMMON) -> void:
	kind = of_kind
	rarity = with_rarity


## Blight taken off by one sparkle.
func power() -> float:
	return kind.power * Catalog.balance.rarity_power[rarity] * (1 + Catalog.balance.level_power * (level - 1))


## Blight taken off each second when it has enough to aim at: one number to compare Lumari by.
func strength() -> float:
	return power() * kind.target_count / kind.attack_interval


## The share it adds to the Stardust Floppy scoops up, cheering from a nest.
func cheer() -> float:
	return Catalog.balance.cheer_share[rarity] * level


func is_fully_grown() -> bool:
	return level > Catalog.balance.level_prices.size()


func rarity_name() -> String:
	return RARITY_NAMES[rarity]


func color() -> Color:
	return RARITY_COLORS[rarity]


## How the collection book files it.
func page() -> String:
	return "%s:%d" % [kind.id, rarity]


func to_save() -> Dictionary:
	return {"kind": String(kind.id), "rarity": rarity, "level": level, "name": own_name, "stone": stone}


## Returns null when the save names a kind the game doesn't know.
static func from_save(saved: Variant) -> Lumari:
	if saved is not Dictionary:
		return null
	var known := Catalog.familiar(str(saved.get("kind")))
	if not known:
		return null
	var lumari := Lumari.new(known, clampi(int(saved.get("rarity", 0)), 0, Rarity.LEGENDARY) as Rarity)
	lumari.level = clampi(int(saved.get("level", 1)), 1, Catalog.balance.level_prices.size() + 1)
	lumari.own_name = str(saved.get("name", ""))
	lumari.stone = int(saved.get("stone", RESTING))
	return lumari
