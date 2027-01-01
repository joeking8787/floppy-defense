class_name GlassDoorView
extends Sprite2D
## A door that hangs in a doorway, with glass like the wall beside it on both sides. It fades to see-through while Floppy is near.

const TILE := 64.0
## How near she has to be, in tiles from the picture.
const OPENS := 3.0
const SEE_THROUGH := 0.2
const FADE_SEC := 0.25

var _is_open := false
var _wall: Texture2D
## The doorway it hangs in, and where the picture of the wall beside it starts. In tiles.
var _doorway: Rect2i


static func make(map: InteriorData, x: int, y: int) -> GlassDoorView:
	var view := GlassDoorView.new()
	var left := x
	while map.is_floor(Vector2i(left - 1, y)):
		left -= 1
	var right := x + 1
	while map.is_floor(Vector2i(right, y)):
		right += 1
	var top := y
	while map.is_wall_face(Vector2i(left - 1, top - 1)):
		top -= 1
	view._doorway = Rect2i(left, top, right - left, y + 1 - top)
	view._wall = load(map.walls[map.ground[y][left - 1]])
	return view


## In the world.
func look_for(point: Vector2) -> void:
	var room := transform * get_rect()
	_is_open = point.distance_to(point.clamp(room.position, room.end)) <= OPENS * TILE


func _process(delta: float) -> void:
	modulate.a = move_toward(modulate.a, SEE_THROUGH if _is_open else 1.0, delta / FADE_SEC)


func _draw() -> void:
	# In the world, whatever size its own picture has.
	draw_set_transform_matrix(transform.affine_inverse())
	var door := transform * get_rect()
	var place := Rect2(_doorway.position * TILE, _doorway.size * TILE)
	_draw_glass(place.position.x, door.position.x, place)
	_draw_glass(door.end.x, place.end.x, place)


## The wall goes on from `left` to `right`, as if there were no doorway.
func _draw_glass(left: float, right: float, place: Rect2) -> void:
	var larger := Art.size(_wall) / _wall.get_size()
	var wide := Art.size(_wall).x
	draw_texture_rect_region(_wall, Rect2(left, place.position.y, right - left, place.size.y), Rect2(Vector2(fposmod(left, wide), 0) / larger, Vector2(right - left, place.size.y) / larger))
