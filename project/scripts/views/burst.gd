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
