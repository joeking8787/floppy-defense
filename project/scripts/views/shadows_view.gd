class_name ShadowsView
extends Node2D
## The shadows of everything in a region that stands still, all drawn in one go under everyone.

## A crown or a roof makes the shadow a little wider than the foot.
const SPREAD := 0.4
const LARGER := 1.25
## The middle lies this much of its depth above the foot, so it reaches under the thing and shows in front.
const BACK := 0.06
## A building stands in the ground. Its shadow follows the foot of its walls: a dark line where they meet, and a soft one
## further out. How far each reaches down, and how strong it is.
const LINES: Array[Vector2] = [Vector2(40, 0.42), Vector2(13, 0.6)]
## It starts this far up behind the wall, and fades this far beyond the corners.
const BEHIND := 10.0
const CORNER := 22.0

## Indoors a floor is flat and bright, so what stands there needs more to hold it down: an oval as wide as all of its
## picture, and a dark line under its feet. How much of the picture's width, how strong, and how deep the line is.
const INDOORS_WIDE := 1.08
const INDOORS_OPACITY := 0.66
const LINE_OPACITY := 0.62
const LINE_DEEP := 16.0

## Indoors it is brown, because nothing is green in there.
var tint := ContactShadow.OLIVE

## Where each one's foot is, and how wide its shadow is.
var _feet: Dictionary[Sprite2D, Vector3] = {}
## The pictures of buildings, and where they stand.
var _buildings: Dictionary[Sprite2D, Vector2] = {}


## What hangs on a wall throws its own shape on it, a little lower and soft at the edge. It hides behind the picture, and
## fades with it.
class OnWall:
	extends Node2D

	const TINT := Color("2c1a0e")
	## Where each copy of the picture lies, in the world, and how strong it is. Together they are about 0.34.
	const COPIES: Array[Vector3] = [Vector3(0, 6, 0.1), Vector3(-3, 9, 0.1), Vector3(3, 9, 0.1), Vector3(0, 12, 0.1)]

	func _init() -> void:
		show_behind_parent = true

	func _draw() -> void:
		var sprite := get_parent() as Sprite2D
		for copy in COPIES:
			draw_texture(sprite.texture, sprite.get_rect().position + Vector2(copy.x, copy.y) / sprite.scale, Color(TINT, copy.z))


## `sprite` stands with its foot on its own position, which is `at` in the world.
func add(sprite: Sprite2D, at: Vector2) -> void:
	if Feet.edge(sprite.texture, sprite.hframes, sprite.frame):
		_buildings[sprite] = at
		# Once it is mended its walls stand a little differently.
		sprite.frame_changed.connect(queue_redraw)
		queue_redraw()
		return
	var foot := Feet.of(sprite.texture)
	var full := sprite.texture.get_width() / float(sprite.hframes)
	var wide := lerpf(foot.y - foot.x, full, SPREAD) * LARGER
	var middle := (foot.x + foot.y - full) / 2 * (-1 if sprite.flip_h else 1)
	if _is_indoors():
		wide = full * INDOORS_WIDE
		middle = 0.0
	_feet[sprite] = Vector3(at.x + middle * sprite.scale.x, at.y, wide * sprite.scale.x)
	queue_redraw()


## It is being lifted, or goes away while the rest stays.
func drop(sprite: Sprite2D) -> void:
	_feet.erase(sprite)
	if _buildings.erase(sprite):
		sprite.frame_changed.disconnect(queue_redraw)
	queue_redraw()


func _is_indoors() -> bool:
	return tint != ContactShadow.OLIVE


func _draw() -> void:
	for foot: Vector3 in _feet.values():
		var deep := minf(foot.z * ContactShadow.DEPTH, ContactShadow.MOST_DEPTH)
		ContactShadow.paint(self, Vector2(foot.x, foot.y - deep * BACK), foot.z, Color(tint, INDOORS_OPACITY if _is_indoors() else ContactShadow.OPACITY))
	if _is_indoors():
		for foot: Vector3 in _feet.values():
			ContactShadow.paint(self, Vector2(foot.x, foot.y), foot.z / INDOORS_WIDE, Color(tint, LINE_OPACITY), LINE_DEEP)
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for sprite in _buildings:
		# They leave together, but not in the same moment.
		if not is_instance_valid(sprite):
			continue
		for line in Feet.edge(sprite.texture, sprite.hframes, sprite.frame):
			for how in LINES:
				_add_band(line, _buildings[sprite], how, points, colors, indices)
	# All of them in one go.
	if points:
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)


## A band under the foot of a wall that fades downwards and at both ends. `how` is one of LINES.
func _add_band(line: PackedVector2Array, at: Vector2, how: Vector2, points: PackedVector2Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var first := points.size()
	var ends := PackedVector2Array([line[0] - Vector2(CORNER, 0)])
	ends.append_array(line)
	ends.append(line[-1] + Vector2(CORNER, 0))
	for i in ends.size():
		var is_end := i == 0 or i == ends.size() - 1
		var shows := 0.0 if is_end else how.y
		points.append_array([at + ends[i] - Vector2(0, BEHIND), at + ends[i], at + ends[i] + Vector2(0, how.x * 0.4), at + ends[i] + Vector2(0, how.x)])
		for share: float in [1, 1, 0.42, 0]:
			colors.append(Color(tint, shows * share))
		if i:
			for row in 3:
				var here := first + i * 4 + row
				indices.append_array([here - 4, here, here - 3, here - 3, here, here + 1])
