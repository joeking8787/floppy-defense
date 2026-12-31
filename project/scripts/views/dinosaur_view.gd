class_name DinosaurView
extends Node2D
## A dinosaur on the path, or the Dragon above it. Its position is where it is on the path.

const CRUMBLE := preload("res://scenes/crumble.gdshader")
const DUST := preload("res://assets/painted/battle/dust.webp")
const SHADOW := preload("res://assets/painted/battle/shadow.webp")
## The poses in a dinosaur's picture. The Dragon flies where the others walk.
const ROAR := 2
const WALK: Array[int] = [3, 4, 5, 4]
## Leaning back, then bumping into whoever holds it. The Dragon breathes in, then out.
const LEAN := 6
const BUMP := 7
const DIZZY := 8
const PUSH: Array[int] = [LEAN, BUMP, BUMP]
const COLD := Color("a8dcff")
const LIT := Color(1.5, 1.5, 1.5)
const DUST_COLORS: Array[Color] = [Color("e6d3b3"), Color("c4a884"), Color("9c8468"), Color("c9a8e8")]
const BAR_WIDTH := 76.0
const CRUMBLE_SEC := 0.9
const BREATH_IN_SEC := 0.8
const STEP_HEIGHT := 5.0
## Feet stand this far below the middle of the path.
const FEET := 20.0
## A bar higher than this would slip under the counters.
const BAR_TOP := 224.0

var dinosaur: Battle.Dinosaur

var _picture := PosedSprite.new()
var _size := Vector2.ZERO
var _full := Vector2.ONE
var _bar := LittleBar.new()
var _squash: Tween
var _knock: Tween
var _glow_left := 0.0
var _last_x := 0.0
var _time := randf()


static func make(for_dinosaur: Battle.Dinosaur) -> DinosaurView:
	var view := DinosaurView.new()
	view.dinosaur = for_dinosaur
	return view


func _ready() -> void:
	var kind := dinosaur.kind
	_size = Art.size(kind.sprite_texture, EnemyData.POSES)
	var shadow := Art.sprite(SHADOW)
	shadow.modulate = Art.SHADE
	shadow.position.y = FEET - 6
	shadow.scale *= _size.x * 0.7 / Art.size(SHADOW).x
	add_child(shadow)
	_picture.wear(kind.sprite_texture, EnemyData.POSES)
	_full = _picture.scale
	_picture.step_sec = 0.16 if kind.flies_at else 0.12 / dinosaur.speed + 0.04
	_picture.position.y = FEET - kind.flies_at
	add_child(_picture)
	_bar.size.x = BAR_WIDTH * (4 if kind.is_boss else 1)
	_bar.color = Color("d29bff")
	add_child(_bar)
	_last_x = position.x
	if kind.is_boss:
		_picture.hold(ROAR, 1.0)
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)


func _process(delta: float) -> void:
	_time += delta
	var kind := dinosaur.kind
	_bar.share = dinosaur.blight / dinosaur.most_blight
	_bar.position.y = maxf(FEET - kind.flies_at - _size.y - 18, BAR_TOP - position.y)
	# The pictures face left, the way most of the path goes.
	if absf(position.x - _last_x) > 1:
		_picture.flip_h = position.x > _last_x
		_last_x = position.x
	var breathes_in := kind.fire_every_sec > 0 and dinosaur.fire_left < BREATH_IN_SEC
	_picture.loop = PUSH if dinosaur.is_held else [LEAN] as Array[int] if breathes_in else WALK
	var up := 0.0
	if not GameState.calm:
		up = sin(_time * 3) * 10 if kind.flies() else 0.0 if dinosaur.is_held else absf(sin(_time * PI / _picture.step_sec / 2)) * STEP_HEIGHT
	_picture.position.y = FEET - kind.flies_at - up
	_glow_left -= delta
	_picture.self_modulate = LIT if _glow_left > 0 else COLD if dinosaur.slow_percent > 0 else Color.WHITE


## Where a sparkle meets it, seen from its position.
func middle() -> Vector2:
	return Vector2(0, FEET - dinosaur.kind.flies_at - _size.y * 0.45)


## Breathes dimming fire. Returns where that comes from.
func breathe_out() -> Vector2:
	_picture.hold(BUMP, 0.9)
	var side := 1 if _picture.flip_h else -1
	return position + Vector2(_size.x * 0.27 * side, FEET - dinosaur.kind.flies_at - _size.y * 0.72)


func squash() -> void:
	_glow_left = 0.06
	if _squash:
		_squash.kill()
	_picture.scale = _full
	_squash = create_tween()
	_squash.tween_property(_picture, "scale", _full * Vector2(1.14, 0.88), 0.05)
	_squash.tween_property(_picture, "scale", _full, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Rocks back from magic that lands on it. `way` is where the magic was going, from -1 for left to 1 for right.
func knock(way: float, strength := 1.0) -> void:
	squash()
	if GameState.calm:
		return
	if _knock:
		_knock.kill()
	_knock = create_tween()
	_knock.tween_property(_picture, "position:x", way * 16 * strength, 0.04)
	_knock.parallel().tween_property(_picture, "rotation", way * 0.13 * strength, 0.04)
	_knock.tween_property(_picture, "position:x", 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_knock.parallel().tween_property(_picture, "rotation", 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Sits down dizzy, wobbles and blows away as dust.
func crumble() -> void:
	set_process(false)
	_bar.hide()
	if _knock:
		_knock.kill()
	_picture.rotation = 0
	_picture.set_process(false)
	_picture.frame = DIZZY
	_picture.self_modulate = Color.WHITE
	var material_now := ShaderMaterial.new()
	material_now.shader = CRUMBLE
	material_now.set_shader_parameter("gone", 0.0)
	material_now.set_shader_parameter("frames", float(EnemyData.POSES))
	_picture.material = material_now
	var tween := create_tween()
	if not GameState.calm:
		for side: float in [8, -8, 8, 0]:
			tween.tween_property(_picture, "position:x", side, 0.05)
	tween.tween_callback(_blow_dust)
	tween.tween_property(material_now, "shader_parameter/gone", 1.0, CRUMBLE_SEC)
	tween.tween_interval(0.8)
	tween.tween_callback(queue_free)


## The wave is over, or it reached the Ward Pylon: it turns round and runs home.
func run_home() -> void:
	set_process(false)
	_bar.hide()
	_picture.self_modulate = Color.WHITE
	_picture.loop = WALK
	_picture.flip_h = true
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:x", position.x + 260, 0.9)
	tween.tween_property(self, "modulate:a", 0.0, 0.9)
	tween.chain().tween_callback(queue_free)


func _blow_dust() -> void:
	var dust := CPUParticles2D.new()
	dust.position = middle()
	dust.texture = DUST
	var frames := CanvasItemMaterial.new()
	frames.particles_animation = true
	frames.particles_anim_h_frames = 4
	frames.particles_anim_v_frames = 1
	dust.material = frames
	dust.amount = clampi(int(_size.x / 7), 18, 50)
	dust.one_shot = true
	dust.explosiveness = 0.35
	dust.lifetime = 1.1
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = _size * Vector2(0.3, 0.36)
	dust.direction = Vector2(1, -0.5)
	dust.spread = 30
	dust.gravity = Vector2(40, 60)
	dust.initial_velocity_min = 40
	dust.initial_velocity_max = 130
	dust.scale_amount_min = 0.35
	dust.scale_amount_max = 0.9
	dust.anim_speed_min = 1
	dust.anim_speed_max = 1
	dust.color_initial_ramp = Art.pick_from(DUST_COLORS)
	dust.emitting = true
	add_child(dust)
