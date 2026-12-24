class_name Hero
extends Walker
## Floppy in the grove. Battle does her fighting. The middle of tile (2, 1) is the point (2, 1).

## Everywhere she can go, in half tiles.
const AREA := Rect2i(-4, -1, 25, 15)
const CELL := 0.5

var dizzy_left := 0.0
## Can't be bumped again yet.
var steady_left := 0.0
var cooldown := 0.0
var word_left := 0.0
## Guard mode: she keeps this spot and comes back to it.
var post := Vector2.INF


func _init() -> void:
	position = Vector2(1, 4.2)
	_grid = make_grid(AREA, CELL)


## Marks a patch she has to walk around.
func block(patch: Rect2) -> void:
	for x in range(AREA.position.x, AREA.end.x):
		for y in range(AREA.position.y, AREA.end.y):
			if patch.has_point(Vector2(x, y) * CELL):
				_grid.set_point_solid(Vector2i(x, y))


func is_running() -> bool:
	return super() and dizzy_left <= 0


func step(delta: float, speed: float) -> void:
	steady_left = maxf(0, steady_left - delta)
	cooldown = maxf(0, cooldown - delta)
	word_left = maxf(0, word_left - delta)
	if dizzy_left > 0:
		dizzy_left = maxf(0, dizzy_left - delta)
		return
	advance(speed * delta)
