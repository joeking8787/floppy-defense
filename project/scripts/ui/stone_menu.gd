class_name StoneMenu
extends Control
## The card beside a tower stone: who can hatch there, or what the Lumari on it can do next. The battle waits while it
## is open, and a tap anywhere else closes it.

signal closed
signal kind_picked(kind: FamiliarData)
signal grow_pressed
signal home_pressed

const STARDUST := preload("res://assets/painted/ui/item-star.webp")
## From the middle of the stone to the edge of the card, below it and above whoever stands on it.
const GAP := 40.0
const GAP_ABOVE := 100.0
const TOP := 106.0

var _tower: Tower
var _stone: Vector2
var _paper := PanelContainer.new()
var _page := VBoxContainer.new()
var _opened := Engine.get_process_frames()
var _was_pressed := false


## `stone` is its middle on the screen.
func _init(battle: Battle, stone: Vector2, tower: Tower, kinds: Array[FamiliarData]) -> void:
	_tower = tower
	_stone = stone
	position = PaperPopup.EVERYWHERE.position
	size = PaperPopup.EVERYWHERE.size
	z_index = 90
	add_child(_paper)
	_page.add_theme_constant_override("separation", 8)
	_paper.add_child(_page)
	if tower:
		_show_tower(battle)
	else:
		_show_kinds(battle, kinds)


func _ready() -> void:
	_paper.reset_size()
	var wanted := _stone + Vector2(-_paper.size.x / 2, GAP)
	if wanted.y + _paper.size.y > PaperPopup.DESIGN_SIZE.y - 8:
		wanted.y = _stone.y - GAP_ABOVE - _paper.size.y
	wanted.x = clampf(wanted.x, 8, PaperPopup.DESIGN_SIZE.x - _paper.size.x - 8)
	wanted.y = maxf(wanted.y, TOP)
	_paper.position = wanted - position


func _gui_input(event: InputEvent) -> void:
	var press := event as InputEventMouseButton
	if not press:
		return
	accept_event()
	if press.pressed:
		# The tap that opened the card can still arrive here.
		_was_pressed = Engine.get_process_frames() > _opened + 1
	elif _was_pressed:
		close()


func close() -> void:
	closed.emit()
	queue_free()


func _show_kinds(battle: Battle, kinds: Array[FamiliarData]) -> void:
	_page.add_child(PaperPopup.line("Who hatches here?", 36))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	_page.add_child(row)
	for kind in kinds:
		var card := PaperPopup.card_button(_pick.bind(kind), Vector2(196, 196))
		var inside := card.get_child(0)
		inside.add_child(PaperPopup.picture(kind.tier_textures[0], FamiliarData.POSES, 2.6))
		inside.add_child(PaperPopup.line(kind.display_name, 26))
		inside.add_child(_price(kind.tier_prices[0]))
		card.disabled = battle.stardust < kind.tier_prices[0]
		card.modulate.a = 0.6 if card.disabled else 1.0
		row.add_child(card)
	if kinds.size() == 1:
		_page.add_child(PaperPopup.line(kinds[0].about, 28))


func _show_tower(battle: Battle) -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	_page.add_child(top)
	var shown := PaperPopup.picture(_tower.kind.tier_textures[_tower.tier - 1], FamiliarData.POSES, 2.6)
	shown.material = Shimmer.material(_tower.shimmer)
	top.add_child(PaperPopup.framed(shown, _tower.color(), 6))
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.size_flags_vertical = SIZE_SHRINK_CENTER
	top.add_child(words)
	var extra := roundi(Catalog.balance.glow_power[_tower.glow] * 100)
	var glow := Lumari.RARITY_NAMES[_tower.glow] + (" glow, +%d%% power" % extra if extra else " glow")
	for text: Array in [[_tower.kind.display_name, 36], ["Tier %d of %d" % [_tower.tier, _tower.kind.tier_prices.size()], 28], [glow, 28]]:
		words.add_child(PaperPopup.line(text[0], text[1]))
	if _tower.shimmer:
		words.add_child(PaperPopup.line(_tower.shimmer.shimmer_name + "!", 28))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	_page.add_child(row)
	var price := _tower.grow_price()
	var grow := PaperPopup.card_button(func() -> void: _choose(grow_pressed), Vector2(196, 96))
	grow.get_child(0).add_child(PaperPopup.line("Grow" if price else "Fully grown!", 26))
	if price:
		grow.get_child(0).add_child(_price(price))
	grow.disabled = price == 0 or battle.stardust < price
	grow.modulate.a = 0.6 if grow.disabled and price else 1.0
	row.add_child(grow)
	var home := PaperPopup.card_button(func() -> void: _choose(home_pressed), Vector2(196, 96))
	home.get_child(0).add_child(PaperPopup.line("Send home", 26))
	home.get_child(0).add_child(_price(_tower.refund(), "+"))
	row.add_child(home)


func _price(amount: int, sign := "") -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(PaperPopup.picture(STARDUST, 1, 2))
	row.add_child(PaperPopup.line(sign + Hud.amount(amount), 34))
	return row


func _pick(kind: FamiliarData) -> void:
	close()
	kind_picked.emit(kind)


func _choose(what: Signal) -> void:
	close()
	what.emit()
