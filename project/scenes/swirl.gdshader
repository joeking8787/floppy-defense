shader_type canvas_item;
// Turns the painted spiral inside a portal or a portal-egg, and leaves the frame around it alone.

// The oval that turns, as shares of the picture.
uniform vec2 middle = vec2(0.5);
uniform vec2 reach = vec2(0.35);
// Turns by this many radians a second.
uniform float pace = 1.0;

void fragment() {
	vec2 from = (UV - middle) / reach;
	float far = length(from);
	if (far < 1.0) {
		float turn = -TIME * pace;
		vec2 turned = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * from;
		vec4 moving = texture(TEXTURE, middle + turned * reach);
		COLOR = mix(moving, COLOR, smoothstep(0.75, 1.0, far));
	}
}
