shader_type canvas_item;
render_mode blend_mul;
// Weather over the grove: soft bands of colour drifting by, with checkerboard edges like all soft light here.

uniform vec3 tints[6] : source_color;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
// Bands a second. 0 stands still.
uniform float pace = 0.25;
// How much of the screen one art pixel takes.
uniform float pixel = 3.0;

varying vec2 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	vec2 cell = floor(spot / pixel);
	float at = (cell.x + cell.y * 0.6) / 46.0 + TIME * pace;
	float edge = fract(at);
	bool odd = mod(cell.x + cell.y, 2.0) > 0.5;
	float band = floor(at) + (edge > 0.7 && odd ? 1.0 : 0.0);
	COLOR = vec4(mix(vec3(1.0), tints[int(mod(band, 6.0))], strength), 1.0);
}
