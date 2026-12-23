class_name NestView
extends Node2D
## One nest in the Cozy Nook. The strongest resting Lumari show; the last nest also counts the rest.

const NEST := preload("res://assets/sprites/nest.png")
const FRONT := preload("res://assets/sprites/nest-front.png")

var index := 0
var is_last := false
var lumari: Lumari

var _view: LumariView
var _rate := Art.label(40)


static func make(for_index: int, last: bool) -> NestView:
	var view := NestView.new()
	view.index = for_index
	view.is_last = last
	return view


func _ready() -> void:
	add_child(Art.sprite(NEST))
	add_child(Art.sprite(FRONT))
	_rate.position.y = 22
	add_child(_rate)


## `all` are the resting ones, strongest first.
func show_from(all: Array[Lumari]) -> void:
	var here: Lumari = all[index] if index < all.size() else null
	if here != lumari:
		lumari = here
		if _view:
			_view.queue_free()
			_view = null
		if here:
			_view = LumariView.make(here)
			_view.position.y = 4
			add_child(_view)
			move_child(_view, 1)
	_rate.visible = here != null
	if here:
		_rate.text = "+%s/s" % Hud.amount(here.resting_rate())
	if is_last and all.size() > index + 1:
		_rate.text = "and %d more" % (all.size() - index - 1)
