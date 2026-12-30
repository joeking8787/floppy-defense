extends Node
## Plays one song at a time behind the game. Scenes say which, and it carries on when the next scene wants the same.

## The old song has made way, and the new one has started if there is one.
signal changed

const TRACKS: Dictionary[StringName, String] = {
	&"peaceful": "res://assets/audio/music/track-1-peaceful.mp3",
	&"foray": "res://assets/audio/music/track-2-foray.mp3",
	&"defense": "res://assets/audio/music/track-3-defense.mp3",
	&"rescue": "res://assets/audio/music/track-4-rescue.mp3",
}
## Quieter than the effects in Sounds.
const MUSIC_DB := -16.0
const FADE_OUT_SEC := 0.6
const FADE_IN_SEC := 1.0

var _paths := TRACKS
## What should play now, or empty for silence.
var _track := &""
## What the player holds, or empty.
var _loaded := &""
var _is_on := true
var _is_changing := false
var _missing: Array[StringName] = []
var _player := AudioStreamPlayer.new()
var _fade: Tween
## On the web every song goes through this one stream. See _load_song().
var _web_song: AudioStreamMP3


func _ready() -> void:
	add_child(_player)
	EventBus.page_hidden.connect(func() -> void: _player.stream_paused = true)
	EventBus.page_shown.connect(
		func() -> void:
			if _is_on:
				_player.stream_paused = false
	)


func play(track: StringName) -> void:
	if track == _track:
		return
	_track = track
	_is_on = GameState.music
	_change()


func stop() -> void:
	if _track:
		_track = &""
		_change()


## Off keeps the place in the song, so on again carries on from there.
func set_enabled(on: bool) -> void:
	if on == _is_on:
		return
	_is_on = on
	if _is_changing:
		return
	if on and _loaded != _track:
		_start()
	elif on:
		_player.stream_paused = false
		_fade_in()
	elif _loaded:
		_fade_out().tween_callback(func() -> void: _player.stream_paused = true)


## True while the old song fades. Loading the next one holds the game up for a moment, so main.gd stays dark until `changed`.
func is_changing() -> bool:
	return _is_changing


func _change() -> void:
	if _loaded and _loaded == _track:
		# Back before the old song was gone.
		_is_changing = false
		if _is_on:
			_fade_in()
		changed.emit()
	elif _loaded and _is_on:
		_is_changing = true
		_fade_out().tween_callback(_start)
	else:
		_start()


## Lets go of the old song before it loads the new one, so only one is in memory.
func _start() -> void:
	_player.stop()
	_player.stream = null
	_player.stream_paused = false
	_loaded = &""
	_is_changing = false
	if _track and _is_on:
		_player.stream = _load_song(_track)
	if _player.stream:
		_loaded = _track
		_player.volume_linear = 0
		_player.play()
		_fade_in()
	changed.emit()


## Null when its file isn't there.
func _load_song(track: StringName) -> AudioStream:
	var path: String = _paths.get(track, "")
	if not ResourceLoader.exists(path):
		if track not in _missing:
			_missing.append(track)
			push_warning("There is no music for %s." % track)
		return null
	var song: AudioStreamMP3 = load(path)
	song.loop = true
	if not OS.has_feature("web"):
		return song
	# The browser keeps every stream that has ever played, fully unpacked, until the page closes: some 60 MB for three
	# minutes, and Godot 4.8 has no way to give it back. Registering the same stream again does replace what it kept.
	if not _web_song:
		_web_song = AudioStreamMP3.new()
	_web_song.data = song.data
	_web_song.loop = true
	AudioServer.register_stream_as_sample(_web_song)
	return _web_song


func _fade_in() -> void:
	_new_fade().tween_property(_player, "volume_linear", db_to_linear(MUSIC_DB), FADE_IN_SEC)


func _fade_out() -> Tween:
	var fade := _new_fade()
	fade.tween_property(_player, "volume_linear", 0.0, FADE_OUT_SEC)
	return fade


func _new_fade() -> Tween:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	return _fade
