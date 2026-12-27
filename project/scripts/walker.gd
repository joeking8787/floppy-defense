class_name Walker
extends RefCounted
## Someone who runs where they are sent, on a grid that goes around whatever is in the way.
## Points are in tiles.

var position := Vector2.ZERO
## Which way they last moved, for turning their picture.
var heading := Vector2.ZERO

var _way := PackedVector2Array()
var _grid: AStarGrid2D
## How far along the way to look for a corner to cut. More looks nicer and takes longer.
var _look_ahead := 1000
var _pushed := false


## `area` is counted in cells of `cell` tiles. `middle` is where in a cell its point lies.
static func make_grid(area: Rect2i, cell: float, middle := Vector2.ZERO) -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.region = area
	grid.cell_size = Vector2.ONE * cell
	grid.offset = middle
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	return grid


func go_to(point: Vector2) -> void:
	var from := _start_cell()
	var to := _cell(point)
	if from == to:
		_way = [point]
		return
	# Partial, so a tap on something solid brings them as close as they can get.
	_way = _grid.get_point_path(from, to, true)
	if _way.is_empty():
		return
	if not _grid.is_point_solid(to) and _cell(_way[-1]) == to:
		_way[-1] = point
	_straighten()


func can_reach(point: Vector2) -> bool:
	return not _grid.is_point_solid(_cell(point)) and not _grid.get_id_path(_start_cell(), _cell(point)).is_empty()


func is_open(point: Vector2) -> bool:
	return _grid.region.has_point(Vector2i(((point - _grid.offset) / _grid.cell_size).round())) and not _grid.is_point_solid(_cell(point))


func is_running() -> bool:
	return not _way.is_empty() or _pushed


func goal() -> Vector2:
	return _way[-1] if _way else position


func stop() -> void:
	_way.clear()


## Walks straight ahead without a goal, for a joystick or the arrow keys. Slides along whatever is in the way.
func push(direction: Vector2, distance: float) -> void:
	_pushed = not direction.is_zero_approx()
	if not _pushed:
		return
	stop()
	heading = direction
	# In short steps, so a slow frame can't carry them through a wall.
	var steps := ceili(distance / (_grid.cell_size.x * 0.4))
	for i in steps:
		var step := direction.limit_length() * distance / steps
		for way: Vector2 in [step, Vector2(step.x, 0), Vector2(0, step.y)]:
			if not way.is_zero_approx() and is_open(position + way):
				position += way
				break


## Moves along the way to the goal.
func advance(distance: float) -> void:
	while _way and distance > 0:
		var far := position.distance_to(_way[0])
		if far > 0:
			heading = _way[0] - position
		position = position.move_toward(_way[0], distance)
		distance -= far
		if distance >= 0:
			_way.remove_at(0)


func _cell(point: Vector2) -> Vector2i:
	return Vector2i(((point - _grid.offset) / _grid.cell_size).round()).clamp(_grid.region.position, _grid.region.end - Vector2i.ONE)


## Where a way starts. Someone cutting a corner can be just inside something solid, and no way starts there, so it is
## the closest open cell instead.
func _start_cell() -> Vector2i:
	var here := _cell(position)
	if not _grid.is_point_solid(here):
		return here
	var best := here
	var least := INF
	for x in range(-1, 2):
		for y in range(-1, 2):
			var cell := here + Vector2i(x, y)
			if not _grid.region.has_point(cell) or _grid.is_point_solid(cell):
				continue
			var far := position.distance_to(_grid.get_point_position(cell))
			if far < least:
				least = far
				best = cell
	return best


## Skips corners they can cut, so they don't walk like a chess piece.
func _straighten() -> void:
	var short := PackedVector2Array()
	var here := position
	var i := 0
	while i < _way.size():
		var next := i
		for j in range(i, mini(_way.size(), i + _look_ahead)):
			if _is_clear(here, _way[j]):
				next = j
		short.append(_way[next])
		here = _way[next]
		i = next + 1
	_way = short


func _is_clear(from: Vector2, to: Vector2) -> bool:
	var steps := ceili(from.distance_to(to) / (_grid.cell_size.x * 0.5))
	for i in range(1, steps + 1):
		if _grid.is_point_solid(_cell(from.lerp(to, float(i) / steps))):
			return false
	return true
