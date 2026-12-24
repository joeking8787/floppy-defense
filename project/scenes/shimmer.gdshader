shader_type canvas_item;
// Lays a bright rim that runs around a painting's edge over it, and tints the rest a little.

uniform float frames = 3.0;
uniform vec3 rims[6] : source_color;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
// Colours a second. 0 stands still.
uniform float pace = 5.0;

// Pixels of the picture. Keep it under ROOM in tools/make_battle_art.py, or it finds the next frame.
const float WIDE = 4.0;
const vec2 AROUND[8] = vec2[](vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0), vec2(0.7, 0.7), vec2(-0.7, 0.7), vec2(0.7, -0.7), vec2(-0.7, -0.7));

void fragment() {
	vec2 cell = UV / TEXTURE_PIXEL_SIZE;
	float column = mod(cell.x, 1.0 / TEXTURE_PIXEL_SIZE.x / frames);
	float least = 1.0;
	for (int i = 0; i < 8; i++) {
		least = min(least, texture(TEXTURE, UV + AROUND[i] * WIDE * TEXTURE_PIXEL_SIZE).a);
	}
	float band = mod((column + cell.y) / 26.0 - TIME * pace / 2.0, 6.0);
	int now = int(band) % 6;
	vec3 rim = mix(rims[now], rims[(now + 1) % 6], smoothstep(0.3, 0.7, fract(band)));
	float light = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	vec3 inside = mix(COLOR.rgb, tint.rgb * min(light * 1.15, 1.0), tint.a);
	COLOR.rgb = mix(inside, rim, smoothstep(0.2, 0.8, 1.0 - least));
}
