class_name DropView
extends Node2D
## A sparkle of Stardust or a Dino Pebble on the ground.

const STARDUST := preload("res://assets/painted/ui/item-star.webp")
const PEBBLE := preload("res://assets/painted/ui/item-dino-pebble.webp")

var drop: Battle.Drop

var _star := Art.sprite(STARDUST)


static func make(for_drop: Battle.Drop) -> DropView:
	var view := DropView.new()
	view.drop = for_drop
	return view


func _ready() -> void:
	if drop.is_pebble:
		_star.texture = PEBBLE
	_star.scale *= 0.8
	add_child(_star)
	_star.position.y = -60
	create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).tween_property(_star, "position:y", 0.0, 0.45)

