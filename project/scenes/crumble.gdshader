shader_type canvas_item;
// Takes a picture apart one crumb at a time, from its tail to its nose.

uniform float gone : hint_range(0.0, 1.0) = 0.0;
uniform float frames = 9.0;
uniform vec3 dust : source_color = vec3(0.80, 0.71, 0.60);

const float CRUMB = 6.0;

void fragment() {
	vec2 cell = floor(UV / TEXTURE_PIXEL_SIZE / CRUMB);
	float speck = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	float across = 1.0 - fract(UV.x * frames);
	COLOR.rgb = mix(COLOR.rgb, dust, smoothstep(0.0, 0.35, gone) * 0.75);
	COLOR.a *= smoothstep(gone - 0.06, gone, speck * 0.6 + across * 0.4) * step(gone, 0.999);
}
