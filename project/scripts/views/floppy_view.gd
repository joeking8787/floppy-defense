class_name FloppyView
extends Node2D
## A hero walking the way they are going: Floppy with Twinkle circling her, or a friend whose picture has the same
## frames. The rules say where they are.

const PICTURE := preload("res://assets/painted/floppy.webp")
const TWINKLE := preload("res://assets/painted/twinkle.webp")
const SPARKLE := preload("res://assets/painted/battle/sparkle-star.webp")
const SHADOW := preload("res://assets/painted/battle/shadow.webp")
const DIZZY := preload("res://assets/painted/battle/dizzy-star.webp")
const COLUMNS := 6
const ROWS := 2
## The first frame of each way she can face: standing, then a step with either foot. The side faces right.
const FRONT := 0
const SIDE := 3
const BACK := 6
const CHEER := 9
const TIRED := 10
## Feet together between the steps, so both sides swing.
const STRIDE: Array[int] = [1, 0, 2, 0]
const STEP_SEC := 0.12
const STEP_HEIGHT := 7.0
## How tall a frame is in the world, and how far below her feet it goes on.
const HEIGHT := 254.0
const BELOW_FEET := 7.0
const TWINKLE_HEIGHT := 96.0
const CHEER_SEC := 0.9
## How much of a casting frame is below the feet. The cells come from tools/make_painted_art.py.
const CAST_BELOW_FEET := 20.0 / 392
const CHEER_HEIGHT := 26.0
const ORBIT := Vector2(104, 40)
const ORBIT_SEC := 2.6

## Who she is right now: the hero of the grove, or a walker at the Academy.
var walker: Walker
## Sitting down dizzy on an Expedition. In a battle her grip says so.
var is_dizzy_now := false
var has_twinkle := true

var _time := 0.0
var _walked := 0.0
var _facing := FRONT
var _cheering := 0.0
## The casting pictures, while a spell is cast.
var _casting: Sprite2D
var _cast_times: PackedFloat32Array
var _cast_sec := 0.0
## From then on they may walk, which cuts the last pictures short.
var _cast_lands_sec := 0.0
var _body := Node2D.new()
var _picture := Art.painting(PICTURE, HEIGHT, COLUMNS, ROWS)
var _stars: Array[Node2D] = []
var _dizzy: Array[Sprite2D] = []
var _bounced := 0
var _feet := BELOW_FEET - HEIGHT / 2
var _carried: Node2D
var _puff := PuffBar.new()


func _ready() -> void:
	var shadow := Art.sprite(SHADOW)
	shadow.modulate = Art.SHADE
	shadow.scale *= 1.2
	add_child(shadow)
	add_child(_body)
	_picture.position.y = _feet
	_body.add_child(_picture)
	for i in 3:
		var star := Art.sprite(DIZZY)
		star.z_index = 1
		_body.add_child(star)
		_dizzy.append(star)
	_puff.position.y = -262
	_puff.z_index = 1
	add_child(_puff)


func _process(delta: float) -> void:
	_time += delta
	var hero := walker as Hero
	var is_dizzy := is_dizzy_now or (hero != null and hero.is_dizzy())
	_puff.grip = hero.grip if hero else null
	_cheering = maxf(0, _cheering - delta)
	_walked = _walked + delta if walker.is_running() else 0.0
	if walker.is_running():
		_turn(walker.heading)
	_pose(is_dizzy)
	_step_cast(delta, is_dizzy)
	_circle()
	for i in _dizzy.size():
		_dizzy[i].visible = is_dizzy
		_dizzy[i].position = Vector2.from_angle(_time * 5 + i * TAU / 3) * Vector2(64, 20) + Vector2(0, -216)
	_picture.self_modulate = Color(0.8, 0.78, 0.95) if is_dizzy else Color.WHITE


## Someone else with the same frames. `tall` is the height of a frame in the world.
static func make_friend(picture: Texture2D, tall: float) -> FloppyView:
	var view := FloppyView.new()
	view.has_twinkle = false
	view._picture.texture = picture
	view._picture.scale = Vector2.ONE * tall * ROWS / picture.get_height()
	view._feet = BELOW_FEET - tall / 2
	return view


func _turn(heading: Vector2) -> void:
	var turned := _facing
	if absf(heading.x) >= absf(heading.y):
		turned = SIDE
		_picture.flip_h = heading.x < 0
	elif not heading.is_zero_approx():
		turned = BACK if heading.y < 0 else FRONT
		_picture.flip_h = false
	_facing = turned
	_wear()


func _pose(is_dizzy: bool) -> void:
	var up := 0.0
	var stretch := 1.0 + 0.008 * sin(_time * 3)
	if is_dizzy:
		_picture.frame = TIRED
	elif _cheering > 0:
		_picture.frame = CHEER
		up = absf(sin(_cheering / CHEER_SEC * TAU)) * CHEER_HEIGHT
	elif walker.is_running():
		var steps := _walked / STEP_SEC
		_picture.frame = _facing + STRIDE[int(steps) % STRIDE.size()]
		up = absf(sin(steps * PI / 2)) * STEP_HEIGHT
		stretch = 1.0
	else:
		_picture.frame = _facing
	_body.position.y = 0.0 if GameState.calm else -up
	_body.scale = Vector2.ONE if GameState.calm else Vector2(2 - stretch, stretch)


## Something she wears on her back. It changes sides as she turns.
func carry(thing: Node2D) -> void:
	_carried = thing
	_body.add_child(thing)
	_wear()


func cheer() -> void:
	_cheering = CHEER_SEC


## Plays the casting pictures. They are painted facing right.
func cast(hero: HeroData, sheet: Texture2D, to_the_left: bool) -> void:
	_end_cast()
	_cheering = 0
	_cast_times = hero.cast_times
	_cast_lands_sec = hero.skill_lands_sec
	_cast_sec = 0
	_facing = SIDE
	_picture.flip_h = to_the_left
	_casting = Art.painting(sheet, hero.cast_height, SpellView.COLUMNS, SpellView.ROWS)
	_casting.position.y = hero.cast_height * (CAST_BELOW_FEET - 0.5)
	_casting.flip_h = to_the_left
	_body.add_child(_casting)
	_picture.hide()


func _step_cast(delta: float, is_dizzy: bool) -> void:
	if not _casting:
		return
	_cast_sec += delta
	var frame := SpellView.frame_at(_cast_times, _cast_sec)
	if frame < 0 or is_dizzy or (walker.is_running() and _cast_sec >= _cast_lands_sec):
		_end_cast()
		return
	_casting.frame = frame
	_body.position.y = 0
	_body.scale = Vector2.ONE


func _end_cast() -> void:
	if _casting:
		_casting.queue_free()
		_casting = null
	_picture.show()


func _wear() -> void:
	if not _carried:
		return
	_carried.scale.x = -1 if _picture.flip_h else 1
	# In the middle of her back when that is the side we see.
	_carried.position.x = -BackBasket.BACK.x if _facing == BACK else 0.0
	_body.move_child(_carried, _picture.get_index() + 1 if _facing == BACK else 0)


## Where the next star pop comes from.
func pop() -> Vector2:
	if not has_twinkle:
		return position + Vector2(0, -130) * scale
	_bounced = (_bounced + 1) % _stars.size()
	var star := _stars[_bounced]
	var tween := create_tween()
	tween.tween_property(star, "scale", Vector2(1.25, 1.25), 0.07)
	tween.tween_property(star, "scale", Vector2.ONE, 0.1)
	return position + star.position * scale


func _circle() -> void:
	if not has_twinkle:
		return
	var wanted := 2 if GameState.battle.knows(&"twinkle_twins") else 1
	while _stars.size() < wanted:
		var holder := Node2D.new()
		holder.add_child(Art.painting(TWINKLE, TWINKLE_HEIGHT))
		add_child(holder)
		_stars.append(holder)
	for i in _stars.size():
		var turn := _time / ORBIT_SEC * TAU + i * PI
		_stars[i].position = Vector2(cos(turn), sin(turn)) * ORBIT + Vector2(0, -96)
		_stars[i].rotation = 0.0 if GameState.calm else 0.12 * sin(_time * 2.4 + i)
		# Behind her on the far side.
		_stars[i].show_behind_parent = false
		move_child(_stars[i], 1 if sin(turn) < 0 else get_child_count() - 1)
