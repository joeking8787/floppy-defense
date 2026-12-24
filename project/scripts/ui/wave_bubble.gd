class_name WaveBubble
extends Node2D
## The bubble at the portal: who comes next, and a ring that shows what calling them early pays. A tap calls the wave.

signal pressed

const SIZE := Vector2(224, 116)
const MOST_KINDS := 3

var battle: Battle

var _button: Button
var _ring := Hud.TimerRing.new()
var _pays := PaperPopup.line("", 30)
var _title := PaperPopup.line("", 28)
var _row := HBoxContainer.new()
var _shown_wave := -1


func _ready() -> void:
	_button = PaperPopup.button("", func() -> void: pressed.emit(), SIZE)
	_button.position = -SIZE / 2
	add_child(_button)
	_title.position = Vector2(0, 8)
	_title.size = Vector2(SIZE.x, 30)
	_button.add_child(_title)
	_row.position = Vector2(8, 38)
	_row.size = Vector2(SIZE.x - 16, 70)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 3)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button.add_child(_row)
	# Hangs on the corner, so it never covers who is coming.
	_ring.position = Vector2(-SIZE.x / 2, -SIZE.y / 2 + 8)
	add_child(_ring)
	_pays.position = Vector2(-40, -20)
	_pays.size = Vector2(80, 40)
	_ring.add_child(_pays)


func _process(_delta: float) -> void:
	visible = battle != null and battle.can_call()
	if not visible:
		return
	if _shown_wave != battle.wave:
		_show_next()
	_ring.visible = battle.early_bonus() > 0
	_ring.share = battle.early_left / battle.balance.early_sec
	_pays.text = "+%d" % battle.early_bonus()
	var grown := 1.0 if GameState.calm else 1 + 0.03 * sin(Time.get_ticks_msec() / 220.0)
	scale = Vector2.ONE * grown


## So another battle draws it again.
func forget() -> void:
	_shown_wave = -1


func _show_next() -> void:
	_shown_wave = battle.wave
	_title.text = "Call wave %d" % (battle.wave + 1)
	for part in _row.get_children():
		_row.remove_child(part)
		part.queue_free()
	var next := battle.next_wave()
	var is_full := next.size() >= MOST_KINDS
	for kind: EnemyData in next.keys().slice(0, MOST_KINDS):
		var shown := PaperPopup.picture(kind.sprite_texture, EnemyData.POSES, 1)
		shown.custom_minimum_size = Vector2(32 if is_full else 44, 60)
		shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_row.add_child(shown)
		_row.add_child(PaperPopup.line("x%d" % next[kind], 22 if is_full else 28))


