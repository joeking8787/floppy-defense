extends Node2D
## The title. The first tap is also what lets a web page start making sound.

signal play_pressed
signal academy_pressed

@onready var _play: Button = $Play
@onready var _academy: Button = $Academy
@onready var _twinkle: Sprite2D = $Twinkle


func _ready() -> void:
	_play.pressed.connect(_start.bind(play_pressed))
	_academy.pressed.connect(_start.bind(academy_pressed))
	if not GameState.calm:
		var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		bob.tween_property(_twinkle, "position:y", -14.0, 1.4).as_relative()
		bob.tween_property(_twinkle, "position:y", 14.0, 1.4).as_relative()


func _start(chosen: Signal) -> void:
	_play.disabled = true
	_academy.disabled = true
	$Tap.play()
	chosen.emit()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
