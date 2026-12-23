class_name Art
## Small helpers for drawing.


## Scale that fits a picture inside a space without stretching it.
static func fit(texture: Texture2D, space: Vector2) -> Vector2:
	var size := texture.get_size()
	return Vector2.ONE * minf(space.x / size.x, space.y / size.y)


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
