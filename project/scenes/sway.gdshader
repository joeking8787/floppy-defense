shader_type canvas_item;
// Leans the plants of the details picture in a soft wind. Their roots stay where they are, and everything else stays still.
// What leans, how far and when is hidden in the colour each piece is drawn with: see DetailsView.leaning().

// 0 stands still, for the Calm setting.
uniform float breeze = 1.0;

// The rows of the details picture.
const float ROWS = 5.0;
// Seconds there and back. TIME starts again after an hour, and every pace fits into that a whole number of times.
const float WAVE_SEC = 4.0;
const float HOUR = 3600.0;

void vertex() {
	// Nothing painted is redder than 1, so this is a plant.
	if (COLOR.r > 1.5) {
		float reach = COLOR.r - 2.0;
		float late = COLOR.g;
		// 1 at the tip and 0 at the root.
		float up = COLOR.b + 1.0 - UV.y * ROWS;
		float own_sec = HOUR / floor(mix(720.0, 1200.0, fract(late * 5.7)));
		float lean = 0.75 * sin(TIME / WAVE_SEC * TAU - late) + 0.25 * sin(TIME / own_sec * TAU - late * 3.0);
		VERTEX.x += lean * reach * up * breeze;
		COLOR.rgb = vec3(1.0);
	}
}
