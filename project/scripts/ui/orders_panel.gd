class_name OrdersPanel
extends SidePanel
## The Order Board: three cards with who asks, what for, and what it pays.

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
}
const ENOUGH := Color("3f7d3a")
const FACE_SHARE := 0.62

var _cards := VBoxContainer.new()
var _needs: Array[Dictionary] = []
var _sends: Array[Button] = []


func _init(for_spot: Academy.Spot) -> void:
	super(for_spot, "Order Board")
	_cards.add_theme_constant_override("separation", 10)
	_page.add_child(_cards)
	fill()


func fill() -> void:
	for card in _cards.get_children():
		_cards.remove_child(card)
		card.queue_free()
	_needs.clear()
	_sends.clear()
	for slot in GameState.academy.orders.size():
		_add_card(slot)
	_process(0)


func _process(_delta: float) -> void:
	var academy := GameState.academy
	for slot in mini(_needs.size(), academy.orders.size()):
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
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)

	var who := VBoxContainer.new()
	who.custom_minimum_size.x = 136
	who.alignment = BoxContainer.ALIGNMENT_CENTER
	who.add_theme_constant_override("separation", 0)
	row.add_child(who)
	var face := PaperPopup.picture(FACES[order.from][1], Person.FRAMES, 2.3)
	var part: AtlasTexture = face.texture
	# From the hat or ears down to the shoulders.
	face.custom_minimum_size.y *= FACE_SHARE
	part.region.size.y *= FACE_SHARE
	who.add_child(face)
	who.add_child(PaperPopup.line(FACES[order.from][0], 25))

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(middle)
	var wanted := _line_in(middle)
	var needs := {}
	for item in order.needs:
		needs[item] = SidePanel.add_need(wanted, Catalog.item(item), 28, 2.5)
	_needs.append(needs)
	var pays := _line_in(middle)
	for part_paid: Array in [[BRICK, order.bricks], [STAR, order.stars]]:
		pays.add_child(PaperPopup.picture(part_paid[0], 1, 2))
		pays.add_child(PaperPopup.line("+%d" % part_paid[1], 26))

	var buttons := VBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(buttons)
	var send := PaperPopup.button("Send", func() -> void: send_pressed.emit(slot), Vector2(120, 88))
	_sends.append(send)
	buttons.add_child(send)
	var swap := PaperPopup.button("", func() -> void: swap_pressed.emit(slot), Vector2(120, 72))
	var arrows := PaperPopup.picture(SWAP, 1, 2)
	arrows.position = Vector2(36, 12)
	swap.add_child(arrows)
	buttons.add_child(swap)


static func _line_in(column: VBoxContainer) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	column.add_child(row)
	return row
