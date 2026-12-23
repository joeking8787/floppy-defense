extends Node2D
## The title. The Play tap is also what lets a web page start making sound.

signal play_pressed

@onready var _play: Button = $Play
@onready var _twinkle: Sprite2D = $Twinkle


func _ready() -> void:
	_play.pressed.connect(_start)
	if not GameState.calm:
		var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		bob.tween_property(_twinkle, "position:y", -14.0, 1.4).as_relative()
		bob.tween_property(_twinkle, "position:y", 14.0, 1.4).as_relative()


func _start() -> void:
	_play.disabled = true
	$Tap.play()
	play_pressed.emit()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
