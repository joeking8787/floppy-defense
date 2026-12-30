class_name Room
extends RefCounted
## The rules of Floppy's room, with no drawing in them: where she can walk, what she stands at, and what fits where.
## Points are in squares, from the top left corner of the floor.

enum Fit { FITS, NO_ROOM, BLOCKS_THE_WAY }

## The ground is looked at in quarters of a square.
const CELL := 0.25
## The doorways to the rooms beside this one.
const WEST_DOOR := Rect2i(0, 3, 1, 2)
const EAST_DOOR := Rect2i(13, 3, 1, 2)
const WAYS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


## Something in the room, or a doorway.
class Place:
	## Null for the doormat and other doorways.
	var data: FurnitureData
	var area: Rect2i

	func _init(on: Rect2i, kind: FurnitureData = null) -> void:
		area = on
		data = kind

	func far_from(point: Vector2) -> float:
		var on_floor := Rect2(area)
		if data and data.place == FurnitureData.Place.HANGS:
			# As if it stood against the wall.
			on_floor = Rect2(area.position.x, 0, area.size.x, 0)
		return point.distance_to(point.clamp(on_floor.position, on_floor.end))


## Someone walking about the room.
class RoomWalker:
	extends Walker

	func go_by(grid: AStarGrid2D) -> void:
		_grid = grid


var data: RoomData
var walker := RoomWalker.new()
## In the order she put them there. Change it only with put(), shift() and take().
var places: Array[Place] = []
var doormat: Place


func _init(room_data: RoomData) -> void:
	data = room_data
	doormat = Place.new(data.doormat)
	_lay_floor()
	come_in()


## Floppy is on the doormat, where nothing can land on her.
func come_in() -> void:
	walker.stop()
	walker.position = doormat_middle()


func doormat_middle() -> Vector2:
	return _door_middle(data.doormat)


## Off the side wall, where her feet can go.
func _door_middle(door: Rect2i) -> Vector2:
	var inside := _inside().grow(-CELL / 2)
	return Rect2(door).get_center().clamp(inside.position, inside.end)


## Moves Floppy straight to a doorway, without coming in over the doormat.
func place_walker(point: Vector2) -> void:
	walker.stop()
	walker.position = point


## Which doorway this point is in: "doormat", "west", "east", or "".
## A side room has the door it is linked by as its doormat, and keeps nothing else free.
func door_at(point: Vector2) -> String:
	if is_on_doormat(point):
		return "doormat"
	if WEST_DOOR in data.kept_free and Rect2(WEST_DOOR).has_point(point):
		return "west"
	if EAST_DOOR in data.kept_free and Rect2(EAST_DOOR).has_point(point):
		return "east"
	return ""


# What stands where


## Would this kind fit with its top left corner at this square? `moving` is the one she holds, which isn't in its own way.
func fit(kind: FurnitureData, at: Vector2i, moving: Place = null) -> Fit:
	var area := Rect2i(at, kind.size)
	var space := data.wall_space if kind.place == FurnitureData.Place.HANGS else Rect2i(Vector2i.ZERO, data.size)
	if not space.encloses(area):
		return Fit.NO_ROOM
	for place in places:
		if place != moving and place.data.place == kind.place and place.area.intersects(area):
			return Fit.NO_ROOM
	if kind.place != FurnitureData.Place.STANDS:
		return Fit.NO_ROOM if area.intersects(data.doormat) else Fit.FITS
	if area.intersects(data.doormat) or data.kept_free.any(func(way: Rect2i) -> bool: return way.intersects(area)):
		return Fit.BLOCKS_THE_WAY
	var there := places.filter(func(place: Place) -> bool: return place != moving)
	there.append(Place.new(area, kind))
	return Fit.FITS if _can_get_about(there) else Fit.BLOCKS_THE_WAY


## Null where it doesn't fit.
func put(kind: FurnitureData, at: Vector2i) -> Place:
	if fit(kind, at) != Fit.FITS:
		return null
	var place := Place.new(Rect2i(at, kind.size), kind)
	places.append(place)
	_lay_floor()
	return place


func shift(place: Place, at: Vector2i) -> bool:
	if fit(place.data, at, place) != Fit.FITS:
		return false
	place.area.position = at
	_lay_floor()
	return true


func take(place: Place) -> void:
	places.erase(place)
	_lay_floor()


## Everything at once, as it was before. Areas go by place.
func put_back(were: Dictionary[Place, Rect2i]) -> void:
	places.assign(were.keys())
	for place in were:
		place.area = were[place]
	_lay_floor()


## The top left square of the first free place, or null. A rug first looks for one with nothing on top, so she can see it.
func first_free(kind: FurnitureData) -> Variant:
	var space := data.wall_space if kind.place == FurnitureData.Place.HANGS else Rect2i(Vector2i.ZERO, data.size)
	var covered: Variant = null
	for y in range(space.position.y, space.end.y):
		for x in range(space.position.x, space.end.x):
			var at := Vector2i(x, y)
			if fit(kind, at) != Fit.FITS:
				continue
			if kind.place != FurnitureData.Place.LIES or not _is_under_something(Rect2i(at, kind.size)):
				return at
			if covered == null:
				covered = at
	return covered


func _is_under_something(area: Rect2i) -> bool:
	return places.any(func(place: Place) -> bool: return place.data.place == FurnitureData.Place.STANDS and place.area.intersects(area))


# Walking


## The piece she stands at, or null. What hangs behind another counts only when nothing stands here. Rugs never do.
func place_at(point: Vector2) -> Place:
	for sort: FurnitureData.Place in [FurnitureData.Place.STANDS, FurnitureData.Place.HANGS]:
		var closest: Place
		var least := data.reach
		for place in places:
			var far := place.far_from(point)
			if place.data.place == sort and far <= least:
				closest = place
				least = far
		if closest:
			return closest
	return null


func is_on_doormat(point: Vector2) -> bool:
	return Rect2(data.doormat).has_point(point)


## Where she stands to use it: on the doormat or in the doorway, on the floor below what hangs, or at the nearer side of a piece, so she
## doesn't hide it. In front of it where neither side is free.
func beside(place: Place) -> Vector2:
	if not place.data:
		return _door_middle(place.area)
	if place.data.place == FurnitureData.Place.HANGS:
		return Vector2(Rect2(place.area).get_center().x, data.from_walls.y + CELL / 2)
	var best := _in_front(place.area)[0]
	var least := INF
	for side in _sides(place.area):
		var far := walker.position.distance_to(side)
		if far < least and walker.can_reach(side):
			best = side
			least = far
	if least == INF:
		for front in _in_front(place.area):
			if walker.can_reach(front):
				return front
	return best


func _sides(area: Rect2i) -> Array[Vector2]:
	# Beside one in the front row she stays off the wall.
	var foot := minf(area.end.y - CELL, _inside().end.y - CELL / 2)
	return [Vector2(area.position.x - data.beside, foot), Vector2(area.end.x + data.beside, foot)]


## The middle first, then the middle of each square.
func _in_front(area: Rect2i) -> Array[Vector2]:
	var foot := area.end.y + data.from_pieces.y + CELL
	var all: Array[Vector2] = [Vector2(Rect2(area).get_center().x, foot)]
	for x in area.size.x:
		all.append(Vector2(area.position.x + x + 0.5, foot))
	# In a corner she stands a little off the side wall.
	var inside := _inside().grow(-CELL / 2)
	for i in all.size():
		all[i].x = clampf(all[i].x, inside.position.x, inside.end.x)
	return all


## From the doormat, can she reach every doorway, now and later, and a side or the front of everything that stands here?
func _can_get_about(there: Array) -> bool:
	var grid := _floor_with(there)
	var reached := _reached(grid, _cell(doormat_middle()))
	var can_reach := func(point: Vector2) -> bool: return reached.has(_cell(point))
	for way in data.kept_free:
		if not can_reach.call(_door_middle(way)):
			return false
	for place: Place in there:
		if place.data.place == FurnitureData.Place.STANDS and not (_sides(place.area) + _in_front(place.area)).any(can_reach):
			return false
	return true


## Every open cell that can be walked to from this one. Walkers never squeeze between two corners, so straight steps tell it all.
func _reached(grid: AStarGrid2D, from: Vector2i) -> Dictionary[Vector2i, bool]:
	var found: Dictionary[Vector2i, bool] = {}
	if grid.is_point_solid(from):
		return found
	found[from] = true
	var edge: Array[Vector2i] = [from]
	while edge:
		var cell: Vector2i = edge.pop_back()
		for way in WAYS:
			var next := cell + way
			if grid.region.has_point(next) and not found.has(next) and not grid.is_point_solid(next):
				found[next] = true
				edge.append(next)
	return found


func _cell(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).floor())


## Where her feet can go in an empty room.
func _inside() -> Rect2:
	return Rect2(Vector2.ZERO, data.size).grow_individual(-data.from_walls.x, -data.from_walls.y, -data.from_walls.x, -data.from_walls.y)


func _lay_floor() -> void:
	walker.go_by(_floor_with(places))


func _floor_with(there: Array) -> AStarGrid2D:
	var cells := Rect2i(Vector2i.ZERO, Vector2i(data.size / CELL))
	var grid := Walker.make_grid(cells, CELL, Vector2.ONE * CELL / 2)
	grid.fill_solid_region(cells)
	grid.fill_solid_region(_cells_in(_inside()), false)
	for place: Place in there:
		if place.data.place == FurnitureData.Place.STANDS:
			var around := Rect2(place.area).grow_individual(data.from_pieces.x, data.from_pieces.y, data.from_pieces.x, data.from_pieces.y)
			grid.fill_solid_region(_cells_in(around).intersection(cells))
	return grid


## The cells whose middle is in here.
static func _cells_in(area: Rect2) -> Rect2i:
	var from := Vector2i((area.position / CELL - Vector2.ONE / 2).ceil())
	return Rect2i(from, Vector2i((area.end / CELL - Vector2.ONE / 2).ceil()) - from)
