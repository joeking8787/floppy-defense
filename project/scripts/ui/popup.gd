class_name PaperPopup
extends Control
## A sheet of paper over the grove. Everything behind it waits until it is closed.

signal closed

## Reaches past the design area, so wider and taller screens are covered too.
const EVERYWHERE := Rect2(-1200, -600, 3580, 2020)
const DESIGN_SIZE := Vector2(1180, 820)
const INK := Color("3f2f2a")

var _page := VBoxContainer.new()


func _init(title: String, width := 700.0) -> void:
	z_index = 100
	size = DESIGN_SIZE
	mouse_filter = MOUSE_FILTER_IGNORE
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.14, 0.16, 0.55)
	shade.position = EVERYWHERE.position
	shade.size = EVERYWHERE.size
	add_child(shade)
	var middle := CenterContainer.new()
	middle.size = DESIGN_SIZE
	middle.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(middle)
	var paper := PanelContainer.new()
	paper.custom_minimum_size.x = width
	middle.add_child(paper)
	var margin := MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	paper.add_child(margin)
	_page.add_theme_constant_override("separation", 14)
	margin.add_child(_page)
	if title:
		add_text(title, 46).theme_type_variation = &"Title"


func close() -> void:
	closed.emit()
	queue_free()


func add_text(text: String, font_size := 30) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	_page.add_child(label)
	return label


func add_row(gap := 14) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", gap)
	_page.add_child(row)
	return row


static func button(text: String, action: Callable, least := Vector2(200, 76)) -> Button:
	var made := Button.new()
	made.text = text
	made.focus_mode = FOCUS_NONE
	made.custom_minimum_size = least
	made.pressed.connect(action)
	return made


## The first frame of a strip. `pixel` is its size: 4 is as big as out in the world.
static func picture(texture: Texture2D, frames: int, pixel := 3.0) -> TextureRect:
	var part := AtlasTexture.new()
	part.atlas = texture
	part.region = Rect2(0, 0, texture.get_width() / float(frames), texture.get_height())
	var shown := TextureRect.new()
	shown.texture = part
	shown.custom_minimum_size = Art.size(texture, frames) / 4 * pixel
	shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shown.size_flags_horizontal = SIZE_SHRINK_CENTER
	shown.size_flags_vertical = SIZE_SHRINK_CENTER
	shown.mouse_filter = MOUSE_FILTER_IGNORE
	return shown


## One frame of a strip, as large as fits in this room.
static func fitted(texture: Texture2D, frames: int, frame: int, room: Vector2) -> TextureRect:
	var shown := picture(texture, frames)
	var part: AtlasTexture = shown.texture
	part.region.position.x = part.region.size.x * frame
	shown.custom_minimum_size = room
	shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return shown


static func line(text: String, font_size: int) -> Label:
	var made := Label.new()
	made.text = text
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	made.add_theme_font_size_override("font_size", font_size)
	made.mouse_filter = MOUSE_FILTER_IGNORE
	return made


## A button with a column inside for a picture and a few words. The column is its first child.
static func card_button(action: Callable, least: Vector2) -> Button:
	var card := button("", action, least)
	var inside := VBoxContainer.new()
	inside.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	inside.alignment = BoxContainer.ALIGNMENT_CENTER
	inside.add_theme_constant_override("separation", 0)
	inside.mouse_filter = MOUSE_FILTER_IGNORE
	card.add_child(inside)
	return card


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
