class_name AcademyGround
extends RefCounted
## The ground of one map, the Academy or the inside of a building: where places may stand, and where people can walk
## around them. Every map has one of its own, so walking in one never changes where people can walk in another.

## On a bridge people walk, but nothing may stand there.
enum Land { FREE, BRIDGE, WALL }

const OPEN := 0
const CLOSED := 1
const REACHED := 2
const BRIDGE_LETTERS := "=-"

## A tile's kind of land, row by row, with an edge of wall around the world so nothing has to look past it.
var _land := PackedByteArray()
## The same tiles, open or closed, before anything is built.
var _bare := PackedByteArray()

## What everybody walking about shares.
var grid: AStarGrid2D

var _map: MapData
## All of it, in tiles.
var _world: Rect2i
var _walls := PackedByteArray()


func _init(map: MapData) -> void:
	_map = map
	_world = Rect2i(Vector2i.ZERO, map.size())
	grid = Walker.make_grid(_world, 1.0, Vector2(0.5, 0.5))
	_walls.resize(_size())
	_read_land()


## Closes the ground under these, and opens it again where something stood before.
func lay(footprints: Array[Rect2i]) -> void:
	var walls := _walls_with(footprints)
	for y in _world.size.y:
		var row := _index(Vector2i(0, y))
		for x in _world.size.x:
			if walls[row + x] != _walls[row + x]:
				grid.set_point_solid(Vector2i(x, y), walls[row + x] == CLOSED)
	_walls = walls


## Nothing of the land is in the way here. It doesn't know about other places.
func is_free(space: Rect2i) -> bool:
	if not _world.encloses(space):
		return false
	for y in range(space.position.y, space.end.y):
		for x in range(space.position.x, space.end.x):
			if _land[_index(Vector2i(x, y))] != Land.FREE:
				return false
	return true


## Every tile somebody at this point could walk to if these stood on the ground. One look at the whole map is
## much quicker than a path to each door. Read it with `is_in`.
func reach(from: Vector2, footprints: Array[Rect2i]) -> PackedByteArray:
	var tiles := _walls_with(footprints)
	var wide := _wide()
	var waiting := PackedInt32Array()
	if Rect2(_world).has_point(from):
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


func is_in(reached: PackedByteArray, point: Vector2) -> bool:
	return Rect2(_world).has_point(point) and reached[_index(Vector2i(point))] == REACHED


## The middle of the nearest tile that was reached, or the point itself if none was.
func nearest(reached: PackedByteArray, point: Vector2) -> Vector2:
	var closest := point
	var least := INF
	for y in _world.size.y:
		var row := _index(Vector2i(0, y))
		for x in _world.size.x:
			if reached[row + x] != REACHED:
				continue
			var middle := Vector2(x + 0.5, y + 0.5)
			var far := middle.distance_squared_to(point)
			if far < least:
				least = far
				closest = middle
	return closest


func _walls_with(footprints: Array[Rect2i]) -> PackedByteArray:
	var walls := _bare.duplicate()
	for footprint in footprints:
		var patch := footprint.intersection(_world)
		for y in range(patch.position.y, patch.end.y):
			var row := _index(Vector2i(0, y))
			for x in range(patch.position.x, patch.end.x):
				walls[row + x] = CLOSED
	return walls


func _read_land() -> void:
	_land.resize(_size())
	_land.fill(Land.WALL)
	for y in _world.size.y:
		for x in _world.size.x:
			_land[_index(Vector2i(x, y))] = Land.BRIDGE if _map.ground[y][x] in BRIDGE_LETTERS else Land.FREE
	for patch in _map.solid():
		var inside := patch.intersection(_world)
		for y in range(inside.position.y, inside.end.y):
			for x in range(inside.position.x, inside.end.x):
				_land[_index(Vector2i(x, y))] = Land.WALL
	_bare.resize(_size())
	for i in _land.size():
		_bare[i] = CLOSED if _land[i] == Land.WALL else OPEN


func _wide() -> int:
	return _world.size.x + 2


func _size() -> int:
	return _wide() * (_world.size.y + 2)


func _index(tile: Vector2i) -> int:
	return (tile.y + 1) * _wide() + tile.x + 1
