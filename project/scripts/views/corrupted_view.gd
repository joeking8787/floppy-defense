class_name CorruptedView
extends Node2D
## A corrupted Familiar on screen. Its healthy picture waits underneath the blighted one.

signal healed

const SCENE := preload("res://scenes/corrupted_view.tscn")
const COLD := Color("a8dcff")
const CLEANSE_COLORS: Array[Color] = [Color("fff2a8"), Color.WHITE, Color("a8f57e")]
const BLIGHT_BAR_WIDTH := 60.0
const HEAL_SEC := 0.6
## Big friends are drawn at the size of 4 screen pixels for each of theirs, instead of 3.
const BIG := Vector2.ONE * 4 / 3

var target: Field.Walker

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


static func make(for_target: Field.Walker) -> CorruptedView:
	var view: CorruptedView = SCENE.instantiate()
	view.target = for_target
	return view


func _ready() -> void:
	var data := target.friend.kind
	_bright.texture = data.sprite_texture
	_bright.modulate.a = 0
	_dim.texture = data.blighted_texture
	if target.friend.big:
		scale = BIG
	$Shimmer.emitting = target.friend.shimmer
	_ring.hide()
	_wash.hide()
	modulate.a = 0
	_fade_in = create_tween()
	_fade_in.tween_property(self, "modulate:a", 1.0, 0.5)


func _process(_delta: float) -> void:
	_bar_fill.size.x = maxf(Art.snap(BLIGHT_BAR_WIDTH * target.blight / target.max_blight), Art.PIXEL)
	_dim.self_modulate = COLD if target.slow_percent > 0 else Color.WHITE
	if GameState.calm:
		return
	var time := Time.get_ticks_msec() / 1000.0 + _phase
	# Slow overlapping waves, like a candle, never a strobe.
	var flicker := sin(time * 5.1) * 0.5 + sin(time * 8.3) * 0.5
	_creature.position.y = Art.snap(sin(time * 1.9) * 6)
	_creature.modulate.a = 0.88 + flicker * 0.1


func squash() -> void:
	if _squash:
		_squash.kill()
	_squash = create_tween()
	_squash.tween_property(_creature, "scale", Vector2(1.1, 0.92), 0.07)
	_squash.tween_property(_creature, "scale", Vector2.ONE, 0.07)


## It got through: it fades out and will come through the portal another time.
func fade_away() -> void:
	_fade_in.kill()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)


## Moss-glow drains the Blight and the light comes back. The bubble takes over from here.
func cleanse() -> void:
	set_process(false)
	_fade_in.kill()
	if _squash:
		_squash.kill()
	modulate.a = 1
	_smoke.emitting = false
	_bar.hide()
	_creature.modulate.a = 1
	_creature.scale = Vector2.ONE
	_dim.self_modulate = Color.WHITE
	var ring_scale := Art.PIXEL_SCALE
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
	glow.tween_property(_bright, "modulate:a", 1.0, 0.3).set_delay(0.2)
	glow.tween_property(_dim, "modulate:a", 0.0, 0.3).set_delay(0.3)
	glow.tween_callback(healed.emit).set_delay(HEAL_SEC)
	glow.tween_callback(_creature.hide).set_delay(HEAL_SEC)
	glow.tween_callback(func() -> void: add_child(Burst.make(Vector2.ZERO, CLEANSE_COLORS, 16))).set_delay(HEAL_SEC)
	glow.tween_property(_ring, "modulate:a", 0.0, 0.5).set_delay(HEAL_SEC)
	glow.tween_property(_ring, "scale", ring_scale * 1.25, 0.5).set_delay(HEAL_SEC)
	glow.tween_callback(queue_free).set_delay(HEAL_SEC + 0.9)
