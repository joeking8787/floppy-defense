class_name PuppetRig
## How the painted pieces of each hero hang together. A hero is in units of their own, with their feet at zero, up is
## negative, and they look to the right. Floppy stands 610 tall. Shoulders sit in the armholes painted on the bodies.

enum View { SIDE, FRONT, BACK }

## What a piece follows: the ground, the body, which leans about the hips, or the head.
enum On { FEET, BODY, HEAD }

## How a piece moves. An arm bends in a curve, so no elbow shows.
enum Kind { PLAIN, HEAD, LEG, ARM, SKIRT }


class Piece:
	var kind := Kind.PLAIN
	var on := On.BODY
	var name: StringName
	var at: Vector2
	## The point of the painting that sits there, as a share of its size.
	var pivot: Vector2
	## Which joint turns it, or -1.
	var joint := -1
	## The joint that lifts a leg or bends an arm.
	var second := -1
	var mirrored := false
	## Degrees it hangs turned at rest.
	var rest := 0.0
	## Drawn over everything else while it is held up high.
	var rises := false
	## How far feet together and feet apart are from each other.
	var spread := 0.0

	static func make(piece: StringName, where: Vector2, point: Vector2, joined := -1, follows := On.BODY) -> Piece:
		var made := Piece.new()
		made.name = piece
		made.at = where
		made.pivot = point
		made.joint = joined
		made.on = follows
		return made

	static func head(piece: StringName, where: Vector2, point: Vector2) -> Piece:
		var made := make(piece, where, point, HeroPose.HEAD)
		made.kind = Kind.HEAD
		return made

	static func leg(piece: StringName, where: Vector2, point: Vector2, is_far: bool, apart := 0.0) -> Piece:
		var made := make(piece, where, point, HeroPose.LEG_FAR if is_far else HeroPose.LEG, On.FEET)
		made.kind = Kind.LEG
		made.second = HeroPose.LIFT_FAR if is_far else HeroPose.LIFT
		made.spread = apart
		return made

	static func arm(piece: StringName, where: Vector2, is_far: bool, turned := 0.0, flipped := false) -> Piece:
		var made := make(piece, where, Vector2(0.47, 0.115), HeroPose.ARM_FAR if is_far else HeroPose.ARM)
		made.kind = Kind.ARM
		made.second = HeroPose.ELBOW_FAR if is_far else HeroPose.ELBOW
		made.rest = turned
		made.mirrored = flipped
		return made

	func over_all() -> Piece:
		rises = true
		return self

	func as_skirt() -> Piece:
		kind = Kind.SKIRT
		return self


var sheet: PuppetSheet
## In the order they are drawn, for each way the hero can face.
var views: Dictionary[View, Array] = {}
## How much larger than Floppy.
var size := 1.0
## What the body leans about.
var hips := -100.0
## Units of the world for one of the puppet's.
var scale := 240.0 / 610


static func of(id: StringName) -> PuppetRig:
	match id:
		&"gregory": return gregory()
		&"sydney": return sydney()
	return floppy()


static func floppy() -> PuppetRig:
	var rig := PuppetRig.new()
	rig.sheet = preload("res://data/puppets/floppy.tres")
	rig.hips = -88
	rig.views[View.SIDE] = [
		Piece.make(&"side-tail", Vector2(-88, -148), Vector2(0.7, 0.5), HeroPose.TAIL),
		Piece.arm(&"side-arm", Vector2(34, -234), true),
		Piece.leg(&"side-leg", Vector2(4, -112), Vector2(0.42, 0.16), true, 18),
		Piece.leg(&"side-leg", Vector2(0, -112), Vector2(0.42, 0.16), false, -14),
		Piece.make(&"side-skirt", Vector2(0, -188), Vector2(0.49, 0.3)).as_skirt(),
		Piece.make(&"side-body", Vector2(0, -186), Vector2(0.5, 0.77)),
		Piece.make(&"side-ear-far", Vector2(-12, -150), Vector2(0.62, 0.9), HeroPose.EAR_FAR, On.HEAD),
		Piece.arm(&"side-arm", Vector2(-25, -237), false).over_all(),
		Piece.head(&"side-head", Vector2(2, -272), Vector2(0.5, 0.93)),
		Piece.make(&"side-ear-near", Vector2(-44, -150), Vector2(0.85, 0.92), HeroPose.EAR, On.HEAD),
	]
	rig.views[View.FRONT] = [
		Piece.leg(&"front-leg-left", Vector2(-44, -112), Vector2(0.55, 0.12), false),
		Piece.leg(&"front-leg-right", Vector2(44, -112), Vector2(0.45, 0.12), true),
		Piece.arm(&"front-arm", Vector2(-72, -240), false, 22),
		Piece.arm(&"front-arm", Vector2(72, -240), true, 22, true),
		Piece.make(&"front-skirt", Vector2(0, -186), Vector2(0.5, 0.1)).as_skirt(),
		Piece.make(&"front-body", Vector2(0, -174), Vector2(0.5, 0.97)),
		Piece.make(&"front-ear-left", Vector2(-44, -150), Vector2(0.8, 0.93), HeroPose.EAR, On.HEAD),
		Piece.make(&"front-ear-right", Vector2(44, -150), Vector2(0.2, 0.93), HeroPose.EAR_FAR, On.HEAD),
		Piece.head(&"front-head", Vector2(0, -268), Vector2(0.5, 0.96)),
	]
	rig.views[View.BACK] = [
		Piece.leg(&"back-leg", Vector2(-44, -112), Vector2(0.55, 0.12), false),
		_mirrored(Piece.leg(&"back-leg", Vector2(44, -112), Vector2(0.55, 0.12), true)),
		Piece.arm(&"back-arm", Vector2(-72, -240), false, 4),
		Piece.arm(&"back-arm", Vector2(72, -240), true, 4, true),
		Piece.make(&"back-skirt", Vector2(0, -186), Vector2(0.5, 0.1)).as_skirt(),
		Piece.make(&"back-body", Vector2(0, -174), Vector2(0.5, 0.97)),
		Piece.make(&"back-ear-left", Vector2(-44, -140), Vector2(0.6, 0.93), HeroPose.EAR, On.HEAD),
		Piece.make(&"back-ear-right", Vector2(44, -140), Vector2(0.4, 0.93), HeroPose.EAR_FAR, On.HEAD),
		Piece.make(&"back-tail", Vector2(0, -128), Vector2(0.5, 0.5), HeroPose.TAIL),
		Piece.head(&"back-head", Vector2(0, -268), Vector2(0.5, 0.96)),
	]
	return rig


static func gregory() -> PuppetRig:
	var rig := PuppetRig.new()
	rig.sheet = preload("res://data/puppets/gregory.tres")
	rig.size = 1.13
	rig.hips = -170
	rig.views[View.SIDE] = [
		Piece.arm(&"side-arm", Vector2(66, -322), true),
		Piece.leg(&"side-leg", Vector2(20, -198), Vector2(0.5, 0.12), true, 26),
		Piece.leg(&"side-leg", Vector2(-4, -198), Vector2(0.5, 0.12), false, -26),
		Piece.make(&"side-body", Vector2(-3, -110), Vector2(0.5, 1)),
		Piece.head(&"side-head", Vector2(18, -376), Vector2(0.5, 0.94)),
		Piece.arm(&"side-arm", Vector2(-62, -318), false).over_all(),
	]
	rig.views[View.FRONT] = [
		Piece.leg(&"front-leg-left", Vector2(-58, -205), Vector2(0.55, 0.12), false),
		Piece.leg(&"front-leg-right", Vector2(58, -205), Vector2(0.45, 0.12), true),
		Piece.arm(&"front-arm", Vector2(-104, -332), false, 14),
		Piece.arm(&"front-arm", Vector2(104, -332), true, 14, true),
		Piece.make(&"front-body", Vector2(0, -98), Vector2(0.5, 1)),
		Piece.head(&"front-head", Vector2(0, -366), Vector2(0.5, 0.98)),
	]
	rig.views[View.BACK] = [
		Piece.leg(&"back-leg", Vector2(-58, -205), Vector2(0.5, 0.12), false),
		_mirrored(Piece.leg(&"back-leg", Vector2(58, -205), Vector2(0.5, 0.12), true)),
		Piece.arm(&"back-arm", Vector2(-108, -332), false, 6),
		Piece.arm(&"back-arm", Vector2(108, -332), true, 6, true),
		Piece.head(&"back-head", Vector2(0, -372), Vector2(0.5, 0.97)),
		Piece.make(&"back-body", Vector2(0, -98), Vector2(0.5, 1)),
	]
	return rig


static func sydney() -> PuppetRig:
	var rig := PuppetRig.new()
	# Not preloaded: most of the time she isn't on screen.
	rig.sheet = load("res://data/puppets/sydney.tres")
	rig.hips = -100
	rig.views[View.SIDE] = [
		_turned(Piece.make(&"side-wing", Vector2(-20, -258), Vector2(0.97, 0.56), HeroPose.EAR_FAR), -22),
		Piece.make(&"side-tail", Vector2(-40, -92), Vector2(0.86, 0.42), HeroPose.TAIL),
		Piece.arm(&"side-arm", Vector2(38, -262), true),
		Piece.leg(&"side-leg", Vector2(24, -106), Vector2(0.48, 0.16), true, 18),
		Piece.leg(&"side-leg", Vector2(10, -106), Vector2(0.48, 0.16), false, -14),
		Piece.make(&"side-skirt", Vector2(8, -205), Vector2(0.5, 0.16)).as_skirt(),
		Piece.make(&"side-body", Vector2(8, -178), Vector2(0.5, 0.97)),
		_turned(Piece.make(&"side-wing", Vector2(-44, -252), Vector2(0.97, 0.56), HeroPose.EAR), -46),
		Piece.arm(&"side-arm", Vector2(-20, -260), false).over_all(),
		Piece.head(&"side-head", Vector2(10, -296), Vector2(0.45, 0.97)),
	]
	rig.views[View.FRONT] = [
		Piece.leg(&"front-leg-left", Vector2(-42, -118), Vector2(0.55, 0.14), false),
		Piece.leg(&"front-leg-right", Vector2(42, -118), Vector2(0.45, 0.14), true),
		Piece.make(&"front-body", Vector2(0, -34), Vector2(0.475, 1)),
		Piece.arm(&"front-arm", Vector2(-92, -256), false, 20),
		Piece.arm(&"front-arm", Vector2(92, -256), true, 20, true),
		Piece.head(&"front-head", Vector2(0, -296), Vector2(0.5, 0.99)),
	]
	rig.views[View.BACK] = [
		Piece.leg(&"back-leg", Vector2(-42, -118), Vector2(0.5, 0.14), false),
		_mirrored(Piece.leg(&"back-leg", Vector2(42, -118), Vector2(0.5, 0.14), true)),
		Piece.arm(&"back-arm", Vector2(-80, -268), false, 10),
		Piece.arm(&"back-arm", Vector2(80, -268), true, 10, true),
		Piece.make(&"back-body", Vector2(0, -20), Vector2(0.52, 1)),
		Piece.head(&"back-head", Vector2(0, -292), Vector2(0.5, 0.98)),
	]
	return rig


static func _turned(piece: Piece, degrees: float) -> Piece:
	piece.rest = degrees
	return piece


static func _mirrored(piece: Piece) -> Piece:
	piece.mirrored = true
	return piece
