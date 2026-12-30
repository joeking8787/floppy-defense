class_name PartnerView
extends Node2D
## The Lumari who flies beside a hero, a little behind and above them, and sends rays of her own.

const POSES := 3
const MAGIC := 2
const MAGIC_SEC := 0.3
## Where she flies, seen from the hero's feet, in the Academy's units. Behind them, whichever way they look.
const BESIDE := Vector2(-104, 6)
const HEIGHT := 178.0
const BOB := 10.0
const BOB_SEC := 1.7
## How fast she comes after them.
const FOLLOWS := 5.0

var _data: HeroData
var _picture := PosedSprite.new()
var _time := randf() * 10
var _full := Vector2.ONE


static func make(hero: HeroData) -> PartnerView:
	var view := PartnerView.new()
	view._data = hero
	return view


func _ready() -> void:
	var shadow := Art.sprite(Art.SHADOW)
	shadow.modulate = Art.SHADE
	shadow.scale *= 0.6
	add_child(shadow)
	_picture.wear(_data.partner_picture, POSES)
	_picture.scale = Vector2.ONE * _data.partner_height / _data.partner_picture.get_height()
	_picture.offset.y = 0
	_picture.blinks = true
	_full = _picture.scale
	_picture.position.y = -HEIGHT
	add_child(_picture)


## Call it every frame with where the hero stands and which way they look.
func follow(feet: Vector2, to_the_left: bool, delta: float) -> void:
	var there := feet + BESIDE * Vector2(-1 if to_the_left else 1, 1) * scale
	position = there if delta <= 0 else position.lerp(there, 1 - exp(-FOLLOWS * delta))


func _process(delta: float) -> void:
	_time += delta
	if GameState.calm:
		return
	var turn := _time / BOB_SEC * TAU
	_picture.position.y = -HEIGHT + sin(turn) * BOB
	# Her wings beat softly.
	_picture.scale.x = _full.x * (0.94 + 0.06 * sin(_time * 13))


## Her ray leaves now. Returns where from.
func send() -> Vector2:
	_picture.hold(MAGIC, MAGIC_SEC)
	return position + _picture.position * scale
