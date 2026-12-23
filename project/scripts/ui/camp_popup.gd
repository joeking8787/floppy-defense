class_name CampPopup
extends PaperPopup
## Sydney's camp between waves: new kinds of Lumari, more tower stones and Floppy's skills.

## Something was bought, so it can be celebrated. The camp stays open.
signal bought(what: String)

const SYDNEY := preload("res://assets/sprites/sydney.png")
const STARDUST := preload("res://assets/sprites/stardust.png")
const STONE := preload("res://assets/sprites/tower-stone.png")
const GREGORY := preload("res://assets/sprites/gregory.png")
const CARD := Vector2(248, 230)

var _words: Label
var _cards := GridContainer.new()


func _init() -> void:
	super("Sydney's camp", 1080)
	var top := add_row(20)
	top.add_child(picture(SYDNEY, 4, 2))
	_words = line("", 34)
	_words.custom_minimum_size.x = 620
	_words.size_flags_vertical = SIZE_SHRINK_CENTER
	top.add_child(_words)
	top.add_child(button("Done", close, Vector2(220, 84)))
	_cards.columns = 4
	_cards.size_flags_horizontal = SIZE_SHRINK_CENTER
	_cards.add_theme_constant_override("h_separation", 12)
	_cards.add_theme_constant_override("v_separation", 12)
	_page.add_child(_cards)
	_fill()


## One thing worth buying that she can pay for now, or empty.
static func idea() -> String:
	var nook := GameState.nook
	for skill in Catalog.skills():
		if skill.id not in nook.skills and nook.stardust >= skill.cost:
			return "You can learn %s!" % skill.display_name
	for kind in Catalog.familiars():
		if kind.id not in nook.kinds and nook.stardust >= kind.unlock_cost:
			return "%s would love to come!" % GameState.short_name(kind)
	if nook.stone_price() and nook.stardust >= nook.stone_price() and nook.resting():
		return "You can open another tower stone!"
	for one in nook.guards():
		if nook.level_price(one) and nook.stardust >= nook.level_price(one):
			return "Tap %s to level up!" % GameState.lumari_name(one)
	return ""


func _fill() -> void:
	var nook := GameState.nook
	var said := idea()
	_words.text = "You have %s %s.\n%s" % [
		Hud.amount(nook.stardust), GameState.name_of("stardust"), said if said else "Come back when you have more!"
	]
	for card in _cards.get_children():
		_cards.remove_child(card)
		card.queue_free()
	for kind in Catalog.familiars():
		if kind.unlock_cost:
			var action := func() -> bool: return nook.open_kind(kind)
			_add(picture(kind.sprite_texture, 4), GameState.short_name(kind), kind.about, kind.unlock_cost, kind.id in nook.kinds, action)
	var price := nook.stone_price()
	_add(picture(STONE, 2), "Tower stone", "Room for one more guard", price, price == 0, nook.open_stone)
	for skill in Catalog.skills():
		var action := func() -> bool: return nook.learn(skill)
		_add(picture(skill.icon, skill.icon_frames), skill.display_name, skill.about, skill.cost, skill.id in nook.skills, action)
	_add(picture(GREGORY, 1, 2), "Gregory", "Coming another day", 0, false, Callable())


func _add(shown: Control, title: String, about: String, price: int, owned: bool, action: Callable) -> void:
	var card := card_button(_buy.bind(title, action), CARD)
	var inside := card.get_child(0)
	inside.add_child(shown)
	inside.add_child(line(title, 32))
	inside.add_child(line(about, 24))
	if owned:
		inside.add_child(line("Yours!", 32))
	elif price:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.mouse_filter = MOUSE_FILTER_IGNORE
		row.add_child(picture(STARDUST, 1, 2))
		row.add_child(line(Hud.amount(price), 36))
		inside.add_child(row)
	card.disabled = owned or price == 0 or GameState.nook.stardust < price
	card.modulate.a = 1.0 if owned or not card.disabled else 0.6
	_cards.add_child(card)


func _buy(title: String, action: Callable) -> void:
	if action.call():
		_fill()
		bought.emit(title)
