class_name PickPopup
extends PaperPopup
## Shows some of her Lumari as big cards to tap one.

signal picked(lumari: Lumari)

const PER_PAGE := 8

var _all: Array[Lumari] = []
var _start := 0
var _grid := GridContainer.new()


func _init(title: String, details: String, all: Array[Lumari]) -> void:
	super(title, 960)
	_all = all.duplicate()
	_all.sort_custom(func(a: Lumari, b: Lumari) -> bool: return a.strength() > b.strength())
	if details:
		add_text(details)
	_grid.columns = 4
	_grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	_page.add_child(_grid)
	var bottom := add_row()
	if _all.size() > PER_PAGE:
		bottom.add_child(button("More", _turn, Vector2(270, 80)))
	bottom.add_child(button("Never mind", close, Vector2(270, 80)))
	_fill()


func _turn() -> void:
	_start = _start + PER_PAGE if _start + PER_PAGE < _all.size() else 0
	_fill()


func _fill() -> void:
	for card in _grid.get_children():
		_grid.remove_child(card)
		card.queue_free()
	for one: Lumari in _all.slice(_start, _start + PER_PAGE):
		var card := card_button(_pick.bind(one), Vector2(220, 232))
		var inside := card.get_child(0)
		inside.add_child(LumariPopup.portrait(one))
		inside.add_child(line(GameState.lumari_name(one), 30))
		inside.add_child(line("Level %d  Power %s" % [one.level, Hud.amount(snappedf(one.strength(), 0.1))], 26))
		_grid.add_child(card)


func _pick(one: Lumari) -> void:
	close()
	picked.emit(one)
