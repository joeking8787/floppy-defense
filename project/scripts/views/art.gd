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


static func sprite(texture: Texture2D, frames := 1) -> Sprite2D:
	var made := Sprite2D.new()
	made.texture = texture
	made.hframes = frames
	made.scale = PIXEL_SCALE
	return made


## Small words out in the world, readable on grass.
static func label(font_size: int, width := 260.0) -> Label:
	var made := Label.new()
	made.theme_type_variation = &"ForestLabel"
	made.add_theme_font_size_override("font_size", font_size)
	made.size = Vector2(width, font_size + 8)
	made.position = Vector2(-width / 2, 0)
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return made
