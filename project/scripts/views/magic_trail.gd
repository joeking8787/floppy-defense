class_name MagicTrail
extends Node2D
## A tapering streak of light behind something that moves: deep colour outside, the light one in the core.

const LAYERS: Array[float] = [1.0, 0.62, 0.28]

var colors: Array[Color] = []
var width := 30.0
## How long light stays where it was drawn.
var lasts := 0.14
## Nothing more is coming, so it goes once the last light has faded.
var is_over := false

var _path := PackedVector2Array()
var _ages := PackedFloat32Array()


static func make(for_colors: Array[Color], wide: float, stays: float) -> MagicTrail:
	var trail := MagicTrail.new()
	trail.colors = for_colors
	trail.width = wide
	trail.lasts = stays
	return trail


func reach(point: Vector2) -> void:
	if _path and _path[-1].distance_to(point) < 3:
		_ages[-1] = 0
		return
	_path.append(point)
	_ages.append(0.0)


func _process(delta: float) -> void:
	for i in _ages.size():
		_ages[i] += delta
	while _ages and _ages[0] > lasts:
		_ages.remove_at(0)
		_path.remove_at(0)
	if is_over and _ages.is_empty():
		queue_free()
	queue_redraw()


func _draw() -> void:
	var count := _path.size()
	if count < 2:
		return
	var points := PackedVector2Array()
	var shades := PackedColorArray()
	var corners := PackedInt32Array()
	for layer in LAYERS.size():
		var color := colors[2 - layer]
		var start := points.size()
		for i in count:
			var ahead := _path[mini(i + 1, count - 1)] - _path[maxi(i - 1, 0)]
			var side := ahead.orthogonal().normalized() * width * 0.5 * LAYERS[layer] * maxf(0, 1 - _ages[i] / lasts)
			points.append(_path[i] + side)
			points.append(_path[i] - side)
			shades.append(color)
			shades.append(color)
			if i > 0:
				var here := start + i * 2
				corners.append_array([here - 2, here - 1, here + 1, here - 2, here + 1, here])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), corners, points, shades)
