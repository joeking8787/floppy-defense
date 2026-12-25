class_name MagicBolt
extends Node2D
## A ball of magic on its way to a dinosaur, with a streak behind it. It bursts where it lands.

const ARC := 24.0
const SPIN := 14.0
const TRAIL_SEC := 0.11
## How wide the burst is for a ball one wide.
const BURST := 3.4

## Where it lands. Someone may still be moving, so it is asked for all the way.
var aim: Callable
var landed: Callable

var _from := Vector2.ZERO
var _colors: Array[Color] = []
var _across := 50.0
var _lasts := 0.2
var _seconds := 0.0
var _ball: Sprite2D
var _trail: MagicTrail


## `lands` is called with the point where it lands.
static func make(from: Vector2, aimed: Callable, seconds: float, picture: Texture2D, colors: Array[Color], across: float, lands := Callable()) -> MagicBolt:
	var bolt := MagicBolt.new()
	bolt._from = from
	bolt.aim = aimed
	bolt.landed = lands
	bolt._lasts = seconds
	bolt._colors = colors
	bolt._across = across
	bolt.position = from
	bolt.z_index = 14
	bolt.add_child(MagicBloom.shine(colors[1], across * 2.6))
	bolt._ball = Sprite2D.new()
	bolt._ball.texture = picture
	bolt._ball.scale = Vector2.ONE * across / picture.get_width()
	bolt.add_child(bolt._ball)
	return bolt


func _ready() -> void:
	_trail = MagicTrail.make(_colors, _across * 0.85, TRAIL_SEC)
	_trail.z_index = 13
	get_parent().add_child.call_deferred(_trail)
	_trail.reach(_from)


func _process(delta: float) -> void:
	_seconds += delta
	var share := minf(1, _seconds / _lasts)
	var to: Vector2 = aim.call()
	position = _from.lerp(to, share) + Vector2(0, -sin(share * PI) * ARC)
	_trail.reach(position)
	if not GameState.calm:
		_ball.rotation += SPIN * delta
	if share < 1:
		return
	_trail.is_over = true
	var effects := get_parent()
	effects.add_child(MagicBloom.make(position, _colors, _across * BURST, 0.32))
	effects.add_child(Burst.spray(position, _colors, 9, (to - _from).normalized()))
	if landed.is_valid():
		landed.call()
	queue_free()
