class_name Art
## Small helpers for drawing. Paintings are described in docs/painted-art.md, and the
## pixel art they are replacing in docs/pixel-art.md.

## How big each pixel of a picture is on screen.
const PIXEL := 4
## The same for the paintings, by folder.
const PAINTED: Dictionary[String, float] = {"academy/": 1.0, "small/": 1 / 1.5, "ui/": 0.5}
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


## How much of the world one pixel of a picture covers. Keep in step with tools/make_painted_art.py.
static func unit(texture: Texture2D) -> float:
	for folder in PAINTED:
		if texture.resource_path.begins_with("res://assets/painted/" + folder):
			return PAINTED[folder]
	return PIXEL


## How big a picture is in the world.
static func size(texture: Texture2D, frames := 1) -> Vector2:
	return Vector2(texture.get_width() / float(frames), texture.get_height()) * unit(texture)


## Paintings are drawn smoothly; pixel art is not.
static func filter(texture: Texture2D) -> CanvasItem.TextureFilter:
	return CanvasItem.TEXTURE_FILTER_NEAREST if unit(texture) == PIXEL else CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## Puts a picture on a sprite at the size it has in the world.
static func dress(made: Sprite2D, texture: Texture2D, frames := 1) -> void:
	made.texture = texture
	made.hframes = frames
	made.scale = Vector2.ONE * unit(texture)
	made.texture_filter = filter(texture)


static func sprite(texture: Texture2D, frames := 1) -> Sprite2D:
	var made := Sprite2D.new()
	dress(made, texture, frames)
	return made


## A painting drawn `height` tall in the world, whatever size it was packed at.
static func painting(texture: Texture2D, height: float, columns := 1, rows := 1) -> Sprite2D:
	var made := Sprite2D.new()
	made.texture = texture
	made.hframes = columns
	made.vframes = rows
	made.scale = Vector2.ONE * height * rows / texture.get_height()
	made.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
