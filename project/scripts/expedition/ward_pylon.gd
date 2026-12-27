class_name WardPylon
extends RefCounted
## One Blight Portal and the Ward Pylon that closes it, with no drawing. The Expedition decides who steps out where.
##
## Cakey and Cakey build the pylon in `build_sec`, and nothing slows them down. Meanwhile dinosaurs come out in groups.

enum Stage { OPEN, BUILDING, SHUT }


## Some dinosaurs of one kind that step out one after another.
class Group:
	var kind: EnemyData
	var count := 0
	## When the portal starts to swirl for them, in seconds since the pylon was placed.
	var at := 0.0


class Arrival:
	var kind: EnemyData
	var at := 0.0


## The middle of the portal.
var at: Vector2
var index := 0
var stage := Stage.OPEN
## Where the pylon and its builders stand, once it is placed.
var stand: Vector2
## What the builders have left before everyone goes home.
var puff := 0.0
## Since the pylon was placed.
var seconds := 0.0

var _map: ExpeditionData
var _groups: Array[Group] = []
var _arrivals: Array[Arrival] = []


func _init(map: ExpeditionData, number: int, middle: Vector2) -> void:
	_map = map
	index = number
	at = middle


func place(where: Vector2, gap_sec: float) -> void:
	stage = Stage.BUILDING
	stand = where
	puff = _map.builders_puff
	seconds = 0
	_plan(gap_sec)


func shut() -> void:
	stage = Stage.SHUT
	_groups.clear()
	_arrivals.clear()


func is_building() -> bool:
	return stage == Stage.BUILDING


func is_built() -> bool:
	return seconds >= _map.build_sec


## How much of the pylon is done, from 0 to 1.
func share() -> float:
	return 1.0 if stage == Stage.SHUT else clampf(seconds / _map.build_sec, 0, 1)


## How much puff the builders have left, from 0 to 1.
func puff_share() -> float:
	return puff / _map.builders_puff


## The groups the portal starts to swirl for now. Each is told only once.
func take_groups() -> Array[Group]:
	var now: Array[Group] = []
	while _groups and _groups[0].at <= seconds:
		now.append(_groups.pop_front())
	return now


## Who steps out now. Each is told only once.
func take_arrivals() -> Array[EnemyData]:
	var now: Array[EnemyData] = []
	while _arrivals and _arrivals[0].at <= seconds:
		now.append(_arrivals.pop_front().kind)
	return now


## Reads this portal's line. Whoever would be too late to step out is left out, so the portal never swirls for nobody.
func _plan(gap_sec: float) -> void:
	_groups.clear()
	_arrivals.clear()
	var next := 0.0
	for part in _map.waves[index].split(",", false):
		var words := part.strip_edges().split(" ", false)
		if words[0] == "wait":
			next += float(words[1])
			continue
		var group := Group.new()
		group.kind = Catalog.enemy(words[1])
		group.at = next
		next += _map.swirl_sec
		for i in int(words[0]):
			if next < _map.build_sec:
				var arrival := Arrival.new()
				arrival.kind = group.kind
				arrival.at = next
				_arrivals.append(arrival)
				group.count += 1
			next += group.kind.spacing_sec
		if group.count:
			_groups.append(group)
		next += gap_sec
