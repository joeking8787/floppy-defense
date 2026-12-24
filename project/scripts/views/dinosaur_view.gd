class_name DinosaurView
extends Node2D
## A dinosaur on the path, or the Dragon above it. Its position is where it is on the path.

const CRUMBLE := preload("res://scenes/crumble.gdshader")
const DUST := preload("res://assets/sprites/dust.png")
const SHADOW := preload("res://assets/sprites/shadow.png")
const COLD := Color("a8dcff")
const LIT := Color(1.5, 1.5, 1.5)
const DUST_COLORS: Array[Color] = [Color("e6d3b3"), Color("c4a884"), Color("9c8468"), Color("c9a8e8")]
const BAR_WIDTH := 88.0
const BAR_HEIGHT := 12.0
const CRUMBLE_SEC := 0.9
## Feet stand this far below the middle of the path.
const FEET := 20.0
## A bar higher than this would slip under the counters.
const BAR_TOP := 224.0

var dinosaur: Battle.Dinosaur

var _picture := PixelSprite.new()
var _bar := Node2D.new()
var _fill := ColorRect.new()
var _bar_y := 0.0
var _squash: Tween
var _glow_left := 0.0
var _last_x := 0.0


static func make(for_dinosaur: Battle.Dinosaur) -> DinosaurView:
	var view := DinosaurView.new()
	view.dinosaur = for_dinosaur
	return view


func _ready() -> void:
	var texture := dinosaur.kind.sprite_texture
	var tall := texture.get_height() * Art.PIXEL
	var shadow := Art.sprite(SHADOW)
	shadow.modulate = Color(0.17, 0.2, 0.25, 0.35)
	shadow.position.y = FEET - 4
	shadow.scale.x *= texture.get_width() / 4.0 / 30
	add_child(shadow)
	_picture.texture = texture
	_picture.hframes = 4
	_picture.scale = Art.PIXEL_SCALE
	_picture.loop = [0, 1, 2, 1]
	_picture.step_sec = 0.16 if dinosaur.kind.flies_at else 0.09 / dinosaur.speed + 0.03
	_picture.position.y = FEET - tall / 2.0 - dinosaur.kind.flies_at * Art.PIXEL
	add_child(_picture)
	_bar_y = _picture.position.y - tall / 2.0 - 24
	add_child(_bar)
	var wide := BAR_WIDTH * (4.0 if dinosaur.kind.is_boss else 1.0)
	_add_bar(Color("241a35"), Rect2(-wide / 2 - 4, -4, wide + 8, BAR_HEIGHT + 8))
	_add_bar(Color("5a4a70"), Rect2(-wide / 2, 0, wide, BAR_HEIGHT))
	_fill.color = Color("d29bff")
	_fill.position = Vector2(-wide / 2, 0)
	_fill.size = Vector2(wide, BAR_HEIGHT)
	_bar.add_child(_fill)
	_last_x = position.x
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)


func _process(delta: float) -> void:
	var wide := BAR_WIDTH * (4.0 if dinosaur.kind.is_boss else 1.0)
	_fill.size.x = maxf(Art.snap(wide * dinosaur.blight / dinosaur.kind.base_blight), Art.PIXEL)
	_bar.position.y = maxf(_bar_y, BAR_TOP - position.y)
	# The pictures face left, the way most of the path goes.
	if absf(position.x - _last_x) > 1:
		_picture.flip_h = position.x > _last_x
		_last_x = position.x
	_glow_left -= delta
	_picture.self_modulate = LIT if _glow_left > 0 else COLD if dinosaur.slow_percent > 0 else Color.WHITE


func squash() -> void:
	_glow_left = 0.06
	if _squash:
		_squash.kill()
	_picture.scale = Art.PIXEL_SCALE
	_squash = create_tween()
	_squash.tween_property(_picture, "scale", Art.PIXEL_SCALE * Vector2(1.08, 0.94), 0.06)
	_squash.tween_property(_picture, "scale", Art.PIXEL_SCALE, 0.08)


## Blinks, wobbles and blows away as dust.
func crumble() -> void:
	set_process(false)
	_bar.hide()
	_picture.set_process(false)
	_picture.frame = PixelSprite.BLINK
	_picture.self_modulate = Color.WHITE
	var material_now := ShaderMaterial.new()
	material_now.shader = CRUMBLE
	material_now.set_shader_parameter("gone", 0.0)
	_picture.material = material_now
	var tween := create_tween()
	if not GameState.calm:
		for side: float in [8, -8, 8, 0]:
			tween.tween_property(_picture, "position:x", side, 0.05)
	tween.tween_callback(_blow_dust)
	tween.tween_property(material_now, "shader_parameter/gone", 1.0, CRUMBLE_SEC)
	tween.tween_interval(0.8)
	tween.tween_callback(queue_free)


## The wave is over, or it reached the Lantern: it turns round and runs home.
func run_home() -> void:
	set_process(false)
	_bar.hide()
	_picture.self_modulate = Color.WHITE
	_picture.flip_h = true
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:x", position.x + 260, 0.9)
	tween.tween_property(self, "modulate:a", 0.0, 0.9)
	tween.chain().tween_callback(queue_free)


func _blow_dust() -> void:
	var dust := CPUParticles2D.new()
	var size := _picture.texture.get_size() * Art.PIXEL / Vector2(8, 2)
	dust.position = _picture.position
	dust.texture = DUST
	var frames := CanvasItemMaterial.new()
	frames.particles_animation = true
	frames.particles_anim_h_frames = 4
	frames.particles_anim_v_frames = 1
	dust.material = frames
	dust.amount = clampi(int(size.x), 24, 90)
	dust.one_shot = true
	dust.explosiveness = 0.35
	dust.lifetime = 1.1
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = size * 0.8
	dust.direction = Vector2(1, -0.5)
	dust.spread = 30
	dust.gravity = Vector2(40, 60)
	dust.initial_velocity_min = 40
	dust.initial_velocity_max = 130
	dust.scale_amount_min = Art.PIXEL
	dust.scale_amount_max = Art.PIXEL
	dust.anim_speed_min = 1
	dust.anim_speed_max = 1
	dust.color_initial_ramp = Art.pick_from(DUST_COLORS)
	dust.emitting = true
	add_child(dust)


func _add_bar(color: Color, area: Rect2) -> void:
	var part := ColorRect.new()
	part.color = color
	part.position = area.position
	part.size = area.size
	_bar.add_child(part)
