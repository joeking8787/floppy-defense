class_name PortalPicker
extends PaperPopup
## Where the Portal Circle can take her: a Foray, a rescue or a battle, each a card with a painting.

signal foray_pressed
signal rescue_pressed(map: ExpeditionData)
signal battle_pressed

const PALE := Color(1, 1, 1, 0.45)
## Loaded when the cards are built and never preloaded, so the paintings leave memory with the popup.
const PICTURE := "res://assets/painted/ui/card-%s.webp"
const PICTURE_ROOM := Vector2(268, 201)
const FRAME := Color("8a6440")
const CARD := Vector2(304, 430)
const CLOSE := Vector2(72, 72)
const READY := Color("ffd77a")
const SETTLED := Color("cddbb4")
const FACE := Vector2(76, 76)
const CHIP := Vector2(206, 100)
## With room for when they join.
const WIDE_CHIP := Vector2(480, 100)
const FADED := Color(1, 1, 1, 0.75)


## A little padlock.
class Lock:
	extends Node2D

	func _draw() -> void:
		draw_arc(Vector2(0, -7), 9, PI, TAU, 16, FRAME, 5, true)
		var body := StyleBoxFlat.new()
		body.bg_color = READY
		body.border_color = FRAME
		body.set_border_width_all(3)
		body.set_corner_radius_all(6)
		draw_style_box(body, Rect2(-15, -9, 30, 24))
		draw_circle(Vector2(0, 2), 3.5, FRAME, true, -1, true)


func _init() -> void:
	super("", 1020)
	var top := add_row()
	# As wide as the X, so the title stays in the middle.
	var space := Control.new()
	space.custom_minimum_size = CLOSE
	top.add_child(space)
	var title := line("Portal Circle", 46)
	title.theme_type_variation = &"Title"
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(title)
	top.add_child(button("X", close, CLOSE))
	add_text("Where shall we go?")
	var cards := add_row(18)
	cards.add_child(_card("foray", "Seal-Light Foray", "Shut Blight Portals and gather Bricks & materials.", "Pick Tier", foray_pressed.emit))
	var map := GameState.portal_rescue_map()
	if map:
		cards.add_child(_rescue_card(map))
	var battle := GameState.battle
	cards.add_child(_card("battle", battle.map.display_name, "Defend the Ward Pylon and look for Dino Pebbles.", "Back to Battle!" if battle.wave > 0 else "Defend", battle_pressed.emit))
	var faces := add_row(8)
	for hero in Catalog.heroes():
		faces.add_child(_face(hero))


## The face, and beside it the name over a few words. Pale with a lock until they join. There is nothing to tap.
func _face(hero: HeroData) -> Control:
	var is_open := GameState.hero_open(hero)
	var chip := Control.new()
	chip.custom_minimum_size = CHIP if is_open else WIDE_CHIP
	chip.mouse_filter = MOUSE_FILTER_IGNORE
	var shown := fitted(hero.portrait, hero.portrait_frames, 0, FACE)
	shown.size = FACE
	shown.position.y = (CHIP.y - FACE.y) / 2
	shown.modulate = Color.WHITE if is_open else PALE
	chip.add_child(shown)
	var name_line := line(hero.display_name, 26)
	name_line.theme_type_variation = &"Title"
	var words := line("Coming along" if is_open else hero.opens_when, 18)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.position.x = FACE.x + 12
	column.size = chip.custom_minimum_size - Vector2(column.position.x, 0)
	for one: Label in [name_line, words]:
		one.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		column.add_child(one)
	chip.add_child(column)
	if not is_open:
		var lock := Lock.new()
		lock.position = shown.position + FACE - Vector2(18, 20)
		chip.add_child(lock)
	return chip


func _rescue_card(map: ExpeditionData) -> Button:
	var go := rescue_pressed.emit.bind(map)
	var family := GameState.family_name(map)
	match GameState.rescue_card_state(map):
		GameState.RescueCardState.IN_PROGRESS:
			return _card("rescue", map.display_name, "A rescue is still underway. Lead them home!", "Back to Rescue!", go)
		GameState.RescueCardState.HOME_SAFE:
			return _card("rescue", map.display_name, "The %s family lives safely at the Academy." % family, "Home Safe!", go, false)
	return _card("rescue", map.display_name, "The %s family is hiding in the woods." % family, "Rescue", go)


## `action` comes after the popup has closed, so it can open the next one.
func _card(picture_name: String, title: String, about: String, call_out: String, action: Callable, enabled := true) -> Button:
	var card := card_button(
		func() -> void:
			close()
			action.call(),
		CARD
	)
	card.disabled = not enabled
	var inside: VBoxContainer = card.get_child(0)
	inside.add_theme_constant_override("separation", 6)
	var shown := fitted(load(PICTURE % picture_name), 1, 0, PICTURE_ROOM)
	shown.modulate = Color.WHITE if enabled else FADED
	inside.add_child(_frame(shown))
	var name_line := line(title, 28)
	name_line.theme_type_variation = &"Title"
	inside.add_child(name_line)
	var words := line(about, 20)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size = Vector2(PICTURE_ROOM.x - 12, 56)
	words.size_flags_horizontal = SIZE_SHRINK_CENTER
	inside.add_child(words)
	inside.add_child(_pill(call_out, READY if enabled else SETTLED))
	return card


func _frame(inside: Control) -> PanelContainer:
	var box := StyleBoxFlat.new()
	box.bg_color = FRAME
	box.set_content_margin_all(3)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", box)
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.size_flags_horizontal = SIZE_SHRINK_CENTER
	frame.add_child(inside)
	return frame


func _pill(text: String, color: Color) -> PanelContainer:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(20)
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", box)
	pill.mouse_filter = MOUSE_FILTER_IGNORE
	pill.size_flags_horizontal = SIZE_SHRINK_CENTER
	pill.add_child(line(text, 22))
	return pill
