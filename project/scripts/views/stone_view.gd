class_name StoneView
extends Node2D
## One tower stone and whoever guards it. Locked until Sydney opens it.

const STONE := preload("res://assets/sprites/tower-stone.png")
const SPOT := preload("res://assets/sprites/spot-open.png")

var index := 0
## True while she can tap it to put a Lumari there.
var glowing := false

var _stone := Art.sprite(STONE, 2)
var _spot := Art.sprite(SPOT)
var _guard: Lumari
var _view: LumariView


static func make(for_index: int) -> StoneView:
	var view := StoneView.new()
	view.index = for_index
	return view


func _ready() -> void:
	add_child(_spot)
	add_child(_stone)


func _process(_delta: float) -> void:
	var nook := GameState.nook
	_stone.frame = 0 if index < nook.open_stones else 1
	_spot.visible = glowing
	_spot.modulate.a = 1.0 if GameState.calm else 0.65 + 0.35 * sin(Time.get_ticks_msec() / 180.0)
	var guard := nook.guard_of(index)
	if guard != _guard:
		_guard = guard
		if _view:
			_view.queue_free()
			_view = null
		if guard:
			_view = LumariView.make(guard)
			_view.position.y = -24
			add_child(_view)


func guard_view() -> LumariView:
	return _view
