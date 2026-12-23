class_name Sounds
extends Node
## Plays the grove's sound effects.

## Steps of a pentatonic scale, so sparkles landing together always sound sweet.
const SPARKLE_NOTES: Array[float] = [1.0, 1.125, 1.25, 1.5, 1.6875]
## Sparkles come thick and fast, so some stay quiet.
const SPARKLE_GAP_MSEC := 140

var _last_sparkle := 0

@onready var _place: AudioStreamPlayer = $Place
@onready var _sparkle: AudioStreamPlayer = $Sparkle
@onready var _cleanse: AudioStreamPlayer = $Cleanse
@onready var _welcome: AudioStreamPlayer = $Welcome
@onready var _scoop: AudioStreamPlayer = $Scoop
@onready var _dim: AudioStreamPlayer = $Dim


func place() -> void:
	_place.play()


func sparkle() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_sparkle < SPARKLE_GAP_MSEC:
		return
	_last_sparkle = now
	_sparkle.pitch_scale = SPARKLE_NOTES.pick_random()
	_sparkle.play()


func cleanse() -> void:
	_cleanse.play()


func welcome() -> void:
	_welcome.play()


func scoop() -> void:
	_scoop.play()


func dim() -> void:
	_dim.play()
