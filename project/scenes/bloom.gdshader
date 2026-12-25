shader_type canvas_item;
// Magic bursting open: flat painted colours swirling outwards, eaten away from the middle by petals until only the last
// licks at the rim are left.
render_mode unshaded;

uniform vec4 light : source_color = vec4(1.0);
uniform vec4 main : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform vec4 deep : source_color = vec4(0.9, 0.5, 0.1, 1.0);
// From 0 to 1 while it lasts.
uniform float age = 0.0;
uniform float seed = 0.0;
uniform float petals = 6.0;

float chance(vec2 at) {
	return fract(sin(dot(at, vec2(41.3, 289.1)) + seed) * 4375.85);
}

// A saw that leans, for the licks of flame at the rim.
float licks(float turn, float many, float shift) {
	float along = fract(turn * many + shift);
	return pow(along, 1.6) * (0.5 + 0.5 * chance(vec2(mod(floor(turn * many + shift), many), many)));
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	float grown = 1.0 - pow(1.0 - min(age * 2.4, 1.0), 3.0);
	float turn = fract(atan(at.y, at.x) / TAU + far * 0.16 + age * 0.05 + seed);
	float rim = grown * (0.74 + 0.14 * licks(turn, 11.0, 0.0) + 0.10 * licks(turn, 23.0, 0.4));
	// The petals open from the middle.
	float open = smoothstep(0.12, 0.85, age);
	float petal = abs(sin((turn * petals + 0.12 * sin(turn * 19.0)) * PI));
	float bite = chance(vec2(floor(turn * petals), 3.0));
	float hole = open * (0.30 + 0.75 * pow(petal, 0.7) * (0.75 + 0.5 * bite)) * 1.06;
	float soft = max(fwidth(far), 0.004);
	float inside = smoothstep(rim, rim - soft * 1.5, far) * smoothstep(hole - soft * 1.5, hole, far);
	vec3 color = main.rgb;
	color = mix(color, deep.rgb, smoothstep(rim * 0.86 - soft, rim * 0.86, far + 0.05 * licks(turn, 17.0, 0.7)));
	color = mix(color, light.rgb, 1.0 - smoothstep(0.045, 0.045 + soft, far - hole));
	// Bright strokes along the swirl.
	float lane = floor(turn * 26.0);
	float stroke = step(0.62, chance(vec2(lane, 1.0))) * smoothstep(0.30, 0.42, 0.5 - abs(fract(turn * 26.0) - 0.5));
	float reach = rim * (0.35 + 0.6 * chance(vec2(lane, 2.0)));
	stroke *= step(abs(far - reach), 0.13 * grown);
	color = mix(color, light.rgb, stroke);
	// At first it is all light.
	color = mix(light.rgb, color, smoothstep(0.02, 0.14, age));
	COLOR = vec4(color, inside * smoothstep(1.0, 0.82, age) * COLOR.a);
}
