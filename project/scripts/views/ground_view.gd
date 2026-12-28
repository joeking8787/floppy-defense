class_name GroundView
extends Node2D
## The Academy's ground, from the letters of the map. The shader paints it on one large rectangle.

const SHADER := preload("res://scenes/ground.gdshader")
const TILE := 64.0
## The painted grounds, with their ink. Expeditions use these.
const PAINTED: Dictionary[StringName, Texture2D] = {
	&"grass": preload("res://assets/painted/ground/grass.webp"),
	&"path": preload("res://assets/painted/ground/path.webp"),
	&"cobbles": preload("res://assets/painted/ground/cobbles.webp"),
	&"water": preload("res://assets/painted/ground/water.webp"),
	&"cliff": preload("res://assets/painted/ground/cliff.webp"),
	&"bank": preload("res://assets/painted/ground/cliff.webp"),
}
## The Academy's calm washes, without a line on anything she can walk on.
const WASHES: Dictionary[StringName, Texture2D] = {
	&"grass": preload("res://assets/painted/ground/wash-grass.webp"),
	&"path": preload("res://assets/painted/ground/wash-path.webp"),
	&"cobbles": preload("res://assets/painted/ground/wash-stone.webp"),
	&"water": preload("res://assets/painted/ground/wash-water.webp"),
	&"cliff": preload("res://assets/painted/ground/cliff.webp"),
	&"bank": preload("res://assets/painted/ground/wash-bank.webp"),
}
## The letters each ground covers, in the order the shader reads them. What is left is water.
## The road runs on under a bridge, so no water shows at the ends of its deck.
## The deck of the West Bridge isn't here, so the river shows through its crack.
const LOW: Array[String] = [".:=#%^", ":=", "#"]
const HIGH: Array[String] = ["%^", "^"]

## The ground goes on past the edges, where a panel covers half the screen or the screen is wider than the map.
const BEYOND := 1600.0

var _map: MapData
var _fine := 1.0
var _soft := false


## `fine` is how much larger than the Academy's it will be drawn, so the brush strokes stay the same size.
## `soft` is for an Expedition: the painted grounds, calmed down so whoever stands on them is seen first.
static func make(map: MapData, fine := 1.0, soft := false) -> GroundView:
	var view := GroundView.new()
	view._fine = fine
	view._soft = soft
	view._map = map
	return view


func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	var textures := PAINTED if _soft else WASHES
	for texture in textures:
		paint.set_shader_parameter(texture, textures[texture])
	paint.set_shader_parameter(&"ink", 1.0 if _soft else 0.0)
	paint.set_shader_parameter(&"low", _where(LOW, Image.FORMAT_RGB8))
	paint.set_shader_parameter(&"high", _where(HIGH, Image.FORMAT_RG8))
	paint.set_shader_parameter(&"size", _map.size() * TILE)
	paint.set_shader_parameter(&"flow", 0.0 if GameState.calm else 1.0)
	paint.set_shader_parameter(&"fine", _fine)
	paint.set_shader_parameter(&"calm", 1.0 if _soft else 0.0)
	material = paint


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _map.size() * TILE).grow(BEYOND), Color.WHITE)


## A picture with a pixel for each tile, and a colour channel for each ground.
func _where(grounds: Array[String], format: Image.Format) -> ImageTexture:
	var size := _map.size()
	var image := Image.create_empty(size.x, size.y, false, format)
	for y in size.y:
		for x in size.x:
			var there := Color.BLACK
			for i in grounds.size():
				there[i] = 1.0 if _map.ground[y][x] in grounds[i] else 0.0
			image.set_pixel(x, y, there)
	return ImageTexture.create_from_image(image)
