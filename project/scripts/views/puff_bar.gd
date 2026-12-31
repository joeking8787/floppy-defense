class_name PuffBar
extends LittleBar
## How much puff someone who holds dinosaurs has left. Only there when some is gone, unless it always shows.

var grip: Grip
var always_shows := false


func _process(_delta: float) -> void:
	visible = grip != null and (always_shows or (grip.dizzy_left <= 0 and grip.puff < grip.most_puff))
	if visible:
		share = grip.share()
		color = Color("8fe07a") if share > 0.35 else Color("ffb84a")
