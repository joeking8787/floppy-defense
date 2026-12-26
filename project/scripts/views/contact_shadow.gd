@tool
class_name ContactShadow
extends Node2D
## A soft oval where something touches the ground, made in code. It is the colour of grass in the shade, not grey.
##
## Whoever walks carries one as a child: it hides behind its parent and never changes how things sort. What stands still
## has its shadow drawn by ShadowsView instead, flat on the ground, so it never falls over someone standing behind it.

const OLIVE := Color("2c3218")
const OPACITY := 0.62
## How deep an oval is for its width, and the most it can be: a wide house has a long shadow, not a round one.
const DEPTH := 0.34
const MOST_DEPTH := 84.0
## The rounded ends of a long one, for its depth.
const ENDS := 1.5

@export var width := 120.0:
	set(value):
		width = value
		queue_redraw()
## 0 takes the depth that suits the width.
@export var height := 0.0:
	set(value):
		height = value
		queue_redraw()
@export_range(0, 1) var opacity := OPACITY:
	set(value):
		opacity = value
		queue_redraw()
@export var tint := OLIVE:
	set(value):
		tint = value
		queue_redraw()

static var _oval: GradientTexture2D


static func make(wide: float) -> ContactShadow:
	var made := ContactShadow.new()
	made.width = wide
	return made


func _init() -> void:
	show_behind_parent = true


func _draw() -> void:
	paint(self, Vector2.ZERO, width, Color(tint, opacity), height)


## Draws one on anything, with its middle at `at`. They all share a picture, so many in a row are drawn at once.
static func paint(on: CanvasItem, at: Vector2, wide: float, color: Color, deep := 0.0) -> void:
	if not deep:
		deep = minf(wide * DEPTH, MOST_DEPTH)
	var oval := _picture()
	var half := oval.get_size() * Vector2(0.5, 1)
	var end := minf(wide / 2, deep * ENDS)
	var corner := at - Vector2(wide, deep) / 2
	on.draw_texture_rect_region(oval, Rect2(corner, Vector2(end, deep)), Rect2(Vector2.ZERO, half), color)
	on.draw_texture_rect_region(oval, Rect2(corner + Vector2(wide - end, 0), Vector2(end, deep)), Rect2(Vector2(half.x, 0), half), color)
	if wide > end * 2:
		# The middle column, stretched.
		on.draw_texture_rect_region(oval, Rect2(corner + Vector2(end, 0), Vector2(wide - end * 2, deep)), Rect2(half.x - 0.5, 0, 1, half.y), color)


static func _picture() -> GradientTexture2D:
	if not _oval:
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0, 0.35, 0.7, 1])
		fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.82), Color(1, 1, 1, 0.26), Color(1, 1, 1, 0)])
		_oval = GradientTexture2D.new()
		_oval.gradient = fade
		_oval.fill = GradientTexture2D.FILL_RADIAL
		_oval.fill_from = Vector2(0.5, 0.5)
		_oval.fill_to = Vector2(1, 0.5)
		_oval.width = 128
		_oval.height = 128
	return _oval
