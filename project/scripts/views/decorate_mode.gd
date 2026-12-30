class_name DecorateMode
extends Node2D
## She decorates her room with a finger: what she holds, the squares that show where it fits, and the cards of the tray.
## It feels like MoveMode outside. The rules are in Room.fit() and Cottage, and nothing changes until she lets go.
## It lies under what stands in the room and over the rest.
## A piece's own square counts from the corner of its room. Where its view is drawn counts from the corner of the house.

## She took this one up. It may be one that isn't in the room yet.
signal lifted(view: FurnitureView)
## The room has to be drawn as it is now. `place` is what came down just now, or null. `has_paid` when it was new.
signal changed(place: Room.Place, has_paid: bool)
signal said(words: String)

const SQUARE := HomeWorld.SQUARE
## Faint lines between the squares of the floor.
const LINE := Color(1, 1, 1, 0.28)
const LINE_WIDTH := 2.0
const RIM := 6.0
## A finger that has gone this far on the screen pulls a card up or swipes along. Until then it may still be a tap.
const PULLED := 14.0

var cottage: Cottage
var tray: DecorTray
var is_on := false

## What she holds, or null.
var _view: FurnitureView
## Where it is in the room, or null for one from the tray.
var _place: Room.Place
## The room that has it, or that it would come to.
var _room_id := Cottage.CENTER
var _square := Vector2i.ZERO
var _fit := Room.Fit.FITS
## From its top left corner to the finger, in the world.
var _grip := Vector2.ZERO
var _is_held := false
var _is_over_tray := false
var _glide: Tween

## The finger is on the strip of cards.
var _is_on_cards := false
var _is_swiping := false
var _card: DecorTray.Card
var _began := Vector2.ZERO
var _finger := Vector2.ZERO
var _last_msec := 0


## The view glides from room to room while she holds something, and that stays under her finger.
func _process(_delta: float) -> void:
	if _is_held:
		_follow()


func start(with: DecorTray) -> void:
	tray = with
	is_on = true
	cottage.start_decorating()
	tray.refresh()
	queue_redraw()


func finish() -> void:
	settle()
	is_on = false
	tray = null
	queue_redraw()


## Another room is decorated from here on. Undo goes back no further.
func go_to_room(room_id: String) -> void:
	settle()
	if room_id != cottage.active_id and cottage.enter(room_id):
		tray.refresh()
		queue_redraw()


## The finger goes down: on a card, on this piece of furniture, or on nothing. Call settle() first.
func take(at: Vector2, view: FurnitureView, place: Room.Place) -> void:
	_began = at
	_finger = at
	if tray.is_over(at):
		if tray.is_on_strip(at):
			_is_on_cards = true
			_is_swiping = false
			_card = tray.card_at(at)
			_last_msec = Time.get_ticks_msec()
			tray.hold_still()
		return
	if view:
		_place = place
		_hold(view, _to_world(at) - view.square * SQUARE)


func drag(at: Vector2) -> void:
	if _is_on_cards:
		_drag_cards(at)
	if _is_held:
		_finger = at
		_follow()


## The finger is up. On green the piece stays, and over the tray it is put away.
func let_go() -> void:
	if _is_on_cards:
		var tapped := _card if not _is_swiping else null
		_leave_cards()
		if tapped:
			_tap_card(tapped)
		return
	if not _is_held:
		return
	_is_held = false
	tray.carry(null)
	if _is_over_tray:
		var gone := _place
		_drop()
		if gone:
			cottage.put_away(gone)
		changed.emit(null, false)
		return
	if _fit != Room.Fit.FITS:
		said.emit("Something is in the way" if _fit == Room.Fit.NO_ROOM else "Floppy needs to get past")
		_glide_home()
		return
	var kind := _view.kind
	var place := _place
	_drop()
	if place:
		changed.emit(place if cottage.move(place, _square) else null, false)
	else:
		_put_down(kind, _square)


## The finger is gone without letting go here, so nothing changes.
func give_back() -> void:
	if _is_on_cards:
		_leave_cards()
	if not _is_held:
		return
	_is_held = false
	tray.carry(null)
	_glide_home()


## Whatever she held, or is still gliding, is home now.
func settle() -> void:
	give_back()
	if _view:
		_drop()
		changed.emit(null, false)


func undo() -> void:
	settle()
	if cottage.undo() >= 0:
		changed.emit(null, false)


# The cards


func _drag_cards(at: Vector2) -> void:
	var by := at - _finger
	var whole := at - _began
	_finger = at
	if _is_swiping:
		var now := Time.get_ticks_msec()
		tray.swipe(by.x, (now - _last_msec) / 1000.0)
		_last_msec = now
		return
	if absf(whole.x) > PULLED and absf(whole.x) >= absf(whole.y):
		_is_swiping = true
		tray.swipe(whole.x, 1)
	elif whole.y < -PULLED and _card and _card.kind:
		var kind := _card.kind
		_leave_cards()
		if _may_take(kind):
			_place = null
			var view := FurnitureView.make(kind, Vector2.ZERO)
			_hold(view, view.grip())


func _leave_cards() -> void:
	_is_on_cards = false
	_card = null
	tray.let_run()


func _tap_card(card: DecorTray.Card) -> void:
	if card.paper:
		if cottage.is_on_show(card.paper):
			return
		var is_new := card.paper.id not in cottage.papers
		if cottage.show_paper(card.paper):
			changed.emit(null, is_new)
		else:
			said.emit(DecorTray.TOO_FEW)
		return
	if not _may_take(card.kind):
		return
	var at: Variant = cottage.room.first_free(card.kind)
	if at == null:
		said.emit("There is no room for it right now")
	else:
		_put_down(card.kind, at)


func _may_take(kind: FurnitureData) -> bool:
	if cottage.can_take(kind):
		return true
	said.emit(DecorTray.TOO_FEW if cottage.is_for_sale(kind) else "It is in your room already")
	return false


func _put_down(kind: FurnitureData, at: Vector2i) -> void:
	var is_new := not cottage.tray.has(kind.id)
	var place := cottage.put_down(kind, at)
	changed.emit(place, is_new and place != null)


# What she holds


func _hold(view: FurnitureView, grip: Vector2) -> void:
	_view = view
	_room_id = cottage.active_id
	_grip = grip
	_is_held = true
	_is_over_tray = false
	lifted.emit(view)
	_square = Vector2i(view.square) - Cottage.room_offset(_room_id)
	_fit = Room.Fit.FITS
	_follow(true)


func _follow(is_new := false) -> void:
	_is_over_tray = tray.is_over(_finger)
	_view.visible = not _is_over_tray
	tray.carry(_view.picture() if _is_over_tray else null, _finger)
	var square := Vector2i(((_to_world(_finger) - _grip) / SQUARE).round()) - Cottage.room_offset(_room_id)
	if square != _square or is_new:
		_square = square
		_fit = cottage.rooms[_room_id].room.fit(_view.kind, square, _place)
		_view.put(Cottage.to_house_square(_room_id, square))
	queue_redraw()


## Back to where it stood, or down into the tray.
func _glide_home() -> void:
	queue_redraw()
	_view.show()
	var from := _view.square
	var to := Vector2(Cottage.to_house_square(_room_id, _place.area.position)) if _place else Vector2(from.x, cottage.room.data.size.y + 2)
	_glide = create_tween()
	_glide.tween_method(_view.put, from, to, MoveMode.GLIDE_SEC).set_trans(Tween.TRANS_SINE)
	_glide.tween_callback(settle)


## Lets go of the view. The room draws itself anew when it hears `changed`.
func _drop() -> void:
	if _glide:
		_glide.kill()
		_glide = null
	if not _place:
		_view.queue_free()
	_view = null
	_place = null
	queue_redraw()


func _to_world(at: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * at


func _draw() -> void:
	if not is_on:
		return
	var data := cottage.room.data
	draw_set_transform(Vector2(Cottage.room_offset(cottage.active_id)) * SQUARE)
	_draw_lines(Rect2i(Vector2i.ZERO, data.size))
	if not _view or not _is_held or _is_over_tray:
		return
	if _view.kind.place == FurnitureData.Place.HANGS:
		_draw_lines(data.wall_space)
	var color := MoveMode.GREEN if _fit == Room.Fit.FITS else MoveMode.AMBER
	for y in _view.kind.size.y:
		for x in _view.kind.size.x:
			draw_rect(Rect2(Vector2(_square + Vector2i(x, y)) * SQUARE, Vector2.ONE * SQUARE).grow(-MoveMode.GAP), Color(color, MoveMode.FILL))
	draw_rect(Rect2(Vector2(_square) * SQUARE, Vector2(_view.kind.size) * SQUARE), color, false, RIM)


func _draw_lines(space: Rect2i) -> void:
	for x in range(space.position.x + 1, space.end.x):
		draw_line(Vector2(x, space.position.y) * SQUARE, Vector2(x, space.end.y) * SQUARE, LINE, LINE_WIDTH)
	for y in range(space.position.y + 1, space.end.y):
		draw_line(Vector2(space.position.x, y) * SQUARE, Vector2(space.end.x, y) * SQUARE, LINE, LINE_WIDTH)
