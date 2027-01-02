class_name OlderSaves
## Brings an older save up to date, one version at a time. The numbers here are from the games those saves were made
## with, so they never change.

## What Lumari levels and tower stones cost in versions 3 to 5.
const LEVEL_PRICES: Array[int] = [40, 100, 250, 600]
const STONE_PRICES: Array[int] = [300, 700, 1500]
const STARTING_STONES := 3
## Chances of Common, Rare, Epic and Legendary for the luck of an egg. A first egg was -1 and a Dragon's was -2.
const EGG_LUCK: Dictionary[int, Vector4] = {
	-2: Vector4(0, 0, 0.75, 0.25),
	-1: Vector4(0, 1, 0, 0),
	0: Vector4(0.75, 0.22, 0.03, 0),
	1: Vector4(0.55, 0.35, 0.09, 0.01),
	2: Vector4(0.4, 0.4, 0.16, 0.04),
}
const STARDUST_PER_BRICK := 50
const MOST_BRICKS := 100
## The most Bricks for the friends rescued in the first game of all, one for each.
const MOST_THANKS := 20


static func migrate(saved: Dictionary, newest: int) -> Dictionary:
	if saved["save_version"] < 3:
		return _start_afresh(saved, newest)
	if saved["save_version"] < 4:
		# Before Glow Weather an egg was only its luck, and no Lumari had a shimmer.
		saved["eggs"] = saved.get("eggs", []).map(func(luck: Variant) -> Dictionary: return {"luck": luck, "shimmer": ""})
		for one: Variant in saved["lumari"]:
			if one is Dictionary:
				one["shimmer"] = ""
		saved["save_version"] = 4.0
	if saved["save_version"] < 5:
		# Before the Academy: everything there is still cracked, and the basket is empty.
		saved["academy"] = {}
		saved["joystick"] = false
		saved["save_version"] = 5.0
	if saved["save_version"] < 6:
		_move_to_battle_maps(saved)
		saved["save_version"] = 6.0
	if saved["save_version"] < 7:
		# Before garden plots there was nothing to decorate with. What can be rebuilt now was still cracked.
		saved["academy"] = saved.get("academy", {})
		saved["academy"]["spare"] = {}
		saved["save_version"] = 7.0
	if saved["save_version"] < 8:
		# Before Expeditions no family had come home, and dinosaurs are gentle until she says otherwise.
		saved["expedition"] = {}
		saved["rescued"] = []
		saved["gentle"] = true
		saved["helps_themselves"] = true
		saved["save_version"] = 8.0
	if saved["save_version"] < 9:
		# Before there were three games, nobody wrote down when one was last played.
		saved["academy"] = saved.get("academy", {})
		saved["played_at"] = 0.0
		saved["save_version"] = 9.0
	if saved["save_version"] < 10:
		# Before the big grid nobody wrote down where Floppy stood. The old map is gone, so she starts on the plaza.
		saved["academy"] = saved.get("academy", {})
		saved["academy"]["at"] = []
		saved["save_version"] = 10.0
	if saved["save_version"] < 11:
		# Before places could be moved, each stood where the game put it. One without a foot of its own still does.
		saved["academy"] = saved.get("academy", {})
		saved["save_version"] = 11.0
	if saved["save_version"] < 12:
		# Before the West Bridge could be mended, nobody had given anything for it.
		saved["academy"] = saved.get("academy", {})
		if saved["academy"].get("places") is Dictionary and saved["academy"]["places"].get("west_bridge") is Dictionary:
			saved["academy"]["places"]["west_bridge"].merge({"stage": 0.0, "left": 0.0, "given": {}}, true)
		saved["save_version"] = 12.0
	if saved["save_version"] < 13:
		# Before she could decorate, every room was the same. Two gifts wait in the tray.
		saved["home"] = {
			"rooms": {"center": {"wall": "cream_plaster", "floor": "warm_plank", "furniture": [
				{"id": "starter_bed", "x": 1.0, "y": 0.0}, {"id": "wardrobe_chest", "x": 11.0, "y": 0.0}, {"id": "window_round_top", "x": 4.0, "y": -3.0},
			]}},
			"tray": {"braided_rug": 1.0, "moss_pot": 1.0},
			"papers": ["cream_plaster", "warm_plank"],
		}
		saved["save_version"] = 13.0
	if saved["save_version"] < 14:
		# Before the cottage had wings its one room was a bedroom.
		if saved.get("home") is Dictionary:
			saved["home"]["wings"] = []
			var rooms: Variant = saved["home"].get("rooms")
			if rooms is Dictionary and rooms.get("center") is Dictionary:
				rooms["center"]["kind"] = "bedroom"
		saved["save_version"] = 14.0
	if saved["save_version"] < 15:
		# Before there was music nobody could turn it off.
		saved["music"] = true
		saved["save_version"] = 15.0
	if saved["save_version"] < 16:
		# Before Sydney joined, everyone always came along.
		saved["stay_home"] = []
		saved["save_version"] = 16.0
	if saved["save_version"] < 17:
		# Before friends came to Clover Path, Floppy was always there alone. A battle under way goes on like that.
		if saved.get("battle") is Dictionary and saved["battle"]:
			saved["battle"]["squad"] = ["floppy"]
		# Everyone who can comes along now.
		saved["stay_home"] = []
		saved["save_version"] = 17.0
	if saved["save_version"] < 18:
		# Before keepers had wishes, every building was as it was first mended.
		saved["academy"] = saved.get("academy", {})
		saved["academy"]["wishes"] = {}
		if saved["academy"].get("places") is Dictionary:
			for place: Variant in saved["academy"]["places"].values():
				if place is Dictionary:
					place["tier"] = 1.0
		saved["save_version"] = 18.0
	return saved


## The lane game (1), and a grove that was never published (2). Their Familiars were a free test set.
static func _start_afresh(saved: Dictionary, newest: int) -> Dictionary:
	GameState.start_new_game()
	GameState.academy.bricks = mini(int(saved.get("welcomed", 0.0)), MOST_THANKS)
	var fresh: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
	fresh["save_version"] = float(newest)
	fresh["played_at"] = 0.0
	return fresh


## Before the battle maps one endless grove was guarded by Lumari she kept and raised. They become friends in the
## Book, the eggs that were waiting hatch there too, and her Stardust becomes Bricks.
static func _move_to_battle_maps(saved: Dictionary) -> void:
	var random := RandomNumberGenerator.new()
	var friends: Array = saved["lumari"].duplicate()
	var stardust := int(saved.get("stardust", 0.0))
	for one: Variant in friends:
		if one is Dictionary:
			for level in clampi(int(one.get("level", 1)) - 1, 0, LEVEL_PRICES.size()):
				stardust += LEVEL_PRICES[level]
	for stone in clampi(int(saved.get("open_stones", 0.0)) - STARTING_STONES, 0, STONE_PRICES.size()):
		stardust += STONE_PRICES[stone]
	# A kind she had just paid for was promised to the next egg.
	var next_kinds: Array = saved.get("promised", []).duplicate()
	var kinds: Array = saved.get("kinds", [])
	var found: Array = saved.get("found", [])
	for egg: Variant in saved.get("eggs", []):
		if egg is not Dictionary:
			continue
		var kind: Variant = next_kinds.pop_front() if next_kinds else kinds[random.randi() % kinds.size()] if kinds else "twinkle"
		var luck: Vector4 = EGG_LUCK.get(int(egg.get("luck", 0)), EGG_LUCK[0])
		var rarity := random.rand_weighted(PackedFloat32Array([luck.x, luck.y, luck.z, luck.w]))
		friends.append({"kind": kind, "rarity": float(rarity), "name": "", "shimmer": egg.get("shimmer", "")})
		for page: String in ["%s:%d" % [kind, rarity], "%s:%s" % [kind, egg["shimmer"]] if egg.get("shimmer") else ""]:
			if page and page not in found:
				found.append(page)
	saved["friends"] = friends
	saved["found"] = found
	saved["moved_bricks"] = float(mini(stardust / STARDUST_PER_BRICK, MOST_BRICKS))
	var academy: Dictionary = saved.get("academy", {})
	academy["bricks"] = float(academy.get("bricks", 0.0)) + saved["moved_bricks"]
	saved["academy"] = academy
	# The first steps are new, so she is shown them again.
	saved["lesson"] = 0.0
	for gone: String in ["lumari", "eggs", "promised", "open_stones", "stardust", "wave", "guard_mode"]:
		saved.erase(gone)
