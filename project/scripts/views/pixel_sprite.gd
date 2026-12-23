class_name PixelSprite
extends Sprite2D
## A picture made of animation frames side by side. It breathes and blinks by itself.
## Characters have 4 frames: rest, halfway, moved, blink. Any extra ones are poses to `hold`.

const BLINK := 3
const BLINK_SEC := 0.14

@export var loop: Array[int] = [0, 0, 1, 2, 2, 1]
@export var step_sec := 0.15
@export var blinks := true

var _time := randf() * 10
var _next_blink := randf_range(1, 5)
var _held_sec := 0.0


func _process(delta: float) -> void:
	_time += delta
	if _held_sec > 0:
		_held_sec -= delta
		return
	if GameState.calm:
		frame = 0
		return
	if blinks:
		_next_blink -= delta
		if _next_blink < 0:
			frame = BLINK
			if _next_blink < -BLINK_SEC:
				_next_blink = randf_range(2.5, 6)
			return
	frame = loop[int(_time / step_sec) % loop.size()]


## Shows one frame for a moment.
func hold(pose: int, seconds: float) -> void:
	frame = pose
	_held_sec = seconds
