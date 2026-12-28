class_name FurnitureView
extends Node2D
## A piece of furniture in Floppy's room. It stands at the middle of its front edge, which it is sorted by.

const HOP := Vector2(1.06, 0.92)

var _place: Room.Place
var _picture: Sprite2D
## How large the picture is when nothing moves.
var _still: Vector2
var _hopping: Tween


static func make(place: Room.Place) -> FurnitureView:
	var view := FurnitureView.new()
	view._place = place
	view.position = Vector2(Rect2(place.area).get_center().x, place.area.end.y) * HomeWorld.SQUARE
	view._picture = Art.sprite(load(place.data.picture))
	view._picture.offset.y = -view._picture.texture.get_height() / 2.0
	view._still = view._picture.scale
	view.add_child(view._picture)
	return view


## Its picture and the squares it stands on, for tapping it. In the world.
func area() -> Rect2:
	var size := Art.size(_picture.texture)
	var squares := Rect2(_place.area)
	return Rect2(position - Vector2(size.x / 2, size.y), size).merge(Rect2(squares.position * HomeWorld.SQUARE, squares.size * HomeWorld.SQUARE))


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
