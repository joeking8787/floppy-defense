class_name ShopPopup
extends PaperPopup
## Sydney's Familiar House: 4 portal-eggs with their price and how many are left.

signal bought(data: FamiliarData)

const SYDNEY := preload("res://assets/sprites/sydney.png")
const STARDUST := preload("res://assets/sprites/stardust.png")

var _eggs: Dictionary[FamiliarData, Button] = {}
var _left: Dictionary[FamiliarData, Label] = {}
var _countdown: Label


func _init() -> void:
	super("Sydney's Familiar House", 940)
	var top := add_row(24)
	top.add_child(picture(SYDNEY, 4))
	_countdown = Label.new()
	_countdown.size_flags_vertical = SIZE_SHRINK_CENTER
	_countdown.custom_minimum_size.x = 420
	top.add_child(_countdown)
	var shelf := add_row()
	var kinds := Catalog.familiar_ids().map(Catalog.familiar)
	kinds.sort_custom(func(a: FamiliarData, b: FamiliarData) -> bool: return a.cost < b.cost)
	for data: FamiliarData in kinds:
		shelf.add_child(_egg(data))
	add_row().add_child(button("Back to the grove", close, Vector2(360, 76)))
	_refresh()


func _process(_delta: float) -> void:
	_refresh()


func _egg(data: FamiliarData) -> Button:
	var egg := button("", _buy.bind(data), Vector2(212, 286))
	var inside := VBoxContainer.new()
	inside.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	inside.alignment = BoxContainer.ALIGNMENT_CENTER
	inside.add_theme_constant_override("separation", 0)
	inside.mouse_filter = MOUSE_FILTER_IGNORE
	egg.add_child(inside)
	inside.add_child(picture(data.egg_texture(), 4, 4))
	inside.add_child(_line(data.display_name.trim_prefix("Princess Joy's "), 34))
	var price := HBoxContainer.new()
	price.alignment = BoxContainer.ALIGNMENT_CENTER
	price.mouse_filter = MOUSE_FILTER_IGNORE
	price.add_child(picture(STARDUST, 1))
	price.add_child(_line(Hud.amount(data.cost), 38))
	inside.add_child(price)
	_left[data] = _line("", 28)
	inside.add_child(_left[data])
	_eggs[data] = egg
	return egg


func _line(text: String, font_size: int) -> Label:
	var line := Label.new()
	line.text = text
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_font_size_override("font_size", font_size)
	return line


func _refresh() -> void:
	_countdown.text = "You have %s %s\nNew eggs in %s" % [
		Hud.amount(GameState.nook.stardust), GameState.name_of("stardust"), Hud.clock(GameState.shop.restock_left)
	]
	for data in _eggs:
		var stock: int = GameState.shop.stock.get(data.id, 0)
		_left[data].text = "%d left" % stock if stock else "Back soon"
		_eggs[data].disabled = not GameState.shop.can_buy(data, GameState.nook)
		_eggs[data].modulate.a = 0.65 if _eggs[data].disabled else 1.0


func _buy(data: FamiliarData) -> void:
	if GameState.shop.buy(data, GameState.nook):
		bought.emit(data)
		close()
