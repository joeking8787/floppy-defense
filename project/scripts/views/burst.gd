class_name Burst
extends CPUParticles2D
## A puff of little stars that tidies itself away.

const SCENE := preload("res://scenes/burst.tscn")


static func make(at: Vector2, colors: Array[Color], count: int) -> Burst:
	var burst: Burst = SCENE.instantiate()
	burst.position = at
	burst.amount = count
	burst.color_initial_ramp = Art.pick_from(colors)
	burst.emitting = true
	burst.finished.connect(burst.queue_free)
	return burst


## Sparks flung on the way the magic was going, which then drop.
static func spray(at: Vector2, colors: Array[Color], count: int, way: Vector2) -> Burst:
	var burst := make(at, colors, count)
	burst.direction = way + Vector2(0, -0.5)
	burst.spread = 75
	burst.gravity = Vector2(0, 620)
	burst.initial_velocity_min = 160
	burst.initial_velocity_max = 460
	burst.lifetime = 0.6
	return burst
