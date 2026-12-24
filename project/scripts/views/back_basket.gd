class_name BackBasket
extends Node2D
## The basket on Floppy's back, with what she carries peeking out.

const BASKET := preload("res://assets/painted/small/back-basket.webp")
const MOST_SHOWN := 6
## Over the shoulder she isn't facing, measured from her feet.
const BACK := Vector2(-44, -78)

var _items: Array[Sprite2D] = []


func _ready() -> void:
	for i in MOST_SHOWN:
		var item := Art.sprite(BASKET)
		item.scale *= 0.55
		# Two rows of three, the back row higher up.
		item.position = Vector2(-20 + 20 * (i % 3), -10 - 14 * (1 - i / 3)) + BACK
		add_child(item)
		_items.append(item)
	var basket := Art.sprite(BASKET)
	basket.position = BACK
	add_child(basket)


func _process(_delta: float) -> void:
	var carried: Array[ItemData] = []
	for item in Catalog.items():
		for i in GameState.academy.count(item.id):
			carried.append(item)
	for i in MOST_SHOWN:
		# Filled from the front row, so nothing floats.
		var shown := _items[MOST_SHOWN - 1 - i]
		shown.visible = i < carried.size()
		if shown.visible:
			shown.texture = carried[i].icon
