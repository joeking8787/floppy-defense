shader_type canvas_item;
render_mode unshaded;
// Water falling: the painting slides down in two takes that fade into each other, over the foam that stays put.

uniform float flow = 1.0;

void fragment() {
	float t = TIME * 0.7 * flow;
	float one = fract(t);
	float two = fract(t + 0.5);
	vec3 first = texture(TEXTURE, vec2(UV.x, 0.08 + UV.y * 0.7 + 0.2 - one * 0.25)).rgb;
	vec3 second = texture(TEXTURE, vec2(UV.x, 0.08 + UV.y * 0.7 + 0.2 - two * 0.25)).rgb;
	vec3 falling = mix(first, second, abs(one * 2.0 - 1.0));
	vec3 still = texture(TEXTURE, UV).rgb;
	float foam = smoothstep(0.72, 0.86, UV.y);
	float lip = 1.0 - smoothstep(0.02, 0.1, UV.y);
	COLOR = vec4(mix(falling, still, max(foam, lip) * flow + (1.0 - flow)), 1.0);
	// Soft at the foot, where it meets the river.
	COLOR.a = smoothstep(0.0, 0.05, UV.x) * (1.0 - smoothstep(0.95, 1.0, UV.x)) * (1.0 - smoothstep(0.93, 1.0, UV.y));
}
