class_name Room
extends RefCounted
## The rules of Floppy's room, with no drawing in them: where she can walk, and what she stands at.
## Points are in squares, from the top left corner of the floor.

## The ground is looked at in quarters of a square.
const CELL := 0.25


## Something in the room she can walk up to.
class Place:
	## Null for the doormat.
	var data: FurnitureData
	var area: Rect2i

	func _init(on: Rect2i, kind: FurnitureData = null) -> void:
		area = on
		data = kind

	func far_from(point: Vector2) -> float:
		return point.distance_to(point.clamp(area.position, area.end))


## Someone walking about the room.
class RoomWalker:
	extends Walker

	func _init(grid: AStarGrid2D) -> void:
		_grid = grid


var data: RoomData
var walker: Walker
var places: Array[Place] = []
var doormat: Place


func _init(room_data: RoomData) -> void:
	data = room_data
	doormat = Place.new(data.doormat)
	for id in data.pieces:
		var kind := Catalog.furniture(id)
		places.append(Place.new(Rect2i(data.pieces[id], kind.size), kind))
	walker = RoomWalker.new(_lay_floor())
	walker.position = data.start


## The piece she stands at, or null.
func place_at(point: Vector2) -> Place:
	var closest: Place
	var least := data.reach
	for place in places:
		var far := place.far_from(point)
		if far <= least:
			closest = place
			least = far
	return closest


func is_on_doormat(point: Vector2) -> bool:
	return Rect2(data.doormat).has_point(point)


## Where she stands to use it: on the doormat, or at the nearer side of a piece, so she doesn't hide it. In front of it
## where neither side is free.
func beside(place: Place) -> Vector2:
	var area := Rect2(place.area)
	if place == doormat:
		return area.get_center()
	var best := Vector2(area.get_center().x, area.end.y + data.from_pieces.y + CELL)
	var least := INF
	for x: float in [area.position.x - data.beside, area.end.x + data.beside]:
		var side := Vector2(x, area.end.y - CELL)
		var far := walker.position.distance_to(side)
		if far < least and walker.can_reach(side):
			best = side
			least = far
	return best


func _lay_floor() -> AStarGrid2D:
	var cells := Rect2i(Vector2i.ZERO, Vector2i(data.size / CELL))
	var grid := Walker.make_grid(cells, CELL, Vector2.ONE * CELL / 2)
	var inside := Rect2(Vector2.ZERO, data.size).grow_individual(-data.from_walls.x, -data.from_walls.y, -data.from_walls.x, -data.from_walls.y)
	for y in cells.size.y:
		for x in cells.size.x:
			var cell := Vector2i(x, y)
			var point := grid.get_point_position(cell)
			var is_taken := places.any(
				func(place: Place) -> bool:
					return Rect2(place.area).grow_individual(data.from_pieces.x, data.from_pieces.y, data.from_pieces.x, data.from_pieces.y).has_point(point)
			)
			grid.set_point_solid(cell, is_taken or not inside.has_point(point))
	return grid
