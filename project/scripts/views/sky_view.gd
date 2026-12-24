class_name SkyView
extends Node2D
## The sky of a Glow Weather over the whole grove: its colours, and whatever drifts down.

const SHADER := preload("res://scenes/sky.gdshader")
const FADE_SEC := 1.2
const MOTES := 46

var _tint := ColorRect.new()
var _material := ShaderMaterial.new()
var _motes: CPUParticles2D
var _fade: Tween


func _ready() -> void:
	_material.shader = SHADER
	_material.set_shader_parameter("strength", 0.0)
	if GameState.calm:
		_material.set_shader_parameter("pace", 0.0)
	_tint.material = _material
	_tint.position = PaperPopup.EVERYWHERE.position
	_tint.size = PaperPopup.EVERYWHERE.size
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint.hide()
	add_child(_tint)


func show_weather(weather: WeatherData) -> void:
	clear()
	_material.set_shader_parameter("tints", Shimmer.bands(weather.sky_tints))
	_tint.show()
	_fade_to(1)
	if not GameState.calm:
		_motes = _make_motes(weather)
		add_child(_motes)


func clear() -> void:
	if _motes:
		_motes.emitting = false
		get_tree().create_timer(_motes.lifetime).timeout.connect(_motes.queue_free)
		_motes = null
	if _tint.visible:
		_fade_to(0)
		_fade.tween_callback(_tint.hide)


func _fade_to(strength: float) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_material, "shader_parameter/strength", strength, FADE_SEC)


func _make_motes(weather: WeatherData) -> CPUParticles2D:
	var made := CPUParticles2D.new()
	var frames := CanvasItemMaterial.new()
	frames.particles_animation = true
	frames.particles_anim_h_frames = weather.mote_frames
	frames.particles_anim_v_frames = 1
	made.material = frames
	made.texture = weather.mote_texture
	made.amount = MOTES
	made.lifetime = 5
	made.position = PaperPopup.DESIGN_SIZE / 2
	made.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	made.emission_rect_extents = Vector2(900, 480)
	made.direction = Vector2(-0.35, 1)
	made.spread = 12
	made.gravity = Vector2.ZERO
	made.initial_velocity_min = weather.mote_speed * 0.7
	made.initial_velocity_max = weather.mote_speed * 1.3
	made.anim_speed_min = 1
	made.anim_speed_max = 1
	made.scale_amount_min = 0.35
	made.scale_amount_max = 0.6
	made.color_initial_ramp = Art.pick_from(weather.mote_colors)
	return made
