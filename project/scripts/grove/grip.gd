class_name Grip
extends RefCounted
## How Floppy or a Frost Lumari holds dinosaurs: they stop beside whoever stands in their way, until the holder
## runs out of puff, sits down dizzy for a while and lets go.

var at := Vector2.ZERO
## How many at once.
var room := 1
var most_puff := 100.0
var puff := 100.0
var dizzy_left := 0.0
var held: Array[Battle.Dinosaur] = []


func _init(for_room: int, with_puff: float) -> void:
	room = for_room
	most_puff = with_puff
	puff = with_puff


## `is_ready` is false while the holder is on the move or can't hold anyone. Returns true when it just ran out of puff.
func step(delta: float, dinosaurs: Array[Battle.Dinosaur], is_ready: bool, balance: BalanceData) -> bool:
	if dizzy_left > 0:
		dizzy_left -= delta
		if dizzy_left <= 0:
			puff = most_puff
		return false
	if not is_ready:
		let_go()
	else:
		_hold(dinosaurs, balance.hold_reach)
	if held.is_empty():
		puff = minf(most_puff, puff + most_puff / balance.catch_breath_sec * delta)
		return false
	for dinosaur in held:
		puff -= dinosaur.kind.tires * delta
	if puff > 0:
		return false
	puff = 0
	dizzy_left = balance.dizzy_sec
	let_go()
	return true


func let_go() -> void:
	for dinosaur in held:
		dinosaur.is_held = false
	held.clear()


func share() -> float:
	return puff / most_puff


func give(more: float) -> void:
	puff = minf(most_puff, puff + more)


## Up at once, with this share of their puff.
func get_up(with_share: float) -> void:
	dizzy_left = 0
	puff = most_puff * with_share


func rest() -> void:
	let_go()
	dizzy_left = 0
	puff = most_puff


func _hold(dinosaurs: Array[Battle.Dinosaur], reach: float) -> void:
	for dinosaur: Battle.Dinosaur in held.duplicate():
		# Beaten, or pushed out of reach.
		if dinosaur not in dinosaurs or dinosaur.position.distance_to(at) > reach:
			dinosaur.is_held = false
			held.erase(dinosaur)
	while held.size() < room:
		var closest: Battle.Dinosaur
		var least := reach
		for dinosaur in dinosaurs:
			var far := dinosaur.position.distance_to(at)
			if far <= least and not dinosaur.is_held and not dinosaur.kind.flies() and dinosaur.is_out():
				closest = dinosaur
				least = far
		if not closest:
			return
		closest.is_held = true
		held.append(closest)
