class_name SidePanel
extends PanelContainer
## A sheet of paper over the right half of the Academy. The map and its timers go on beside it.

signal closed

const AREA := Rect2(572, 108, 600, 704)
const COLUMN := 520.0
const LONG_TITLE := 24

var spot: Academy.Spot

var _page := VBoxContainer.new()
## The title, beside the X. There is room under it for something small.
var _heading := VBoxContainer.new()


func _init(for_spot: Academy.Spot, title: String) -> void:
	spot = for_spot
	position = AREA.position
	# As tall as what is in it.
	custom_minimum_size.x = AREA.size.x
	_page.add_theme_constant_override("separation", 10)
	add_child(_page)
	var top := HBoxContainer.new()
	# A long one is smaller, to stay on one line.
	var words := PaperPopup.line(title, 40 if title.length() < LONG_TITLE else 29)
	words.theme_type_variation = &"Title"
	words.autowrap_mode = TextServer.AUTOWRAP_WORD
	_heading.size_flags_horizontal = SIZE_EXPAND_FILL
	_heading.alignment = BoxContainer.ALIGNMENT_CENTER
	_heading.add_theme_constant_override("separation", 0)
	_heading.add_child(words)
	top.add_child(_heading)
	var leave := PaperPopup.button("X", close, Vector2(72, 72))
	leave.size_flags_vertical = SIZE_SHRINK_BEGIN
	top.add_child(leave)
	_page.add_child(top)


func close() -> void:
	closed.emit()
	queue_free()


func add_words(text: String, font_size := 30) -> Label:
	var words := PaperPopup.line(text, font_size)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD
	words.custom_minimum_size.x = COLUMN
	_page.add_child(words)
	return words


func add_row(gap := 12) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", gap)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	_page.add_child(row)
	return row


func add_button(text: String, action: Callable) -> Button:
	var made := PaperPopup.button(text, action, Vector2(400, 92))
	made.add_theme_font_size_override("font_size", 39)
	made.size_flags_horizontal = SIZE_SHRINK_CENTER
	_page.add_child(made)
	return made


## One frame of a strip.
static func frame_of(texture: Texture2D, frames: int, shown: int, pixel: int) -> TextureRect:
	var made := PaperPopup.picture(texture, frames, pixel)
	var part: AtlasTexture = made.texture
	part.region.position.x = part.region.size.x * shown
	return made


## "2 of 3" beside the picture of what is needed. Returns the words, to keep up to date.
static func add_need(row: HBoxContainer, item: ItemData, font_size := 33, pixel := 3.0) -> Label:
	row.add_child(PaperPopup.picture(item.icon, 1, pixel))
	var words := PaperPopup.line("", font_size)
	row.add_child(words)
	return words
