shader_type canvas_item;
// Paints orange and grey-brown fur in another colour, and leaves the blue uniform and white shirt alone.

uniform vec3 fur : source_color = vec3(1.0);

void fragment() {
	vec4 seen = texture(TEXTURE, UV);
	float warm = smoothstep(0.06, 0.2, seen.r - seen.b);
	float light = max(seen.r, max(seen.g, seen.b));
	COLOR.rgb = mix(seen.rgb, fur * light * 1.08, warm * 0.85);
	COLOR.a = seen.a;
}
