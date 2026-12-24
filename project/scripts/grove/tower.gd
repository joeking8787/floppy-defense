class_name Tower
extends RefCounted
## A Lumari on a tower stone, for one battle. It has no name and goes home when the battle ends.

var kind: FamiliarData
## Counts from 1.
var tier := 1
var glow := Lumari.Rarity.COMMON
## From a wishing star, or null.
var shimmer: WeatherData
var stone := 0
## Stardust paid for it so far.
var spent := 0
## Null for a kind that stays on its stone. Otherwise where it steps onto the path.
var grip: Grip

## Until it has stepped out of its portal-egg.
var hatching_left := 0.0
var cooldown := 0.0
var asleep_left := 0.0


func _init(of_kind: FamiliarData, on_stone: int, with_glow := Lumari.Rarity.COMMON) -> void:
	kind = of_kind
	stone = on_stone
	glow = with_glow
	if kind.holds:
		grip = Grip.new(kind.holds, kind.puff)


## Blight taken off by one sparkle.
func power() -> float:
	var balance := Catalog.balance
	return kind.power * balance.tier_power[tier - 1] * (1 + balance.glow_power[glow]) * (shimmer.shimmer_power if shimmer else 1.0)


func can_fight() -> bool:
	return hatching_left <= 0 and asleep_left <= 0 and not (grip and grip.dizzy_left > 0)


## The price of its next tier, or 0 when it is fully grown.
func grow_price() -> int:
	return kind.tier_prices[tier] if tier < kind.tier_prices.size() else 0


## Stardust that comes back when it goes home.
func refund() -> int:
	return roundi(spent * Catalog.balance.send_home_share)


func color() -> Color:
	return Lumari.RARITY_COLORS[glow]


func to_save() -> Dictionary:
	return {"kind": String(kind.id), "stone": stone, "tier": tier, "spent": spent, "shimmer": String(shimmer.shimmer_id) if shimmer else ""}
