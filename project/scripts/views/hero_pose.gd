class_name HeroPose
## How a hero holds themselves at any moment, as one number for each joint: degrees, or units of the puppet for HIP, BOB
## and the lifts. A turn below zero swings something hanging forward, the way they look. PuppetRig has the pieces.
##
## A throw has a time below zero while they wind up and zero when the magic leaves the paw.

enum {
	HIP, BOB, LEAN, SQUASH, HEAD, EAR, EAR_FAR, LEG, LEG_FAR, LIFT, LIFT_FAR,
	ARM, ELBOW, ARM_FAR, ELBOW_FAR, SKIRT, TAIL, APART, COUNT,
}

## How a hero sends their magic: over the head like a ball, or both paws straight ahead with a kick back.
enum Throw { PITCH, BLAST }

## Seconds for two steps.
const CYCLE := 0.5
const TURNS: Array[int] = [ARM, ARM_FAR]
## From standing, through the wind-up, the throw, the follow-through and back. The arm goes all the way round to 360.
## Both paws draw a circle of light on the way, which is what reads as casting.
const THROWS: Dictionary[Throw, Array] = {
	Throw.PITCH: [
		[-0.26, {ARM: 0, ELBOW: -8, ELBOW_FAR: -8}],
		[-0.17, {ARM: 70, ELBOW: -20, ARM_FAR: -60, ELBOW_FAR: -30, LEAN: -8, HEAD: 6, EAR: 8, EAR_FAR: 8, SQUASH: 0.05, HIP: -8, LEG_FAR: -20, LIFT_FAR: 10, SKIRT: 0.06}],
		[-0.06, {ARM: 136, ELBOW: 26, ARM_FAR: -96, ELBOW_FAR: -4, LEAN: -17, HEAD: 13, EAR: -4, EAR_FAR: -2, SQUASH: -0.03, HIP: -14, LEG: 4, LEG_FAR: -62, LIFT_FAR: 34, SKIRT: 0.1, TAIL: 12}],
		[0.0, {ARM: 262, ELBOW: -14, ARM_FAR: 10, ELBOW_FAR: -20, LEAN: 16, HEAD: -10, EAR: -34, EAR_FAR: -36, SQUASH: -0.05, HIP: 22, LEG: 34, LEG_FAR: -36, SKIRT: -0.16, TAIL: -10}],
		[0.07, {ARM: 322, ELBOW: -26, ARM_FAR: 96, ELBOW_FAR: 16, LEAN: 33, HEAD: -24, EAR: 6, EAR_FAR: 4, SQUASH: 0.1, HIP: 34, BOB: -12, LEG: 48, LEG_FAR: -40, LIFT: 6, SKIRT: 0.14, TAIL: 14}],
		[0.17, {ARM: 330, ELBOW: -30, ARM_FAR: 88, ELBOW_FAR: 10, LEAN: 30, HEAD: -21, EAR: 14, EAR_FAR: 16, SQUASH: 0.08, HIP: 33, BOB: -11, LEG: 46, LEG_FAR: -38, LIFT: 6, SKIRT: 0.02}],
		[0.34, {ARM: 360, ELBOW: -8, ELBOW_FAR: -8}],
	],
	Throw.BLAST: [
		[-0.34, {ELBOW: -8, ELBOW_FAR: -8}],
		[-0.12, {ARM: 34, ELBOW: -118, ARM_FAR: 26, ELBOW_FAR: -104, LEAN: -10, HEAD: 9, SQUASH: 0.1, HIP: -16, LEG: 14, LEG_FAR: -10}],
		[-0.05, {ARM: 40, ELBOW: -122, ARM_FAR: 32, ELBOW_FAR: -108, LEAN: -13, HEAD: 11, SQUASH: 0.12, HIP: -20, LEG: 16, LEG_FAR: -12}],
		[0.0, {ARM: -88, ELBOW: -2, ARM_FAR: -92, ELBOW_FAR: -2, LEAN: 17, HEAD: -13, SQUASH: -0.05, HIP: 26, LEG: 30, LEG_FAR: -28}],
		[0.05, {ARM: -92, ELBOW: -2, ARM_FAR: -97, ELBOW_FAR: -2, LEAN: 13, HEAD: -10, SQUASH: -0.02, HIP: 22, LEG: 30, LEG_FAR: -26}],
		[0.12, {ARM: -116, ELBOW: -10, ARM_FAR: -128, ELBOW_FAR: -8, LEAN: -15, HEAD: 9, SQUASH: 0.03, HIP: -20, LEG: 12, LEG_FAR: -34, LIFT_FAR: 14}],
		[0.24, {ARM: -106, ELBOW: -14, ARM_FAR: -118, ELBOW_FAR: -12, LEAN: -12, HEAD: 7, SQUASH: 0.05, HIP: -20, LEG: 10, LEG_FAR: -22, LIFT_FAR: 4}],
		[0.5, {ELBOW: -8, ELBOW_FAR: -8}],
	],
}


static func blank() -> PackedFloat32Array:
	var pose := PackedFloat32Array()
	pose.resize(COUNT)
	return pose


static func stand(seconds: float) -> PackedFloat32Array:
	var pose := blank()
	var breath := sin(seconds * 3)
	pose[SQUASH] = -0.012 * breath
	pose[ARM] = 2 * breath
	pose[ARM_FAR] = -2 * breath
	pose[ELBOW] = -6
	pose[ELBOW_FAR] = -6
	pose[EAR] = 1.5 * sin(seconds * 3 - 0.8)
	pose[EAR_FAR] = 1.5 * sin(seconds * 3 - 1.1)
	pose[APART] = 1
	return pose


## `share` goes from 0 to 1 over two steps.
static func walk(share: float, view: PuppetRig.View) -> PackedFloat32Array:
	var pose := blank()
	var turn := share * TAU
	var swing := sin(turn)
	var other := cos(turn)
	var twice := cos(2 * turn)
	pose[BOB] = 2 + 6 * twice
	pose[EAR] = -6 - 5 * cos(2 * turn - 1.6)
	pose[EAR_FAR] = -6 - 5 * cos(2 * turn - 1.9)
	pose[SKIRT] = 0.07 * sin(turn - 0.6)
	pose[TAIL] = 8 * sin(2 * turn)
	if view == PuppetRig.View.SIDE:
		pose[APART] = 0.15
		pose[LEG] = -44 * swing
		pose[LEG_FAR] = 44 * swing
		pose[LIFT] = maxf(0, other) * 12 - 15 * swing * swing
		pose[LIFT_FAR] = maxf(0, -other) * 12 - 15 * swing * swing
		pose[LEAN] = 4 + 1.2 * twice
		pose[HEAD] = -3 - 1.5 * cos(2 * turn - 0.9)
		pose[ARM] = 44 * swing
		pose[ELBOW] = -28 - 22 * swing
		pose[ARM_FAR] = -44 * swing - 6
		pose[ELBOW_FAR] = -28 + 22 * swing
	else:
		# Towards us or away: the legs come up in turn, the body sways over the one that stands.
		pose[LIFT] = maxf(0, swing) * 26
		pose[LIFT_FAR] = maxf(0, -swing) * 26
		pose[LEAN] = 3.2 * swing
		pose[HEAD] = -2.2 * sin(turn - 0.4)
		pose[ARM] = 7 + 9 * swing
		pose[ARM_FAR] = 7 - 9 * swing
		pose[ELBOW] = -10 - 16 * maxf(0, -swing)
		pose[ELBOW_FAR] = -10 - 16 * maxf(0, swing)
		pose[EAR_FAR] = -pose[EAR]
	return pose


## Both arms up and a hop, seen from the front.
static func cheer(share: float) -> PackedFloat32Array:
	var pose := blank()
	var up := absf(sin(share * TAU))
	pose[BOB] = up * 60
	pose[SQUASH] = 0.07 - 0.12 * up
	pose[ARM] = 118 + 14 * up
	pose[ARM_FAR] = 118 + 14 * up
	pose[ELBOW] = 12
	pose[ELBOW_FAR] = 12
	pose[LEG] = 10 * up
	pose[LEG_FAR] = -10 * up
	pose[LIFT] = up * 60
	pose[LIFT_FAR] = up * 60
	pose[EAR] = 14 * up - 6
	pose[EAR_FAR] = 6 - 14 * up
	return pose


static func throw_starts(kind: Throw) -> float:
	return THROWS[kind][0][0]


static func throw_ends(kind: Throw) -> float:
	return THROWS[kind][-1][0]


static func throw(kind: Throw, seconds: float) -> PackedFloat32Array:
	var keys := THROWS[kind]
	var next := 1
	while next < keys.size() - 1 and seconds > keys[next][0]:
		next += 1
	var before: Array = keys[next - 1]
	var after: Array = keys[next]
	var share := smoothstep(0, 1, inverse_lerp(before[0], after[0], seconds))
	var pose := blank()
	pose[APART] = 1
	for joint in APART:
		pose[joint] = lerpf(before[1].get(joint, 0.0), after[1].get(joint, 0.0), share)
	return pose


## On the way from one pose to another. An arm takes the short way round.
static func between(from: PackedFloat32Array, to: PackedFloat32Array, share: float) -> PackedFloat32Array:
	var pose := to.duplicate()
	for joint in COUNT:
		var start := from[joint]
		if joint in TURNS:
			start = to[joint] + wrapf(start - to[joint], -180, 180)
		pose[joint] = lerpf(start, to[joint], share)
	return pose
