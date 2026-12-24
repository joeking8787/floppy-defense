class_name SpotView
extends Node2D
## One place at the Academy: its picture as it stands now, its sign, whoever works there, and its bubble.

const SIGN := preload("res://assets/sprites/academy/sign.png")
const SEED := preload("res://assets/sprites/academy/bubble-seed.png")
const SLEEP := preload("res://assets/sprites/academy/bubble-sleep.png")
const HEART := preload("res://assets/sprites/academy/bubble-heart.png")
const READY: Dictionary[StringName, Texture2D] = {
	&"glow_moss": preload("res://assets/sprites/academy/bubble-glow-moss.png"),
	&"star_sap": preload("res://assets/sprites/academy/bubble-star-sap.png"),
	&"moss_muffin": preload("res://assets/sprites/academy/bubble-moss-muffin.png"),
}
const CAKEYS: Array[Texture2D] = [
	preload("res://assets/sprites/academy/cakey-big.png"), preload("res://assets/sprites/academy/cakey-little.png")
]
const DUST: Array[Color] = [Color("e8dcc4"), Color("c9b48f"), Color.WHITE]
const TILE := AcademyWorld.TILE
const SIGN_STEP := Vector2(1.7, 0.2)
## Next to anything narrower than this the sign stands beside it, so it hides nothing.
const NARROW := 5
## Bubbles over tall buildings float above the door instead, where she can see them.
const HIGHEST_BUBBLE := 72.0
const BUBBLE_SIZE := 112.0

var spot: Academy.Spot
## Floppy is at the door.
var is_near := false
## In the world, not in here, so it is drawn over everything.
var bubble := Art.sprite(SEED)

var _picture := Sprite2D.new()
var _sign: Sprite2D
var _builders: Array[PixelSprite] = []
var _time := randf() * 10


static func make(for_spot: Academy.Spot) -> SpotView:
	var view := SpotView.new()
	view.spot = for_spot
	view.position = for_spot.data.foot * TILE
	return view


## Its other parts stand beside it, so Floppy can walk between them.
func add_parts(things: Node2D, above: Node2D) -> void:
	var data := spot.data
	if data.keeper_texture:
		things.add_child(_person(data.keeper_texture, data.keeper_at))
	if not data.starts_built:
		_sign = Art.sprite(SIGN, 2)
		_sign.frame = 1 if data.job == BuildingData.Job.LATER else 0
		_sign.offset.y = -SIGN.get_height() / 2.0
		_sign.position = (data.door + SIGN_STEP) * TILE
		if data.footprint.size.x <= NARROW:
			_sign.position.x = (data.footprint.end.x + 0.8) * TILE
		things.add_child(_sign)
		if data.job != BuildingData.Job.LATER:
			for i in CAKEYS.size():
				var builder := _person(CAKEYS[i], data.foot + Vector2(-3.2 + 6.4 * i, 0.5), 3)
				builder.loop = [0, 1, 1, 2]
				builder.blinks = false
				things.add_child(builder)
				_builders.append(builder)
	bubble.hide()
	above.add_child(bubble)


func _ready() -> void:
	_picture.texture = spot.data.sprite_texture
	_picture.hframes = spot.data.frames
	_picture.scale = Art.PIXEL_SCALE
	_picture.offset.y = -spot.data.sprite_texture.get_height() / 2.0
	add_child(_picture)


func _process(delta: float) -> void:
	_time += delta
	var data := spot.data
	if data.job == BuildingData.Job.GROW:
		_picture.frame = 0 if not spot.is_planted else data.frames - 1 if spot.is_ripe() else 1 + int(spot.growth() * (data.frames - 2))
	elif data.frames > 1:
		_picture.frame = spot.stage
	if _sign:
		_sign.visible = spot.stage == Academy.Stage.CRACKED
	for builder in _builders:
		builder.visible = spot.stage == Academy.Stage.SCAFFOLD
	_show_bubble()


## Where the picture is, for tapping it. In the world.
func area() -> Rect2:
	var size := Vector2(_picture.texture.get_width() / float(_picture.hframes), _picture.texture.get_height()) * Art.PIXEL
	return Rect2(position - Vector2(size.x / 2, size.y), size).merge(Rect2(spot.data.door * TILE - Vector2.ONE * TILE, Vector2.ONE * TILE * 2))


## Just above it, or above its door when it is tall.
func top() -> Vector2:
	var tall := HIGHEST_BUBBLE if spot.data.is_flat else minf(HIGHEST_BUBBLE, _picture.texture.get_height())
	return spot.data.door * TILE + Vector2(0, -(tall + 18) * Art.PIXEL)


func is_bubble_tapped(point: Vector2) -> bool:
	return bubble.visible and bubble.position.distance_to(point) < BUBBLE_SIZE / 2 * 1.2


func hop() -> void:
	var tween := create_tween()
	tween.tween_property(_picture, "scale", Art.PIXEL_SCALE * Vector2(1.08, 0.92), 0.08)
	tween.tween_property(_picture, "scale", Art.PIXEL_SCALE, 0.14)


func _show_bubble() -> void:
	var shown: Texture2D
	# These call her from further away.
	var is_waiting := false
	match spot.data.job:
		BuildingData.Job.GROW:
			if spot.is_ripe():
				shown = READY[spot.data.grows]
				is_waiting = true
			else:
				shown = SLEEP if spot.is_planted else SEED
		BuildingData.Job.MAKE:
			is_waiting = not spot.ready.is_empty()
			shown = READY[spot.ready[0]] if is_waiting else spot.data.bubble
		BuildingData.Job.HOME:
			shown = HEART if spot.stage == Academy.Stage.BUILT else spot.data.bubble
			is_waiting = GameState.academy.can_rebuild(spot)
			if spot.stage == Academy.Stage.SCAFFOLD:
				shown = null
		BuildingData.Job.LATER:
			pass
		_:
			shown = spot.data.bubble
	bubble.visible = shown != null and (is_near or is_waiting)
	if not bubble.visible:
		return
	bubble.texture = shown
	var bounce := 0.0 if GameState.calm else Art.snap(absf(sin(_time * 3)) * -12)
	bubble.position = top() + Vector2(0, bounce - 60)


static func _person(texture: Texture2D, at: Vector2, frames := 4) -> PixelSprite:
	var person := PixelSprite.new()
	person.texture = texture
	person.hframes = frames
	person.scale = Art.PIXEL_SCALE
	person.offset.y = -texture.get_height() / 2.0
	person.position = at * TILE
	return person
