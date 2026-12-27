class_name FollowCamera
extends Camera2D
## Glides after a point and stops at the edges of the world. Everything here is in the camera's parent.

const CATCH_UP := 7.0
## How far the picture jumps when a big spell lands, and for how long.
const SHAKE := 13.0
const SHAKE_SEC := 0.4

## Never shows anything outside this.
var bounds := Rect2()
var target := Vector2.ZERO
## Space on the right that a panel covers, so what matters stays in the rest.
var covered := 0.0

var _covered_now := 0.0
var _shake := 0.0


func _process(delta: float) -> void:
	var share := 1 - exp(-CATCH_UP * delta)
	_covered_now = lerpf(_covered_now, covered, share)
	position = position.lerp(_wanted(), share)
	_shake = maxf(0, _shake - delta / SHAKE_SEC)
	offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake * _shake * SHAKE


func shake() -> void:
	_shake = 0.0 if GameState.calm else 1.0


## Goes straight there.
func jump() -> void:
	_covered_now = covered
	position = _wanted()
	reset_smoothing()


## The point nearest to this one where nothing outside the bounds shows.
func inside(at: Vector2) -> Vector2:
	return _keep(at, bounds)


## What lies under this point of the screen.
func point_at(on_screen: Vector2) -> Vector2:
	return position + (on_screen - get_viewport_rect().size / 2) / zoom / (get_parent() as Node2D).global_scale


func _wanted() -> Vector2:
	return _keep(target + Vector2(_covered_now / 2, 0), bounds.grow_side(SIDE_RIGHT, _covered_now))


func _keep(at: Vector2, area: Rect2) -> Vector2:
	var half := get_viewport_rect().size / zoom / (get_parent() as Node2D).global_scale / 2
	var middle := area.get_center()
	# A screen larger than the world shows its middle.
	if area.size.x > half.x * 2:
		middle.x = clampf(at.x, area.position.x + half.x, area.end.x - half.x)
	if area.size.y > half.y * 2:
		middle.y = clampf(at.y, area.position.y + half.y, area.end.y - half.y)
	return middle
