class_name ShadowsView
extends Node2D
## The shadows of everything in a region that stands still, all drawn in one go under everyone.

## A crown or a roof makes the shadow a little wider than the foot.
const SPREAD := 0.4
const LARGER := 1.25
## The middle lies this much of its depth above the foot, so it reaches under the thing and shows in front.
const BACK := 0.06

## Where each one's foot is, and how wide its shadow is.
var _feet: Array[Vector3] = []


## `sprite` stands with its foot on its own position, which is `at` in the world.
func add(sprite: Sprite2D, at: Vector2) -> void:
	var foot := Feet.of(sprite.texture)
	var full := sprite.texture.get_width() / float(sprite.hframes)
	var wide := lerpf(foot.y - foot.x, full, SPREAD) * LARGER
	var middle := (foot.x + foot.y - full) / 2 * (-1 if sprite.flip_h else 1)
	_feet.append(Vector3(at.x + middle * sprite.scale.x, at.y, wide * sprite.scale.x))
	queue_redraw()


func _draw() -> void:
	for foot in _feet:
		var deep := minf(foot.z * ContactShadow.DEPTH, ContactShadow.MOST_DEPTH)
		ContactShadow.paint(self, Vector2(foot.x, foot.y - deep * BACK), foot.z, Color(ContactShadow.OLIVE, ContactShadow.OPACITY))
