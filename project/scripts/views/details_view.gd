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
## What leans in the wind, and how tall each is painted, in pixels. Everything else is hard, or lies flat.
const LEANS: Dictionary[String, float] = {
	"g": 141, "s": 88, "f": 137, "v": 105, "V": 98, "l": 63, "L": 73, "d": 71, "D": 46, "j": 167,
}
const BLADES_TALL := 53.0
## How far a tip moves to each side, in the world.
const TIP := 4.0
## Tiles from one gust to the next, across and down, and how far a plant can be out of step with its neighbour.
const GUST := Vector2(15, 24)
const OUT_OF_STEP := 0.7
const SWAY := preload("res://scenes/sway.gdshader")

var _region: RegionData

static var _wind: ShaderMaterial


static func make(region: RegionData) -> DetailsView:
	var view := DetailsView.new()
	view._region = region
	view.material = wind()
	return view


## What everything that leans is drawn with.
static func wind() -> ShaderMaterial:
	if not _wind:
		_wind = ShaderMaterial.new()
		_wind.shader = SWAY
	_wind.set_shader_parameter(&"breeze", 0.0 if GameState.calm else 1.0)
	return _wind


## The colour that tells the shader to lean a plant: how far its picture's top edge goes, when, and its row in the picture.
## `tall` is how much of the picture it fills, `size` how large it is drawn and `foot` where it stands in the world.
static func leaning(frame: int, tall: float, size: float, foot: Vector2) -> Color:
	var picture: Texture2D = load(PICTURE)
	var cell_tall := picture.get_height() / ceilf(FRAMES / float(COLUMNS))
	var gust := foot / TILE / GUST
	var own := float(hash(foot) % 1000) / 1000 * OUT_OF_STEP
	return Color(2 + TIP * size * cell_tall / tall, fposmod((gust.x + gust.y) * TAU + own, TAU), frame / COLUMNS)


## How tall this piece is painted if it leans, or 0.
static func _tall(frame: int) -> float:
	return BLADES_TALL if frame == BLADES else LEANS.get(LETTERS[frame], 0.0) if frame < LETTERS.length() else 0.0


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
	var tall := _tall(piece.frame)
	var color := leaning(piece.frame, tall, piece.size, piece.foot) if tall else Color(1, 1, 1, piece.shows)
	var from := Vector2(piece.frame % COLUMNS, piece.frame / COLUMNS) * cell
	draw_texture_rect_region(picture, at, Rect2(from, cell), color)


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
			if not _is_lawn(Vector2i(x, y)) or not _is_lawn(Vector2i(x - 1, y)) or not _is_lawn(Vector2i(x + 1, y)) or taken.has(_region.at + Vector2i(x, y)):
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
			if ground[y][x] != "." or taken.has(_region.at + Vector2i(x, y)):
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
			if region.details[y][x] in LETTERS and not taken.has(tile):
				all.append(tile)
	return all


## Every tile something stands on. Looked up for each tile of the region, so it has to be quick.
static func _taken() -> Dictionary[Vector2i, bool]:
	var all: Dictionary[Vector2i, bool] = {}
	for spot in GameState.academy.spots:
		var space := spot.space()
		for y in range(space.position.y, space.end.y):
			for x in range(space.position.x, space.end.x):
				all[Vector2i(x, y)] = true
	return all
