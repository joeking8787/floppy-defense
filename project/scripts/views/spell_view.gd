class_name SpellView
extends Node2D
## The magic of a hero's spell, drawn apart from the hero. It plays once and tidies itself away.

const COLUMNS := 3
const ROWS := 3

var _times: PackedFloat32Array
## Below zero until the magic starts.
var _seconds := 0.0
var _picture: Sprite2D


## `flipped` when the dinosaurs are to the left.
static func make(hero: HeroData, sheet: Texture2D, flipped: bool) -> SpellView:
	var view := SpellView.new()
	view._times = hero.magic_times
	view._seconds = -hero.magic_starts_sec
	view._picture = Art.painting(sheet, hero.magic_height, COLUMNS, ROWS)
	view._picture.position.y = -hero.magic_lift
	view._picture.flip_h = flipped
	view._picture.hide()
	view.add_child(view._picture)
	return view


## Which frame shows this long after the first, or -1 when they are over.
static func frame_at(times: PackedFloat32Array, seconds: float) -> int:
	for i in times.size():
		seconds -= times[i]
		if seconds < 0:
			return i
	return -1


func _process(delta: float) -> void:
	_seconds += delta
	if _seconds < 0:
		return
	var frame := frame_at(_times, _seconds)
	if frame < 0:
		queue_free()
		return
	_picture.show()
	_picture.frame = frame
