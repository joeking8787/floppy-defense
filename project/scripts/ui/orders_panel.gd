class_name OrdersPanel
extends SidePanel
## The Order Board: three cards with who asks, what for, why, and what it pays.

signal send_pressed(slot: int)
signal swap_pressed(slot: int)

const BRICK := preload("res://assets/painted/ui/item-brick.webp")
const STAR := preload("res://assets/painted/ui/item-academy-star.webp")
const SWAP := preload("res://assets/painted/ui/icon-swap.webp")
## Everyone who asks or tells her something: their name and their picture, and its frames where a person has others.
const FACES: Dictionary[StringName, Array] = {
	&"olivia": ["Olivia", preload("res://assets/painted/small/olivia.webp")],
	&"sydney": ["Sydney", preload("res://assets/painted/small/sydney.webp")],
	&"mushy": ["Mushy", preload("res://assets/painted/small/mushy.webp")],
	&"gregory": ["Gregory", preload("res://assets/painted/small/gregory.webp")],
	&"fox": ["A student", preload("res://assets/painted/small/fox.webp")],
	&"mouse": ["A student", preload("res://assets/painted/small/mouse.webp")],
	&"floppy": ["Floppy", preload("res://assets/painted/ui/face-floppy.webp"), 1],
	&"cakey_big": ["Big Cakey", preload("res://assets/painted/small/cakey-big.webp"), 2],
	&"cakey_little": ["Little Cakey", preload("res://assets/painted/small/cakey-little.webp"), 2],
	&"badger_mum": ["Badger mum", preload("res://assets/painted/small/badger-mum.webp")],
	&"badger_dad": ["Badger dad", preload("res://assets/painted/small/badger-dad.webp")],
	&"hartwood": ["Professor Hartwood", preload("res://assets/painted/small/prof-bio-arcana.webp")],
	&"prof_kinetic": ["Commander India", preload("res://assets/painted/small/prof-kinetic.webp")],
	&"pip": ["Pip", preload("res://assets/painted/small/mouse.webp")],
	&"hollyhock": ["Hollyhock", preload("res://assets/painted/small/badger-mum.webp")],
	&"tansy": ["Tansy", preload("res://assets/painted/small/badger-child.webp")],
	&"badgers": ["The {family} family", preload("res://assets/painted/small/badger-mum.webp")],
}
const ENOUGH := Color("3f7d3a")
const FACE_SHARE := 0.62
const FACE_TALL := 100.0
const REASON_SIZE := 22
## A longer name than this gets smaller letters and room for two lines.
const LONG_NAME := 20

var _only := -1
var _cards := VBoxContainer.new()
## By the place of their order.
var _needs: Dictionary[int, Dictionary] = {}
var _sends: Dictionary[int, Button] = {}


## With `only` it is the order in that place alone, for a friend she is talking to. She can't swap a friend.
func _init(for_spot: Academy.Spot, only := -1) -> void:
	_only = only
	super(for_spot, "Order Board" if only < 0 else name_of(GameState.academy.orders[only].from))
	_cards.add_theme_constant_override("separation", 8)
	_page.add_child(_cards)
	fill()


func fill() -> void:
	for card in _cards.get_children():
		_cards.remove_child(card)
		card.queue_free()
	_needs.clear()
	_sends.clear()
	for slot in GameState.academy.orders.size():
		if _only < 0 or slot == _only:
			_add_card(slot)
	_process(0)


func _process(_delta: float) -> void:
	var academy := GameState.academy
	for slot in _needs:
		var order := academy.orders[slot]
		for item: StringName in _needs[slot]:
			var words: Label = _needs[slot][item]
			var has := mini(academy.count(item), order.needs[item])
			words.text = "%d/%d" % [has, order.needs[item]]
			words.add_theme_color_override("font_color", ENOUGH if has == order.needs[item] else PaperPopup.INK)
		_sends[slot].disabled = not academy.can_send(slot)
		_sends[slot].modulate.a = 1.0 if academy.can_send(slot) else 0.55


func _add_card(slot: int) -> void:
	var order := GameState.academy.orders[slot]
	var card := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color("fff8e8")
	box.border_color = Color("c9a878")
	box.set_border_width_all(4)
	box.set_content_margin_all(10)
	box.anti_aliasing = false
	card.add_theme_stylebox_override("panel", box)
	_cards.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	card.add_child(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	column.add_child(row)

	var face := PaperPopup.picture(FACES[order.from][1], Person.FRAMES, 2.3)
	var part: AtlasTexture = face.texture
	# From the hat or ears down to the shoulders.
	face.custom_minimum_size.y *= FACE_SHARE
	part.region.size.y *= FACE_SHARE
	# Long ears make the picture smaller, not the card taller.
	face.custom_minimum_size *= minf(1, FACE_TALL / face.custom_minimum_size.y)
	row.add_child(face)

	var beside := VBoxContainer.new()
	beside.size_flags_horizontal = SIZE_EXPAND_FILL
	beside.alignment = BoxContainer.ALIGNMENT_CENTER
	beside.add_theme_constant_override("separation", 0)
	row.add_child(beside)
	var called := name_of(order.from)
	var is_long := called.length() > LONG_NAME
	var name_line := PaperPopup.line(called, 20 if is_long else 24)
	if is_long:
		name_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	beside.add_child(name_line)
	var below := HBoxContainer.new()
	below.add_theme_constant_override("separation", 6)
	beside.add_child(below)

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation", 0)
	below.add_child(middle)
	var wanted := _line_in(middle)
	var needs := {}
	for item in order.needs:
		needs[item] = SidePanel.add_need(wanted, Catalog.item(item), 24, 2)
	_needs[slot] = needs
	var pays := _line_in(middle)
	for part_paid: Array in [[BRICK, order.bricks], [STAR, order.stars]]:
		pays.add_child(PaperPopup.picture(part_paid[0], 1, 1.7))
		pays.add_child(PaperPopup.line("+%d" % part_paid[1], 24))

	var send := PaperPopup.button("Send", func() -> void: send_pressed.emit(slot), Vector2(108, 72))
	send.add_theme_font_size_override("font_size", 28)
	send.size_flags_vertical = SIZE_SHRINK_CENTER
	_sends[slot] = send
	below.add_child(send)
	if _only < 0:
		below.add_child(_swap_button(slot))

	var reason := PaperPopup.line(order.reason(), REASON_SIZE)
	reason.autowrap_mode = TextServer.AUTOWRAP_WORD
	reason.custom_minimum_size.x = COLUMN - 2 * box.content_margin_left
	column.add_child(reason)


func _swap_button(slot: int) -> Button:
	var swap := PaperPopup.button("", func() -> void: swap_pressed.emit(slot), Vector2(72, 72))
	swap.size_flags_vertical = SIZE_SHRINK_CENTER
	var arrows := PaperPopup.picture(SWAP, 1, 2)
	arrows.set_anchors_and_offsets_preset(PRESET_CENTER, PRESET_MODE_MINSIZE)
	swap.add_child(arrows)
	return swap


## A family goes by the name she gave them.
static func name_of(friend: StringName) -> String:
	var called: String = FACES[friend][0]
	for map in Catalog.expeditions():
		if map.family == friend:
			called = called.replace("{family}", GameState.family_name(map))
	return called


static func _line_in(column: VBoxContainer) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	column.add_child(row)
	return row
