class_name Board
extends Node2D
## Draws the forest paths and turns touches into spaces. Points are in the parent's coordinates.

const CELL := Vector2(140, 162)
const MOSS_SIZE := Vector2(137, 137)
## How far outside a space a finger can let go and still count.
const DROP_MARGIN := 24.0

const MOSS := preload("res://assets/sprites/moss.png")
const MOSS_FLOWERS := preload("res://assets/sprites/moss-flowers.png")
const MOSS_GLOWING := preload("res://assets/sprites/moss-glowing.png")

var _glows: Dictionary[Vector2i, Sprite2D] = {}

@onready var _reach: ColorRect = $Reach


func _ready() -> void:
	for row in Defense.ROWS:
		for col in Defense.COLS:
			var space := Vector2i(col, row)
			_add_moss(space, MOSS_FLOWERS if (row * 2 + col) % 3 == 1 else MOSS)
			var glow := _add_moss(space, MOSS_GLOWING)
			glow.hide()
			_glows[space] = glow
	move_child(_reach, -1)


func center_of(space: Vector2i) -> Vector2:
	return position + (Vector2(space) + Vector2(0.5, 0.5)) * CELL


## The point `x` spaces along a path.
func point_on_path(row: int, x: float) -> Vector2:
	return position + Vector2(x, row + 0.5) * CELL


## The space under a point, or Defense.NOWHERE. A near miss counts as the closest space.
func space_at(point: Vector2) -> Vector2i:
	var local := point - position
	var area := Rect2(Vector2.ZERO, Vector2(Defense.COLS, Defense.ROWS) * CELL)
	if not area.grow(DROP_MARGIN).has_point(local):
		return Defense.NOWHERE
	return Vector2i((local / CELL).floor()).clamp(Vector2i.ZERO, Vector2i(Defense.COLS - 1, Defense.ROWS - 1))


func show_open_spaces(defense: Defense) -> void:
	for space in _glows:
		_glows[space].visible = defense.can_place(space)


## Brightens the space a Familiar would land on and shows how far it would reach.
func aim(space: Vector2i, data: FamiliarData) -> void:
	for other in _glows:
		var chosen := other == space
		_glows[other].modulate.a = 1.0 if chosen else 0.75
		_glows[other].scale = Art.fit(MOSS_GLOWING, MOSS_SIZE) * (1.08 if chosen else 1.0)
	_reach.visible = space != Defense.NOWHERE
	if not _reach.visible:
		return
	var from := 0 if data.covers_whole_path() else space.x
	var to := Defense.COLS if data.covers_whole_path() else mini(Defense.COLS, space.x + 1 + data.reach_spaces)
	_reach.position = Vector2(from, space.y + 0.1) * CELL
	_reach.size = Vector2(to - from, 0.8) * CELL


func stop_aiming() -> void:
	_reach.hide()
	for space in _glows:
		_glows[space].hide()


func _add_moss(space: Vector2i, texture: Texture2D) -> Sprite2D:
	var moss := Sprite2D.new()
	moss.texture = texture
	moss.scale = Art.fit(texture, MOSS_SIZE)
	moss.position = center_of(space) - position
	add_child(moss)
	return moss
