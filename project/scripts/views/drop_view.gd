class_name DropView
extends Node2D
## A sparkle of Stardust or a Dino Pebble on the ground.

const STARDUST := preload("res://assets/sprites/stardust.png")
const PEBBLE := preload("res://assets/sprites/academy/item-dino-pebble.png")
const LEAVING_SOON_SEC := 3.0

var drop: Battle.Drop

var _star := Art.sprite(STARDUST)
var _time := randf() * 10


static func make(for_drop: Battle.Drop) -> DropView:
	var view := DropView.new()
	view.drop = for_drop
	return view


func _ready() -> void:
	if drop.is_pebble:
		_star.texture = PEBBLE
	add_child(_star)
	_star.position.y = -60
	create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).tween_property(_star, "position:y", 0.0, 0.45)


func _process(delta: float) -> void:
	_time += delta
	if drop.left > 0 and drop.left < LEAVING_SOON_SEC:
		modulate.a = 0.65 + 0.35 * cos(_time * 5)
