class_name MakePanel
extends SidePanel
## A place that makes things: what it takes, a big button, and the queue.

signal make_pressed(recipe: RecipeData)

const EMPTY := Color(0.25, 0.18, 0.16, 0.12)

var _needs: Dictionary[StringName, Label] = {}
var _recipe: RecipeData
var _make: Button
var _slots: Array[TextureRect] = []
var _bar := ColorRect.new()
var _left: Label


func _init(for_spot: Academy.Spot) -> void:
	super(for_spot, for_spot.data.display_name)
	_recipe = Catalog.recipes(for_spot.data.id)[0]
	var makes := Catalog.item(_recipe.makes)
	var top := add_row(16)
	top.add_child(PaperPopup.picture(for_spot.data.keeper_texture, Person.FRAMES, 3))
	top.add_child(PaperPopup.picture(makes.icon, 1, 5))
	add_words(makes.display_name, 42)
	var row := add_row()
	for item in _recipe.needs:
		_needs[item] = SidePanel.add_need(row, Catalog.item(item))
	_make = add_button("Make one", func() -> void: make_pressed.emit(_recipe))
	var queue := add_row(14)
	for i in Catalog.academy.queue_slots:
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(92, 92)
		var box := StyleBoxFlat.new()
		box.bg_color = EMPTY
		box.anti_aliasing = false
		slot.add_theme_stylebox_override("panel", box)
		var shown := PaperPopup.picture(makes.icon, 1, 4)
		shown.position = Vector2(14, 14)
		shown.size = shown.custom_minimum_size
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
	_left = add_words("", 32)
	_process(0)


func _process(_delta: float) -> void:
	var academy := GameState.academy
	for item in _needs:
		_needs[item].text = "%d/%d" % [mini(academy.count(item), _recipe.needs[item]), _recipe.needs[item]]
	_make.disabled = not academy.can_make(spot, _recipe)
	for i in _slots.size():
		_slots[i].visible = i < spot.queue.size()
		_slots[i].modulate.a = 1.0 if i == 0 else 0.6
	_bar.size.x = Art.snap(340 * (1 - spot.left / spot.queue[0].seconds)) if spot.queue else 0.0
	if spot.queue:
		_left.text = "Ready in %d" % ceili(spot.left)
	elif academy.has_all(_recipe.needs):
		_left.text = "%s is ready to start!" % spot.data.keeper_name
	else:
		for item in _recipe.needs:
			if academy.count(item) < _recipe.needs[item]:
				_left.text = "%s needs more %s" % [spot.data.keeper_name, Catalog.item(item).in_words(2)]
				break
