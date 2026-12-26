class_name DetailsView
extends Node2D
## The small things on a region's ground: grass, ferns, stones. They lie flat under everyone and never block the way.
## All of them come from one picture and are drawn in one go, so a screen full costs no more than one.

const PICTURE := "res://assets/painted/small/details.webp"
## Tall grass, short grass, fern, stump, stones, pebbles, glowcaps and flowers, in the order of the picture.
const LETTERS := "gsfurocb"
const TILE := 64.0
## How far one may stand from the middle of its tile, in tiles, so no rows show.
const STRAY := Vector2(0.34, 0.26)
const SIZES := Vector2(0.86, 1.14)

var _region: RegionData


static func make(region: RegionData) -> DetailsView:
	var view := DetailsView.new()
	view._region = region
	return view


func _draw() -> void:
	var picture: Texture2D = load(PICTURE)
	var cell := Vector2(picture.get_width() / float(LETTERS.length()), picture.get_height())
	for spot in spots(_region):
		var random := RandomNumberGenerator.new()
		# The same every time she comes.
		random.seed = hash(spot)
		var size := cell * Art.unit(picture) * random.randf_range(SIZES.x, SIZES.y)
		var foot := Vector2(spot) + Vector2(0.5, 0.75) + STRAY * Vector2(random.randf_range(-1, 1), random.randf_range(-1, 1))
		var at := Rect2(foot * TILE - Vector2(size.x / 2, size.y), size)
		if random.randf() < 0.5:
			# A negative width draws it the other way round.
			at.size.x *= -1
		var letter := _region.details[spot.y - _region.at.y][spot.x - _region.at.x]
		draw_texture_rect_region(picture, at, Rect2(Vector2(LETTERS.find(letter) * cell.x, 0), cell))


## The tiles of the world with something small on them. What she builds takes its place.
static func spots(region: RegionData) -> Array[Vector2i]:
	var taken: Array[Rect2i] = []
	for building in Catalog.buildings():
		taken.append(building.footprint)
	var all: Array[Vector2i] = []
	for y in region.details.size():
		for x in region.details[y].length():
			var tile := region.at + Vector2i(x, y)
			if region.details[y][x] in LETTERS and not taken.any(func(patch: Rect2i) -> bool: return patch.has_point(tile)):
				all.append(tile)
	return all
