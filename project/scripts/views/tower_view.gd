class_name TowerView
extends Node2D
## A Lumari on a tower stone in its lucky glow. It gets bigger and brighter with each tier. Its position is where it
## stands, and a Frost Lumari walks onto the path when someone comes.

const AURA := preload("res://assets/sprites/aura.png")
const GLOW := preload("res://assets/sprites/glow.png")
const SLEEPY := preload("res://assets/sprites/sleepy.png")
const TWINKLES := preload("res://assets/sprites/star.png")
const DIZZY := preload("res://assets/sprites/dizzy-star.png")
const LIT := Color(2.2, 2.2, 2.2)
const ASLEEP := Color(0.55, 0.5, 0.72)
## How much bigger than its picture each tier is.
const SIZES: Array[float] = [1.0, 1.25, 1.5]
const WALK_SPEED := 520.0

var tower: Tower
## Where it goes while someone is near, seen from its stone.
var post := Vector2.ZERO
var is_called := false

var _halo := Art.sprite(GLOW)
var _body := Node2D.new()
var _picture := PixelSprite.new()
var _sleepy := Art.sprite(SLEEPY)
var _dizzy := Art.sprite(DIZZY)
var _puff := PuffBar.new()
var _home := Vector2.ZERO
var _tier := 0
var _shimmer: WeatherData
var _flash_left := 0.0
var _glints: CPUParticles2D
var _bounce: Tween


static func make(for_tower: Tower) -> TowerView:
	var view := TowerView.new()
	view.tower = for_tower
	return view


func _ready() -> void:
	_home = position
	var aura := Art.sprite(AURA)
	aura.modulate = Color(tower.color(), 0.95)
	aura.position.y = 4
	add_child(aura)
	add_child(_halo)
	add_child(_body)
	_picture.texture = tower.kind.sprite_texture
	_picture.hframes = 4
	_body.add_child(_picture)
	add_child(_sleepy)
	add_child(_dizzy)
	_puff.grip = tower.grip
	add_child(_puff)
	_glow_up()
	_grow()


func _process(delta: float) -> void:
	if tower.shimmer != _shimmer:
		_glow_up()
	if tower.tier != _tier:
		_grow()
	var asleep := tower.asleep_left > 0
	var is_dizzy := tower.grip != null and tower.grip.dizzy_left > 0
	_sleepy.visible = asleep
	_dizzy.visible = is_dizzy
	_flash_left -= delta
	_body.modulate = LIT if _flash_left > 0 else ASLEEP if asleep or is_dizzy else Color.WHITE
	var top := -_height() - 24
	var bob := 0.0 if GameState.calm else Art.snap(sin(Time.get_ticks_msec() / 400.0) * 8)
	_sleepy.position = Vector2(44, top + bob)
	_dizzy.position = Vector2(bob * 3, top)
	_puff.position.y = top
	if tower.grip:
		var goal := post if is_called and not is_dizzy and not asleep else _home
		if position != goal:
			_picture.flip_h = goal.x < position.x
			position = position.move_toward(goal, WALK_SPEED * delta)
	queue_redraw()


## Where its sparkles come from, seen from the stone.
func middle() -> Vector2:
	return position + Vector2(0, -_height() / 2)


func bounce() -> void:
	if _bounce:
		_bounce.kill()
	_body.scale = Vector2.ONE
	_bounce = create_tween()
	_bounce.tween_property(_body, "scale", Vector2(1.12, 1.12), 0.08)
	_bounce.tween_property(_body, "scale", Vector2.ONE, 0.1)


## A star's light has reached it.
func flash() -> void:
	_flash_left = 0.35
	bounce()


## A small gold star for each tier.
func _draw() -> void:
	for i in _tier:
		var at := Vector2((i - (_tier - 1) / 2.0) * 24, 26)
		draw_rect(Rect2(at - Vector2(10, 10), Vector2(20, 20)), Color("3a2438"))
		draw_rect(Rect2(at - Vector2(6, 6), Vector2(12, 12)), Color("ffe27a"))


func _height() -> float:
	return tower.kind.sprite_texture.get_height() * Art.PIXEL * SIZES[_tier - 1]


func _glow_up() -> void:
	_shimmer = tower.shimmer
	_picture.material = Shimmer.material(_shimmer)
	if _glints:
		_glints.queue_free()
		_glints = null
	if _shimmer and not GameState.calm:
		_glints = _make_glints()
		add_child(_glints)


## Tiny stars that come and go around a shimmering one.
func _make_glints() -> CPUParticles2D:
	var made := CPUParticles2D.new()
	var frames := CanvasItemMaterial.new()
	frames.particles_animation = true
	frames.particles_anim_h_frames = 3
	frames.particles_anim_v_frames = 1
	made.material = frames
	made.texture = TWINKLES
	made.amount = 4
	made.lifetime = 1.1
	made.position.y = -56
	made.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	made.emission_rect_extents = Vector2(60, 56)
	made.gravity = Vector2.ZERO
	made.scale_amount_min = Art.PIXEL
	made.scale_amount_max = Art.PIXEL
	made.anim_speed_min = 1
	made.anim_speed_max = 1
	made.color_initial_ramp = Art.pick_from(_shimmer.rim_colors)
	return made


func _grow() -> void:
	_tier = tower.tier
	_picture.scale = Art.PIXEL_SCALE * SIZES[_tier - 1]
	_picture.position.y = -_height() / 2 + 12
	_halo.position.y = _picture.position.y
	_halo.scale = Art.PIXEL_SCALE * (0.9 + 0.25 * (_tier - 1))
	_halo.modulate = Color(tower.color(), 0.12 + 0.2 * (_tier - 1))
	bounce()
