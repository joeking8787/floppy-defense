class_name Friend
extends RefCounted
## A corrupted Familiar once it is itself again: in a bubble, in Floppy's arms or in a nest.

var kind: EnemyData
var big := false
var shimmer := false
## The name she gave this one, or empty.
var own_name := ""


func _init(of_kind: EnemyData, is_big := false, is_shimmer := false) -> void:
	kind = of_kind
	big = is_big
	shimmer = is_shimmer


## Stardust made each second in a nest.
func rate() -> float:
	var made := float(kind.stardust_per_sec)
	if big:
		made *= Catalog.balance.big_multiplier
	if shimmer:
		made *= Catalog.balance.shimmer_multiplier
	return made


func to_save() -> Dictionary:
	return {"kind": String(kind.id), "big": big, "shimmer": shimmer, "name": own_name}


## Returns null when the save names a kind the game doesn't know.
static func from_save(saved: Variant) -> Friend:
	if saved is not Dictionary:
		return null
	var known := Catalog.enemy(str(saved.get("kind")))
	if not known:
		return null
	var friend := Friend.new(known, saved.get("big") == true, saved.get("shimmer") == true)
	friend.own_name = str(saved.get("name", ""))
	return friend
