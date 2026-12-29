class_name FurnitureView
extends Node2D
## A piece of furniture in Floppy's room. One that stands has its place at the middle of its front edge, which it is
## sorted by. A rug, or what hangs, has it in its middle.

const HOP := Vector2(1.06, 0.92)

var kind: FurnitureData
## Its top left square. Between two squares while it glides.
var square := Vector2.ZERO

var _picture: Sprite2D
## How large the picture is when nothing moves.
var _still: Vector2
var _hopping: Tween


static func make(what: FurnitureData, at: Vector2) -> FurnitureView:
	var view := FurnitureView.new()
	view.kind = what
	view._picture = Art.sprite(load(what.picture))
	if view.stands():
		view._picture.offset.y = -view._picture.texture.get_height() / 2.0
	view._still = view._picture.scale
	view.add_child(view._picture)
	view.put(at)
	return view


func stands() -> bool:
	return kind.place == FurnitureData.Place.STANDS


func put(at: Vector2) -> void:
	square = at
	position = (at + Vector2(kind.size) * Vector2(0.5, 1.0 if stands() else 0.5)) * HomeWorld.SQUARE


func picture() -> Texture2D:
	return _picture.texture


## Its picture and the squares it takes, for tapping it. In the world.
func area() -> Rect2:
	var size := Art.size(_picture.texture)
	var corner := position - size * Vector2(0.5, 1.0 if stands() else 0.5)
	return Rect2(corner, size).merge(Rect2(square * HomeWorld.SQUARE, Vector2(kind.size) * HomeWorld.SQUARE))


## The middle of its picture, from the corner of its top left square: where a finger holds it.
func grip() -> Vector2:
	var middle := position - square * HomeWorld.SQUARE
	return middle - Vector2(0, Art.size(_picture.texture).y / 2) if stands() else middle


func hop() -> void:
	if GameState.calm:
		return
	if _hopping:
		_hopping.kill()
	_picture.scale = _still
	_hopping = create_tween()
	_hopping.tween_property(_picture, "scale", _still * HOP, 0.08)
	_hopping.tween_property(_picture, "scale", _still * (Vector2.ONE * 2 - HOP), 0.1)
	_hopping.tween_property(_picture, "scale", _still, 0.14)
