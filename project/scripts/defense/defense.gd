class_name Defense
extends RefCounted
## The rules of the forest paths, with no drawing in them.
##
## A corrupted Familiar's `x` counts spaces from the left edge: it arrives at COLS,
## by the portal, and drifts to 0. Signals say what happened so the scene can show it.

signal arrived(target: Corrupted)
signal sparkle_sent(familiar: Placed, target: Corrupted)
signal sparkle_landed(target: Corrupted)
signal cleansed(target: Corrupted)
## It slipped past and drifts back through the portal. Nothing is lost.
signal returned(target: Corrupted)

const ROWS := 3
const COLS := 5
const NOWHERE := Vector2i(-1, -1)
const EPSILON := 1e-6


## A defender Familiar, in the tray or on a path.
class Placed:
	var data: FamiliarData
	## Column and row on the paths, or NOWHERE while in the tray.
	var space := NOWHERE
	var cooldown := 0.0


class Corrupted:
	var data: EnemyData
	var row := 0
	var x := float(COLS)
	var blight := 0.0
	var max_blight := 0.0
	var slow_percent := 0.0
	var slow_left := 0.0


class Sparkle:
	var target: Corrupted
	var data: FamiliarData
	var left := 0.0


var balance: BalanceData
var tray: Array[Placed] = []
var familiars: Array[Placed] = []
var corrupted: Array[Corrupted] = []
var sparkles: Array[Sparkle] = []
var random := RandomNumberGenerator.new()

var _until_arrival: float
var _arrival_count := 0


func _init(with_balance: BalanceData) -> void:
	balance = with_balance
	_until_arrival = balance.spawn_interval_start


func add_to_tray(data: FamiliarData) -> Placed:
	var familiar := Placed.new()
	familiar.data = data
	tray.append(familiar)
	return familiar


func familiar_at(space: Vector2i) -> Placed:
	for familiar in familiars:
		if familiar.space == space:
			return familiar
	return null


func can_place(space: Vector2i) -> bool:
	return Rect2i(0, 0, COLS, ROWS).has_point(space) and not familiar_at(space)


## Puts a Familiar from the tray, or one already on a path, on an empty space.
func place(familiar: Placed, space: Vector2i) -> bool:
	if not can_place(space):
		return false
	if familiar in tray:
		tray.erase(familiar)
		familiars.append(familiar)
	familiar.space = space
	return true


func arrive(data: EnemyData, row: int) -> Corrupted:
	var target := Corrupted.new()
	target.data = data
	target.row = row
	target.blight = data.base_blight
	target.max_blight = data.base_blight
	corrupted.append(target)
	arrived.emit(target)
	return target


func step(delta: float) -> void:
	_send_arrivals(delta)
	_drift(delta)
	_send_sparkles(delta)
	_land_sparkles(delta)


## Corrupted Familiars this one can help, nearest first.
func in_reach(familiar: Placed) -> Array[Corrupted]:
	var from := float(familiar.space.x)
	var to := from + 1 + familiar.data.reach_spaces
	var found := corrupted.filter(
		func(target: Corrupted) -> bool:
			if target.row != familiar.space.y:
				return false
			return familiar.data.covers_whole_path() or (target.x >= from and target.x <= to)
	)
	found.sort_custom(
		func(a: Corrupted, b: Corrupted) -> bool: return absf(a.x - from - 0.5) < absf(b.x - from - 0.5)
	)
	return found


func familiars_to_save() -> Array:
	return (familiars + tray).map(
		func(familiar: Placed) -> Dictionary:
			var saved := {"kind": String(familiar.data.id)}
			if familiar.space != NOWHERE:
				saved["col"] = familiar.space.x
				saved["row"] = familiar.space.y
			return saved
	)


## Anything the save says that can't be placed waits in the tray instead of being lost.
func load_familiars(saved_familiars: Array) -> void:
	for saved: Variant in saved_familiars:
		if saved is not Dictionary:
			continue
		var data := Catalog.familiar(str(saved.get("kind")))
		if not data:
			continue
		var familiar := add_to_tray(data)
		if saved.get("col") is float and saved.get("row") is float:
			place(familiar, Vector2i(int(saved["col"]), int(saved["row"])))


func _send_arrivals(delta: float) -> void:
	if balance.arrival_order.is_empty():
		return
	_until_arrival -= delta
	if _until_arrival > EPSILON:
		return
	_until_arrival += balance.spawn_interval_start
	var kind := balance.arrival_order[_arrival_count % balance.arrival_order.size()]
	_arrival_count += 1
	arrive(Catalog.enemy(kind), random.randi_range(0, ROWS - 1))


func _drift(delta: float) -> void:
	for target: Corrupted in corrupted.duplicate():
		target.x -= delta / target.data.sec_per_space * (1.0 - target.slow_percent)
		if target.slow_percent > 0:
			target.slow_left -= delta
			if target.slow_left <= EPSILON:
				target.slow_percent = 0.0
		if target.x <= 0:
			corrupted.erase(target)
			returned.emit(target)


func _send_sparkles(delta: float) -> void:
	for familiar in familiars:
		familiar.cooldown = maxf(0.0, familiar.cooldown - delta)
		if familiar.cooldown > EPSILON:
			continue
		var nearest := in_reach(familiar)
		if nearest.is_empty():
			continue
		familiar.cooldown = familiar.data.attack_interval
		for i in familiar.data.target_count:
			var sparkle := Sparkle.new()
			sparkle.target = nearest[i % nearest.size()]
			sparkle.data = familiar.data
			sparkle.left = balance.sparkle_flight_sec
			sparkles.append(sparkle)
			sparkle_sent.emit(familiar, sparkle.target)


func _land_sparkles(delta: float) -> void:
	for sparkle in sparkles:
		sparkle.left -= delta
		var target := sparkle.target
		if sparkle.left > EPSILON or target not in corrupted:
			continue
		target.blight = maxf(0.0, target.blight - sparkle.data.power)
		if sparkle.data.slow_percent > 0:
			target.slow_percent = sparkle.data.slow_percent
			target.slow_left = sparkle.data.slow_duration
		sparkle_landed.emit(target)
		if target.blight <= 0:
			corrupted.erase(target)
			cleansed.emit(target)
	sparkles = sparkles.filter(func(sparkle: Sparkle) -> bool: return sparkle.left > EPSILON)
