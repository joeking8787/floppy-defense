class_name Scenery
## The trees, fences, lamps and other scenery of the Academy, from the letters of the map. The inside of a building is a map
## too, whose letters are pieces of its own.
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
	"c": [SMALL + "wheelbarrow.webp"],
	"m": [SMALL + "glowcaps.webp"],
	"T": [SMALL + "table.webp"],
	"n": [SMALL + "banner-blue.webp", SMALL + "banner-purple.webp", SMALL + "banner-red.webp"],
	"F": [ACADEMY + "fountain.webp"],
	"Z": [ACADEMY + "benches.webp"],
	"1": [SMALL + "stall-teal.webp"],
	"2": [SMALL + "stall-purple.webp"],
	"3": [SMALL + "stall-gold.webp"],
	"W": [ACADEMY + "waterfall.webp"],
	"V": [ACADEMY + "waterfall.webp"],
	# The far wall with the deck, and the near wall.
	MapData.BRIDGE: [ACADEMY + "bridge-across.webp", ACADEMY + "bridge-across-near.webp"],
}
## These join up with their neighbours, and have a frame for each way they can.
const JOINED: Dictionary[String, String] = {
	"f": SMALL + "fence.webp",
	"w": SMALL + "wall.webp",
	"h": SMALL + "hedge.webp",
}
## A garden bed that is only for show.
const SPARE_BED := SMALL + "bed-flowers.webp"
const SPARE_BED_LETTER := "P"
## Trees stand and grow a little differently from each other.
const TREES := "tp"
## These lie on the ground, so nobody walks behind them.
const FLAT := "WV" + MapData.BRIDGE
## These cast no shadow: what joins would darken twice, and the benches only touch the ground at their two ends.
const SHADELESS := FLAT + "fwhZ"
## Grass grows at the foot of these.
const TUFTED := "lrcP"
const LAMP := "l"
## Around the lantern, in pixels of its picture.
const LAMP_LIGHT: Array[Rect2] = [Rect2(-88, -62, 280, 280)]
## A waterfall comes over the top edge of the map, and its letter stands where it meets the water. One is narrower.
const FALLING := preload("res://scenes/waterfall.gdshader")
const FALLS: Dictionary[String, float] = {"W": 1.0, "V": 0.875}
## From the top left corner of a bridge's deck to that of its picture, whose deck runs on past the posts by this much.
const BRIDGE_LANDING := 20.0
const BRIDGE_STEP := Vector2(-12 - BRIDGE_LANDING, -94)
## How far below the deck the near wall stands, in the world.
const NEAR_WALL_BELOW := 126.0
const NEAR_WALL_TOP := 340.0
## The walls indoors are pale, so the light of what hangs on them is softer.
const ON_WALL := 0.6
## This one hangs from the ceiling.
const CHANDELIER := &"chandelier"


## The little walnut block that a chain is fixed to, with its top edge at its own position. In the world.
class Bracket:
	extends Node2D

	const SIZE := Vector2(46, 11)
	const CUP := Vector2(20, 9)
	const LINE := 2.0
	const WALNUT := Color("6e4629")
	const LIT := Color("94653f")

	func _draw() -> void:
		for part: Rect2 in [Rect2(-CUP.x / 2, SIZE.y, CUP.x, CUP.y), Rect2(-SIZE.x / 2, 0, SIZE.x, SIZE.y)]:
			draw_rect(part.grow(LINE), WallsView.INK)
			draw_rect(part, WALNUT)
			draw_rect(Rect2(part.position, Vector2(part.size.x, 3)), LIT)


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
	if map is InteriorData:
		return _piece(map, letter, x, y)
	# The same mix every time, but no rows of twins.
	var pick := x * 7 + y * 3
	var thing: Sprite2D
	if letter in FALLS:
		return _waterfall(letter, x)
	elif letter == MapData.BRIDGE:
		thing = Art.sprite(load(THINGS[letter][0]))
		thing.centered = false
		thing.position = Vector2(x, y) * TILE + BRIDGE_STEP
		return thing
	elif letter in THINGS:
		thing = Art.sprite(load(THINGS[letter][pick % THINGS[letter].size()]))
	elif letter in JOINED:
		thing = Art.sprite(load(JOINED[letter]), 8)
		thing.frame = _joined(map, x, y, letter)
	elif letter == SPARE_BED_LETTER:
		thing = Art.sprite(load(SPARE_BED))
	else:
		return null
	if letter in TREES:
		thing.scale *= 0.9 + 0.06 * (pick % 4)
		thing.flip_h = pick % 5 < 2
	Feet.stand(thing)
	if letter in TUFTED:
		Tufts.grow(thing, Vector2i(x, y))
	if letter == LAMP:
		WarmLight.hang(thing, LAMP_LIGHT)
	thing.position = _foot(map, letter, x, y)
	return thing


## Whether it lies or hangs, so nobody walks behind it.
static func is_flat(map: MapData, letter: String) -> bool:
	return _hangs((map as InteriorData).piece(letter)) if map is InteriorData else letter in FLAT


static func casts_shadow(map: MapData, letter: String) -> bool:
	return (map as InteriorData).piece(letter).stands() if map is InteriorData else letter not in SHADELESS


## A door hangs in the way, so whoever is past it is behind it.
static func _hangs(piece: InteriorPieceData) -> bool:
	return not piece.stands() and not piece.opens


## The middle of its bottom edge, in the world.
static func _foot(map: MapData, letter: String, x: int, y: int) -> Vector2:
	return Vector2(x + (1.0 if map.covers(letter).x % 2 == 0 and map.covers(letter).x else 0.5), y + 1) * TILE


static func _piece(map: InteriorData, letter: String, x: int, y: int) -> Sprite2D:
	var piece := map.piece(letter)
	if not piece:
		return null
	var thing: Sprite2D
	if piece.pots:
		thing = GrowingTableView.make(piece, map.under(x, y))
	elif piece.opens:
		thing = GlassDoorView.make(map, x, y)
	else:
		thing = Sprite2D.new()
	Art.dress(thing, load(piece.picture))
	if piece.stands():
		Feet.stand(thing)
	else:
		thing.offset.y = -thing.texture.get_height() / 2.0
	if piece.place == FurnitureData.Place.HANGS and not piece.lights:
		thing.add_child(ShadowsView.OnWall.new())
	if piece.lights:
		WarmLight.hang(thing, piece.lights, 1.0 if piece.stands() else ON_WALL, WarmLight.AMBER)
	if piece.id == CHANDELIER:
		var bracket := Bracket.new()
		bracket.position.y = -thing.texture.get_height()
		bracket.scale = Vector2.ONE / thing.scale
		thing.add_child(bracket)
	thing.position = _foot(map, letter, x, y) + map.nudges.get(letter, Vector2.ZERO) * TILE
	return thing


## The wall of a bridge that Floppy walks behind.
static func near_wall(x: int, y: int) -> Sprite2D:
	var wall := Art.sprite(load(THINGS[MapData.BRIDGE][1]))
	wall.centered = false
	wall.offset.y = -NEAR_WALL_TOP
	wall.position = Vector2(x * TILE + BRIDGE_STEP.x + BRIDGE_LANDING, (y + MapData.BRIDGE_DECK.y) * TILE + NEAR_WALL_BELOW)
	return wall


static func _waterfall(letter: String, x: int) -> Sprite2D:
	var fall := Art.sprite(load(THINGS[letter][0]))
	fall.centered = false
	fall.scale *= FALLS[letter]
	fall.position.x = x * TILE
	fall.material = ShaderMaterial.new()
	(fall.material as ShaderMaterial).shader = FALLING
	return fall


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
