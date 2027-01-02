class_name SpotView
extends Node2D
## One place at the Academy: its picture as it stands now, its sign, whoever works there, and its bubble.

const SIGN := preload("res://assets/painted/small/sign.webp")
const SEED := preload("res://assets/painted/ui/bubble-seed.webp")
const SLEEP := preload("res://assets/painted/ui/bubble-sleep.webp")
const HAMMER := preload("res://assets/painted/ui/bubble-hammer.webp")
const SCAFFOLD := preload("res://assets/painted/academy/scaffold.webp")
const READY: Dictionary[StringName, Texture2D] = {
	&"glow_moss": preload("res://assets/painted/ui/bubble-glow-moss.webp"),
	&"star_sap": preload("res://assets/painted/ui/bubble-star-sap.webp"),
	&"moss_muffin": preload("res://assets/painted/ui/bubble-moss-muffin.webp"),
	&"glow_gear": preload("res://assets/painted/ui/bubble-glow-gear.webp"),
	&"star_sap_tea": preload("res://assets/painted/ui/bubble-star-sap-tea.webp"),
	&"moon_berry_tart": preload("res://assets/painted/ui/bubble-moon-berry-tart.webp"),
}
const CAKEYS: Array[Texture2D] = [
	preload("res://assets/painted/small/cakey-big.webp"), preload("res://assets/painted/small/cakey-little.webp")
]
const DUST: Array[Color] = [Color("e8dcc4"), Color("c9b48f"), Color.WHITE]
const TILE := AcademyWorld.TILE
const SIGN_STEP := Vector2(1.7, 0.2)
## Next to anything narrower than this the sign stands beside it, so it hides nothing.
const NARROW := 5
## Bubbles over tall buildings float above the door instead, where she can see them.
const HIGHEST_BUBBLE := 236.0
const BUBBLE_SIZE := 132.0 * AcademyWorld.LARGER
## The least a place takes up for a finger, about 64 on the screen.
const LEAST_AREA := 170.0
const KEEPER_SEES := 330.0
## Someone shorter than this has a smaller shadow.
const GROWN_UP := 200.0
## How far above the front edge of a plot its decoration stands.
const PLOT_SOIL := 26.0
## Grass grows at the foot of the beds and plots.
const TUFTED: Array[BuildingData.Job] = [BuildingData.Job.GROW, BuildingData.Job.PLOT]

## While she moves it, it floats this far up, and shows a little of what is under it, over everything around.
const LIFT := 26.0
const SEE_THROUGH := 0.72
const OVER_THINGS := 2

## Seconds the windows take to light up once she has mended a building.
const LIGHT_SEC := 1.5

## The wings of Floppy's Cottage. They come with its region, so never preload them.
const COTTAGE := &"cottage"
const COTTAGE_WINGS: Dictionary[String, String] = {
	"west": "res://assets/painted/academy/cottage-west-wing.webp",
	"east": "res://assets/painted/academy/cottage-east-wing.webp",
}
## The glow around the window of each, in pixels of its picture, reaching as far past the panes as the cottage's own do.
const WING_LIGHTS: Dictionary[String, Rect2] = {"west": Rect2(82, 145, 132, 160), "east": Rect2(27, 138, 132, 160)}
## How far a wing goes on behind the wall it is built against.
const WING_SEAM := 2.0

## How it squashes when she uses it.
const HOP := Vector2(1.08, 0.92)
## How high friends hop when they come to a bridge, in the world, and how long after each other.
const HOP_HEIGHT := 46.0
const HOP_SEC := 0.16
const HOP_AFTER_SEC := 0.07

var spot: Academy.Spot
## Floppy is at the door.
var is_near := false
## Its bubble waits while she moves things.
var is_quiet := false
## In the world, not in here, so it is drawn over everything.
var bubble := Art.sprite(SEED)

var _picture := Sprite2D.new()
var _sign: Sprite2D
var _scaffold: Sprite2D
## In its windows, once it is whole.
var _light: WarmLight
## Of the cottage: a picture for each side, shown once that wing is built.
var _wings: Dictionary[String, Sprite2D] = {}
## Where each stands, seen from the foot of the cottage, when nothing hops.
var _wings_at: Dictionary[Sprite2D, Vector2] = {}
var _wing_lights: Array[WarmLight] = []
## Where its shadow is, or null while she carries it.
var _shadows: ShadowsView
## What stands on a garden plot.
var _decoration: Sprite2D
var _keeper: Person
var _builders: Array[Person] = []
## Who stands beside a bridge while it is mended. Their usual figures hide until then.
var _friends: Array[Person] = []
var _parts: Array[Node] = []
## Where it and its parts stood when she lifted it.
var _stood: Dictionary[Node2D, Vector2] = {}
var _time := randf() * 10


static func make(for_spot: Academy.Spot) -> SpotView:
	var view := SpotView.new()
	view.spot = for_spot
	view.position = for_spot.data.foot * TILE
	return view


## The wings that are painted.
static func wing_pictures() -> Array[String]:
	var all: Array[String] = []
	for picture: String in COTTAGE_WINGS.values():
		if ResourceLoader.exists(picture):
			all.append(picture)
	return all


## Its other parts stand beside it, so Floppy can walk between them. Whoever takes it away takes them too.
func add_parts(things: Node2D, above: Node2D) -> Array[Node]:
	var parts: Array[Node] = [bubble]
	var data := spot.data
	# Whoever works inside has no place out here.
	if data.keeper_texture and data.keeper_at:
		_keeper = _person(data.keeper_texture, data.keeper_at)
		_keeper.waves_within = KEEPER_SEES
		things.add_child(_keeper)
		parts.append(_keeper)
	if not data.starts_built:
		_sign = Art.sprite(SIGN, 2)
		_sign.offset.y = -SIGN.get_height() / 2.0
		_sign.position = (data.door + SIGN_STEP) * TILE
		if data.footprint.size.x <= NARROW:
			_sign.position.x = (data.footprint.end.x + 0.8) * TILE
		if data.sign_at:
			_sign.position = data.sign_at * TILE
		var shadow := ContactShadow.make(SIGN.get_width() / 2.0)
		_sign.add_child(shadow)
		things.add_child(_sign)
		parts.append(_sign)
		if data.job != BuildingData.Job.LATER:
			for i in CAKEYS.size():
				var builder := _person(CAKEYS[i], data.foot + Vector2(-3.2 + 6.4 * i, 0.5), 2)
				builder.work = [0, 1]
				builder.work_sec = 0.32 + 0.06 * i
				things.add_child(builder)
				_builders.append(builder)
				parts.append(builder)
	for picture in data.friends:
		var friend := _person(picture, data.foot)
		friend.visible = GameState.gathering() == spot
		things.add_child(friend)
		_friends.append(friend)
		parts.append(friend)
	place_friends()
	if _keeper:
		_keeper.visible = not GameState.is_gathered(data.keeper_texture)
	bubble.scale *= AcademyWorld.LARGER
	bubble.hide()
	above.add_child(bubble)
	_parts = parts
	return parts


func _ready() -> void:
	Art.dress(_picture, spot.data.sprite_texture, spot.data.frames)
	Feet.stand(_picture)
	if spot.data.job in TUFTED and not spot.data.is_flat:
		Tufts.grow(_picture, Vector2i(spot.data.foot))
	if Feet.edge(_picture.texture, spot.data.frames):
		Tufts.grow_along(_picture, spot.data)
	if spot.data.lights:
		_light = WarmLight.hang(_picture, spot.data.lights, spot.data.light_strength)
		_light.lit = 1.0 if spot.stage == Academy.Stage.BUILT else 0.0
	if spot.data.id == COTTAGE:
		_add_wings()
	add_child(_picture)
	if spot.data.job == BuildingData.Job.PLOT:
		_decoration = Sprite2D.new()
		_decoration.position.y = -PLOT_SOIL
		add_child(_decoration)
	elif not spot.data.starts_built and spot.data.job != BuildingData.Job.LATER and not spot.data.is_flat:
		# One scaffolding for every building, stretched to fit. It would only hide a bridge.
		_scaffold = Art.sprite(SCAFFOLD)
		var wanted := Art.size(_picture.texture, spot.data.frames) * Vector2(1.02, 0.96)
		_scaffold.scale = wanted / SCAFFOLD.get_size()
		_scaffold.position.y = -wanted.y / 2
		add_child(_scaffold)


func _process(delta: float) -> void:
	_time += delta
	var data := spot.data
	if data.starts_built and data.job == BuildingData.Job.GROW:
		_picture.frame = 0 if not spot.is_planted else data.frames - 1 if spot.is_ripe() else mini(1 + int(spot.growth() * (data.frames - 2)), data.frames - 2)
	elif data.frames > 1:
		_picture.frame = 1 if spot.stage == Academy.Stage.BUILT else 0
	if _scaffold:
		_scaffold.visible = spot.stage == Academy.Stage.SCAFFOLD
	if _light:
		_light.lit = move_toward(_light.lit, 1, delta / LIGHT_SEC) if spot.stage == Academy.Stage.BUILT else 0.0
	for light in _wing_lights:
		light.lit = move_toward(light.lit, 1, delta / LIGHT_SEC) if spot.stage == Academy.Stage.BUILT else 0.0
	sync_wings()
	if _decoration:
		_show_decoration()
	if _sign:
		_sign.visible = spot.stage == Academy.Stage.CRACKED
		_sign.frame = 0 if GameState.academy.is_open(spot) or GameState.academy.is_mendable(spot) else 1
	if _keeper:
		_keeper.visible = not GameState.is_gathered(data.keeper_texture)
		_keeper.look_for(GameState.academy.walker.position * TILE)
	for builder in _builders:
		builder.visible = spot.stage == Academy.Stage.SCAFFOLD
	if _friends:
		_gather()
	_show_bubble()


## Behind the cottage, so its eaves lie over the seam.
func _add_wings() -> void:
	var texture := _picture.texture
	var frames := _picture.hframes
	var foot := Feet.of(texture)
	var middle := texture.get_width() / float(frames) / 2
	var walls := Feet.edge(texture, frames, frames - 1)
	for side in COTTAGE_WINGS:
		if not ResourceLoader.exists(COTTAGE_WINGS[side]):
			continue
		var picture: Texture2D = load(COTTAGE_WINGS[side])
		var wing := Art.sprite(picture)
		Feet.stand(wing)
		var wing_foot := Feet.of(picture)
		var wing_middle := picture.get_width() / 2.0
		if side == "west":
			wing.position.x = (foot.x - middle) * Art.unit(texture) - (wing_foot.y - wing_middle) * Art.unit(picture) + WING_SEAM
		else:
			wing.position.x = (foot.y - middle) * Art.unit(texture) - (wing_foot.x - wing_middle) * Art.unit(picture) - WING_SEAM
		var wing_walls := Feet.edge(picture)
		if walls and wing_walls:
			# The doorstep of the cottage is lower than its walls, and the wing is level with the wall beside it.
			wing.position.y = walls[0][0].y - wing_walls[-1][-1].y if side == "west" else walls[-1][-1].y - wing_walls[0][0].y
			Tufts.grow_along(wing, spot.data, 1, picture)
		var light := WarmLight.hang(wing, [WING_LIGHTS[side]], spot.data.light_strength)
		light.lit = 1.0 if spot.stage == Academy.Stage.BUILT else 0.0
		_wing_lights.append(light)
		wing.hide()
		add_child(wing)
		_wings[side] = wing
		_wings_at[wing] = wing.position
	sync_wings()


## Shows the wings she has built, each with its shadow.
func sync_wings() -> void:
	for side in _wings:
		var wing := _wings[side]
		var is_there := side in GameState.cottage.wings and spot.stage == Academy.Stage.BUILT
		if wing.visible == is_there:
			continue
		wing.visible = is_there
		if not _shadows:
			continue
		if is_there:
			_shadows.add(wing, position + _wings_at[wing])
		else:
			_shadows.drop(wing)


func _shown_wings() -> Array[Sprite2D]:
	var shown: Array[Sprite2D] = []
	for wing: Sprite2D in _wings.values():
		if wing.visible:
			shown.append(wing)
	return shown


## A building may stand where they would, now that she can move them.
func place_friends() -> void:
	for i in _friends.size():
		_friends[i].position = GameState.academy.way_near(spot.data.friends_at[i]) * TILE


## They are there at once, with a small hop, because some live far away.
func _gather() -> void:
	var is_time := GameState.gathering() == spot
	if is_time == _friends[0].visible:
		return
	place_friends()
	for i in _friends.size():
		_friends[i].visible = is_time
		if is_time and not GameState.calm:
			_hop_up(_friends[i], i * HOP_AFTER_SEC)


## Only the picture, so the shadow stays on the ground.
func _hop_up(friend: Person, wait: float) -> void:
	var stood := friend.offset.y
	var tween := friend.create_tween()
	tween.tween_interval(wait)
	tween.tween_property(friend, "offset:y", stood - HOP_HEIGHT / friend.scale.y, HOP_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(friend, "offset:y", stood, HOP_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Where the picture is, for tapping it. In the world.
func area() -> Rect2:
	var size := Art.size(_picture.texture, _picture.hframes)
	var all := Rect2(position - Vector2(size.x / 2, size.y), size).merge(Rect2(spot.data.door * TILE - Vector2.ONE * TILE, Vector2.ONE * TILE * 2))
	for wing in _shown_wings():
		all = all.merge(Rect2(position + wing.transform * wing.get_rect().position, Art.size(wing.texture)))
	var more := (Vector2.ONE * LEAST_AREA - all.size).max(Vector2.ZERO) / 2
	return all.grow_individual(more.x, more.y, more.x, more.y)


## Just above it, or above its door when it is tall.
func top() -> Vector2:
	var tall := HIGHEST_BUBBLE if spot.data.is_flat else minf(HIGHEST_BUBBLE, Art.size(_picture.texture).y)
	return spot.data.door * TILE + Vector2(0, -tall - 72)


## Its own shadow is drawn with everything else that stands still.
func cast(shadows: ShadowsView) -> void:
	if not spot.data.is_flat:
		_shadows = shadows
		shadows.add(_picture, position)
		for wing in _shown_wings():
			shadows.add(wing, position + _wings_at[wing])


func drop_shadow(shadows: ShadowsView) -> void:
	_shadows = null
	shadows.drop(_picture)
	for wing in _shown_wings():
		shadows.drop(wing)


## It and everything that belongs to it float this far from where they stand. Only a new view stands on the ground again.
func carry(by: Vector2) -> void:
	if _stood.is_empty():
		for part: Node2D in [self] + _parts:
			_stood[part] = part.position
			part.z_index += OVER_THINGS
			part.modulate.a *= SEE_THROUGH
	for part in _stood:
		part.position = _stood[part] + by + Vector2(0, -LIFT)


## Whoever takes it away takes these too.
func parts() -> Array[Node]:
	return _parts


func is_bubble_tapped(point: Vector2) -> bool:
	return bubble.visible and bubble.position.distance_to(point) < BUBBLE_SIZE / 2 * 1.2


func hop() -> void:
	for picture: Sprite2D in [_picture] + _shown_wings():
		var still := Vector2.ONE * Art.unit(picture.texture)
		var tween := create_tween()
		tween.tween_property(picture, "scale", still * HOP, 0.08)
		tween.tween_property(picture, "scale", still, 0.14)
		if picture == _picture:
			continue
		# It gives way to the cottage, so no gap opens between them.
		var stood := _wings_at[picture]
		var moves := create_tween()
		moves.tween_property(picture, "position", stood * HOP, 0.08)
		moves.tween_property(picture, "position", stood, 0.14)


func _show_decoration() -> void:
	var what := Catalog.decoration(spot.decoration)
	_decoration.visible = what != null
	if what and _decoration.texture != what.picture:
		Art.dress(_decoration, what.picture)
		_decoration.offset.y = -what.picture.get_height() / 2.0


func _show_bubble() -> void:
	var shown: Texture2D
	# These call her from further away.
	var is_waiting := false
	var job := spot.data.job
	if spot.stage != Academy.Stage.BUILT:
		job = BuildingData.Job.LATER
		if GameState.academy.is_open(spot):
			shown = HAMMER
			is_waiting = GameState.academy.can_rebuild(spot)
		elif GameState.academy.is_mendable(spot):
			shown = HAMMER
			is_waiting = GameState.academy.can_give(spot)
	match job:
		BuildingData.Job.GROW:
			if spot.is_ripe():
				shown = READY[spot.data.grows]
				is_waiting = true
			else:
				shown = SLEEP if spot.is_planted else SEED
		BuildingData.Job.MAKE:
			is_waiting = not spot.ready.is_empty()
			shown = READY[spot.ready[0]] if is_waiting else spot.data.bubble
		BuildingData.Job.LATER, BuildingData.Job.BRIDGE:
			pass
		_:
			shown = spot.data.bubble
	bubble.visible = shown != null and not is_quiet and (is_near or is_waiting)
	if not bubble.visible:
		return
	bubble.texture = shown
	var bounce := 0.0 if GameState.calm else absf(sin(_time * 3)) * -12
	bubble.position = top() + Vector2(0, bounce - 106)


static func _person(texture: Texture2D, at: Vector2, frames := Person.FRAMES) -> Person:
	var person := Person.make(texture, frames)
	person.position = at * TILE
	var shadow := ContactShadow.make(Person.SHADOW)
	# The picture it hangs from is made smaller, so this makes up for it. Little ones have a little shadow.
	shadow.scale *= minf(1, Art.size(texture, frames).y / GROWN_UP) / Art.unit(texture)
	person.add_child(shadow)
	return person
