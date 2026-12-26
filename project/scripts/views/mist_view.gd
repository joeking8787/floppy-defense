class_name MistView
extends Node2D
## Pale mist over a region whose gate is still closed. The road goes on into it and fades.

const SHADER := preload("res://scenes/mist.gdshader")
## It starts this many tiles before the edge.
const BEFORE := 3.0

var _region: RegionData


static func make(region: RegionData) -> MistView:
	var view := MistView.new()
	view._region = region
	return view


func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	paint.set_shader_parameter(&"edge", _region.at * AcademyWorld.TILE)
	paint.set_shader_parameter(&"into", Vector2(_region.at.sign()))
	paint.set_shader_parameter(&"flow", 0.0 if GameState.calm else 1.0)
	material = paint


## It lies right of the world or below it, and goes on as far as the ground does.
func _draw() -> void:
	var world := Rect2(Vector2.ZERO, Catalog.map.size() * AcademyWorld.TILE).grow(GroundView.BEYOND)
	var from := _region.at * AcademyWorld.TILE - Vector2(_region.at.sign()) * BEFORE * AcademyWorld.TILE
	var start := Vector2(from.x if _region.at.x else world.position.x, from.y if _region.at.y else world.position.y)
	draw_rect(Rect2(start, world.end - start), Color.WHITE)
