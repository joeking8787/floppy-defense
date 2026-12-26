@tool
class_name Feet
## Stands a picture on its painted foot, so whoever is lower on the screen is in front. Nothing is set by hand:
## tools/measure_feet.gd finds the feet.

const DATA := "res://data/feet.tres"
## The lowest part of a picture, which counts as its foot.
const LOWEST := 0.08
## Fainter than this is only a soft edge.
const SEEN := 0.4

static var _data: FeetData


static func of(texture: Texture2D) -> Vector3:
	if not _data:
		_data = load(DATA)
	return _data.feet.get(texture.resource_path, Vector3(0, texture.get_width(), 0))


## Puts the sprite's own position, which it is sorted by, at the bottom of what is painted.
static func stand(sprite: Sprite2D) -> void:
	sprite.centered = true
	sprite.offset.y = of(sprite.texture).z - sprite.texture.get_height() / 2.0 / sprite.vframes


## Slow, so only for tools and tests.
static func measure(texture: Texture2D, frames := 1) -> Vector3:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var cell := Vector2i(image.get_width() / frames, image.get_height())
	var bottom := -1
	for y in range(cell.y - 1, -1, -1):
		if range(image.get_width()).any(func(x: int) -> bool: return image.get_pixel(x, y).a > SEEN):
			bottom = y
			break
	if bottom < 0:
		return Vector3(0, cell.x, 0)
	var left := cell.x
	var right := 0
	for y in range(maxi(0, bottom - maxi(6, roundi(cell.y * LOWEST))), bottom + 1):
		for x in cell.x * frames:
			if image.get_pixel(x, y).a > SEEN:
				left = mini(left, x % cell.x)
				right = maxi(right, x % cell.x + 1)
	return Vector3(left, right, cell.y - 1 - bottom)


## Every picture that stands at the Academy, and how many frames it has.
static func standing() -> Dictionary[String, int]:
	var all: Dictionary[String, int] = {}
	for letter in Scenery.THINGS:
		if letter not in Scenery.FLAT:
			for picture: String in Scenery.THINGS[letter]:
				all[picture] = 1
	all[Scenery.SPARE_BED] = 1
	for building in Catalog.buildings():
		if not building.is_flat:
			all[building.picture] = building.frames
	return all
