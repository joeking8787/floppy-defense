class_name BeastView
extends DinosaurView
## A dinosaur on an Expedition. It rests, chases, leans back before a bump, and sits down when a skill stops it.

const REST: Array[int] = [0]
const LEANING: Array[int] = [LEAN]
const SITTING: Array[int] = [DIZZY]
const STILL_SEC := 0.12

var beast: Expedition.Beast

var _last := Vector2.ZERO
var _still_sec := 1.0


static func of(for_beast: Expedition.Beast) -> BeastView:
	var view := BeastView.new()
	view.beast = for_beast
	view.dinosaur = Battle.Dinosaur.new()
	view.dinosaur.kind = for_beast.kind
	return view


func _ready() -> void:
	super()
	_picture.blinks = true
	_last = position


func _process(delta: float) -> void:
	_time += delta
	_bar.share = beast.share()
	_bar.visible = beast.share() < 1
	_bar.position.y = FEET - _size.y - 18
	_still_sec = 0.0 if position.distance_to(_last) > 0.5 else _still_sec + delta
	if absf(position.x - _last.x) > 0.5:
		_picture.flip_h = position.x > _last.x
	elif beast.target and beast.mood != Expedition.Mood.REST:
		_picture.flip_h = beast.target.walker.position.x > beast.walker.position.x
	_last = position
	var walks := _still_sec < STILL_SEC
	_picture.blinks = not walks and beast.mood in [Expedition.Mood.REST, Expedition.Mood.CHASE]
	match beast.mood:
		Expedition.Mood.WARN: _picture.loop = LEANING
		Expedition.Mood.DAZED: _picture.loop = SITTING
		_: _picture.loop = WALK if walks else REST
	var up := 0.0
	if walks and not GameState.calm:
		up = absf(sin(_time * PI / _picture.step_sec / 2)) * STEP_HEIGHT
	_picture.position.y = FEET - up
	_glow_left -= delta
	_picture.self_modulate = LIT if _glow_left > 0 else Color.WHITE


func bump() -> void:
	_picture.hold(BUMP, 0.45)


## How much of the world it covers, for a tap.
func area() -> Rect2:
	return Rect2(position + Vector2(-_size.x / 2, FEET - _size.y), _size).grow(18)
