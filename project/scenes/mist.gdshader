shader_type canvas_item;
render_mode unshaded;
// Mist that thickens the further it is past the edge of the open world, with slow uneven billows.

const vec3 PALE = vec3(0.90, 0.93, 0.89);
const float TILE = 64.0;

uniform vec2 edge;
// Which way the closed region lies: (1, 0) or (0, 1).
uniform vec2 into = vec2(1.0, 0.0);
uniform float flow = 1.0;

varying highp vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float t = TIME * 0.25 * flow;
	float along = dot(at, into.yx) / TILE;
	float past = dot(at - edge, into) / TILE;
	float billow = sin(along * 0.55 + t + 1.4 * sin(past * 0.6 - t)) * 0.7 + sin(along * 1.3 - t * 1.6 + past * 0.9) * 0.4;
	float thick = smoothstep(-1.5, 5.5, past + billow);
	COLOR = vec4(PALE, thick);
}
