class_name InteriorData
extends MapData
## The inside of one building: a map like the Academy's, with letters of its own for its floors, its walls and what stands there.
## Rooms are parts of one map with doorways between them. More floors go side by side, with BLANK between.
##
## On the ground, "." and ":" are floors, "=" is a doorway, where she walks and nothing stands, "W" is the painted face of a
## back wall, four tiles tall, "|" is the top of a wall between two rooms, and BLANK is black.

const TOP := "|"

## The picture that repeats over each floor letter, and over each back wall letter.
@export var floors: Dictionary[String, String] = {}
@export var walls: Dictionary[String, String] = {}
## Which piece each letter of `things` is. It stands as in MapData.COVERS, or hangs with its bottom edge on its tile's.
@export var pieces: Dictionary[String, StringName] = {}
## How far beside its tiles one is drawn, in tiles.
@export var nudges: Dictionary[String, Vector2] = {}
## Just inside the front door. Walking onto it takes her out.
@export var doormat: Rect2i
@export_file("*.webp") var doormat_picture := ""
@export var people: Array[InteriorPersonData] = []
## Where friends with an open order sit, one for each order, and where she stands to talk to them.
@export var seats: PackedVector2Array = []
@export var seats_from: PackedVector2Array = []
## What she hears the first time she comes in, written like the lines in QuestData.
@export var hello := ""
## What changes as the building gets better, the lowest tier first.
@export var tiers: Array[InteriorTierData] = []


## The same building as it is at this tier.
func at_tier(tier: int) -> InteriorData:
	var reached := tiers.filter(func(one: InteriorTierData) -> bool: return one.tier <= tier)
	if reached.is_empty():
		return self
	var map: InteriorData = duplicate()
	map.walls = walls.duplicate()
	map.pieces = pieces.duplicate()
	map.nudges = nudges.duplicate()
	for one: InteriorTierData in reached:
		map.walls.merge(one.walls, true)
		map.pieces.merge(one.pieces, true)
		map.nudges.merge(one.nudges, true)
	return map


## Null for a letter that is nothing.
func piece(letter: String) -> InteriorPieceData:
	return Catalog.interior_piece(pieces.get(letter, &""))


func covers(letter: String) -> Vector2i:
	var there := piece(letter)
	return there.size if there and there.stands() else Vector2i.ZERO


## The tiles these people stand on, or all of them. She walks around them. Whoever sits has a table there already.
func taken(who := people) -> Array[Rect2i]:
	var all: Array[Rect2i] = []
	for person in who:
		all.append(Rect2i(Vector2i(person.at), Vector2i.ONE))
	return all


## The tiles under every table she can tend.
func tables() -> Array[Rect2i]:
	var all: Array[Rect2i] = []
	for y in things.size():
		for x in things[y].length():
			var there := piece(things[y][x])
			if there and there.pots:
				all.append(under(x, y))
	return all


## The tiles that what stands at this letter covers.
func under(x: int, y: int) -> Rect2i:
	var tiles := covers(things[y][x])
	return Rect2i(Vector2i(x - (tiles.x - 1) / 2, y + 1 - tiles.y), tiles)


func is_floor(tile: Vector2i) -> bool:
	return _letter(tile) in OPEN


func is_wall_face(tile: Vector2i) -> bool:
	return _letter(tile) in walls


func is_wall_top(tile: Vector2i) -> bool:
	return _letter(tile) == TOP


## BLANK for everything past the map.
func _letter(tile: Vector2i) -> String:
	return ground[tile.y][tile.x] if Rect2i(Vector2i.ZERO, size()).has_point(tile) else BLANK
