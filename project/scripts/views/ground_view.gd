class_name GroundView
extends Node2D
## The Academy's ground: water with grass, dirt, paving and rock laid over it, each with soft edges.
##
## Every layer's tiles sit half a tile up and to the left, so each one covers a corner where four tiles of the map
## meet. Which of the four belong to the layer picks the picture's column; its row only varies the texture.
## Keep in step with tools/pixel_art/tiles.py.

const TILE := 16
## The texture repeats after this many tiles.
const SPAN := 8
const WATER := preload("res://assets/sprites/academy/ground-water.png")
const WATER_FRAMES := 4
const WATER_SEC := 0.28
## From the bottom up: the picture, and the letters of the map it covers.
const LAYERS: Array[Array] = [
	[preload("res://assets/sprites/academy/ground-grass.png"), ".:#%^"],
	[preload("res://assets/sprites/academy/ground-dirt.png"), ":"],
	[preload("res://assets/sprites/academy/ground-paving.png"), "#"],
	[preload("res://assets/sprites/academy/ground-rock.png"), "%^"],
	[preload("res://assets/sprites/academy/ground-high.png"), "^"],
]

var _map: MapData


static func make(map: MapData) -> GroundView:
	var view := GroundView.new()
	view._map = map
	return view


func _ready() -> void:
	scale = Art.PIXEL_SCALE
	position = -Vector2.ONE * TILE / 2 * Art.PIXEL
	var size := _map.size()
	var water := _add_layer(WATER)
	var source: TileSetAtlasSource = water.tile_set.get_source(0)
	for place in SPAN * SPAN:
		source.create_tile(Vector2i(0, place))
		if not GameState.calm:
			source.set_tile_animation_frames_count(Vector2i(0, place), WATER_FRAMES)
			for i in WATER_FRAMES:
				source.set_tile_animation_frame_duration(Vector2i(0, place), i, WATER_SEC)
	for y in size.y + 1:
		for x in size.x + 1:
			# Under solid land the water would only be painted over.
			if _corners(x, y, ".:#%^") != 15:
				water.set_cell(Vector2i(x, y), 0, Vector2i(0, _place(x, y)))
	for layer in LAYERS:
		var tiles := _add_layer(layer[0])
		source = tiles.tile_set.get_source(0)
		for y in size.y + 1:
			for x in size.x + 1:
				var column := _corners(x, y, layer[1])
				if column:
					var tile := Vector2i(column, _place(x, y))
					if not source.has_tile(tile):
						source.create_tile(tile)
					tiles.set_cell(Vector2i(x, y), 0, tile)


func _add_layer(texture: Texture2D) -> TileMapLayer:
	var tiles := TileMapLayer.new()
	tiles.tile_set = TileSet.new()
	tiles.tile_set.tile_size = Vector2i(TILE, TILE)
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	tiles.tile_set.add_source(source, 0)
	add_child(tiles)
	return tiles


func _place(x: int, y: int) -> int:
	return y % SPAN * SPAN + x % SPAN


## Adds up which corners belong: 1 top left, 2 top right, 4 bottom left, 8 bottom right.
func _corners(x: int, y: int, letters: String) -> int:
	var sum := 0
	for i in 4:
		var row := clampi(y - 1 + i / 2, 0, _map.ground.size() - 1)
		var column := clampi(x - 1 + i % 2, 0, _map.ground[row].length() - 1)
		if _map.ground[row][column] in letters:
			sum += 1 << i
	return sum
