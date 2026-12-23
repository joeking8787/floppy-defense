class_name BasketView
extends Node2D
## The basket where new eggs land.

const BASKET := preload("res://assets/sprites/basket.png")
const FRONT := preload("res://assets/sprites/basket-front.png")
const EGG := preload("res://assets/sprites/egg.png")
const PLACES: Array[Vector2] = [Vector2(0, -44), Vector2(-52, -34), Vector2(52, -34)]

var _eggs: Array[PixelSprite] = []
var _count := Art.label(44, 160)


func _ready() -> void:
	add_child(Art.sprite(BASKET))
	for place in PLACES:
		var egg := PixelSprite.new()
		egg.texture = EGG
		egg.hframes = 4
		egg.loop = [0, 1, 2, 3]
		egg.blinks = false
		egg.scale = Art.PIXEL_SCALE
		egg.position = place
		add_child(egg)
		_eggs.append(egg)
	add_child(Art.sprite(FRONT))
	_count.position.y = 10
	add_child(_count)


func _process(_delta: float) -> void:
	var waiting := GameState.nook.eggs.size()
	for i in _eggs.size():
		_eggs[i].visible = i < waiting
	_count.visible = waiting > 1
	_count.text = "x%d" % waiting
	if waiting and not GameState.calm and not GameState.battle.running:
		_eggs[0].position.x = Art.snap(sin(Time.get_ticks_msec() / 90.0) * 6) if Time.get_ticks_msec() % 1600 < 500 else 0.0


func hop() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.12, 0.9), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.12)
