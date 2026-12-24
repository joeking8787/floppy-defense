class_name PosedSprite
extends Sprite2D
## A picture made of poses side by side, standing on its position. It goes through `loop`, and blinks by itself.

## The pose with closed eyes, for those who have one.
const BLINK := 1
const BLINK_SEC := 0.14

var loop: Array[int] = [0]
var step_sec := 0.15
var blinks := false

var _time := randf() * 10
var _next_blink := randf_range(1, 5)
var _held_sec := 0.0


func wear(picture: Texture2D, poses: int) -> void:
	Art.dress(self, picture, poses)
	offset.y = -picture.get_height() / 2.0


func _process(delta: float) -> void:
	_time += delta
	if _held_sec > 0:
		_held_sec -= delta
		return
	if GameState.calm:
		frame = loop[0]
		return
	if blinks:
		_next_blink -= delta
		if _next_blink < 0:
			frame = BLINK
			if _next_blink < -BLINK_SEC:
				_next_blink = randf_range(2.5, 6)
			return
	frame = loop[int(_time / step_sec) % loop.size()]


## Shows one pose for a moment.
func hold(pose: int, seconds: float) -> void:
	frame = pose
	_held_sec = seconds
