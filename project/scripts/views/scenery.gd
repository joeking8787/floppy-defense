class_name Scenery
## The trees, fences, lamps and other scenery of the Academy, from the letters of the map.
## Only the names of the pictures are here, so a region far away takes no picture memory.

const TILE := 64.0
const SMALL := "res://assets/painted/small/"
const ACADEMY := "res://assets/painted/academy/"
## Letters of the map, and the pictures one of them can have.
const THINGS: Dictionary[String, Array] = {
	"t": [SMALL + "tree-round.webp", SMALL + "tree-small.webp", SMALL + "tree-round.webp", SMALL + "tree-blossom.webp"],
	"p": [SMALL + "tree-pine.webp"],
	"b": [SMALL + "bush.webp"],
	"B": [SMALL + "bush-flower.webp"],
	"l": [SMALL + "lamp.webp"],
	"r": [SMALL + "boulder.webp"],
	"m": [SMALL + "glowcaps.webp"],
	"T": [SMALL + "table.webp"],
	"n": [SMALL + "banner-blue.webp", SMALL + "banner-purple.webp", SMALL + "banner-red.webp"],
	"F": [ACADEMY + "fountain.webp"],
	"Z": [ACADEMY + "benches.webp"],
	"1": [SMALL + "stall-teal.webp"],
	"2": [SMALL + "stall-purple.webp"],
	"3": [SMALL + "stall-gold.webp"],
}
## These join up with their neighbours, and have a frame for each way they can.
const JOINED: Dictionary[String, String] = {
	"f": SMALL + "fence.webp",
	"w": SMALL + "wall.webp",
	"h": SMALL + "hedge.webp",
}
## An empty garden bed nobody plants yet.
const SPARE_BED := SMALL + "bed.webp"
const SPARE_BED_LETTER := "P"
## Trees stand and grow a little differently from each other.
const TREES := "tp"


## Every picture this region's letters need.
static func pictures(region: RegionData) -> Array[String]:
	var all: Array[String] = []
	var letters := "".join(region.things)
	for letter in THINGS:
		if letter in letters:
			for picture: String in THINGS[letter]:
				if picture not in all:
					all.append(picture)
	for letter in JOINED:
		if letter in letters:
			all.append(JOINED[letter])
	if SPARE_BED_LETTER in letters:
		all.append(SPARE_BED)
	return all


## What stands on this tile of the world, or null.
static func make(map: MapData, x: int, y: int) -> Sprite2D:
	var letter := map.things[y][x]
	# The same mix every time, but no rows of twins.
	var pick := x * 7 + y * 3
	var thing: Sprite2D
	if letter in THINGS:
		thing = Art.sprite(load(THINGS[letter][pick % THINGS[letter].size()]))
	elif letter in JOINED:
		thing = Art.sprite(load(JOINED[letter]), 8)
		thing.frame = _joined(map, x, y, letter)
	elif letter == SPARE_BED_LETTER:
		thing = Art.sprite(load(SPARE_BED), 4)
	else:
		return null
	if letter in TREES:
		thing.scale *= 0.9 + 0.06 * (pick % 4)
		thing.flip_h = pick % 5 < 2
	thing.offset.y = -thing.texture.get_height() / 2.0
	var width: int = MapData.COVERS.get(letter, Vector2i.ONE).x
	thing.position = Vector2(x + (1.0 if width % 2 == 0 else 0.5), y + 1) * TILE
	return thing


## Fences and hedges join up: 1 for a neighbour on the left, 2 on the right, 4 below.
static func _joined(map: MapData, x: int, y: int, letter: String) -> int:
	var sum := 0
	if x > 0 and map.things[y][x - 1] == letter:
		sum += 1
	if x + 1 < map.things[y].length() and map.things[y][x + 1] == letter:
		sum += 2
	if y + 1 < map.things.size() and map.things[y + 1][x] == letter:
		sum += 4
	return sum
