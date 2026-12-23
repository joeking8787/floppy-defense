class_name TrailView
extends Node2D
## Little lights that drift along the way corrupted Familiars will take.

const STAR := preload("res://assets/sprites/trail-star.png")
const GAP := 0.5
const SPACES_PER_SEC := 0.8

var _points := PackedVector2Array()
var _shift := 0.0


## `points` are the middles of the spaces along the way.
func follow(points: PackedVector2Array) -> void:
	_points = points
	queue_redraw()


func _process(delta: float) -> void:
	if GameState.calm:
		return
	_shift = fmod(_shift + delta * SPACES_PER_SEC, GAP)
	queue_redraw()


func _draw() -> void:
	var size := STAR.get_size() * Art.PIXEL
	var along := _shift
	while along < _points.size() - 1:
		var i := int(along)
		var point := _points[i].lerp(_points[i + 1], along - i)
		draw_texture_rect(STAR, Rect2((point - size / 2).snappedf(Art.PIXEL), size), false, Color(1, 1, 1, 0.85))
		along += GAP
