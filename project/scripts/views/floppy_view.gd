class_name FloppyView
extends Node2D
## A hero walking the way they are going, from their painted pieces: Floppy with Twinkle circling her, or a friend. The
## rules say where they are. They throw their magic with their paws, and the big spells have pictures of their own.

const FLOPPY := preload("res://data/heroes/floppy.tres")
const TWINKLE := preload("res://assets/painted/twinkle.webp")
const SPARKLE := preload("res://assets/painted/battle/sparkle-star.webp")
const SHADOW := preload("res://assets/painted/battle/shadow.webp")
const DIZZY := preload("res://assets/painted/battle/dizzy-star.webp")
## How far below the feet the dizzy picture goes on.
const BELOW_FEET := 7.0
const TWINKLE_HEIGHT := 96.0
const CHEER_SEC := 0.9
## How much of a casting frame is below the feet. The cells come from tools/make_painted_art.py.
const CAST_BELOW_FEET := 20.0 / 392
const ORBIT := Vector2(104, 40)
const ORBIT_SEC := 2.6
## How fast they get from one pose to the next. A throw snaps.
const EASE := 24.0
const SNAP := 75.0
const BLINK_SEC := 0.14
## In a throw the face and paws are open from shortly before the magic leaves until this long after.
const SHOUTS_FROM := -0.05
const SHOUTS_SEC := 0.2
## The paw leaves a streak of light this long before and after the magic leaves it.
const STREAK_FROM := -0.16
const STREAK_SEC := 0.1
const LIT_SEC := 0.16
## What is left of the leaning and kicking in the Calm setting.
const CALM_SHARE := 0.35
const LEGS: Array[int] = [HeroPose.LEG, HeroPose.LEG_FAR, HeroPose.LIFT, HeroPose.LIFT_FAR, HeroPose.APART]

## Who she is right now: the hero of the grove, or a walker at the Academy.
var walker: Walker
## Sitting down dizzy on an Expedition. In a battle her grip says so.
var is_dizzy_now := false
var has_twinkle := true

var _data: HeroData
var _time := 0.0
var _walked := 0.0
var _facing := PuppetRig.View.FRONT
var _to_the_left := false
var _cheering := 0.0
var _next_blink := randf_range(1, 4)
## Where they are in a throw: below zero while they wind up, zero when the magic leaves.
var _throw_sec := 0.0
var _is_throwing := false
var _was_wound := false
var _throws_left := false
var _lit := 0.0
## The casting pictures, while a spell is cast.
var _casting: Sprite2D
var _cast_times: PackedFloat32Array
var _cast_sec := 0.0
## From then on they may walk, which cuts the last pictures short.
var _cast_lands_sec := 0.0
var _body := Node2D.new()
## The shadow under their feet. The Academy has its own kind, set before they join the scene.
var shadow: Node2D

var _puppet: HeroPuppet
var _tired: Sprite2D
## The magic growing in their paw, and the streak it leaves.
var _charge := Node2D.new()
var _streak: MagicTrail
var _stars: Array[Node2D] = []
var _dizzy: Array[Sprite2D] = []
var _bounced := 0
var _carried: Node2D
var _puff := PuffBar.new()


func _init(hero: HeroData = FLOPPY) -> void:
	_data = hero
	has_twinkle = hero == FLOPPY
	_puppet = HeroPuppet.make(PuppetRig.of(hero.id))
	_puppet.hold(HeroPose.stand(0))
	_tired = Art.painting(hero.dizzy_picture, hero.dizzy_height)
	_tired.position.y = BELOW_FEET - hero.dizzy_height / 2
	_tired.hide()


func _ready() -> void:
	if not shadow:
		shadow = Art.sprite(SHADOW)
		shadow.modulate = Art.SHADE
		shadow.scale *= 1.2
	add_child(shadow)
	add_child(_body)
	_body.add_child(_puppet)
	_body.add_child(_tired)
	_streak = MagicTrail.make(_data.magic_colors, _data.throw_size * 0.6, 0.1)
	_body.add_child(_streak)
	_charge.add_child(MagicBloom.shine(_data.magic_colors[1], _data.throw_size * 2.6))
	var ball := Sprite2D.new()
	ball.texture = _data.throw_picture
	ball.scale = Vector2.ONE * _data.throw_size / ball.texture.get_width()
	_charge.add_child(ball)
	_charge.hide()
	_body.add_child(_charge)
	for i in 3:
		var star := Art.sprite(DIZZY)
		star.z_index = 1
		_body.add_child(star)
		_dizzy.append(star)
	# Under their feet, in a battle only.
	_puff.position.y = 26
	_puff.size = Vector2(140, 17)
	_puff.always_shows = true
	_puff.z_index = 1
	add_child(_puff)


func _process(delta: float) -> void:
	_time += delta
	var hero := walker as Hero
	var is_dizzy := is_dizzy_now or (hero != null and hero.is_dizzy())
	_puff.grip = hero.grip if hero else null
	_cheering = maxf(0, _cheering - delta)
	_walked = _walked + delta if walker.is_running() else 0.0
	_step_throw(delta, is_dizzy)
	if walker.is_running():
		_turn(walker.heading)
	_pose(delta, is_dizzy)
	_step_cast(delta, is_dizzy)
	_circle()
	for i in _dizzy.size():
		_dizzy[i].visible = is_dizzy
		_dizzy[i].position = Vector2.from_angle(_time * 5 + i * TAU / 3) * Vector2(64, 20) + Vector2(0, -216)


func _turn(heading: Vector2) -> void:
	if absf(heading.x) >= absf(heading.y):
		_facing = PuppetRig.View.SIDE
		_to_the_left = heading.x < 0
	elif not heading.is_zero_approx():
		_facing = PuppetRig.View.BACK if heading.y < 0 else PuppetRig.View.FRONT
		_to_the_left = false


func _pose(delta: float, is_dizzy: bool) -> void:
	_tired.visible = is_dizzy and not _casting
	_puppet.visible = not is_dizzy and not _casting
	_puppet.face = ""
	_puppet.paws = ""
	_next_blink -= delta
	if _next_blink < 0:
		_puppet.face = "-blink"
		if _next_blink < -BLINK_SEC:
			_next_blink = randf_range(2, 5)
	var view := _facing
	var turned := _to_the_left
	var pose: PackedFloat32Array
	if _is_throwing:
		view = PuppetRig.View.SIDE
		turned = _throws_left
		pose = HeroPose.throw(_data.throw, _throw_sec)
		if walker.is_running():
			var way := -1 if absf(walker.heading.x) > 0.01 and (walker.heading.x < 0) != turned else 1
			var steps := HeroPose.walk(fposmod(_walked / HeroPose.CYCLE * way, 1), view)
			for joint in LEGS:
				pose[joint] = steps[joint]
			pose[HeroPose.HIP] = 0
			pose[HeroPose.BOB] = steps[HeroPose.BOB]
		if _throw_sec > SHOUTS_FROM and _throw_sec < SHOUTS_SEC:
			_puppet.face = "-shout"
			_puppet.paws = "-open"
	elif _cheering > 0:
		view = PuppetRig.View.FRONT
		turned = false
		pose = HeroPose.cheer(1 - _cheering / CHEER_SEC)
		_puppet.face = "-laugh"
	elif walker.is_running():
		pose = HeroPose.walk(fmod(_walked / HeroPose.CYCLE, 1), view)
	else:
		pose = HeroPose.stand(_time)
	if GameState.calm:
		pose[HeroPose.BOB] = 0
		pose[HeroPose.SQUASH] = 0
		for joint: int in [HeroPose.LEAN, HeroPose.HIP, HeroPose.HEAD, HeroPose.EAR, HeroPose.EAR_FAR]:
			pose[joint] *= CALM_SHARE
	var is_same_way := view == _puppet.view and turned == (_puppet.scale.x < 0)
	if is_same_way:
		pose = HeroPose.between(_puppet.pose, pose, 1 - exp(-(SNAP if _is_throwing else EASE) * delta))
	_puppet.view = view
	_puppet.scale.x = -1 if turned else 1
	_puppet.hold(pose)
	_lit = maxf(0, _lit - delta / LIT_SEC)
	_puppet.self_modulate = Color.WHITE.lerp(_data.magic_colors[1] * 1.3, _lit * 0.45)
	_glow()
	_wear()


# Throwing


## Their magic leaves in this many seconds if the dinosaur is still there. Call it every frame until it does.
func wind_up(left: float, to_the_left: bool) -> void:
	if left > -HeroPose.throw_starts(_data.throw) or (_is_throwing and _throw_sec >= 0 and _throw_sec < SHOUTS_SEC):
		return
	_is_throwing = true
	_was_wound = true
	_throw_sec = -left
	_throws_left = to_the_left


## Their magic leaves now. Returns where from.
func send(to_the_left: bool) -> Vector2:
	_is_throwing = true
	_was_wound = true
	_throw_sec = 0
	_throws_left = to_the_left
	_lit = 1
	_puppet.view = PuppetRig.View.SIDE
	_puppet.scale.x = -1 if to_the_left else 1
	_puppet.hold(HeroPose.throw(_data.throw, 0))
	if _facing == PuppetRig.View.SIDE and not walker.is_running():
		_to_the_left = to_the_left
	if has_twinkle:
		_bounce()
	return position + _held() * scale


func _step_throw(delta: float, is_dizzy: bool) -> void:
	if not _is_throwing:
		return
	if _throw_sec >= 0:
		_throw_sec += delta
	elif not _was_wound:
		_is_throwing = false
	_was_wound = false
	if _throw_sec > HeroPose.throw_ends(_data.throw) or is_dizzy or _casting:
		_is_throwing = false


## Where the magic is while they hold it: in the paw, or between both.
func _held() -> Vector2:
	var paw := _puppet.paw
	if _data.throw == HeroPose.Throw.BLAST:
		paw = (_puppet.paw + _puppet.paw_far) / 2 + Vector2(20, 0)
	return paw * _puppet.scale


func _glow() -> void:
	var is_winding := _is_throwing and _throw_sec < 0 and not _casting
	_charge.visible = is_winding
	if is_winding:
		_charge.position = _held()
		_charge.scale = Vector2.ONE * smoothstep(0, 0.8, 1 - _throw_sec / HeroPose.throw_starts(_data.throw))
		_charge.rotation = 0.0 if GameState.calm else _time * 9
	if _is_throwing and not _casting and _throw_sec > STREAK_FROM and _throw_sec < STREAK_SEC:
		_streak.reach(_held())


## Something she wears on her back. It changes sides as she turns.
func carry(thing: Node2D) -> void:
	_carried = thing
	_body.add_child(thing)
	_wear()


## True while they face left.
func looks_left() -> bool:
	return _puppet.scale.x < 0


func cheer() -> void:
	_cheering = CHEER_SEC


## Plays the casting pictures. They are painted facing right.
func cast(hero: HeroData, sheet: Texture2D, to_the_left: bool) -> void:
	_end_cast()
	_cheering = 0
	_cast_times = hero.cast_times
	_cast_lands_sec = hero.skill_lands_sec
	_cast_sec = 0
	_facing = PuppetRig.View.SIDE
	_to_the_left = to_the_left
	_casting = Art.painting(sheet, hero.cast_height, SpellView.COLUMNS, SpellView.ROWS)
	_casting.position.y = hero.cast_height * (CAST_BELOW_FEET - 0.5)
	_casting.flip_h = to_the_left
	_body.add_child(_casting)
	_puppet.hide()


func _step_cast(delta: float, is_dizzy: bool) -> void:
	if not _casting:
		return
	_cast_sec += delta
	var frame := SpellView.frame_at(_cast_times, _cast_sec)
	if frame < 0 or is_dizzy or (walker.is_running() and _cast_sec >= _cast_lands_sec):
		_end_cast()
		return
	_casting.frame = frame


func _end_cast() -> void:
	if _casting:
		_casting.queue_free()
		_casting = null


func _wear() -> void:
	if not _carried:
		return
	var is_back := _puppet.view == PuppetRig.View.BACK
	_carried.scale.x = _puppet.scale.x
	# In the middle of her back when that is the side we see.
	_carried.position.x = -BackBasket.BACK.x if is_back else 0.0
	_body.move_child(_carried, _puppet.get_index() + 1 if is_back else 0)


## The next Twinkle hops as the magic goes.
func _bounce() -> void:
	if _stars.is_empty():
		return
	_bounced = (_bounced + 1) % _stars.size()
	var star := _stars[_bounced]
	var tween := create_tween()
	tween.tween_property(star, "scale", Vector2(1.25, 1.25), 0.07)
	tween.tween_property(star, "scale", Vector2.ONE, 0.1)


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
