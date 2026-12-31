class_name AimView
extends Node2D
## While she aims a spell: a ring as wide as the hero can cast, and a circle where it would land, both at their true size.
## It lies on the ground, so it never covers anyone.

const EDGE := Color("fff3d0")
const SHADE := Color("3a2a34", 0.5)
## Around the circle for heroes who get puff back.
const MEND := Color("a8f0a0")
const PALE := Color("b9b4c0")

var hero: Expedition.Member

var _data: HeroData
var _tile := 128.0
## Seen from the hero, in tiles.
var _landing := Vector2.ZERO


static func make(for_hero: Expedition.Member, tile: float) -> AimView:
	var view := AimView.new()
	view.hero = for_hero
	view._data = for_hero.data
	view._tile = tile
	view.scale = Vector2(tile, tile)
	return view


## Call it every frame with where the spell would land, in tiles.
func follow(landing: Vector2) -> void:
	position = hero.walker.position * _tile
	_landing = landing - hero.walker.position
	queue_redraw()


func is_in_range() -> bool:
	return _landing.length() <= _data.skill_reach


func _draw() -> void:
	var color := _data.skill_color
	draw_circle(Vector2.ZERO, _data.skill_reach, Color(color, 0.12), true, -1, true)
	_ring(Vector2.ZERO, _data.skill_reach, color)
	var shown := color if is_in_range() else PALE
	if _data.skill_mend_spread > 0:
		draw_circle(_landing, _data.skill_mend_spread, Color(MEND if is_in_range() else PALE, 0.2), true, -1, true)
		draw_arc(_landing, _data.skill_mend_spread, 0, TAU, 64, MEND if is_in_range() else PALE, 0.04, true)
	draw_circle(_landing, _data.skill_spread, Color(shown, 0.42), true, -1, true)
	_ring(_landing, _data.skill_spread, EDGE if is_in_range() else PALE)


func _ring(at: Vector2, reach: float, color: Color) -> void:
	draw_arc(at, reach, 0, TAU, 96, SHADE, 0.11, true)
	draw_arc(at, reach, 0, TAU, 96, color, 0.06, true)
