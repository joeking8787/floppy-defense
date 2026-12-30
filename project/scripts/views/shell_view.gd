class_name ShellView
extends Node2D
## The cut-open house around Floppy's room, with the garden around that. On a screen that shows more than the painting
## the garden goes on: its edge is laid again and again, every other time mirrored, so no seam shows.
## With more rooms side by side, the ends of the painting stand around all of them, and its beam and its sill go on past
## the walls between them. Those walls are a Divider, which is sorted with whatever stands in the rooms.

## How much of each edge is only garden, in pixels of the picture.
const SIDES := 340.0
const ABOVE := 300.0
const BELOW := 136.0
## The hole for the room, in pixels of the picture. The strips around it reach a little into it, because it was cut by hand.
const HOLE := Rect2(484, 500, 1792, 1280)
const RAGGED := 20.0
## A wall between two rooms, in the same pixels.
const GAP := 256.0
## The lower part of such a wall, in front of whoever goes through its doorway.
const FRONT_WALL := 1652.0
## The beam and the sill have an end, so the two halves above a wall meet in its middle. Leaves and grass blend instead.
const BEAM := Vector2(362, 500)
const SILL := Vector2(FRONT_WALL, 1896)
## A piece of the beam with nothing growing on it, for the lintel and the planks of a doorway.
const CLEAN_WOOD := Rect2(1180, 382, 256, 50)
const LINE := Color("5f412c")
const PLASTER := Color("efe0c0")
## How much of the painting's posts stands on either side of the plaster of a wall between two rooms, in pixels.
const POST := 102.0
## Where that plaster shows in front: under the beam, and down to the sill.
const PLASTER_ROWS: Array[Vector2] = [Vector2(470, 500), Vector2(FRONT_WALL, 1808)]

var _picture: Texture2D
var _rooms := 1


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


## `rooms` is how many it goes around, side by side.
static func make(picture: Texture2D, rooms := 1) -> ShellView:
	var view := ShellView.new()
	view._picture = picture
	view._rooms = rooms
	view.scale = Vector2.ONE * Art.unit(picture)
	return view


func _ready() -> void:
	get_viewport().size_changed.connect(queue_redraw)


func _draw() -> void:
	var seen := get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
	var size := _picture.get_size()
	var length := _length()
	if _rooms > 1:
		# It is not drawn again as the view glides along, so it covers all the view can reach.
		var wide := seen.size.x
		seen.position.x = -wide
		seen.end.x = length + wide
	for down in pieces(size.y, ABOVE, BELOW, seen.position.y, seen.end.y):
		for across in pieces(length, SIDES, SIDES, seen.position.x, seen.end.x):
			if across.at == 0 and _rooms > 1:
				_draw_rooms(down)
				continue
			var from_x := across.from if across.at <= 0 else across.from - length + size.x
			var turned := Vector2(-1 if across.is_mirrored else 1, -1 if down.is_mirrored else 1)
			var corner := Vector2(across.at + (across.size if across.is_mirrored else 0.0), down.at + (down.size if down.is_mirrored else 0.0))
			var part := Vector2(across.size, down.size)
			draw_set_transform(corner, 0, turned)
			draw_texture_rect_region(_picture, Rect2(Vector2.ZERO, part), Rect2(Vector2(from_x, down.from), part))


func _length() -> float:
	return _picture.get_width() + (_rooms - 1) * (HOLE.size.x + GAP)


## One stretch of the height, across all the rooms.
func _draw_rooms(down: Piece) -> void:
	draw_set_transform(Vector2(0, down.at + (down.size if down.is_mirrored else 0.0)), 0, Vector2(1, -1 if down.is_mirrored else 1))
	var width := _picture.get_width()
	var bottom := down.from + down.size
	var is_house := down.at == 0
	var rows: Array[Vector2] = [Vector2(down.from, bottom)]
	if is_house:
		# Between these are the rooms.
		rows = [Vector2(0, HOLE.position.y), Vector2(HOLE.end.y - RAGGED, bottom)]
	var left := HOLE.position.x + RAGGED
	var right := HOLE.end.x - RAGGED
	_strip(down, 0, left, 0, down.from, bottom)
	_strip(down, right, width, _length() - width, down.from, bottom)
	for i in _rooms:
		var shift := i * (HOLE.size.x + GAP)
		for row in rows:
			_strip(down, left if i == 0 else HOLE.position.x, right if i == _rooms - 1 else HOLE.end.x, shift, row.x, row.y)
		if i == 0:
			continue
		if not is_house:
			_blend(down, shift, down.from, bottom)
			continue
		_blend(down, shift, 0, BEAM.x)
		_blend(down, shift, SILL.y, bottom)
		for row: Vector2 in [BEAM, SILL]:
			_strip(down, HOLE.position.x - GAP / 2, HOLE.position.x, shift, row.x, row.y)
			_strip(down, HOLE.end.x, HOLE.end.x + GAP / 2, shift - HOLE.size.x - GAP, row.x, row.y)
		for row in PLASTER_ROWS:
			var plaster := Rect2(HOLE.position.x + shift - GAP + POST, row.x, GAP - 2 * POST, row.y - row.x)
			draw_rect(plaster, PLASTER)
			for x: float in [plaster.position.x, plaster.end.x]:
				draw_line(Vector2(x, row.x), Vector2(x, row.y), LINE, 3)


## Part of the picture, moved this far to the right.
func _strip(down: Piece, from_x: float, to_x: float, shift: float, from_y: float, to_y: float) -> void:
	var part := Vector2(to_x - from_x, to_y - from_y)
	draw_texture_rect_region(_picture, Rect2(Vector2(from_x + shift, from_y - down.from), part), Rect2(Vector2(from_x, from_y), part))


## Above or below a wall between two rooms: what is right of the hole turns into what is left of it.
func _blend(down: Piece, shift: float, from_y: float, to_y: float) -> void:
	_strip(down, HOLE.end.x, HOLE.end.x + GAP, shift - HOLE.size.x - GAP, from_y, to_y)
	var from := Rect2(HOLE.position.x - GAP, from_y, GAP, to_y - from_y)
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	for corner: Vector2 in [from.position, Vector2(from.end.x, from_y), from.end, Vector2(from.position.x, to_y)]:
		points.append(corner + Vector2(shift, -down.from))
		uvs.append(corner / _picture.get_size())
	draw_polygon(points, [Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)], uvs, _picture)


## The wall between two rooms, down to its doorway. Its own place is where that begins, so Floppy is before the wall as
## she goes through. Across it counts from its left edge, in the world.
class Divider:
	extends Node2D

	const PLASTER_SHADE := Color("d3bd96")
	const TIMBER := Color("9a6d47")
	const LINTEL := 34.0
	const ARCH := 58.0

	var _picture: Texture2D
	var _width: float
	## How far up the painted hole begins.
	var _tall: float

	static func make(picture: Texture2D, width: float, tall: float) -> Divider:
		var made := Divider.new()
		made._picture = picture
		made._width = width
		made._tall = tall
		return made

	func _draw() -> void:
		var unit := Art.unit(_picture)
		var post := POST * unit
		var ragged := RAGGED * unit
		var part := Vector2(POST + RAGGED, _tall / unit)
		var top := HOLE.position.y - RAGGED
		draw_rect(Rect2(0, -_tall, _width, _tall), PLASTER)
		draw_texture_rect_region(_picture, Rect2(-ragged, -_tall, post + ragged, _tall), Rect2(Vector2(HOLE.end.x - RAGGED, top), part))
		draw_texture_rect_region(_picture, Rect2(_width - post, -_tall, post + ragged, _tall), Rect2(Vector2(HOLE.position.x - POST, top), part))
		draw_rect(Rect2(post, -_tall, 7, _tall), PLASTER_SHADE)
		for x: float in [post, _width - post]:
			draw_line(Vector2(x, -_tall), Vector2(x, 0), LINE, 2.5)
		for is_right: bool in [false, true]:
			_draw_bracket(is_right)
		var lintel := Rect2(-6, -LINTEL, _width + 12, LINTEL)
		draw_texture_rect_region(_picture, lintel, CLEAN_WOOD)
		draw_rect(lintel, LINE, false, 3)

	## A curved piece of timber in an upper corner of the doorway.
	func _draw_bracket(is_right: bool) -> void:
		var points := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			points.append(Vector2.ONE * ARCH - Vector2.from_angle(i / 12.0 * PI / 2) * ARCH)
		if is_right:
			for i in points.size():
				points[i].x = _width - points[i].x
		draw_colored_polygon(points, TIMBER)
		draw_polyline(points.slice(1), LINE, 3, true)


## The planks in a doorway between two rooms. They lie with the floors.
class Threshold:
	extends Node2D

	const PLANKS := 4

	var _picture: Texture2D
	var _size: Vector2

	static func make(picture: Texture2D, size: Vector2) -> Threshold:
		var made := Threshold.new()
		made._picture = picture
		made._size = size
		return made

	func _draw() -> void:
		for i in PLANKS + 1:
			var top := i * _size.y / PLANKS
			if i < PLANKS:
				draw_texture_rect_region(_picture, Rect2(0, top, _size.x, _size.y / PLANKS), CLEAN_WOOD)
			draw_line(Vector2(0, top), Vector2(_size.x, top), Color(LINE, 0.7), 2)
		for x: float in [0.0, _size.x]:
			draw_line(Vector2(x, 0), Vector2(x, _size.y), Color(LINE, 0.7), 3)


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
