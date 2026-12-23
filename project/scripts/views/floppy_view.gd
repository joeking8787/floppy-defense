class_name FloppyView
extends Node2D
## Floppy, who hops to wherever she is sent. Her position is where her feet are.

signal arrived

const PICTURE := preload("res://assets/sprites/floppy.png")
const SHADOW := preload("res://assets/sprites/shadow.png")
const CHEER := 4
const SPEED := 640.0
const HOP_SEC := 0.3
const HOP_HEIGHT := 32.0

var _goal := Vector2.ZERO
var _going := false
var _time := 0.0
var _body := Node2D.new()
var _picture := PixelSprite.new()
var _carried: FriendPicture


func _ready() -> void:
	_goal = position
	var shadow := Sprite2D.new()
	shadow.texture = SHADOW
	shadow.scale = Art.PIXEL_SCALE
	shadow.modulate = Color(0.173, 0.204, 0.251, 0.35)
	add_child(shadow)
	add_child(_body)
	_picture.texture = PICTURE
	_picture.hframes = 5
	_picture.scale = Art.PIXEL_SCALE
	_picture.position = Vector2(0, -112)
	_body.add_child(_picture)


func _process(delta: float) -> void:
	if _carried:
		_picture.hold(CHEER, 0.1)
	if not _going:
		return
	_time += delta
	position = position.move_toward(_goal, SPEED * delta)
	if not GameState.calm:
		_body.position.y = Art.snap(-absf(sin(_time / HOP_SEC * PI)) * HOP_HEIGHT)
	if position.is_equal_approx(_goal):
		_going = false
		_body.position.y = 0
		arrived.emit()


func go_to(point: Vector2) -> void:
	_goal = point
	_time = 0
	_going = true
	if absf(point.x - position.x) > 8:
		_picture.flip_h = point.x < position.x


func is_going() -> bool:
	return _going


func cheer() -> void:
	_picture.hold(CHEER, 0.7)


func carry(friend: Friend) -> void:
	if _carried:
		_carried.queue_free()
		_carried = null
	if friend:
		_carried = FriendPicture.make(friend)
		_carried.position = Vector2(0, -268)
		_body.add_child(_carried)
