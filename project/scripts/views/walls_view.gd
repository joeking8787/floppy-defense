class_name WallsView
extends Node2D
## The walls of a building's inside, from the letters of its map: the painted faces of the back walls, and the tops of the
## side and front walls, which are only a thin ledge because she looks over them.

const TILE := 64.0
## How wide the ledge is, in the world, and the dark line around it.
const LEDGE := 18.0
const LINE := 3.0
const WOOD := Color("d8b488")
const LIGHT := Color("ecd2a8")
const INK := Color("7d5a3c")
## The soft shade on the floor under a back wall, and how far it reaches.
const SHADE := Color("3b2415", 0.34)
const SHADE_DEEP := 34.0

var _map: InteriorData
var _pictures: Dictionary[String, Texture2D] = {}
var _ledges: Array[Rect2] = []


static func make(map: InteriorData) -> WallsView:
	var view := WallsView.new()
	view._map = map
	view.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for letter in map.walls:
		view._pictures[letter] = load(map.walls[letter])
	view._ledges = ledges(map)
	return view


## Where the tops of the walls are, in the world: beside and below everything indoors, and all of a wall between two rooms.
static func ledges(map: InteriorData) -> Array[Rect2]:
	var all: Array[Rect2] = []
	for y in map.size().y:
		for x in map.size().x:
			var tile := Vector2i(x, y)
			var at := Vector2(tile) * TILE
			if map.is_wall_top(tile):
				# In one piece from its first tile down, and into the front wall.
				if not map.is_wall_top(tile + Vector2i.UP):
					var end := y
					while map.is_wall_top(Vector2i(x, end)):
						end += 1
					var front := LEDGE if _is_outside(map, Vector2i(x, end)) else 0.0
					# Where nothing is beside it, it is as wide as the walls above and below.
					var beside := Vector2(LEDGE if _is_outside(map, tile + Vector2i.LEFT) else 0.0, LEDGE if _is_outside(map, tile + Vector2i.RIGHT) else 0.0)
					all.append(Rect2(at - Vector2(beside.x, 0), Vector2(TILE + beside.x + beside.y, (end - y) * TILE + front)))
				continue
			if not map.is_floor(tile) and not map.is_wall_face(tile):
				continue
			var is_left := _is_outside(map, tile + Vector2i.LEFT)
			var is_right := _is_outside(map, tile + Vector2i.RIGHT)
			if is_left:
				all.append(Rect2(at - Vector2(LEDGE, 0), Vector2(LEDGE, TILE)))
			if is_right:
				all.append(Rect2(at + Vector2(TILE, 0), Vector2(LEDGE, TILE)))
			if _is_outside(map, tile + Vector2i.DOWN):
				# Around the corners too.
				all.append(Rect2(at + Vector2(-LEDGE if is_left else 0.0, TILE), Vector2(TILE + (LEDGE if is_left else 0.0) + (LEDGE if is_right else 0.0), LEDGE)))
	return all


static func _is_outside(map: InteriorData, tile: Vector2i) -> bool:
	return not map.is_floor(tile) and not map.is_wall_face(tile) and not map.is_wall_top(tile)


func _draw() -> void:
	for letter in _pictures:
		for y in _map.size().y:
			for run in InteriorFloorView.runs(_map.ground[y], letter):
				var top := y
				while _map.is_wall_face(Vector2i(run.x, top - 1)):
					top -= 1
				InteriorFloorView.paint(self, _pictures[letter], Rect2i(run.x, y, run.y, 1), Vector2i(0, top))
				if _map.is_floor(Vector2i(run.x, y + 1)):
					_shade(Rect2(run.x * TILE, (y + 1) * TILE, run.y * TILE, SHADE_DEEP))
	for ledge in _ledges:
		draw_rect(ledge.grow(LINE), INK)
	for ledge in _ledges:
		draw_rect(ledge, WOOD)
	for ledge in _ledges:
		draw_rect(ledge.grow_individual(-LEDGE * 0.3, 0, -LEDGE * 0.3, 0) if ledge.size.y > ledge.size.x else ledge.grow_individual(0, -LEDGE * 0.3, 0, -LEDGE * 0.3), LIGHT)


func _shade(area: Rect2) -> void:
	var clear := Color(SHADE, 0)
	draw_polygon([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)], [SHADE, SHADE, clear, clear])
