class_name PlotPanel
extends SidePanel
## What can stand on a garden plot. Each is paid for once and can move to another plot later.

signal picked(what: DecorationData)
signal cleared

const COLUMNS := 3
const CARD := Vector2(172, 218)
const PICTURE := Vector2(120, 108)

var _cards: Dictionary[DecorationData, Button] = {}
var _prices: Dictionary[DecorationData, Label] = {}
var _clear: Button


func _init(for_spot: Academy.Spot) -> void:
	super(for_spot, for_spot.data.display_name)
	add_words("What would look nice here?", 34)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_page.add_child(grid)
	for what in Catalog.decorations():
		var card := PaperPopup.card_button(func() -> void: picked.emit(what), CARD)
		var inside := card.get_child(0)
		var shown := PaperPopup.picture(what.picture, 1)
		shown.custom_minimum_size = PICTURE
		shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		inside.add_child(shown)
		inside.add_child(PaperPopup.line(what.display_name, 26))
		var price := HBoxContainer.new()
		price.alignment = BoxContainer.ALIGNMENT_CENTER
		price.mouse_filter = MOUSE_FILTER_IGNORE
		price.add_child(PaperPopup.picture(OrdersPanel.BRICK, 1, 2))
		_prices[what] = PaperPopup.line("", 28)
		price.add_child(_prices[what])
		inside.add_child(price)
		_cards[what] = card
		grid.add_child(card)
	_clear = add_button("Take it away", func() -> void: cleared.emit())
	_process(0)


func _process(_delta: float) -> void:
	var academy := GameState.academy
	for what in _cards:
		var is_here := spot.decoration == what.id
		var is_paid := is_here or academy.spare.has(what.id)
		_prices[what].text = "Here" if is_here else "Yours" if is_paid else str(what.cost)
		_prices[what].get_parent().get_child(0).visible = not is_paid
		_cards[what].disabled = not academy.can_decorate(spot, what)
		_cards[what].modulate.a = 0.6 if _cards[what].disabled and not is_here else 1.0
	_clear.disabled = spot.decoration.is_empty()
