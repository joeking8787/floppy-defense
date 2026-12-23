class_name CorruptedView
extends Node2D
## A corrupted Familiar on screen. Its healthy picture waits underneath the blighted one.

signal reached_home

const SCENE := preload("res://scenes/corrupted_view.tscn")
const COLD := Color("a8dcff")
const RING_SIZE := Vector2(200, 200)
const CLEANSE_COLORS: Array[Color] = [Color("fff2a8"), Color.WHITE, Color("a8f57e")]
const BLIGHT_BAR_WIDTH := 62.0

var target: Defense.Corrupted

var _phase := randf() * 100
var _squash: Tween
var _fade_in: Tween

@onready var _smoke: CPUParticles2D = $Smoke
@onready var _creature: Node2D = $Creature
@onready var _bright: Sprite2D = $Creature/Bright
@onready var _dim: Sprite2D = $Creature/Dim
@onready var _bar: Node2D = $BlightBar
@onready var _bar_fill: ColorRect = $BlightBar/Fill
@onready var _ring: Sprite2D = $Ring
@onready var _wash: Sprite2D = $Wash


static func make(for_target: Defense.Corrupted) -> CorruptedView:
	var view: CorruptedView = SCENE.instantiate()
	view.target = for_target
	return view


func _ready() -> void:
	var data := target.data
	_bright.texture = data.sprite_texture
	_bright.scale = Art.fit(data.sprite_texture, data.sprite_size)
	_bright.modulate.a = 0
	_dim.texture = data.blighted_texture
	_dim.scale = _bright.scale
	_dim.position.y = data.blighted_shift_y * _bright.scale.y
	_ring.hide()
	_wash.hide()
	z_index = target.row
	modulate.a = 0
	_fade_in = create_tween()
	_fade_in.tween_property(self, "modulate:a", 1.0, 0.5)


func _process(_delta: float) -> void:
	_bar_fill.size.x = BLIGHT_BAR_WIDTH * maxf(target.blight / target.max_blight, 0.02)
	_dim.self_modulate = COLD if target.slow_percent > 0 else Color.WHITE
	if GameState.calm:
		return
	var time := Time.get_ticks_msec() / 1000.0 + _phase
	# Slow overlapping waves, like a candle, never a strobe.
	var flicker := sin(time * 5.1) * 0.5 + sin(time * 8.3) * 0.5
	_creature.position.y = sin(time * 1.9) * 6
	_creature.modulate.a = 0.88 + flicker * 0.1


func squash() -> void:
	if _squash:
		_squash.kill()
	_squash = create_tween()
	_squash.tween_property(_creature, "scale", Vector2(1.1, 0.92), 0.07)
	_squash.tween_property(_creature, "scale", Vector2.ONE, 0.07)


## Slipped past: it fades out and will come through the portal another time.
func fade_away() -> void:
	_fade_in.kill()
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_property(self, "position:x", position.x - 46, 0.5)
	tween.chain().tween_callback(queue_free)


## Moss-glow drains the Blight, the light comes back, then it flies home.
func cleanse(home: Vector2) -> void:
	set_process(false)
	_fade_in.kill()
	if _squash:
		_squash.kill()
	z_index = 10
	modulate.a = 1
	_smoke.emitting = false
	_bar.hide()
	_creature.modulate.a = 1
	_creature.scale = Vector2.ONE
	_dim.self_modulate = Color.WHITE
	var ring_scale := Art.fit(_ring.texture, RING_SIZE)
	_ring.scale = ring_scale * 0.3
	_ring.modulate.a = 0
	_ring.show()
	_wash.modulate.a = 0
	_wash.show()

	var glow := create_tween().set_parallel()
	glow.tween_property(_ring, "modulate:a", 1.0, 0.42)
	glow.tween_property(_ring, "scale", ring_scale, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	glow.tween_property(_wash, "modulate:a", 0.6, 0.32)
	glow.tween_property(_wash, "modulate:a", 0.0, 0.32).set_delay(0.32)
	glow.tween_property(_bright, "modulate:a", 1.0, 0.3).set_delay(0.26)
	glow.tween_property(_dim, "modulate:a", 0.0, 0.38).set_delay(0.36)
	glow.tween_callback(func() -> void: add_child(Burst.make(Vector2.ZERO, CLEANSE_COLORS, 16))).set_delay(0.68)
	glow.tween_property(_ring, "modulate:a", 0.0, 0.5).set_delay(0.68)
	glow.tween_property(_ring, "scale", ring_scale * 1.25, 0.5).set_delay(0.68)
	glow.tween_property(_creature, "scale", Vector2.ONE * 1.18, 0.17).set_delay(0.68)
	glow.tween_property(_creature, "scale", Vector2.ONE, 0.17).set_delay(0.85)

	var start := position
	var arc := Vector2((start.x + home.x) / 2, minf(start.y, home.y) - 150)
	var fly := func(t: float) -> void:
		position = start.lerp(arc, t).lerp(arc.lerp(home, t), t)
		scale = Vector2.ONE * (1 - t * 0.6)
	var flight := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_method(fly, 0.0, 1.0, 0.7 + absf(start.x - home.x) * 0.0007).set_delay(1.08)
	flight.tween_callback(
		func() -> void:
			reached_home.emit()
			queue_free()
	)
