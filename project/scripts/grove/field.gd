class_name Field
extends RefCounted
## The rules of the grid in the middle of the grove, with no drawing in them.
##
## Corrupted Familiars come out of the portal and take the shortest way to the Cozy Nook.
## Eggs, Familiars and hedges each fill a space, so placing them bends that way.
## Signals say what happened so the scene can show it.

signal arrived(walker: Walker)
signal sparkle_sent(familiar: Planted, walker: Walker)
signal sparkle_landed(walker: Walker)
## The Blight is gone. The friend waits in a bubble.
signal cleansed(walker: Walker, bubble: Bubble)
## Nobody picked the bubble up, so the friend went home alone.
signal floated_home(bubble: Bubble)
## It got to the Cozy Nook. It drifts back through the portal: nothing is lost.
signal reached_nook(walker: Walker)
signal hatched(familiar: Planted)
signal wave_started(number: int)
signal wave_finished(number: int, safe: bool)
## Something was put down, moved or picked up.
signal changed

enum Answer { YES, TAKEN, BUSY, BLOCKS_THE_WAY }

const COLS := 8
const ROWS := 6
const ENTRY := Vector2i(7, 1)
const EXIT := Vector2i(0, 3)
const PORTAL := ENTRY + Vector2i.RIGHT
const NOOK := EXIT + Vector2i.LEFT
const NOWHERE := Vector2i(-9, -9)
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT]
const EPSILON := 1e-6


## A Familiar on the field, or its egg until it hatches.
class Planted:
	var data: FamiliarData
	var space := NOWHERE
	var hatch_sec := 0.0
	var hatch_left := 0.0
	var cooldown := 0.0
	var own_name := ""

	func is_egg() -> bool:
		return hatch_left > 0


## A corrupted Familiar on its way between two spaces.
class Walker:
	var friend: Friend
	var from := PORTAL
	var to := ENTRY
	## How far it is from `from` to `to`, 0 to 1.
	var along := 0.0
	var blight := 0.0
	var max_blight := 0.0
	var slow_percent := 0.0
	var slow_left := 0.0

	## In spaces: the middle of space (2, 1) is (2, 1).
	func position() -> Vector2:
		return Vector2(from).lerp(to, along)


class Bubble:
	var friend: Friend
	var position: Vector2
	var left := 0.0


class Sparkle:
	var walker: Walker
	var data: FamiliarData
	var left := 0.0


var balance: BalanceData
var familiars: Array[Planted] = []
var hedges: Array[Vector2i] = []
var walkers: Array[Walker] = []
var bubbles: Array[Bubble] = []
var sparkles: Array[Sparkle] = []
var random := RandomNumberGenerator.new()

## The wave being sent, or the next one during a rest.
var wave := 1
var resting := true
var rest_left := 0.0

var _to_send := 0
var _until_arrival := 0.0
var _all_safe := true
## Steps to the Cozy Nook from every space that has a way there.
var _steps: Dictionary[Vector2i, int] = {}


func _init(with_balance: BalanceData) -> void:
	balance = with_balance
	rest_left = balance.wave_rest_sec
	_steps = _measure()


func step(delta: float) -> void:
	_hatch(delta)
	_send_wave(delta)
	_walk(delta)
	_send_sparkles(delta)
	_land_sparkles(delta)
	_float_bubbles(delta)


# Putting things down


func familiar_at(space: Vector2i) -> Planted:
	for familiar in familiars:
		if familiar.space == space:
			return familiar
	return null


func is_open(space: Vector2i) -> bool:
	return Rect2i(0, 0, COLS, ROWS).has_point(space) and space not in hedges and not familiar_at(space)


## Whether something can go here. `moving` is a Familiar that would leave its space.
func ask(space: Vector2i, moving: Planted = null) -> Answer:
	if not is_open(space) or space == ENTRY or space == EXIT:
		return Answer.TAKEN
	var steps := _measure(space, moving.space if moving else NOWHERE)
	if ENTRY not in steps:
		return Answer.BLOCKS_THE_WAY
	for walker in walkers:
		if space == walker.from or space == walker.to:
			return Answer.BUSY
		if walker.to != NOOK and walker.to not in steps:
			return Answer.BLOCKS_THE_WAY
	return Answer.YES


func plant(data: FamiliarData, space: Vector2i, hatch_sec: float) -> Planted:
	if ask(space) != Answer.YES:
		return null
	var familiar := Planted.new()
	familiar.data = data
	familiar.space = space
	familiar.hatch_sec = hatch_sec
	familiar.hatch_left = hatch_sec
	familiars.append(familiar)
	_rearranged()
	return familiar


func move(familiar: Planted, space: Vector2i) -> bool:
	if ask(space, familiar) != Answer.YES:
		return false
	familiar.space = space
	_rearranged()
	return true


func add_hedge(space: Vector2i) -> bool:
	if ask(space) != Answer.YES:
		return false
	hedges.append(space)
	_rearranged()
	return true


func remove_hedge(space: Vector2i) -> bool:
	if space not in hedges:
		return false
	hedges.erase(space)
	_rearranged()
	return true


## The way corrupted Familiars will take, from the portal to the Cozy Nook.
func route() -> Array[Vector2i]:
	var way: Array[Vector2i] = [PORTAL, ENTRY]
	while way[-1] != NOOK:
		way.append(_next(way[-2], way[-1]))
	return way


# Waves


## Nobody comes until there is a Familiar to help them.
func is_waiting_for_a_familiar() -> bool:
	return resting and not familiars.any(func(familiar: Planted) -> bool: return not familiar.is_egg())


func start_wave() -> void:
	if not resting or is_waiting_for_a_familiar():
		return
	resting = false
	_all_safe = true
	_to_send = mini(balance.wave_size_max, balance.wave_size_start + balance.wave_size_step * (wave - 1))
	_until_arrival = 0
	wave_started.emit(wave)


func arrive(friend: Friend) -> Walker:
	var walker := Walker.new()
	walker.friend = friend
	walker.blight = friend.kind.base_blight * pow(1 + balance.wave_blight_growth, wave - 1)
	if friend.big:
		walker.blight *= balance.big_multiplier
	walker.max_blight = walker.blight
	walkers.append(walker)
	arrived.emit(walker)
	return walker


## Those a Familiar can help, closest to the Cozy Nook first.
func in_reach(familiar: Planted) -> Array[Walker]:
	var reach := familiar.data.reach_spaces
	var found := walkers.filter(
		func(walker: Walker) -> bool:
			return (
				walker.from != PORTAL
				and (familiar.data.reaches_everywhere() or walker.position().distance_to(familiar.space) <= reach)
			)
	)
	found.sort_custom(func(a: Walker, b: Walker) -> bool: return _steps_left(a) < _steps_left(b))
	return found


func add_bubble(friend: Friend, position: Vector2) -> Bubble:
	var bubble := Bubble.new()
	bubble.friend = friend
	bubble.position = position
	bubble.left = balance.bubble_sec
	bubbles.append(bubble)
	return bubble


func _rearranged() -> void:
	_steps = _measure()
	changed.emit()


## Counts the steps to the Cozy Nook from everywhere, as if `filled` were taken and `freed` were empty.
func _measure(filled := NOWHERE, freed := NOWHERE) -> Dictionary[Vector2i, int]:
	var steps: Dictionary[Vector2i, int] = {EXIT: 1}
	var edge: Array[Vector2i] = [EXIT]
	while edge:
		var here: Vector2i = edge.pop_front()
		for side in SIDES:
			var next := here + side
			if next not in steps and next != filled and (next == freed or is_open(next)):
				steps[next] = steps[here] + 1
				edge.append(next)
	return steps


## Keeps going straight when that is just as short, so the way has few corners.
func _next(from: Vector2i, here: Vector2i) -> Vector2i:
	if here == EXIT:
		return NOOK
	for side: Vector2i in [here - from] + SIDES:
		if _steps.get(here + side, 0) == _steps[here] - 1 and here + side in _steps:
			return here + side
	return here


func _steps_left(walker: Walker) -> float:
	return _steps.get(walker.to, 0) + 1 - walker.along


func _hatch(delta: float) -> void:
	for familiar in familiars:
		if familiar.is_egg():
			familiar.hatch_left = maxf(0, familiar.hatch_left - delta)
			if not familiar.is_egg():
				hatched.emit(familiar)


func _send_wave(delta: float) -> void:
	if resting:
		if is_waiting_for_a_familiar():
			return
		rest_left -= delta
		if rest_left <= 0:
			start_wave()
		return
	if _to_send == 0:
		if walkers.is_empty():
			_finish_wave()
		return
	_until_arrival -= delta
	if _until_arrival > EPSILON:
		return
	_until_arrival += maxf(balance.spawn_interval_min, balance.spawn_interval_start - balance.spawn_interval_step * (wave - 1))
	_to_send -= 1
	arrive(_pick_friend())


func _finish_wave() -> void:
	resting = true
	rest_left = balance.wave_rest_sec
	wave += 1
	wave_finished.emit(wave - 1, _all_safe)


func _pick_friend() -> Friend:
	var kinds := Catalog.enemy_ids().map(Catalog.enemy).filter(func(kind: EnemyData) -> bool: return kind.first_wave <= wave)
	# A kind that has just turned up leads its first wave.
	var new_kinds := kinds.filter(func(kind: EnemyData) -> bool: return kind.first_wave == wave and wave > 1)
	var kind: EnemyData = new_kinds[0] if new_kinds and _to_send % 3 == 0 else kinds[random.randi_range(0, kinds.size() - 1)]
	return Friend.new(kind, wave > 1 and random.randf() < balance.big_chance, wave > 1 and random.randf() < balance.shimmer_chance)


func _walk(delta: float) -> void:
	for walker: Walker in walkers.duplicate():
		walker.along += delta / walker.friend.kind.sec_per_space * (1 - walker.slow_percent)
		if walker.slow_percent > 0:
			walker.slow_left -= delta
			if walker.slow_left <= EPSILON:
				walker.slow_percent = 0
		if walker.along < 1:
			continue
		if walker.to == NOOK:
			walkers.erase(walker)
			_all_safe = false
			reached_nook.emit(walker)
			continue
		walker.along -= 1
		var next := _next(walker.from, walker.to)
		walker.from = walker.to
		walker.to = next


func _send_sparkles(delta: float) -> void:
	for familiar in familiars:
		if familiar.is_egg():
			continue
		familiar.cooldown = maxf(0, familiar.cooldown - delta)
		if familiar.cooldown > EPSILON:
			continue
		var close := in_reach(familiar)
		if close.is_empty():
			continue
		familiar.cooldown = familiar.data.attack_interval
		for i in familiar.data.target_count:
			var sparkle := Sparkle.new()
			sparkle.walker = close[i % close.size()]
			sparkle.data = familiar.data
			sparkle.left = balance.sparkle_flight_sec
			sparkles.append(sparkle)
			sparkle_sent.emit(familiar, sparkle.walker)


func _land_sparkles(delta: float) -> void:
	for sparkle in sparkles:
		sparkle.left -= delta
		var walker := sparkle.walker
		if sparkle.left > EPSILON or walker not in walkers:
			continue
		walker.blight = maxf(0, walker.blight - sparkle.data.power)
		if sparkle.data.slow_percent > 0:
			walker.slow_percent = sparkle.data.slow_percent
			walker.slow_left = sparkle.data.slow_duration
		sparkle_landed.emit(walker)
		if walker.blight <= 0:
			walkers.erase(walker)
			cleansed.emit(walker, add_bubble(walker.friend, walker.position()))
	sparkles = sparkles.filter(func(sparkle: Sparkle) -> bool: return sparkle.left > EPSILON)


func _float_bubbles(delta: float) -> void:
	for bubble: Bubble in bubbles.duplicate():
		bubble.left -= delta
		if bubble.left <= 0:
			bubbles.erase(bubble)
			floated_home.emit(bubble)
