class_name PuffBar
extends LittleBar
## How much puff someone who holds dinosaurs has left. Only there when some is gone.

var grip: Grip


func _process(_delta: float) -> void:
	visible = grip != null and grip.dizzy_left <= 0 and grip.puff < grip.most_puff
	if visible:
		share = grip.puff / grip.most_puff
		color = Color("8fe07a") if share > 0.35 else Color("ffb84a")
