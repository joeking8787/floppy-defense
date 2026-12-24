class_name Hero
extends Walker
## Floppy in a battle. Battle does her fighting.

const CELL := 0.5
## She keeps this close to the path and the stones, so she never walks off into the trees.
const ROAM := 2.2
## The counters are above this.
const TOP := 2.0
const SCREEN := Rect2(0, 0, 18, 12.5)

var cooldown := 0.0
var word_left := 0.0
var grip: Grip


func _init(balance: BalanceData, curve: Curve2D, stones: PackedVector2Array) -> void:
	grip = Grip.new(1, balance.hero_puff)
	_grid = make_grid(Rect2i(0, 0, int(SCREEN.size.x / CELL) + 1, int(SCREEN.size.y / CELL) + 1), CELL)
	for x in _grid.region.size.x:
		for y in _grid.region.size.y:
			var point := Vector2(x, y) * CELL
			var is_near := curve.get_closest_point(point).distance_to(point) < ROAM
			for stone in stones:
				is_near = is_near or stone.distance_to(point) < ROAM
				if Rect2(stone - Vector2(0.5, 0.4), Vector2(1, 0.8)).has_point(point):
					_grid.set_point_solid(Vector2i(x, y))
			if not is_near or point.y < TOP:
				_grid.set_point_solid(Vector2i(x, y))
	position = curve.sample_baked(curve.get_baked_length() - 3)


func is_dizzy() -> bool:
	return grip.dizzy_left > 0


func is_running() -> bool:
	return super() and not is_dizzy()


func step(delta: float, speed: float) -> void:
	cooldown = maxf(0, cooldown - delta)
	word_left = maxf(0, word_left - delta)
	if not is_dizzy():
		advance(speed * delta)
	grip.at = position
