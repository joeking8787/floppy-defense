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
// How far the calm paths fray into the grass, where a tile is 1, and how soft that edge is.
const float FRAY = 1.05;
const float FEATHER = 0.05;
// How much each of the three layers of a wash counts. Together they are as strong as one alone.
const float EACH = 0.58;
// How strongly the light glints on the calm water.
const float GLINT = 0.5;
// How many different pieces of dirt the calm roads are made of.
const float PIECES = 12.0;
// The kerb round the calm paving: how wide it is and how long its stones are, where a tile is 64.
const float KERB = 23.0;
const float KERB_STONE = 50.0;
// How far the calm paving goes before it repeats: all the way across the plaza.
const float PAVING = 1230.0;

varying highp vec2 at;

void vertex() {
	at = VERTEX;
}

vec3 painted(sampler2D ground, highp vec2 uv) {
	return mix(texture(ground, uv).rgb, texture(ground, uv, 3.0).rgb, BLUR * calm);
}

// A wash laid over itself at two other sizes, so the same patch never comes back in rows. `across` and `down` are how far
// `uv` moves from one pixel to the next: it can't tell by itself, because it is only asked where the wash shows.
vec3 washed(sampler2D ground, highp vec2 uv, vec2 across, vec2 down) {
	vec3 average = textureLod(ground, uv, 12.0).rgb;
	vec3 sum = textureGrad(ground, uv, across, down).rgb
		+ textureGrad(ground, uv * 0.737 + vec2(0.31, 0.57), across * 0.737, down * 0.737).rgb
		+ textureGrad(ground, uv * 0.541 + vec2(0.83, 0.19), across * 0.541, down * 0.541).rgb;
	return average + (sum - average * 3.0) * EACH;
}

float inside(float share) {
	return smoothstep(0.5 - SOFT, 0.5 + SOFT, share);
}

// Soft random hills, 0 to 1. Without sin(), which an iPad works out too roughly for this.
float hash(highp vec2 cell) {
	highp vec3 p = fract(vec3(cell.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float hills(highp vec2 p) {
	highp vec2 cell = floor(p);
	vec2 part = smoothstep(0.0, 1.0, p - cell);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), part.x), mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), part.x), part.y);
}

// Where in its picture a piece of dirt comes from.
vec2 elsewhere(float piece) {
	return vec2(hash(vec2(piece, 3.0)), hash(vec2(piece, 17.0)));
}

// The kerb's stones, `deep` units in from the edge of the paving. `slope` points into the paving.
vec3 kerb(sampler2D stone, highp vec2 spot, float deep, vec2 slope) {
	// The stones follow the edge in the nearest of four directions, so they stay straight where it wobbles.
	vec2 way = abs(slope);
	vec2 along = way.y > way.x * 2.4 ? vec2(1.0, 0.0) : way.x > way.y * 2.4 ? vec2(0.0, 1.0)
		: vec2(0.707, slope.x * slope.y > 0.0 ? -0.707 : 0.707);
	highp float place = dot(spot, along) / KERB_STONE;
	float tone = hash(vec2(floor(place), along.x * 7.0 + along.y * 3.0 + floor(dot(spot, along.yx * vec2(-1.0, 1.0)) / 320.0)));
	float end = (0.5 - abs(fract(place) - 0.5)) * KERB_STONE;
	float gap = 1.0 - smoothstep(0.8, 2.8, min(end, KERB - deep));
	vec3 color = textureLod(stone, spot / PAVING, 5.0).rgb * (1.06 + 0.12 * tone + 0.08 * (hills(spot / 7.0) - 0.5));
	// Light from above, on the side that lies highest.
	color *= 1.0 + 0.07 * (1.0 - smoothstep(2.0, 6.0, slope.y > 0.0 ? deep : KERB - deep));
	return mix(color, color * vec3(0.72, 0.68, 0.64), gap);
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

	// Only the calm washes: the painted grounds have lines, which would show twice where they fade.
	bool is_wash = ink < 0.5;
	vec2 across = dFdx(at) * fine / 640.0;
	vec2 down = dFdy(at) * fine / 640.0;

	// A trodden path has no clean edge. It keeps one against paving, which lies on top of it.
	float trod = here.g;
	if (is_wash && here.g > 0.02 && here.g < 0.98) {
		// Wide bays, then clumps, then upright blades that hang over the dirt.
		float frayed = 0.43 * hills(at / 52.0) + 0.29 * hills(at / 19.0) + 0.28 * hills(at / vec2(5.5, 12.0)) - 0.5;
		trod += frayed * FRAY * clamp(1.0 - 2.0 * here.b, 0.0, 1.0);
	}
	float feather = is_wash ? FEATHER : SOFT;

	float t = TIME * flow;
	vec2 drift = vec2(sin(at.y * 0.02 + t * 0.9) * 5.0 - t * 9.0, sin(at.x * 0.015 + t * 0.7) * 4.0);
	vec3 color = vec3(0.5);
	if (!is_wash) {
		color = texture(water, (at + drift) * fine / 640.0).rgb;
	} else if (here.r < 0.6) {
		color = washed(water, (at + drift) * fine / 640.0, across, down);
	}
	color *= vec3(0.82, 0.95, 1.0);
	// Glints of light, drifting with the water.
	if (is_wash && here.r < 0.3) {
		highp vec2 glint = (at + drift * 1.5) / vec2(58.0, 11.0);
		float bright = hills(glint) * 0.7 + hills(glint * vec2(2.3, 1.7) + 7.0) * 0.3;
		color = mix(color, vec3(0.86, 0.95, 0.98), GLINT * smoothstep(0.72, 0.84, bright));
	}
	// Deeper away from the shore, and a pale line where it laps.
	color *= mix(vec3(0.86, 0.93, 0.97), vec3(1.0), smoothstep(0.0, 0.4, here.r));
	float lap = here.r + 0.03 * sin(t * 1.3 + at.x * 0.02);
	color = mix(color, vec3(0.95, 0.99, 1.0), 0.75 * (1.0 - smoothstep(0.02, 0.05, abs(lap - 0.3))) * step(land_above, 0.5));
	// The bank, seen from the front.
	vec3 shore = texture(bank, at * fine / 420.0).rgb * 0.85;
	color = mix(color, shore, inside(land_above));

	// A slow change of light, so the repeats don't show.
	float light = 0.5 + 0.25 * sin(at.x * 0.0041 + 1.7 * sin(at.y * 0.0033)) + 0.25 * sin(at.y * 0.0057 - at.x * 0.0019);
	vec3 meadow = color;
	if (!is_wash) {
		meadow = painted(grass, at * fine / 640.0);
	} else if (here.r > 0.4 && max(trod, here.b) < 0.62 || up.g > 0.4) {
		meadow = washed(grass, at * fine / 640.0, across, down);
	}
	meadow = mix(meadow, vec3(0.66, 0.76, 0.36), 0.25) * mix(vec3(0.88, 0.95, 0.88), vec3(1.04, 1.02, 0.94), light);
	color = mix(color, meadow, inside(here.r));
	color = mix(color, INK, ink * 0.7 * line(here.r, 0.045));

	vec3 dirt = color;
	if (!is_wash) {
		dirt = painted(path, at * fine / 640.0);
	} else if (trod > 0.38) {
		// One layer, so every pebble shows once. Each patch of road is another piece of the same dirt, to hide the repeat.
		highp vec2 uv = at * fine / 640.0;
		highp float piece = (0.65 * hills(at / 310.0) + 0.35 * hills(at / 130.0 + 5.0)) * PIECES;
		float next = floor(piece);
		dirt = mix(textureGrad(path, uv + elsewhere(next), across, down).rgb,
			textureGrad(path, uv + elsewhere(next + 1.0), across, down).rgb, smoothstep(0.4, 0.6, piece - next));
		dirt *= mix(0.965, 1.035, hills(at / 340.0 + 9.0));
	}
	color = mix(color, color * 0.8, mix(0.3, 1.0, ink) * 0.8 * smoothstep(0.34, 0.5, trod));
	color = mix(color, dirt, smoothstep(0.5 - feather, 0.5 + feather, trod));
	vec3 stones = color;
	if (!is_wash) {
		stones = painted(cobbles, at * fine / 410.0);
	} else if (here.b > 0.4) {
		stones = textureGrad(cobbles, at * fine / PAVING, across * 640.0 / PAVING, down * 640.0 / PAVING).rgb;
		stones *= mix(0.95, 1.05, hills(at / 290.0 + 4.0));
		if (here.b < 0.99) {
			vec2 slope = vec2(
				textureLod(low, spot + vec2(20.0, 0.0) / size, 0.0).b - textureLod(low, spot - vec2(20.0, 0.0) / size, 0.0).b,
				textureLod(low, spot + vec2(0.0, 20.0) / size, 0.0).b - textureLod(low, spot - vec2(0.0, 20.0) / size, 0.0).b) / 40.0;
			float deep = (here.b - 0.5) / max(length(slope), 0.004);
			stones = mix(stones, kerb(cobbles, at, deep, slope), 1.0 - smoothstep(KERB - 0.7, KERB + 0.7, deep));
		}
	}
	stones *= 0.97;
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
