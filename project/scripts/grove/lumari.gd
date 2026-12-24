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
## Its glow from a wishing star, or null. It is only ever replaced by a stronger one.
var shimmer: WeatherData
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
	return kind.power * Catalog.balance.rarity_power[rarity] * (1 + Catalog.balance.level_power * (level - 1)) * _shimmer_power()


## Blight taken off each second when it has enough to aim at: one number to compare Lumari by.
func strength() -> float:
	return power() * kind.target_count / kind.attack_interval


## The share it adds to the Stardust Floppy scoops up, cheering from a nest.
func cheer() -> float:
	return Catalog.balance.cheer_share[rarity] * level * _shimmer_power()


## False when it has this shimmer already, or one just as strong.
func can_take(offered: WeatherData) -> bool:
	return offered != null and offered.shimmer_power > _shimmer_power()


func take(offered: WeatherData) -> bool:
	if not can_take(offered):
		return false
	shimmer = offered
	return true


func is_fully_grown() -> bool:
	return level > Catalog.balance.level_prices.size()


func rarity_name() -> String:
	return RARITY_NAMES[rarity]


func color() -> Color:
	return RARITY_COLORS[rarity]


## How the collection book files it.
func page() -> String:
	return "%s:%d" % [kind.id, rarity]


## The page for its shimmer, or empty.
func shimmer_page() -> String:
	return "%s:%s" % [kind.id, shimmer.shimmer_id] if shimmer else ""


func to_save() -> Dictionary:
	return {"kind": String(kind.id), "rarity": rarity, "level": level, "name": own_name, "stone": stone, "shimmer": String(shimmer.shimmer_id) if shimmer else ""}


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
	lumari.shimmer = Catalog.shimmer(str(saved.get("shimmer", "")))
	return lumari


func _shimmer_power() -> float:
	return shimmer.shimmer_power if shimmer else 1.0
