class_name Person
extends Sprite2D
## Someone painted at the Academy. They breathe and blink by themselves, and wave when asked.

## Every picture of a person has these frames side by side.
const FRAMES := 3
const STAND := 0
const BLINK := 1
const WAVE := 2
const BLINK_SEC := 0.14
const BREATH := 0.008
## How wide the shadow of someone grown up is.
const SHADOW := 170.0

## Waves at Floppy when she comes this close, in the parent's units. 0 is never.
var waves_within := 0.0
## Frames to go through instead of standing still, for someone at work.
var work: Array[int] = []
var work_sec := 0.35

var _time := randf() * 10
var _next_blink := randf_range(1, 5)
var _wave_left := 0.0
var _was_near := false
var _size := Vector2.ONE


static func make(texture: Texture2D, frames := FRAMES) -> Person:
	var person := Person.new()
	Art.dress(person, texture, frames)
	person.offset.y = -texture.get_height() / 2.0
	person._size = person.scale
	return person


func wave(seconds := 1.6) -> void:
	_wave_left = seconds


## Tells them where Floppy is.
func look_for(point: Vector2) -> void:
	var is_near := position.distance_to(point) < waves_within
	if is_near and not _was_near:
		wave()
	_was_near = is_near


func _process(delta: float) -> void:
	_time += delta
	_wave_left -= delta
	if work:
		frame = work[0 if GameState.calm else int(_time / work_sec) % work.size()]
		return
	_next_blink -= delta
	if _next_blink < -BLINK_SEC:
		_next_blink = randf_range(2.5, 6)
	frame = WAVE if _wave_left > 0 else BLINK if _next_blink < 0 and not GameState.calm else STAND
	var stretch := 0.0 if GameState.calm else BREATH * sin(_time * 3)
	scale = _size * Vector2(1 - stretch, 1 + stretch)
