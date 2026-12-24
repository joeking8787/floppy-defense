class_name LittleBar
extends Node2D
## A small rounded bar over someone's head. Its position is the middle of its top edge.

const EDGE := 4.0
const DARK := Color("3a2a34")
const EMPTY := Color("76677c")

var size := Vector2(80, 10)
var color := Color.WHITE:
	set(value):
		if value != color:
			color = value
			queue_redraw()
## From 0 to 1.
var share := 1.0:
	set(value):
		if not is_equal_approx(value, share):
			share = value
			queue_redraw()


func _draw() -> void:
	var area := Rect2(Vector2(-size.x / 2, 0), size)
	draw_rounded(self, area.grow(EDGE), DARK)
	draw_rounded(self, area, EMPTY)
	draw_rounded(self, Rect2(area.position, Vector2(maxf(size.x * share, size.y), size.y)), color)


## A box with ends as round as they can be.
static func draw_rounded(on: CanvasItem, area: Rect2, fill: Color, corner := area.size.y / 2) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(ceili(corner))
	on.draw_style_box(box, area)
