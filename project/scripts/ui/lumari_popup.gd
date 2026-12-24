class_name LumariPopup
extends PaperPopup
## One Lumari's card: how strong it is, and everything she can do with it between waves.

signal level_pressed
signal join_pressed
signal move_pressed
signal rest_pressed
signal rename_pressed

var lumari: Lumari

var _details: Label
var _level_button: Button
var _join_button: Button


func _init(one: Lumari) -> void:
	super(GameState.lumari_name(one), 760)
	lumari = one
	var top := add_row(28)
	top.add_child(portrait(one, 5))
	var words := VBoxContainer.new()
	words.size_flags_vertical = SIZE_SHRINK_CENTER
	top.add_child(words)
	var rarity := line(GameState.full_name(one), 40)
	rarity.add_theme_color_override("font_color", one.color().darkened(0.4))
	words.add_child(rarity)
	words.add_child(line(one.kind.about, 32))
	if one.shimmer:
		words.add_child(line("%s: %s" % [one.shimmer.shimmer_name, one.shimmer.shimmer_about], 32))
	_details = line("", 34)
	words.add_child(_details)

	var grow := add_row()
	_level_button = button("", func() -> void: level_pressed.emit(), Vector2(340, 80))
	grow.add_child(_level_button)
	_join_button = button("Join with a spare", func() -> void: join_pressed.emit(), Vector2(340, 80))
	grow.add_child(_join_button)
	var more := add_row()
	more.add_child(button("Move to a stone" if one.stone == Lumari.RESTING else "Swap", func() -> void: move_pressed.emit(), Vector2(340, 80)))
	if one.stone == Lumari.RESTING:
		more.add_child(button("Change name", func() -> void: rename_pressed.emit(), Vector2(340, 80)))
	else:
		more.add_child(button("Rest in a nest", func() -> void: rest_pressed.emit(), Vector2(340, 80)))
		add_row().add_child(button("Change name", func() -> void: rename_pressed.emit(), Vector2(340, 80)))
	add_row().add_child(button("Done", close, Vector2(340, 80)))
	refresh()


func refresh() -> void:
	var nook := GameState.nook
	_details.text = "Level %d    Power %s\nResting, it cheers for %s %s" % [
		lumari.level, Hud.amount(roundi(lumari.strength())), Hud.percent(lumari.cheer()), GameState.name_of("stardust")
	]
	var price := nook.level_price(lumari)
	_level_button.text = "Level up: %s" % Hud.amount(price) if price else "Fully grown!"
	_level_button.disabled = price == 0 or nook.stardust < price
	_join_button.visible = price > 0
	_join_button.disabled = nook.spares(lumari).is_empty()


## A Lumari in front of its rarity colour, with its shimmer.
static func portrait(one: Lumari, pixel := 3) -> PanelContainer:
	var shown := picture(one.kind.sprite_texture, 4, pixel)
	shown.material = Shimmer.material(one.shimmer)
	return framed(shown, one.color())


static func framed(inside: Control, color: Color, margin := 12) -> PanelContainer:
	var frame := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = color.lightened(0.55)
	box.border_color = color.darkened(0.15)
	box.set_border_width_all(6)
	box.set_content_margin_all(margin)
	box.anti_aliasing = false
	frame.add_theme_stylebox_override("panel", box)
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.size_flags_vertical = SIZE_SHRINK_CENTER
	frame.size_flags_horizontal = SIZE_SHRINK_CENTER
	frame.add_child(inside)
	return frame
