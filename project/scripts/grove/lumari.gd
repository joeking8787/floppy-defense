class_name Lumari
extends RefCounted
## A friend in the Lumari Book, hatched and named before the battle maps. Friends live at the Academy and don't fight.
## The ones on tower stones are Tower.

## Also the lucky glow of a Tower.
enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

const RARITY_NAMES: Array[String] = ["Common", "Rare", "Epic", "Legendary"]
const RARITY_COLORS: Array[Color] = [Color("7fd068"), Color("5fb0f0"), Color("b07cf0"), Color("ffc83d")]

var kind: FamiliarData
var rarity := Rarity.COMMON
## Its glow from a wishing star, or null.
var shimmer: WeatherData
## The name she gave this one, or empty.
var own_name := ""


func _init(of_kind: FamiliarData, with_rarity := Rarity.COMMON) -> void:
	kind = of_kind
	rarity = with_rarity


func display_name() -> String:
	return own_name if own_name else kind.display_name


## "Starlit Rare"
func looks() -> String:
	return "%s %s" % [shimmer.shimmer_name, RARITY_NAMES[rarity]] if shimmer else RARITY_NAMES[rarity]


func to_save() -> Dictionary:
	return {"kind": String(kind.id), "rarity": rarity, "name": own_name, "shimmer": String(shimmer.shimmer_id) if shimmer else ""}


## Returns null when the save names a kind the game doesn't know.
static func from_save(saved: Variant) -> Lumari:
	if saved is not Dictionary:
		return null
	var known := Catalog.familiar(str(saved.get("kind")))
	if not known:
		return null
	var lumari := Lumari.new(known, clampi(int(saved.get("rarity", 0)), 0, Rarity.LEGENDARY) as Rarity)
	lumari.own_name = str(saved.get("name", ""))
	lumari.shimmer = Catalog.shimmer(str(saved.get("shimmer", "")))
	return lumari


## How the Book files a kind with a glow.
static func glow_page(of_kind: FamiliarData, glow: Rarity) -> String:
	return "%s:%d" % [of_kind.id, glow]


## How the Book files a kind with a shimmer.
static func shimmer_page(of_kind: FamiliarData, with: WeatherData) -> String:
	return "%s:%s" % [of_kind.id, with.shimmer_id]
