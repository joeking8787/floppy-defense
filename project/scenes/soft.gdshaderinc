// A softer look for scenery, so whoever stands in front of it is seen first.
// The colours are kept in step with soft() in tools/make_painted_art.py, which does the same for a whole painted map.

const float COLOR_LEFT = 0.8;
const vec3 PALE = vec3(0.933, 0.925, 0.839);
const float PALER = 0.13;

vec3 paler(vec3 color) {
	float light = dot(color, vec3(0.299, 0.587, 0.114));
	return mix(mix(vec3(light), color, COLOR_LEFT), PALE, PALER);
}
