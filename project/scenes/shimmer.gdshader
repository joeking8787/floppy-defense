shader_type canvas_item;
// Repaints a picture's dark outline with bright colours that run around it, and tints the rest a little.

uniform float frames = 4.0;
uniform vec3 rims[6] : source_color;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
// Steps a second. 0 stands still.
uniform float pace = 5.0;

bool is_empty(sampler2D picture, vec2 cell, vec2 size) {
	return cell.y < 0.0 || cell.y >= size.y || texture(picture, (cell + 0.5) / size).a < 0.5;
}

void fragment() {
	vec2 size = floor(1.0 / TEXTURE_PIXEL_SIZE + 0.5);
	vec2 cell = floor(UV * size);
	float wide = size.x / frames;
	float column = mod(cell.x, wide);
	if (COLOR.a > 0.5) {
		// The next frame starts right beside this one, so its pixels don't count as neighbours.
		bool rim = column < 0.5 || column > wide - 1.5
			|| is_empty(TEXTURE, cell + vec2(1.0, 0.0), size) || is_empty(TEXTURE, cell - vec2(1.0, 0.0), size)
			|| is_empty(TEXTURE, cell + vec2(0.0, 1.0), size) || is_empty(TEXTURE, cell - vec2(0.0, 1.0), size);
		float step_now = floor(TIME * pace);
		if (rim) {
			int band = int(mod(floor((column + cell.y) / 5.0) - step_now, 6.0));
			COLOR.rgb = rims[band];
			float speck = fract(sin(dot(vec2(column, cell.y), vec2(12.9898, 78.233))) * 43758.5453);
			// Two sets of glints take turns.
			if (speck < 0.16 && mod(floor(speck * 100.0) + floor(step_now / 2.0), 2.0) < 0.5) {
				COLOR.rgb = vec3(1.0);
			}
		} else {
			float light = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
			COLOR.rgb = mix(COLOR.rgb, tint.rgb * min(light * 1.15, 1.0), tint.a);
		}
	}
}
