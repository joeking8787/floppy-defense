class_name Shimmer
## The look of a shimmer, for any picture made of frames side by side.

const SHADER := preload("res://scenes/shimmer.gdshader")
const BANDS := 6

## The gold that runs around a golden harvest.
const GOLDEN: Array[Color] = [Color("ffd24a"), Color("fff6c8"), Color("ffb52e")]
const GOLDEN_TINT := Color("ffdc64", 0.55)

static var _materials: Dictionary[StringName, ShaderMaterial] = {}


## The same material for everyone with this shimmer. Null for no shimmer.
static func material(weather: WeatherData, frames := FamiliarData.POSES) -> ShaderMaterial:
	if not weather:
		return null
	var key := StringName("%s:%d" % [weather.id, frames])
	if key not in _materials:
		var made := ShaderMaterial.new()
		made.shader = SHADER
		made.set_shader_parameter("frames", float(frames))
		made.set_shader_parameter("rims", bands(weather.rim_colors))
		made.set_shader_parameter("tint", weather.body_tint)
		if GameState.calm:
			made.set_shader_parameter("pace", 0.0)
		_materials[key] = made
	return _materials[key]


## For one picture of what she picks.
static func golden() -> ShaderMaterial:
	var gold := WeatherData.new()
	gold.id = &"golden"
	gold.rim_colors = GOLDEN
	gold.body_tint = GOLDEN_TINT
	return material(gold, 1)


## Shaders take a fixed number of colours, so a shorter list starts over.
static func bands(colors: Array[Color]) -> PackedColorArray:
	var filled := PackedColorArray()
	for i in BANDS:
		filled.append(colors[i % colors.size()])
	return filled
