class_name Sounds
extends Node
## Plays the game's sound effects, one player for each file.

const FILES: Dictionary[StringName, AudioStream] = {
	&"place": preload("res://assets/audio/place.wav"),
	&"sparkle": preload("res://assets/audio/sparkle.wav"),
	&"cheer": preload("res://assets/audio/cleanse.wav"),
	&"welcome": preload("res://assets/audio/welcome.wav"),
	&"scoop": preload("res://assets/audio/scoop.wav"),
	&"dim": preload("res://assets/audio/dim.wav"),
	&"crumble": preload("res://assets/audio/crumble.wav"),
	&"egg": preload("res://assets/audio/egg.wav"),
	&"horn": preload("res://assets/audio/horn.wav"),
	&"roar": preload("res://assets/audio/roar.wav"),
	&"word": preload("res://assets/audio/word.wav"),
	&"weather": preload("res://assets/audio/weather.wav"),
	&"shimmer": preload("res://assets/audio/shimmer.wav"),
	&"sent": preload("res://assets/audio/sent.wav"),
	&"built": preload("res://assets/audio/built.wav"),
	&"throw": preload("res://assets/audio/throw.wav"),
	&"hit": preload("res://assets/audio/hit.wav"),
	&"boom": preload("res://assets/audio/boom.wav"),
	&"over": preload("res://assets/audio/over.wav"),
}
const VOLUME: Dictionary[StringName, float] = {&"throw": -11.0, &"hit": -9.0, &"boom": -6.0, &"sparkle": -12.0, &"scoop": -8.0, &"crumble": -5.0, &"cheer": -3.0, &"welcome": -5.0}
## The least time between two of the same, so a busy wave doesn't turn into noise.
const GAP_MSEC: Dictionary[StringName, int] = {&"throw": 90, &"hit": 70, &"sparkle": 140, &"scoop": 90, &"crumble": 80}
## Steps of a pentatonic scale, so sparkles landing together always sound sweet.
const SPARKLE_NOTES: Array[float] = [1.0, 1.125, 1.25, 1.5, 1.6875]

var _players: Dictionary[StringName, AudioStreamPlayer] = {}
var _last: Dictionary[StringName, int] = {}


func _ready() -> void:
	for sound in FILES:
		var player := AudioStreamPlayer.new()
		player.stream = FILES[sound]
		player.volume_db = VOLUME.get(sound, -4.0)
		player.max_polyphony = 3
		add_child(player)
		_players[sound] = player


func play(sound: StringName) -> void:
	var now := Time.get_ticks_msec()
	if now - _last.get(sound, -1000) < GAP_MSEC.get(sound, 0):
		return
	_last[sound] = now
	if sound == &"throw" or sound == &"hit":
		_players[sound].pitch_scale = randf_range(0.92, 1.1)
	if sound == &"sparkle":
		_players[sound].pitch_scale = SPARKLE_NOTES.pick_random()
	_players[sound].play()
