class_name MagicBloom
extends Sprite2D
## Magic bursting open where it lands, with light on the ground and sparks. It tidies itself away.

const SHADER := preload("res://scenes/bloom.gdshader")
const GLOW := preload("res://assets/painted/battle/glow.webp")
## The burst reaches this share of its square.
const FILLS := 0.9
const LIGHT_SEC := 0.28

var _age := 0.0
var _lasts := 0.4
var _light: Sprite2D


## `colors` go from light to deep. `across` is how wide the burst gets.
static func make(at: Vector2, colors: Array[Color], across: float, lasts := 0.4) -> MagicBloom:
	var bloom := MagicBloom.new()
	bloom.position = at
	bloom.z_index = 15
	bloom._lasts = lasts
	bloom.texture = PlaceholderTexture2D.new()
	bloom.texture.size = Vector2(64, 64)
	bloom.scale = Vector2.ONE * across / FILLS / 64
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	paint.set_shader_parameter(&"light", colors[0])
	paint.set_shader_parameter(&"main", colors[1])
	paint.set_shader_parameter(&"deep", colors[2])
	paint.set_shader_parameter(&"seed", randf())
	paint.set_shader_parameter(&"petals", 5.0 if across < 260 else 9.0)
	bloom.material = paint
	bloom._light = shine(colors[1], across * 1.6)
	bloom._light.scale /= bloom.scale
	bloom.add_child(bloom._light)
	return bloom


## Light on whatever is behind it.
static func shine(color: Color, across: float) -> Sprite2D:
	var light := Sprite2D.new()
	light.texture = GLOW
	light.scale = Vector2.ONE * across / GLOW.get_width()
	light.modulate = Color(color, 0.45)
	light.show_behind_parent = true
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.material = add
	return light


func _process(delta: float) -> void:
	_age += delta
	_light.modulate.a = 0.42 * maxf(0, 1 - _age / LIGHT_SEC)
	(material as ShaderMaterial).set_shader_parameter(&"age", minf(1, _age / _lasts))
	if _age >= _lasts:
		queue_free()
