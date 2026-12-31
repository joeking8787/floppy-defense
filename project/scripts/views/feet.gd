@tool
class_name Feet
## Stands a picture on its painted foot, so whoever is lower on the screen is in front. Nothing is set by hand:
## tools/measure_feet.gd finds the feet.

const DATA := "res://data/feet.tres"
## The lowest part of a picture, which counts as its foot.
const LOWEST := 0.08
## Fainter than this is only a soft edge.
const SEEN := 0.4
## The edge of a building is measured this often, and what ends higher than this hangs over the ground. In pixels.
const EVERY := 8
const HANGS := 72

static var _data: FeetData


static func of(texture: Texture2D) -> Vector3:
	if not _data:
		_data = load(DATA)
	return _data.feet.get(texture.resource_path, Vector3(0, texture.get_width(), 0))


## Puts the sprite's own position, which it is sorted by, at the bottom of what is painted.
static func stand(sprite: Sprite2D) -> void:
	sprite.centered = true
	sprite.offset.y = of(sprite.texture).z - sprite.texture.get_height() / 2.0 / sprite.vframes


## Where a building's walls meet the ground in this frame: points from left to right, in the world and seen from its foot.
## A gap between walls begins a new line. Empty for what has no edge measured.
static func edge(texture: Texture2D, frames := 1, frame := 0) -> Array[PackedVector2Array]:
	var lines: Array[PackedVector2Array] = []
	var below := of(texture).z
	var all: PackedFloat32Array = _data.edges.get(texture.resource_path, PackedFloat32Array())
	var number := all.size() / frames
	var line := PackedVector2Array()
	for i in number:
		var high := all[frame * number + i]
		if high >= 0:
			line.append(Vector2(i * EVERY + EVERY / 2.0 - texture.get_width() / frames / 2.0, below - high) * Art.unit(texture))
		if (high < 0 or i == number - 1) and line:
			lines.append(line)
			line = PackedVector2Array()
	return lines


## Slow, so only for tools and tests.
static func measure_edge(texture: Texture2D, frames := 1) -> PackedFloat32Array:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var wide := image.get_width() / frames
	var tall := image.get_height()
	var all := PackedFloat32Array()
	for frame in frames:
		var found: Array[float] = []
		for i in wide / EVERY:
			# The middle one of a few columns, so a painted blade of grass doesn't count.
			var highs: Array[float] = []
			for x in range(i * EVERY, (i + 1) * EVERY):
				var high := 0
				while high <= HANGS and image.get_pixel(frame * wide + x, tall - 1 - high).a <= SEEN:
					high += 1
				highs.append(high)
			highs.sort()
			found.append(highs[EVERY / 2])
		for i in found.size():
			var near := found.slice(maxi(0, i - 2), i + 3)
			near.sort()
			var high: float = near[near.size() / 2]
			all.append(high if high <= HANGS else -1.0)
	return all


## The pictures of buildings, whose shadow follows their edge.
static func grounded() -> Array[String]:
	var all: Array[String] = []
	for building in Catalog.buildings():
		if not building.is_flat and building.picture.begins_with(Scenery.ACADEMY) and building.picture not in all:
			all.append(building.picture)
	all.append_array(SpotView.wing_pictures())
	return all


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


## Every picture that stands at the Academy or inside its buildings, and how many frames it has.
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
	for picture in SpotView.wing_pictures():
		all[picture] = 1
	for piece in Catalog.interior_pieces():
		if piece.stands():
			all[piece.picture] = 1
	return all
