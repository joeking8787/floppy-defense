class_name MoveMode
extends Node2D
## She moves her buildings with a finger: the one she holds, the ground that shows where it fits, the edge of the
## screen, and what Undo takes back. The rules are in Academy.fit() and Academy.move(), and nothing changes until she lets go.

## She took this one up. It looks after itself until `stood`.
signal lifted(view: SpotView)
## It stands on the ground again and has to be drawn anew. `has_moved` is false when it is back where it was.
signal stood(spot: Academy.Spot, has_moved: bool)
signal said(words: String)

const TILE := AcademyWorld.TILE
const GREEN := Color("63d471")
const AMBER := Color("ffb02e")
const INK := Color("3f2f2a")
const FILL := 0.5
## Between one tile of colour and the next.
const GAP := 3.0
const RIM := 7.0
## Two little feet, each a sole and its toes, seen from the middle of the tile in front of the door.
const FEET: Array[Vector2] = [Vector2(-25, 9), Vector2(25, -9)]
const SOLE := Vector2(15, 21)
const TOES: Array[Vector3] = [Vector3(-13, -27, 6), Vector3(0, -32, 7), Vector3(13, -27, 6)]
const FEET_ROOM := 66.0
## The screen only runs along once the finger has gone this far, so taking hold near the edge is no surprise.
const PULLED := 24.0
const GLIDE_SEC := 0.3

var academy: Academy
var camera: FollowCamera
var is_on := false

## What she holds, or null. `_is_held` without it means she holds the ground.
var _view: SpotView
var _is_held := false
## On the screen: where the finger went down, and where it is.
var _began := Vector2.ZERO
var _finger := Vector2.ZERO
var _has_pulled := false
## The point of the world she took hold of.
var _grip := Vector2.ZERO
var _by := Vector2i.ZERO
var _fit := Academy.Fit.FITS
var _glide: Tween
var _moves: Array[Move] = []


class Move:
	var spot: Academy.Spot
	var by: Vector2i


func start() -> void:
	is_on = true
	_moves.clear()
	camera.target = camera.position


func finish() -> void:
	settle()
	is_on = false
	_moves.clear()


## The finger goes down on this place, or on the ground. Call settle() first, so the view is a new one.
func take(at: Vector2, view: SpotView) -> void:
	_is_held = true
	_began = at
	_finger = at
	_has_pulled = false
	_grip = camera.point_at(at)
	if not view:
		return
	if view.spot.data.is_fixed:
		said.emit("This one stays here for now")
		return
	_view = view
	_by = Vector2i.ZERO
	_fit = academy.fit(view.spot, _by)
	lifted.emit(view)
	view.carry(Vector2.ZERO)
	queue_redraw()


func drag(at: Vector2) -> void:
	if not _is_held:
		return
	_finger = at
	_has_pulled = _has_pulled or at.distance_to(_began) > PULLED
	_follow()


## The finger is up. On green the place stays.
func let_go() -> void:
	if not _is_held:
		return
	_follow()
	_is_held = false
	if not _view:
		return
	if _fit != Academy.Fit.FITS:
		said.emit("Something is in the way" if _fit == Academy.Fit.NO_ROOM else "Floppy and her friends need to get past")
		_glide_home()
		return
	var spot := _view.spot
	var has_moved := _by != Vector2i.ZERO and academy.move(spot, _by)
	if has_moved:
		var done := Move.new()
		done.spot = spot
		done.by = _by
		_moves.append(done)
	_put_down(has_moved)


## The finger is gone without letting go here, so nothing moves.
func give_back() -> void:
	if not _is_held:
		return
	_is_held = false
	if _view:
		_glide_home()


func can_undo() -> bool:
	return not _moves.is_empty()


func undo() -> void:
	settle()
	if _moves.is_empty():
		return
	var last: Move = _moves.pop_back()
	if academy.move(last.spot, -last.by):
		stood.emit(last.spot, true)
		# She sees it go back, also when it was far away.
		camera.target = camera.inside(last.spot.data.foot * TILE)


func _process(delta: float) -> void:
	if not _is_held:
		return
	if _view and _has_pulled:
		camera.target = camera.inside(camera.target + _push() * Catalog.academy.edge_speed * TILE * delta)
	_follow()


## How hard the finger leans on each edge of the screen, from -1 to 1.
func _push() -> Vector2:
	var edge := Vector2.ONE * Catalog.academy.edge_width
	var screen := get_viewport_rect().size
	var before := (edge - _finger).max(Vector2.ZERO)
	var after := (_finger - screen + edge).max(Vector2.ZERO)
	return ((after - before) / edge).clampf(-1, 1)


func _follow() -> void:
	if not _view:
		# The ground stays under her finger.
		camera.target = camera.inside(camera.position + _grip - camera.point_at(_finger))
		camera.position = camera.target
		return
	var by := Vector2i(((camera.point_at(_finger) - _grip) / TILE).round())
	if by == _by:
		return
	_by = by
	_fit = academy.fit(_view.spot, by)
	_view.carry(Vector2(by) * TILE)
	queue_redraw()


func _glide_home() -> void:
	queue_redraw()
	_glide = create_tween()
	_glide.tween_method(_view.carry, Vector2(_by) * TILE, Vector2.ZERO, GLIDE_SEC).set_trans(Tween.TRANS_SINE)
	_glide.tween_callback(_put_down.bind(false))


## Whatever she held, or is still gliding, is home now.
func settle() -> void:
	give_back()
	if _view:
		_put_down(false)


func _put_down(has_moved: bool) -> void:
	if _glide:
		_glide.kill()
		_glide = null
	var spot := _view.spot
	_view = null
	queue_redraw()
	stood.emit(spot, has_moved)


func _draw() -> void:
	if not _view or not _is_held:
		return
	var color := GREEN if _fit == Academy.Fit.FITS else AMBER
	var space := _view.spot.space()
	space.position += _by
	var door := Vector2i(_view.spot.data.door.floor()) + _by
	for y in range(space.position.y, space.end.y):
		for x in range(space.position.x, space.end.x):
			_draw_tile(Vector2i(x, y), color)
	if not space.has_point(door):
		_draw_tile(door, color)
	draw_rect(Rect2(Vector2(space.position) * TILE, Vector2(space.size) * TILE), color, false, RIM)
	if _fit == Academy.Fit.BLOCKS_THE_WAY:
		_draw_feet((_view.spot.data.door + Vector2(_by)) * TILE + Vector2(0, TILE * 0.6))


func _draw_tile(tile: Vector2i, color: Color) -> void:
	draw_rect(Rect2(Vector2(tile) * TILE, Vector2.ONE * TILE).grow(-GAP), Color(color, FILL))


func _draw_feet(middle: Vector2) -> void:
	draw_circle(middle, FEET_ROOM, AMBER, true, -1, true)
	draw_circle(middle, FEET_ROOM, INK, false, RIM, true)
	for foot in FEET:
		var at := middle + foot + Vector2(0, 7)
		draw_set_transform(at, 0, SOLE / SOLE.y)
		draw_circle(Vector2.ZERO, SOLE.y, INK, true, -1, true)
		draw_set_transform(Vector2.ZERO)
		for toe in TOES:
			draw_circle(at + Vector2(toe.x, toe.y), toe.z, INK, true, -1, true)
