class_name NestView
extends Node2D
## One nest in the Cozy Nook, with whoever lives there and their Stardust.

const NEST := preload("res://assets/sprites/nest.png")
const FRONT := preload("res://assets/sprites/nest-front.png")
const HEAP := preload("res://assets/sprites/heap.png")
const SLEEPY := preload("res://assets/sprites/sleepy.png")
const DARK := Color(0.5, 0.48, 0.68)
## Seconds of earnings before the heap grows to its next size.
const PILE_SEC: Array[float] = [4.0, 20.0, 60.0]

var nest: Nook.Nest

var _friend: Friend
var _picture: FriendPicture
var _lit := Node2D.new()
var _heap := _sprite(HEAP)
var _sleepy := _sprite(SLEEPY)
var _rate := Label.new()


static func make(for_nest: Nook.Nest) -> NestView:
	var view := NestView.new()
	view.nest = for_nest
	return view


func _ready() -> void:
	add_child(_lit)
	_lit.add_child(_sprite(NEST))
	var front := _sprite(FRONT)
	_lit.add_child(front)
	_heap.hframes = 3
	_heap.position = Vector2(0, 40)
	add_child(_heap)
	_sleepy.position = Vector2(48, -96)
	add_child(_sleepy)
	_rate.theme_type_variation = &"ForestLabel"
	_rate.add_theme_font_size_override("font_size", 40)
	_rate.size = Vector2(150, 44)
	_rate.position = Vector2(-75, 54)
	_rate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_rate)


func _process(_delta: float) -> void:
	if nest.friend != _friend:
		_move_in()
	_lit.modulate = DARK if nest.dim else Color.WHITE
	_sleepy.visible = nest.dim
	if nest.dim and not GameState.calm:
		_sleepy.position.y = -96 + Art.snap(sin(Time.get_ticks_msec() / 500.0) * 8)
	_rate.visible = nest.friend != null
	if nest.friend:
		_rate.text = "zzz" if nest.dim else "+%s/s" % Hud.amount(nest.friend.rate())
	var pile := -1
	for i in PILE_SEC.size():
		if nest.friend and nest.heap >= maxf(1, PILE_SEC[i] * nest.friend.rate()):
			pile = i
	_heap.visible = pile >= 0
	_heap.frame = maxi(0, pile)


func _move_in() -> void:
	_friend = nest.friend
	if _picture:
		_picture.queue_free()
		_picture = null
	if not _friend:
		return
	_picture = FriendPicture.make(_friend)
	_picture.position = Vector2(0, -44 if not _friend.big else -60)
	_lit.add_child(_picture)
	_lit.move_child(_picture, 1)
	var landed := _picture.position
	_picture.position.y -= 60
	create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).tween_property(_picture, "position", landed, 0.4)


static func _sprite(texture: Texture2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Art.PIXEL_SCALE
	return sprite
