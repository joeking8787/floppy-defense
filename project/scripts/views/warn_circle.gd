class_name WarnCircle
extends Node2D
## Where a dinosaur is about to bump. It fills up, and then the bump comes.

const EDGE := Color("e8743f")

var beast: Expedition.Beast


static func make(for_beast: Expedition.Beast, tile: float) -> WarnCircle:
	var circle := WarnCircle.new()
	circle.beast = for_beast
	circle.position = for_beast.aim * tile
	# Seen a little from the front, like the shadows.
	circle.scale = Vector2(tile, tile)
	return circle


func _process(_delta: float) -> void:
	if beast.mood != Expedition.Mood.WARN or beast.blight <= 0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var reach := beast.kind.circle
	var share := 1 - clampf(beast.left / beast.kind.warn_sec, 0, 1)
	draw_circle(Vector2.ZERO, reach, Color(EDGE, 0.22), true, -1, true)
	draw_circle(Vector2.ZERO, reach * share, Color(EDGE, 0.4), true, -1, true)
	draw_arc(Vector2.ZERO, reach, 0, TAU, 48, Color("fff3d0"), 0.1, true)
	draw_arc(Vector2.ZERO, reach, 0, TAU, 48, EDGE, 0.055, true)
