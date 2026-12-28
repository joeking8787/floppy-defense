class_name AcademyGround
extends RefCounted
## The ground of one game's Academy: where places may stand, and where people can walk around them.
## The land is the same in every game. What stands on it isn't, so each game has a walking grid of its own.

## On a bridge people walk, but nothing may stand there.
enum Land { FREE, BRIDGE, WALL }

const OPEN := 0
const CLOSED := 1
const REACHED := 2
const BRIDGE_LETTERS := "=-"

## A tile's kind of land, row by row, with an edge of wall around the world so nothing has to look past it.
static var _land := PackedByteArray()
## The same tiles, open or closed, before anything is built.
static var _bare := PackedByteArray()

## What everybody walking about shares.
var grid := Walker.make_grid(Rect2i(Vector2i.ZERO, Catalog.map.size()), 1.0, Vector2(0.5, 0.5))

var _walls := PackedByteArray()


func _init() -> void:
	_walls.resize(_size())


## Closes the ground under these, and opens it again where something stood before.
func lay(footprints: Array[Rect2i]) -> void:
	var walls := _walls_with(footprints)
	var world := Catalog.map.size()
	for y in world.y:
		var row := _index(Vector2i(0, y))
		for x in world.x:
			if walls[row + x] != _walls[row + x]:
				grid.set_point_solid(Vector2i(x, y), walls[row + x] == CLOSED)
	_walls = walls


## Nothing of the land is in the way here. It doesn't know about other places.
static func is_free(space: Rect2i) -> bool:
	if not Rect2i(Vector2i.ZERO, Catalog.map.size()).encloses(space):
		return false
	_read_land()
	for y in range(space.position.y, space.end.y):
		for x in range(space.position.x, space.end.x):
			if _land[_index(Vector2i(x, y))] != Land.FREE:
				return false
	return true


## Every tile somebody at this point could walk to if these stood on the ground. One look at the whole Academy is
## much quicker than a path to each door. Read it with `is_in`.
static func reach(from: Vector2, footprints: Array[Rect2i]) -> PackedByteArray:
	var tiles := _walls_with(footprints)
	var wide := _wide()
	var waiting := PackedInt32Array()
	if Rect2(Vector2.ZERO, Catalog.map.size()).has_point(from):
		waiting.append(_index(Vector2i(from)))
	while waiting:
		var left := waiting[-1]
		waiting.remove_at(waiting.size() - 1)
		if tiles[left] != OPEN:
			continue
		# A whole row at a time. Nobody squeezes between two corners, so only straight steps count.
		while tiles[left - 1] == OPEN:
			left -= 1
		var above_was_open := false
		var below_was_open := false
		while tiles[left] == OPEN:
			tiles[left] = REACHED
			var above_is_open := tiles[left - wide] == OPEN
			if above_is_open and not above_was_open:
				waiting.append(left - wide)
			above_was_open = above_is_open
			var below_is_open := tiles[left + wide] == OPEN
			if below_is_open and not below_was_open:
				waiting.append(left + wide)
			below_was_open = below_is_open
			left += 1
	return tiles


static func is_in(reached: PackedByteArray, point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, Catalog.map.size()).has_point(point) and reached[_index(Vector2i(point))] == REACHED


## The middle of the nearest tile that was reached, or the point itself if none was.
static func nearest(reached: PackedByteArray, point: Vector2) -> Vector2:
	var closest := point
	var least := INF
	var world := Catalog.map.size()
	for y in world.y:
		var row := _index(Vector2i(0, y))
		for x in world.x:
			if reached[row + x] != REACHED:
				continue
			var middle := Vector2(x + 0.5, y + 0.5)
			var far := middle.distance_squared_to(point)
			if far < least:
				least = far
				closest = middle
	return closest


static func _walls_with(footprints: Array[Rect2i]) -> PackedByteArray:
	_read_land()
	var walls := _bare.duplicate()
	var world := Rect2i(Vector2i.ZERO, Catalog.map.size())
	for footprint in footprints:
		var patch := footprint.intersection(world)
		for y in range(patch.position.y, patch.end.y):
			var row := _index(Vector2i(0, y))
			for x in range(patch.position.x, patch.end.x):
				walls[row + x] = CLOSED
	return walls


static func _read_land() -> void:
	if _land:
		return
	var map := Catalog.map
	var world := Rect2i(Vector2i.ZERO, map.size())
	_land.resize(_size())
	_land.fill(Land.WALL)
	for y in world.size.y:
		for x in world.size.x:
			_land[_index(Vector2i(x, y))] = Land.BRIDGE if map.ground[y][x] in BRIDGE_LETTERS else Land.FREE
	for patch in map.solid():
		var inside := patch.intersection(world)
		for y in range(inside.position.y, inside.end.y):
			for x in range(inside.position.x, inside.end.x):
				_land[_index(Vector2i(x, y))] = Land.WALL
	_bare.resize(_size())
	for i in _land.size():
		_bare[i] = CLOSED if _land[i] == Land.WALL else OPEN


static func _wide() -> int:
	return Catalog.map.size().x + 2


static func _size() -> int:
	return _wide() * (Catalog.map.size().y + 2)


static func _index(tile: Vector2i) -> int:
	return (tile.y + 1) * _wide() + tile.x + 1
