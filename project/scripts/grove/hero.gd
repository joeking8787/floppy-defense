class_name Hero
extends Walker
## Floppy or one of her friends in a battle. Battle does their fighting.

const CELL := 0.5
## She keeps this close to the path and the stones, so she never walks off into the trees.
const ROAM := 2.2
## The counters are above this.
const TOP := 2.0
const SCREEN := Rect2(0, 0, 18, 12.5)
## Someone on a lookout stands this far from the sides of the screen, so a Lumari who flies with them is on it too.
const SIDE := 1.25
## Where Floppy starts, in tiles from the end of the path.
const FROM_END := 3.0

## With the numbers for this battle.
var data: HeroData
var grip: Grip
var cooldown := 0.0
## Seconds until their Lumari can give puff again, until their spell can come again, and until one they are casting lands.
var partner_left := 0.0
var skill_left := 0.0
var cast_left := 0.0
## Where the last spell lands.
var skill_at := Vector2.ZERO


## `on_grid` comes from ground(), and everyone in a battle can use the same one.
func _init(balance: BalanceData, curve: Curve2D, on_grid: AStarGrid2D, who: HeroData, holds := 1, starts_ahead := 0.0) -> void:
	data = who
	grip = Grip.new(holds, who.puff)
	_grid = on_grid
	position = curve.sample_baked(curve.get_baked_length() - FROM_END - starts_ahead)
	if holds == 0:
		position = _lookout(balance, curve)
	grip.at = position


static func ground(curve: Curve2D, stones: PackedVector2Array) -> AStarGrid2D:
	var grid := make_grid(Rect2i(0, 0, int(SCREEN.size.x / CELL) + 1, int(SCREEN.size.y / CELL) + 1), CELL)
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var point := Vector2(x, y) * CELL
			var is_near := curve.get_closest_point(point).distance_to(point) < ROAM
			for stone in stones:
				is_near = is_near or stone.distance_to(point) < ROAM
				if Rect2(stone - Vector2(0.5, 0.4), Vector2(1, 0.8)).has_point(point):
					grid.set_point_solid(Vector2i(x, y))
			if not is_near or point.y < TOP:
				grid.set_point_solid(Vector2i(x, y))
	return grid


## The closest open place beside the Ward Pylon where no dinosaur walks into them, away from where Floppy starts.
func _lookout(balance: BalanceData, curve: Curve2D) -> Vector2:
	var pylon := curve.sample_baked(curve.get_baked_length())
	var best := position
	var least := INF
	for x in _grid.region.size.x:
		for y in _grid.region.size.y:
			var point := Vector2(x, y) * CELL
			var far := point.distance_to(pylon)
			if far >= least or far < balance.lookout_off or _grid.is_point_solid(Vector2i(x, y)):
				continue
			if point.x < SIDE or point.x > SCREEN.end.x - SIDE:
				continue
			if point.distance_to(position) > balance.lookout_off and curve.get_closest_point(point).distance_to(point) > balance.hold_reach:
				best = point
				least = far
	return best


func is_dizzy() -> bool:
	return grip.dizzy_left > 0


func is_running() -> bool:
	return super() and not is_dizzy()


func step(delta: float, speed: float) -> void:
	cooldown = maxf(0, cooldown - delta)
	partner_left = maxf(0, partner_left - delta)
	skill_left = maxf(0, skill_left - delta)
	if not is_dizzy() and cast_left <= 0:
		advance(speed * delta)
	grip.at = position
