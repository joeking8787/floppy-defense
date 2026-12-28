shader_type canvas_item;
// Turns the magic inside an open Blight Portal. The stones round it stand still.
// The picture has two frames side by side: shut, then open.

// The middle of the opening and how far it reaches, as shares of one frame.
const vec2 MIDDLE = vec2(0.504, 0.496);
const vec2 REACH = vec2(0.285, 0.355);

uniform float turn = 0.0;
// From 0 to 1, for the moment before someone steps out.
uniform float glow = 0.0;

void fragment() {
	vec2 from = (vec2(UV.x * 2.0 - 1.0, UV.y) - MIDDLE) / REACH;
	float inside = 1.0 - smoothstep(0.78, 0.97, length(from));
	// Turned as a circle and then squeezed into the oval again.
	vec2 turned = (mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * from) * REACH + MIDDLE;
	vec4 magic = texture(TEXTURE, vec2((turned.x + 1.0) / 2.0, turned.y));
	COLOR.rgb = mix(COLOR.rgb, magic.rgb, inside);
	COLOR.rgb += vec3(0.42, 0.3, 0.55) * glow * inside;
}
