class_name Hero
extends Walker
## Floppy in a battle, or the friend who helps her there. Battle does their fighting.

const CELL := 0.5
## She keeps this close to the path and the stones, so she never walks off into the trees.
const ROAM := 2.2
## The counters are above this.
const TOP := 2.0
const SCREEN := Rect2(0, 0, 18, 12.5)
## A helper waits this far from the sides of the screen, so the Lumari who flies with them is on it too.
const SIDE := 1.25

var cooldown := 0.0
var word_left := 0.0
var grip: Grip
## Who helps, or null for Floppy.
var data: HeroData
## For a helper: seconds until their partner's next ray, until Prism Flash can come again, and until one they are
## casting lands.
var partner_left := 0.0
var flash_left := 0.0
var cast_left := 0.0


func _init(balance: BalanceData, curve: Curve2D, stones: PackedVector2Array, helper: HeroData = null) -> void:
	data = helper
	# A helper never holds anyone.
	grip = Grip.new(0, helper.puff) if helper else Grip.new(1, balance.hero_puff)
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
	if helper:
		position = _lookout(balance, curve)
	grip.at = position


## The closest open place beside the Ward Pylon where no dinosaur walks into them, away from where Floppy starts.
func _lookout(balance: BalanceData, curve: Curve2D) -> Vector2:
	var pylon := curve.sample_baked(curve.get_baked_length())
	var best := position
	var least := INF
	for x in _grid.region.size.x:
		for y in _grid.region.size.y:
			var point := Vector2(x, y) * CELL
			var far := point.distance_to(pylon)
			if far >= least or far < balance.helper_stands_off or _grid.is_point_solid(Vector2i(x, y)):
				continue
			if point.x < SIDE or point.x > SCREEN.end.x - SIDE:
				continue
			if point.distance_to(position) > balance.helper_stands_off and curve.get_closest_point(point).distance_to(point) > balance.hold_reach:
				best = point
				least = far
	return best


func is_dizzy() -> bool:
	return grip.dizzy_left > 0


func is_running() -> bool:
	return super() and not is_dizzy()


func step(delta: float, speed: float) -> void:
	cooldown = maxf(0, cooldown - delta)
	word_left = maxf(0, word_left - delta)
	partner_left = maxf(0, partner_left - delta)
	flash_left = maxf(0, flash_left - delta)
	if not is_dizzy() and cast_left <= 0:
		advance(speed * delta)
	grip.at = position
