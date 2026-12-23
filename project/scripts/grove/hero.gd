class_name Hero
extends RefCounted
## Floppy: runs where she is sent, on a grid that goes around whatever is in the way.
## Battle does her fighting. Points are in tiles: the middle of tile (2, 1) is (2, 1).

## Everywhere she can go, in half tiles.
const AREA := Rect2i(-4, -1, 25, 15)
const CELL := 0.5

var position := Vector2(1, 4.2)
var dizzy_left := 0.0
## Can't be bumped again yet.
var steady_left := 0.0
var cooldown := 0.0
var word_left := 0.0
## Guard mode: she keeps this spot and comes back to it.
var post := Vector2.INF

var _way := PackedVector2Array()
var _grid := AStarGrid2D.new()


func _init() -> void:
	_grid.region = AREA
	_grid.cell_size = Vector2.ONE * CELL
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()


## Marks a patch she has to walk around.
func block(patch: Rect2) -> void:
	for x in range(AREA.position.x, AREA.end.x):
		for y in range(AREA.position.y, AREA.end.y):
			if patch.has_point(Vector2(x, y) * CELL):
				_grid.set_point_solid(Vector2i(x, y))


func go_to(point: Vector2) -> void:
	var from := _cell(position)
	var to := _cell(point)
	if from == to:
		_way = [point]
		return
	# Partial, so a tap on something solid brings her as close as she can get.
	_way = _grid.get_point_path(from, to, true)
	if _way.is_empty():
		return
	if not _grid.is_point_solid(to):
		_way[-1] = point
	_straighten()


func is_running() -> bool:
	return not _way.is_empty() and dizzy_left <= 0


func goal() -> Vector2:
	return _way[-1] if _way else position


func stop() -> void:
	_way.clear()


func step(delta: float, speed: float) -> void:
	steady_left = maxf(0, steady_left - delta)
	cooldown = maxf(0, cooldown - delta)
	word_left = maxf(0, word_left - delta)
	if dizzy_left > 0:
		dizzy_left = maxf(0, dizzy_left - delta)
		return
	var left := speed * delta
	while _way and left > 0:
		var far := position.distance_to(_way[0])
		position = position.move_toward(_way[0], left)
		left -= far
		if left >= 0:
			_way.remove_at(0)


func _cell(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).round()).clamp(AREA.position, AREA.end - Vector2i.ONE)


## Skips corners she can cut, so she doesn't walk like a chess piece.
func _straighten() -> void:
	var short := PackedVector2Array()
	var here := position
	var i := 0
	while i < _way.size():
		var next := i
		for j in range(i, _way.size()):
			if _is_clear(here, _way[j]):
				next = j
		short.append(_way[next])
		here = _way[next]
		i = next + 1
	_way = short


func _is_clear(from: Vector2, to: Vector2) -> bool:
	var steps := ceili(from.distance_to(to) / (CELL * 0.5))
	for i in range(1, steps + 1):
		if _grid.is_point_solid(_cell(from.lerp(to, float(i) / steps))):
			return false
	return true
