class_name FamiliarView
extends Node2D
## A Familiar on the field: first its egg, then its picture with a rarity glow underneath.

const SCENE := preload("res://scenes/familiar_view.tscn")
const HATCH_BAR_WIDTH := 72.0

var familiar: Field.Planted

var _glide: Tween
var _bounce: Tween

@onready var _aura: Sprite2D = $Aura
@onready var _body: Node2D = $Body
@onready var _picture: Sprite2D = $Body/Picture
@onready var _egg: Sprite2D = $Body/Egg
@onready var _bar: Node2D = $HatchBar
@onready var _bar_fill: ColorRect = $HatchBar/Fill


static func make(for_familiar: Field.Planted) -> FamiliarView:
	var view: FamiliarView = SCENE.instantiate()
	view.familiar = for_familiar
	return view


func _ready() -> void:
	_picture.texture = familiar.data.sprite_texture
	_egg.texture = familiar.data.egg_texture()
	_aura.modulate = Color(familiar.data.rarity_color(), 0.75)
	_show_stage()


func _process(_delta: float) -> void:
	if familiar.is_egg():
		var done := 1 - familiar.hatch_left / familiar.hatch_sec
		_bar_fill.size.x = maxf(Art.snap(HATCH_BAR_WIDTH * done), Art.PIXEL)


func hatch() -> void:
	_show_stage()
	bounce()


func glide_to(point: Vector2) -> void:
	if _glide:
		_glide.kill()
	_glide = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_glide.tween_property(self, "position", point, 0.3)


func bounce() -> void:
	if _bounce:
		_bounce.kill()
	_body.scale = Vector2.ONE
	_bounce = create_tween()
	_bounce.tween_property(_body, "scale", Vector2.ONE * 1.12, 0.09)
	_bounce.tween_property(_body, "scale", Vector2.ONE, 0.09)


func _show_stage() -> void:
	_egg.visible = familiar.is_egg()
	_bar.visible = familiar.is_egg()
	_picture.visible = not familiar.is_egg()
