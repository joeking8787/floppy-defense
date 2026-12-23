class_name FamiliarView
extends Node2D
## A defender Familiar on screen: its picture, with its rarity glow underneath.

const SCENE := preload("res://scenes/familiar_view.tscn")

var familiar: Defense.Placed

var _glide: Tween
var _bounce: Tween

@onready var _aura: Sprite2D = $Aura
@onready var _body: Node2D = $Body
@onready var _picture: Sprite2D = $Body/Picture


static func make(for_familiar: Defense.Placed) -> FamiliarView:
	var view: FamiliarView = SCENE.instantiate()
	view.familiar = for_familiar
	return view


func _ready() -> void:
	_picture.texture = familiar.data.sprite_texture
	_aura.modulate = Color(familiar.data.rarity_color(), 0.75)


func glide_to(point: Vector2) -> void:
	stop_gliding()
	_glide = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_glide.tween_property(self, "position", point, 0.22)


func stop_gliding() -> void:
	if _glide:
		_glide.kill()


func bounce() -> void:
	if _bounce:
		_bounce.kill()
	_body.scale = Vector2.ONE
	_bounce = create_tween()
	_bounce.tween_property(_body, "scale", Vector2.ONE * 1.12, 0.09)
	_bounce.tween_property(_body, "scale", Vector2.ONE, 0.09)
