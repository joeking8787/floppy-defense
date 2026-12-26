class_name DetailsView
extends Node2D
## The small things on a region's ground: grass, ferns, stones. They lie flat under everyone and never block the way.
## All of them come from one picture and are drawn in one go, so a screen full costs no more than one.

const PICTURE := "res://assets/painted/small/details.webp"
## In the order of the picture: tall grass, short grass, fern, stump, stones, pebbles, glowcaps, flower bush, clover, a little
## clover, four kinds of flowers in the grass, toadstools, fallen leaves, watering can, basket, pot, four stepping stones, and
## then what is in the water: a lily, lily pads, a bud, reeds and a stone.
const LETTERS := "gsfurocb" + "vVlLdDmakep" + "1234" + "ynijq"
const IN_WATER := "ynijq"
## Special enough to be fun to come across.
const FINDS := "ucmke"
const COLUMNS := 8
const TILE := 64.0
## How far one may stand from the middle of its tile, in tiles, so no rows show.
const STRAY := Vector2(0.34, 0.26)
const SIZES := Vector2(0.86, 1.14)
## After the letters come a few blades of grass and one pebble, which nobody places: they are strewn along the paths.
const BLADES := 28
const PEBBLE := 29
## Then the strokes of the brush, dark, pale and in flecks. They break up the lawn, softly, and don't stand on it.
const STROKES := 30
const FRAMES := 33
## How many tiles of lawn have one, how strong it is, and how much of all of them is dark, pale and flecks.
const STROKED := 0.17
const STROKE_SHOWS := Vector2(0.45, 0.9)
const STROKE_KINDS: Array[float] = [0.5, 0.86]
## They come in little bunches with bare edge between: how many in one, how wide it is in tiles, and how many tiles have one.
const BUNCH := Vector2i(3, 5)
const BUNCH_WIDE := 0.32
const BUNCHES := 0.4
const PEBBLES := 0.25
## How far from the edge of the path they lie, in tiles: from just on it to well into the grass.
const FROM_EDGE := Vector2(-0.12, 0.42)
## What stands firmly enough for a shadow, and how wide that is.
const SHADED: Dictionary[String, float] = {"u": 150, "r": 96, "c": 50, "b": 78, "f": 70, "m": 78, "k": 66, "e": 78, "p": 34}
const LIGHTER := 0.42

var _region: RegionData


static func make(region: RegionData) -> DetailsView:
	var view := DetailsView.new()
	view._region = region
	return view


func _draw() -> void:
	var picture: Texture2D = load(PICTURE)
	var cell := picture.get_size() / Vector2(COLUMNS, ceilf(FRAMES / float(COLUMNS)))
	for piece in _strokes():
		_paint(picture, cell, piece)
	var pieces: Array[Piece] = _strewn()
	for spot in spots(_region):
		var random := RandomNumberGenerator.new()
		# The same every time she comes.
		random.seed = hash(spot)
		var piece := Piece.new()
		piece.size = random.randf_range(SIZES.x, SIZES.y)
		piece.foot = (Vector2(spot) + Vector2(0.5, 0.75) + STRAY * Vector2(random.randf_range(-1, 1), random.randf_range(-1, 1))) * TILE
		piece.is_turned = random.randf() < 0.5
		piece.frame = LETTERS.find(_region.details[spot.y - _region.at.y][spot.x - _region.at.x])
		pieces.append(piece)
	pieces.sort_custom(func(a: Piece, b: Piece) -> bool: return a.foot.y < b.foot.y)
	# All the shadows first: two pictures in turns would be drawn one by one.
	for piece in pieces:
		var letter := LETTERS[piece.frame] if piece.frame < LETTERS.length() else ""
		if letter in SHADED:
			ContactShadow.paint(self, piece.foot - Vector2(0, 4), SHADED[letter] * piece.size, Color(ContactShadow.OLIVE, LIGHTER))
	for piece in pieces:
		_paint(picture, cell, piece)


func _paint(picture: Texture2D, cell: Vector2, piece: Piece) -> void:
	var size := cell * Art.unit(picture) * piece.size
	var at := Rect2(piece.foot - Vector2(size.x / 2, size.y), size)
	if piece.is_turned:
		# A negative width draws it the other way round.
		at.size.x *= -1
	var from := Vector2(piece.frame % COLUMNS, piece.frame / COLUMNS) * cell
	draw_texture_rect_region(picture, at, Rect2(from, cell), Color(1, 1, 1, piece.shows))


class Piece:
	var frame := 0
	var foot := Vector2.ZERO
	var size := 1.0
	var is_turned := false
	var shows := 1.0


## Strokes of the brush all over the open lawn.
func _strokes() -> Array[Piece]:
	var all: Array[Piece] = []
	var taken := _taken()
	for y in _region.ground.size():
		for x in _region.size.x:
			var random := RandomNumberGenerator.new()
			random.seed = hash(Vector3i(x, y, 2))
			if not _region.strewn.has_point(Vector2i(x, y)) or random.randf() > STROKED:
				continue
			if not _is_lawn(Vector2i(x, y)) or not _is_lawn(Vector2i(x - 1, y)) or not _is_lawn(Vector2i(x + 1, y)) or _is_in(taken, _region.at + Vector2i(x, y)):
				continue
			var piece := Piece.new()
			var kind := random.randf()
			piece.frame = STROKES + (0 if kind < STROKE_KINDS[0] else 1 if kind < STROKE_KINDS[1] else 2)
			piece.size = random.randf_range(0.7, 1.15)
			piece.is_turned = random.randf() < 0.5
			piece.shows = random.randf_range(STROKE_SHOWS.x, STROKE_SHOWS.y)
			piece.foot = (Vector2(_region.at + Vector2i(x, y)) + Vector2(random.randf(), random.randf_range(0.5, 0.9))) * TILE
			all.append(piece)
	return all


func _is_lawn(tile: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, _region.size).has_point(tile) and _region.ground[tile.y][tile.x] == "."


## Blades and pebbles where grass meets a path.
func _strewn() -> Array[Piece]:
	var all: Array[Piece] = []
	var ground := _region.ground
	var taken := _taken()
	for y in range(_region.strewn.position.y, _region.strewn.end.y):
		for x in range(_region.strewn.position.x, _region.strewn.end.x):
			if ground[y][x] != "." or _is_in(taken, _region.at + Vector2i(x, y)):
				continue
			var random := RandomNumberGenerator.new()
			random.seed = hash(Vector3i(x, y, 1))
			for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var beside := Vector2i(x, y) + side
				if not Rect2i(Vector2i.ZERO, _region.size).has_point(beside) or ground[beside.y][beside.x] != ":":
					continue
				if random.randf() > BUNCHES:
					continue
				var middle := random.randf_range(-0.5, 0.5)
				for i in random.randi_range(BUNCH.x, BUNCH.y):
					var piece := Piece.new()
					piece.frame = PEBBLE if random.randf() < PEBBLES else BLADES
					piece.size = random.randf_range(0.6, 1.3)
					piece.is_turned = random.randf() < 0.5
					var inward := 0.5 - random.randf_range(FROM_EDGE.x, FROM_EDGE.y)
					var along := Vector2(side.y, side.x) * (middle + random.randf_range(-BUNCH_WIDE, BUNCH_WIDE))
					piece.foot = (Vector2(_region.at + Vector2i(x, y)) + Vector2(0.5, 0.5) + Vector2(side) * inward + along) * TILE
					all.append(piece)
	return all


## The tiles of the world with something small on them. What she builds takes its place.
static func spots(region: RegionData) -> Array[Vector2i]:
	var taken := _taken()
	var all: Array[Vector2i] = []
	for y in region.details.size():
		for x in region.details[y].length():
			var tile := region.at + Vector2i(x, y)
			if region.details[y][x] in LETTERS and not _is_in(taken, tile):
				all.append(tile)
	return all


static func _taken() -> Array[Rect2i]:
	var all: Array[Rect2i] = []
	for building in Catalog.buildings():
		all.append(building.footprint)
	return all


static func _is_in(patches: Array[Rect2i], tile: Vector2i) -> bool:
	return patches.any(func(patch: Rect2i) -> bool: return patch.has_point(tile))
