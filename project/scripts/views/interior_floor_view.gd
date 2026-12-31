class_name InteriorFloorView
extends Node2D
## The floors of a building's inside: one picture for each floor letter, repeating over the tiles it covers. The rest is black.

const TILE := 64.0
## The black goes on this far past the edges, where the screen is larger than the map or a panel moves it aside.
const BEYOND := 2400.0

var _map: InteriorData
var _pictures: Dictionary[String, Texture2D] = {}


static func make(map: InteriorData) -> InteriorFloorView:
	var view := InteriorFloorView.new()
	view._map = map
	view.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for letter in map.floors:
		view._pictures[letter] = load(map.floors[letter])
	return view


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _map.size() * TILE).grow(BEYOND), Color.BLACK)
	for letter in _pictures:
		for y in _map.size().y:
			for run in runs(_map.ground[y], letter):
				paint(self, _pictures[letter], Rect2i(run.x, y, run.y, 1), Vector2i.ZERO)


## Where this letter stands in a row: the first tile of each run, and how many there are.
static func runs(row: String, letter: String) -> Array[Vector2i]:
	var all: Array[Vector2i] = []
	for x in row.length():
		if row[x] != letter:
			continue
		if all and all[-1].x + all[-1].y == x:
			all[-1].y += 1
		else:
			all.append(Vector2i(x, 1))
	return all


## Covers these tiles with a picture that repeats every whole number of tiles, counted from `from`. So what is painted
## in pieces joins up.
static func paint(on: CanvasItem, picture: Texture2D, tiles: Rect2i, from: Vector2i) -> void:
	var repeats := (Art.size(picture) / TILE).round()
	var pixels := picture.get_size() / repeats
	on.draw_texture_rect_region(picture, Rect2(Rect2(tiles).position * TILE, tiles.size * TILE), Rect2(Vector2(tiles.position - from) * pixels, Vector2(tiles.size) * pixels))
