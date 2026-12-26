@tool
class_name PaintedBox
extends StyleBox
## A painted frame that stretches in the middle and keeps its corners. Unlike StyleBoxTexture its corners can be drawn
## smaller than they were painted, which keeps them sharp on a screen with small pixels.

@export var texture: Texture2D
## How far the corners reach into the picture, in its pixels.
@export var corner := 60.0
## How far they reach into the box. Small boxes make them smaller.
@export var shown_corner := 32.0
## How much of the bottom of the box stays clear, so a finger can land a little below what is drawn.
@export var clear_below := 0.0


func _draw(canvas: RID, rect: Rect2) -> void:
	if not texture:
		return
	rect.size.y -= clear_below
	var shown := minf(shown_corner, minf(rect.size.x, rect.size.y) / 2)
	var whole := texture.get_size()
	var from_x := [0.0, corner, whole.x - corner, whole.x]
	var from_y := [0.0, corner, whole.y - corner, whole.y]
	var to_x := [rect.position.x, rect.position.x + shown, rect.end.x - shown, rect.end.x]
	var to_y := [rect.position.y, rect.position.y + shown, rect.end.y - shown, rect.end.y]
	for y in 3:
		for x in 3:
			var to := Rect2(to_x[x], to_y[y], to_x[x + 1] - to_x[x], to_y[y + 1] - to_y[y])
			var from := Rect2(from_x[x], from_y[y], from_x[x + 1] - from_x[x], from_y[y + 1] - from_y[y])
			# A short middle shows a piece of the painting, not all of it squeezed.
			if x == 1:
				from.size.x = minf(from.size.x, to.size.x * corner / shown)
			if y == 1:
				from.size.y = minf(from.size.y, to.size.y * corner / shown)
			if to.has_area():
				texture.draw_rect_region(canvas, to, from)
