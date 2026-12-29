class_name DecorTray
extends Control
## The tray below Floppy's room while she decorates: three tabs, cards that scroll sideways, Undo and Done.
## The cards take no taps themselves: DecorateMode follows the finger, because the same card can be tapped, pulled up or
## swiped along. Their pictures are only held while their tab is open.

signal undo_pressed
signal done_pressed

enum Tab { STANDS, HANGS_AND_LIES, PAPERS }

const AREA := Rect2(0, 694, 1180, 126)
const TABS: Array[String] = ["Stand", "Hang\n& lie", "Walls\n& floor"]
const TAB := Vector2(86, 102)
const STRIP := Rect2(286, 10, 636, 108)
const CARD := Vector2(122, 106)
const GAP := 7.0
const BUTTON := Vector2(118, 102)
const PICTURE := Vector2(100, 48)
## A card she can't pay for has less room for its picture, because it says so.
const SMALL_PICTURE := Vector2(54, 38)
const NAME_SIZE := 17
const LEAST_NAME_SIZE := 13
const TOO_FEW := "A few more Bricks first"
const PAPER := Color("f3e6cb")
const RIM := Color("8a5a35")
const CARD_PAPER := Color("fffaee")
const CARD_RIM := Color("a98455")
const CHOSEN := Color("f2c25a")
const BUTTON_CORNER := 26.0
## Something is held over it, so letting go puts that away.
const OPEN := Color("dff0cf")
## How fast a swipe runs out, each second.
const SLOWS := 5.0

var tab := Tab.STANDS

var _cottage: Cottage
var _tabs: Array[Button] = []
var _sizes: Dictionary[Button, Vector2] = {}
var _undo: Button
var _strip := Control.new()
var _row := Control.new()
var _cards: Array[Card] = []
var _speed := 0.0
var _is_swiped := false
var _held := TextureRect.new()
var _is_open := false


class Card:
	extends Panel

	## One of these two.
	var kind: FurnitureData
	var paper: PaperData
	var _picture: TextureRect
	var _side_price: HBoxContainer
	var _price: HBoxContainer
	var _state: Label
	var _words: Label

	func _init(piece: FurnitureData, sheet: PaperData) -> void:
		kind = piece
		paper = sheet
		size = CARD
		mouse_filter = MOUSE_FILTER_IGNORE
		var box := StyleBoxFlat.new()
		box.bg_color = CARD_PAPER
		box.border_color = CARD_RIM
		box.set_border_width_all(3)
		box.set_corner_radius_all(10)
		add_theme_stylebox_override("panel", box)
		var inside := VBoxContainer.new()
		inside.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		inside.alignment = BoxContainer.ALIGNMENT_CENTER
		inside.add_theme_constant_override("separation", 0)
		inside.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(inside)
		var top := HBoxContainer.new()
		top.alignment = BoxContainer.ALIGNMENT_CENTER
		top.mouse_filter = MOUSE_FILTER_IGNORE
		inside.add_child(top)
		_picture = PaperPopup.fitted(load(kind.picture if kind else paper.swatch), 1, 0, PICTURE)
		top.add_child(_picture)
		_side_price = _add_price(top)
		var title := kind.display_name if kind else paper.display_name
		inside.add_child(PaperPopup.line(title, _name_size(title)))
		_price = _add_price(inside)
		_state = PaperPopup.line("", 19)
		_state.add_theme_color_override("font_color", OrdersPanel.ENOUGH)
		inside.add_child(_state)
		_words = PaperPopup.line(TOO_FEW.replace("more ", "more\n"), 15)
		_words.add_theme_constant_override("line_spacing", -5)
		inside.add_child(_words)

	func _add_price(to: Container) -> HBoxContainer:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 3)
		row.mouse_filter = MOUSE_FILTER_IGNORE
		row.add_child(PaperPopup.fitted(OrdersPanel.BRICK, 1, 0, Vector2(24, 20)))
		row.add_child(PaperPopup.line(str(kind.cost if kind else paper.cost), 21))
		to.add_child(row)
		return row

	static func _name_size(title: String) -> int:
		var font := ThemeDB.get_project_theme().default_font
		for font_size in range(NAME_SIZE, LEAST_NAME_SIZE, -1):
			if font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= CARD.x - 10:
				return font_size
		return LEAST_NAME_SIZE

	func show_state(cottage: Cottage) -> void:
		var words := ""
		var is_poor := false
		if kind:
			var many: int = cottage.tray.get(kind.id, 0)
			if many:
				words = "Yours" if many == 1 else "Yours x%d" % many
			elif not cottage.is_for_sale(kind):
				words = "In your room"
			is_poor = words.is_empty() and not cottage.can_take(kind)
		else:
			words = "Here" if cottage.is_on_show(paper) else "Yours" if paper.id in cottage.papers else ""
			is_poor = not cottage.can_show(paper)
		_state.text = words
		_state.visible = not words.is_empty()
		_price.visible = words.is_empty() and not is_poor
		_side_price.visible = is_poor
		_words.visible = is_poor
		_picture.custom_minimum_size = SMALL_PICTURE if is_poor else PICTURE
		modulate.a = 0.6 if is_poor or words == "In your room" else 1.0


func _init(cottage: Cottage) -> void:
	_cottage = cottage
	position = AREA.position
	size = AREA.size
	mouse_filter = MOUSE_FILTER_IGNORE
	for one in TABS.size():
		var made := _button(TABS[one], open_tab.bind(one), TAB, 20)
		made.position = Vector2(8 + one * (TAB.x + 5), 13)
		_tabs.append(made)
	_strip.position = STRIP.position
	_strip.size = STRIP.size
	_strip.clip_contents = true
	_strip.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_strip)
	_row.mouse_filter = MOUSE_FILTER_IGNORE
	_strip.add_child(_row)
	_undo = _button("Undo", undo_pressed.emit, BUTTON, 27)
	_undo.position = Vector2(930, 13)
	_button("Done", done_pressed.emit, BUTTON, 27).position = Vector2(1055, 13)
	_held.mouse_filter = MOUSE_FILTER_IGNORE
	_held.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_held.hide()
	add_child(_held)
	open_tab(Tab.STANDS)


func _ready() -> void:
	get_viewport().size_changed.connect(queue_redraw)
	# Only now do they know their own margins, which are smaller than those of other buttons.
	for button in _sizes:
		button.update_minimum_size()
		button.size = _sizes[button]


func _process(delta: float) -> void:
	if not _is_swiped and absf(_speed) > 1:
		scroll(_speed * delta)
		_speed *= exp(-SLOWS * delta)


func open_tab(which: Tab) -> void:
	tab = which
	_speed = 0
	_row.position.x = 0
	for card in _cards:
		card.free()
	_cards.clear()
	if tab == Tab.PAPERS:
		for paper in Catalog.papers():
			_cards.append(Card.new(null, paper))
	else:
		for kind in Catalog.all_furniture():
			if (kind.place == FurnitureData.Place.STANDS) == (tab == Tab.STANDS):
				_cards.append(Card.new(kind, null))
	for i in _cards.size():
		_cards[i].position = Vector2(i * (CARD.x + GAP), 1)
		_row.add_child(_cards[i])
	for one in _tabs.size():
		_tabs[one].self_modulate = CHOSEN if one == tab else Color.WHITE
	refresh()


## Call it after anything changed.
func refresh() -> void:
	for card in _cards:
		card.show_state(_cottage)
	_undo.disabled = not _cottage.can_undo()


# Points are on the screen


## The tray goes on to the edges of the screen, whatever its shape.
func is_over(point: Vector2) -> bool:
	return point.y >= get_global_rect().position.y


func is_on_strip(point: Vector2) -> bool:
	return _strip.get_global_rect().has_point(point)


func card_at(point: Vector2) -> Card:
	if is_on_strip(point):
		for card in _cards:
			if card.get_global_rect().has_point(point):
				return card
	return null


## A finger on the strip stops it.
func hold_still() -> void:
	_is_swiped = true
	_speed = 0


func swipe(by: float, delta: float) -> void:
	scroll(by)
	_speed = lerpf(_speed, by / maxf(delta, 0.001), 0.5)


func let_run() -> void:
	_is_swiped = false


func scroll(by: float) -> void:
	var whole := _cards.size() * (CARD.x + GAP) - GAP
	_row.position.x = clampf(_row.position.x + by, minf(0, STRIP.size.x - whole), 0)


## Shows what the finger holds over the tray, where the room can't. Null when it holds nothing here.
func carry(picture: Texture2D, at := Vector2.ZERO) -> void:
	_held.visible = picture != null
	if _is_open != _held.visible:
		_is_open = _held.visible
		queue_redraw()
	if not picture:
		return
	_held.texture = picture
	# As large as in the room.
	_held.size = Art.size(picture) * HomeWorld.SCALE
	_held.global_position = at - _held.size / 2


func _draw() -> void:
	var seen := get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
	var sheet := Rect2(seen.position.x, 0, seen.size.x, maxf(size.y, seen.end.y))
	draw_rect(sheet, OPEN if _is_open else PAPER)
	draw_rect(Rect2(sheet.position, Vector2(sheet.size.x, 4)), RIM)


func _button(text: String, action: Callable, least: Vector2, font_size: int) -> Button:
	var made := PaperPopup.button(text, action, least)
	made.add_theme_font_size_override("font_size", font_size)
	made.add_theme_constant_override("line_spacing", -4)
	var theme_of := ThemeDB.get_project_theme()
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var box: PaintedBox = theme_of.get_stylebox(state, &"Button").duplicate()
		box.shown_corner = BUTTON_CORNER
		box.content_margin_left = 6
		box.content_margin_right = 6
		made.add_theme_stylebox_override(state, box)
	add_child(made)
	_sizes[made] = least
	return made
