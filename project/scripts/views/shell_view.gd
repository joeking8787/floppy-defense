class_name ShellView
extends Node2D
## The cut-open house around Floppy's room, with the garden around that. On a screen that shows more than the painting
## the garden goes on: its edge is laid again and again, every other time mirrored, so no seam shows.

## How much of each edge is only garden, in pixels of the picture.
const SIDES := 340.0
const ABOVE := 300.0
const BELOW := 136.0

var _picture: Texture2D


## A stretch of the picture along one side of the screen.
class Piece:
	var at: float
	var from: float
	var size: float
	var is_mirrored: bool

	func _init(stands_at: float, starts: float, reaches: float, mirrored: bool) -> void:
		at = stands_at
		from = starts
		size = reaches
		is_mirrored = mirrored


static func make(picture: Texture2D) -> ShellView:
	var view := ShellView.new()
	view._picture = picture
	view.scale = Vector2.ONE * Art.unit(picture)
	return view


func _ready() -> void:
	get_viewport().size_changed.connect(queue_redraw)


func _draw() -> void:
	var seen := get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
	var size := _picture.get_size()
	for down in pieces(size.y, ABOVE, BELOW, seen.position.y, seen.end.y):
		for across in pieces(size.x, SIDES, SIDES, seen.position.x, seen.end.x):
			var turned := Vector2(-1 if across.is_mirrored else 1, -1 if down.is_mirrored else 1)
			var corner := Vector2(across.at + (across.size if across.is_mirrored else 0.0), down.at + (down.size if down.is_mirrored else 0.0))
			var part := Vector2(across.size, down.size)
			draw_set_transform(corner, 0, turned)
			draw_texture_rect_region(_picture, Rect2(Vector2.ZERO, part), Rect2(Vector2(across.from, down.from), part))


## The whole length, and as much garden before and after it as it takes to cover from `least` to `most`.
static func pieces(length: float, garden_before: float, garden_after: float, least: float, most: float) -> Array[Piece]:
	var all: Array[Piece] = [Piece.new(0, 0, length, false)]
	var before := 0.0
	var is_mirrored := true
	while before > least:
		before -= garden_before
		all.append(Piece.new(before, 0, garden_before, is_mirrored))
		is_mirrored = not is_mirrored
	var after := length
	is_mirrored = true
	while after < most:
		all.append(Piece.new(after, length - garden_after, garden_after, is_mirrored))
		after += garden_after
		is_mirrored = not is_mirrored
	return all
