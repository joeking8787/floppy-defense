shader_type canvas_item;
render_mode unshaded;
// The Academy's ground: each painted texture shows where the map says, with soft uneven edges, and a brown ink line where `ink` asks for one.

// Land, dirt and paving in one, rock and the tops of the cliffs in the other: a pixel for each tile.
uniform sampler2D low : filter_linear, repeat_disable;
uniform sampler2D high : filter_linear, repeat_disable;
uniform sampler2D grass : filter_linear_mipmap, repeat_enable;
uniform sampler2D path : filter_linear_mipmap, repeat_enable;
uniform sampler2D cobbles : filter_linear_mipmap, repeat_enable;
uniform sampler2D water : filter_linear_mipmap, repeat_enable;
uniform sampler2D cliff : filter_linear_mipmap, repeat_enable;
uniform sampler2D bank : filter_linear_mipmap, repeat_enable;
uniform vec2 size = vec2(6144.0, 3456.0);
uniform float flow = 1.0;
// More than 1 paints finer, for a ground that is drawn larger than the Academy's.
uniform float fine = 1.0;
// 1 softens it, for a map where she has to find everyone quickly.
uniform float calm = 0.0;
// How strong the brown lines and the dark rims between the grounds are. The Academy has none.
uniform float ink = 1.0;

#include "res://scenes/soft.gdshaderinc"

const vec3 INK = vec3(0.27, 0.19, 0.14);
const float SOFT = 0.03;
// The grass is painted in sharp strokes, so a calm ground loses more detail than the things on it.
const float BLUR = 0.65;

varying highp vec2 at;

void vertex() {
	at = VERTEX;
}

vec3 painted(sampler2D ground, highp vec2 uv) {
	return mix(texture(ground, uv).rgb, texture(ground, uv, 3.0).rgb, BLUR * calm);
}

float inside(float share) {
	return smoothstep(0.5 - SOFT, 0.5 + SOFT, share);
}

float line(float share, float width) {
	return 1.0 - smoothstep(width * 0.4, width, abs(share - 0.5));
}

void fragment() {
	highp vec2 wobble = vec2(
		sin(at.y * 0.031 + 2.0 * sin(at.x * 0.013)) * 9.0 + sin(at.y * 0.11 + at.x * 0.05) * 3.5,
		sin(at.x * 0.027 + 2.0 * sin(at.y * 0.017)) * 9.0 + sin(at.x * 0.13 - at.y * 0.04) * 3.5);
	highp vec2 spot = (at + wobble) / size;
	vec3 here = texture(low, spot).rgb;
	vec2 up = texture(high, spot).rg;
	float land_above = texture(low, spot - vec2(0.0, 20.0) / size).r;

	float t = TIME * flow;
	vec2 drift = vec2(sin(at.y * 0.02 + t * 0.9) * 5.0 - t * 9.0, sin(at.x * 0.015 + t * 0.7) * 4.0);
	vec3 color = texture(water, (at + drift) * fine / 640.0).rgb * vec3(0.82, 0.95, 1.0);
	// Deeper away from the shore, and a pale line where it laps.
	color *= mix(vec3(0.86, 0.93, 0.97), vec3(1.0), smoothstep(0.0, 0.4, here.r));
	float lap = here.r + 0.03 * sin(t * 1.3 + at.x * 0.02);
	color = mix(color, vec3(0.95, 0.99, 1.0), 0.75 * (1.0 - smoothstep(0.02, 0.05, abs(lap - 0.3))) * step(land_above, 0.5));
	// The bank, seen from the front.
	vec3 shore = texture(bank, at * fine / 420.0).rgb * 0.85;
	color = mix(color, shore, inside(land_above));

	// A slow change of light, so the repeats don't show.
	float light = 0.5 + 0.25 * sin(at.x * 0.0041 + 1.7 * sin(at.y * 0.0033)) + 0.25 * sin(at.y * 0.0057 - at.x * 0.0019);
	vec3 meadow = painted(grass, at * fine / 640.0);
	meadow = mix(meadow, vec3(0.66, 0.76, 0.36), 0.25) * mix(vec3(0.88, 0.95, 0.88), vec3(1.04, 1.02, 0.94), light);
	color = mix(color, meadow, inside(here.r));
	color = mix(color, INK, ink * 0.7 * line(here.r, 0.045));

	vec3 dirt = painted(path, at * fine / 640.0);
	color = mix(color, color * 0.8, mix(0.3, 1.0, ink) * 0.8 * smoothstep(0.34, 0.5, here.g));
	color = mix(color, dirt, inside(here.g));
	vec3 stones = painted(cobbles, at * fine / 410.0) * 0.97;
	color = mix(color, color * 0.75, mix(0.3, 1.0, ink) * smoothstep(0.36, 0.5, here.b));
	color = mix(color, stones, inside(here.b));
	color = mix(color, INK, ink * 0.45 * line(here.b, 0.035));

	color = mix(color, color * 0.7, smoothstep(0.3, 0.5, up.r));
	color = mix(color, texture(cliff, at / 560.0).rgb, inside(up.r));
	color = mix(color, INK, ink * 0.7 * line(up.r, 0.04));
	color = mix(color, color * 0.72, smoothstep(0.25, 0.5, up.g));
	color = mix(color, meadow * 0.95, inside(up.g));
	color = mix(color, INK, ink * 0.6 * line(up.g, 0.04));
	COLOR = vec4(mix(color, paler(color), calm), 1.0);
}
