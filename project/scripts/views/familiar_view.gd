class_name FamiliarView
extends Node2D
## A defender Familiar on screen: its picture, a soft shadow and its rarity glow.

const SCENE := preload("res://scenes/familiar_view.tscn")

var familiar: Defense.Placed

var _phase := randf() * TAU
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
	_picture.scale = Art.fit(_picture.texture, familiar.data.sprite_size)
	_aura.modulate = Color(familiar.data.rarity_color(), 0.75)


func _process(_delta: float) -> void:
	if not GameState.calm:
		_body.position.y = sin(Time.get_ticks_msec() / 520.0 + _phase) * 4


func glide_to(point: Vector2, size: float) -> void:
	stop_gliding()
	_glide = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_glide.tween_property(self, "position", point, 0.22)
	_glide.tween_property(self, "scale", Vector2.ONE * size, 0.22)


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
