class_name FloppyView
extends Node2D
## Floppy, hopping along with Twinkle circling her. The rules say where she is.

const PICTURE := preload("res://assets/sprites/floppy.png")
const TWINKLE := preload("res://assets/sprites/twinkle.png")
const SHADOW := preload("res://assets/sprites/shadow.png")
const DIZZY := preload("res://assets/sprites/dizzy-star.png")
const CHEER := 4
const HOP_SEC := 0.26
const HOP_HEIGHT := 24.0
const ORBIT := Vector2(104, 40)
const ORBIT_SEC := 2.6

var _time := 0.0
var _hop := 0.0
var _body := Node2D.new()
var _picture := PixelSprite.new()
var _stars: Array[Node2D] = []
var _dizzy: Array[Sprite2D] = []
var _bounced := 0


func _ready() -> void:
	var shadow := Art.sprite(SHADOW)
	shadow.modulate = Color(0.17, 0.2, 0.25, 0.35)
	add_child(shadow)
	add_child(_body)
	_picture.texture = PICTURE
	_picture.hframes = 5
	_picture.scale = Art.PIXEL_SCALE
	_picture.position = Vector2(0, -108)
	_body.add_child(_picture)
	for i in 3:
		var star := Art.sprite(DIZZY)
		star.z_index = 1
		_body.add_child(star)
		_dizzy.append(star)


func _process(delta: float) -> void:
	_time += delta
	var hero := GameState.battle.hero
	if hero.is_running():
		_hop += delta
		var ahead := hero.goal().x - hero.position.x
		if absf(ahead) > 0.1:
			_picture.flip_h = ahead < 0
	else:
		_hop = 0
	_body.position.y = 0.0 if GameState.calm else Art.snap(-absf(sin(_hop / HOP_SEC * PI)) * HOP_HEIGHT)
	_circle()
	for i in _dizzy.size():
		_dizzy[i].visible = hero.dizzy_left > 0
		_dizzy[i].position = Vector2.from_angle(_time * 5 + i * TAU / 3) * Vector2(64, 20) + Vector2(0, -216)
	_picture.self_modulate = Color(0.8, 0.78, 0.95) if hero.dizzy_left > 0 else Color.WHITE


func cheer() -> void:
	_picture.hold(CHEER, 0.9)


## Where the next star pop comes from.
func pop() -> Vector2:
	_bounced = (_bounced + 1) % _stars.size()
	var star := _stars[_bounced]
	var tween := create_tween()
	tween.tween_property(star, "scale", Vector2(1.25, 1.25), 0.07)
	tween.tween_property(star, "scale", Vector2.ONE, 0.1)
	return position + star.position


func _circle() -> void:
	var wanted := 2 if GameState.battle.knows(&"twinkle_twins") else 1
	while _stars.size() < wanted:
		var holder := Node2D.new()
		var star := PixelSprite.new()
		star.texture = TWINKLE
		star.hframes = 4
		star.scale = Art.PIXEL_SCALE
		holder.add_child(star)
		add_child(holder)
		_stars.append(holder)
	for i in _stars.size():
		var turn := _time / ORBIT_SEC * TAU + i * PI
		_stars[i].position = Vector2(cos(turn), sin(turn)) * ORBIT + Vector2(0, -96)
		# Behind her on the far side.
		_stars[i].show_behind_parent = false
		move_child(_stars[i], 1 if sin(turn) < 0 else get_child_count() - 1)
