shader_type canvas_item;
// Scenery that keeps out of the way of whoever stands in front of it.

#include "res://scenes/soft.gdshaderinc"

// How much fine detail goes.
const float BLUR = 0.4;

void fragment() {
	COLOR.rgb = paler(mix(COLOR.rgb, texture(TEXTURE, UV, 1.5).rgb, BLUR));
}
