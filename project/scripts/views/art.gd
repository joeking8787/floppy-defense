class_name Art
## Small helpers for drawing. The style is described in docs/pixel-art.md.

## How big each pixel of a picture is on screen.
const PIXEL := 4
const PIXEL_SCALE := Vector2.ONE * PIXEL


## Moves a distance onto the pixel grid, so nothing sits between two pixels.
static func snap(distance: float) -> float:
	return snappedf(distance, PIXEL)


## A gradient that jumps between the colours, for particles that each pick one.
static func pick_from(colors: Array[Color]) -> Gradient:
	var gradient := Gradient.new()
	gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	gradient.colors = PackedColorArray(colors)
	var offsets := PackedFloat32Array()
	for i in colors.size():
		offsets.append(float(i) / colors.size())
	gradient.offsets = offsets
	return gradient
