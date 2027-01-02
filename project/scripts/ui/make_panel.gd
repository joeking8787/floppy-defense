class_name MakePanel
extends SidePanel
## A place that makes things: what it takes, a big button, and the queue. With more than one recipe there is a tab for each.

signal make_pressed(recipe: RecipeData)
signal wish_pressed

const EMPTY := Color(0.25, 0.18, 0.16, 0.12)
const HEART := preload("res://assets/painted/ui/bubble-heart.webp")
const SLOT := Vector2(92, 92)
const SLOT_PICTURE := Vector2(64, 64)
const TAB := Vector2(150, 76)
const TAB_PICTURE := Vector2(60, 60)
const OTHER_TAB := Color(0.82, 0.78, 0.76)
const MAKE_BESIDE_WISH := 300.0
## How large the keeper is, and then when the tabs need the room.
const KEEPER := 3.0
const KEEPER_UNDER_TABS := 1.7

var _recipes: Array[RecipeData] = []
var _recipe: RecipeData
var _tabs: Array[Button] = []
## The labels of what the chosen recipe takes.
var _needs: Dictionary[StringName, Label] = {}
var _needs_row: HBoxContainer
var _picture: TextureRect
var _name: Label
var _buttons: HBoxContainer
var _make: Button
var _slots: Array[TextureRect] = []
var _bar := ColorRect.new()
var _left: Label


func _init(for_spot: Academy.Spot) -> void:
	super(for_spot, for_spot.data.display_name)
	_recipes = GameState.academy.recipes(for_spot)
	if _recipes.size() > 1:
		_add_tabs()
	var top := add_row(16)
	top.add_child(PaperPopup.picture(for_spot.data.keeper_texture, Person.FRAMES, KEEPER_UNDER_TABS if _tabs else KEEPER))
	_picture = PaperPopup.picture(_icon(_recipes[0]), 1, 5)
	top.add_child(_picture)
	_name = add_words("", 37)
	_needs_row = add_row()
	_buttons = add_row()
	_make = PaperPopup.button("Make one", func() -> void: make_pressed.emit(_recipe), Vector2(400, 92))
	_make.add_theme_font_size_override("font_size", 39)
	_buttons.add_child(_make)
	var queue := add_row(14)
	for i in Catalog.academy.queue_slots:
		var slot := Panel.new()
		slot.custom_minimum_size = SLOT
		var box := StyleBoxFlat.new()
		box.bg_color = EMPTY
		box.anti_aliasing = false
		slot.add_theme_stylebox_override("panel", box)
		var shown := TextureRect.new()
		shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		shown.mouse_filter = MOUSE_FILTER_IGNORE
		shown.position = (SLOT - SLOT_PICTURE) / 2
		shown.size = SLOT_PICTURE
		slot.add_child(shown)
		queue.add_child(slot)
		_slots.append(shown)
	var back := ColorRect.new()
	back.color = Color("dcc298")
	back.custom_minimum_size = Vector2(340, 20)
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	_page.add_child(back)
	_bar.color = Color("6fb35a")
	_bar.size = Vector2(0, 20)
	back.add_child(_bar)
	_left = add_words("", 28)
	choose(_recipes[0])


func choose(recipe: RecipeData) -> void:
	_recipe = recipe
	for i in _tabs.size():
		_tabs[i].modulate = Color.WHITE if _recipes[i] == recipe else OTHER_TAB
	(_picture.texture as AtlasTexture).atlas = _icon(recipe)
	_name.text = Catalog.item(recipe.makes).display_name
	for old in _needs_row.get_children():
		_needs_row.remove_child(old)
		old.queue_free()
	_needs.clear()
	for item in recipe.needs:
		_needs[item] = SidePanel.add_need(_needs_row, Catalog.item(item))
	_process(0)


## The keeper wishes for something. It gets a button beside the one to make things, never in place of it.
func offer_wish() -> void:
	_make.custom_minimum_size.x = MAKE_BESIDE_WISH
	var wish := PaperPopup.button("Wish", wish_pressed.emit, Vector2(200, 92))
	wish.icon = HEART
	wish.expand_icon = true
	_buttons.add_child(wish)


func _process(_delta: float) -> void:
	var academy := GameState.academy
	for item in _needs:
		_needs[item].text = "%d/%d" % [mini(academy.count(item), _recipe.needs[item]), _recipe.needs[item]]
	_make.disabled = not academy.can_make(spot, _recipe)
	for i in _slots.size():
		_slots[i].visible = i < spot.queue.size()
		if _slots[i].visible:
			_slots[i].texture = _icon(spot.queue[i])
		_slots[i].modulate.a = 1.0 if i == 0 else 0.6
	_bar.size.x = 340 * (1 - spot.left / spot.queue[0].seconds) if spot.queue else 0.0
	if spot.queue:
		_left.text = "Ready in %d" % ceili(spot.left)
	elif academy.has_all(_recipe.needs):
		_left.text = "%s is ready to start!" % spot.data.keeper_name
	else:
		for item in _recipe.needs:
			if academy.count(item) < _recipe.needs[item]:
				_left.text = "%s needs more %s" % [spot.data.keeper_name, Catalog.item(item).in_words(2)]
				break


func _add_tabs() -> void:
	var row := add_row(14)
	for recipe in _recipes:
		var tab := PaperPopup.button("", choose.bind(recipe), TAB)
		var shown := PaperPopup.fitted(_icon(recipe), 1, 0, TAB_PICTURE)
		shown.set_anchors_and_offsets_preset(PRESET_CENTER, PRESET_MODE_MINSIZE)
		tab.add_child(shown)
		row.add_child(tab)
		_tabs.append(tab)


static func _icon(recipe: RecipeData) -> Texture2D:
	return Catalog.item(recipe.makes).icon
