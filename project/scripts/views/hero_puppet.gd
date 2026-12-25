class_name HeroPuppet
extends Node2D
## Draws a hero from their painted pieces, held as a pose says. One drawing call for a whole hero: first every piece as
## flat ink a little larger, which makes the line round them, then every piece as painted.

## Along an arm: where it starts to bend and over how much of its length, as shares.
const BEND_FROM := 0.25
const BEND_OVER := 0.34
const ARM_STEPS := 14
## Where the paw is along an arm.
const PAW := 0.86
## An arm turned further than this goes over the head instead of under the chin.
const HIGH := 70.0

var rig: PuppetRig
var view := PuppetRig.View.FRONT
var pose := HeroPose.stand(0)
## What is added to the names of the head and arms, such as "-blink" and "-open". Missing ones show the plain piece.
var face := ""
var paws := ""
## Where the paws are, in this node's units, near and far.
var paw := Vector2.ZERO
var paw_far := Vector2.ZERO

var _points := PackedVector2Array()
var _spots := PackedVector2Array()
var _corners := PackedInt32Array()
var _ink_points := PackedVector2Array()
var _ink_spots := PackedVector2Array()


static func make(for_rig: PuppetRig) -> HeroPuppet:
	var puppet := HeroPuppet.new()
	puppet.rig = for_rig
	return puppet


## Takes the pose and finds out where everything is.
func hold(new_pose: PackedFloat32Array) -> void:
	pose = new_pose
	_points.clear()
	_spots.clear()
	_corners.clear()
	_ink_points.clear()
	_ink_spots.clear()
	var whole := Transform2D(0, Vector2.ONE * rig.size * rig.scale, 0, Vector2.ZERO)
	var feet := whole.translated_local(Vector2(pose[HeroPose.HIP], -pose[HeroPose.BOB]))
	var squash := pose[HeroPose.SQUASH]
	var body := feet.translated_local(Vector2(0, rig.hips)).rotated_local(deg_to_rad(pose[HeroPose.LEAN]))
	body = body.scaled_local(Vector2(1 + squash * 0.6, 1 - squash)).translated_local(Vector2(0, -rig.hips))
	var head := body
	for piece: PuppetRig.Piece in rig.views[view]:
		if piece.kind == PuppetRig.Kind.HEAD:
			head = body.translated_local(piece.at).rotated_local(deg_to_rad(pose[HeroPose.HEAD]))
	var last: PuppetRig.Piece
	for piece: PuppetRig.Piece in rig.views[view]:
		if piece.rises and absf(wrapf(pose[piece.joint], -180, 180)) > HIGH:
			last = piece
		else:
			_place(piece, whole, body, head)
	if last:
		_place(last, whole, body, head)
	queue_redraw()


func _place(piece: PuppetRig.Piece, whole: Transform2D, body: Transform2D, head: Transform2D) -> void:
	if piece.kind == PuppetRig.Kind.HEAD:
		_add(piece, head, _worn(piece.name, face))
		return
	var turn := deg_to_rad(piece.rest + (pose[piece.joint] if piece.joint >= 0 else 0.0))
	var there := head if piece.on == PuppetRig.On.HEAD else body
	if piece.kind == PuppetRig.Kind.LEG:
		# The feet stay on the ground when the body bobs.
		there = whole.translated_local(Vector2(pose[HeroPose.HIP] + piece.spread * pose[HeroPose.APART], -pose[piece.second]))
	there = there.translated_local(piece.at)
	if piece.mirrored:
		there = there.scaled_local(Vector2(-1, 1))
	if piece.kind == PuppetRig.Kind.SKIRT:
		there = there * Transform2D(Vector2.RIGHT, Vector2(-pose[HeroPose.SKIRT], 1), Vector2.ZERO)
	there = there.rotated_local(turn)
	if piece.kind == PuppetRig.Kind.ARM:
		_add_arm(piece, there, _worn(piece.name, paws))
	else:
		_add(piece, there, piece.name)


func _worn(piece: StringName, wearing: String) -> StringName:
	var other := StringName(piece + wearing)
	return other if other in rig.sheet.cells else piece


func _add(piece: PuppetRig.Piece, there: Transform2D, cell: StringName) -> void:
	var from := rig.sheet.cells[cell]
	var start := _points.size()
	for corner: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]:
		_add_point(from, there, corner * from.size + (corner * 2 - Vector2.ONE) * PuppetSheet.LINE, piece.pivot * from.size)
	_corners.append_array([start, start + 1, start + 2, start, start + 2, start + 3])


func _add_point(from: Rect2, there: Transform2D, spot: Vector2, pivot: Vector2) -> void:
	_push(there * ((spot - pivot) / PuppetSheet.DETAIL), from.position + spot)


func _push(point: Vector2, spot: Vector2) -> void:
	var sheet_size := rig.sheet.picture.get_size()
	_points.append(point)
	_spots.append(spot / sheet_size)
	_ink_points.append(point)
	_ink_spots.append((spot + Vector2(0, sheet_size.y / 2)) / sheet_size)


## The sleeve and paw are one painting on a strip that bends.
func _add_arm(piece: PuppetRig.Piece, there: Transform2D, cell: StringName) -> void:
	var from := rig.sheet.cells[cell]
	var pivot := piece.pivot * from.size
	var full := from.size.y - pivot.y
	var top := -pivot.y - PuppetSheet.LINE
	var bend := deg_to_rad(pose[piece.second])
	var step := (full + PuppetSheet.LINE - top) / ARM_STEPS
	var start := _points.size()
	var middle := Vector2(0, top)
	var far := top
	var is_past_paw := false
	for i in ARM_STEPS + 1:
		var turned := bend * smoothstep(0, 1, (far / full - BEND_FROM) / BEND_OVER)
		var ahead := Vector2(-sin(turned), cos(turned))
		var side := Vector2(ahead.y, -ahead.x)
		if not is_past_paw and far >= full * PAW:
			is_past_paw = true
			var at := there * (middle / PuppetSheet.DETAIL)
			if piece.joint == HeroPose.ARM:
				paw = at
			else:
				paw_far = at
		for edge: float in [-PuppetSheet.LINE, from.size.x + PuppetSheet.LINE]:
			_push(there * ((middle + side * (edge - pivot.x)) / PuppetSheet.DETAIL), from.position + Vector2(edge, far + pivot.y))
		if i > 0:
			var here := start + i * 2
			_corners.append_array([here - 2, here - 1, here + 1, here - 2, here + 1, here])
		middle += ahead * step
		far += step


func _draw() -> void:
	if _points.is_empty():
		return
	var count := _points.size()
	var corners := _corners.duplicate()
	for corner in _corners:
		corners.append(corner + count)
	var points := _ink_points + _points
	var spots := _ink_spots + _spots
	var colors := PackedColorArray([Color.WHITE])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), corners, points, colors, spots, [], [], rig.sheet.picture.get_rid())
