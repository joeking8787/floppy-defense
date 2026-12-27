class_name PortalView
extends Node2D
## A Blight Portal, and the Ward Pylon and its builders once it is placed. Its position is the middle of its foot.
## What is in here sorts with everyone who walks round it.

const PORTAL := preload("res://assets/painted/small/blight-portal.webp")
const SWIRL := preload("res://scenes/blight_swirl.gdshader")
const FRAMES := 2
const SHUT := 0
const OPEN := 1
## How far below the middle of its tile it stands.
const FOOT := 40.0
const SHADOW := 230.0
## How fast its magic turns, in turns each second.
const SLOW := 0.06
const FAST := 0.75
## Where the builders stand, seen from their pylon.
const PLACES: Array[Vector2] = [Vector2(-66, 14), Vector2(70, 22)]
const BUILDER_SIZE := ExpeditionWorld.FRIEND_SCALE
const BAR := Vector2(110, 14)
const BAR_LIFT := 214.0
const SPARKLES: Array[Color] = [PylonView.LIGHT_COLOR, Color.WHITE]

var pylon: WardPylon
## Where a hero has to be to place the pylon. Whoever makes this view puts it flat on the ground.
var ring := ReachRing.new()

var _picture := Art.sprite(PORTAL, FRAMES)
var _swirl := ShaderMaterial.new()
var _swirl_left := 0.0
var _turn := randf()
var _site: Site
var _builders: Array[Person] = []
var _bar := LittleBar.new()


## The pylon, dark at first and bright when it is done, and the ring that closes round its foot.
class Site:
	extends Node2D
	var pylon: WardPylon
	var _pylon_picture := Art.sprite(PylonView.PYLON, PylonView.FRAMES)
	var _halo := Art.sprite(PylonView.GLOW)

	func _ready() -> void:
		var shadow := Art.sprite(PylonView.SHADOW)
		shadow.modulate = Art.SHADE
		shadow.position.y = -4
		shadow.show_behind_parent = true
		add_child(shadow)
		_pylon_picture.scale *= StopView.PYLON_SIZE
		_pylon_picture.offset.y = -PylonView.PYLON.get_height() / 2.0
		add_child(_pylon_picture)
		_halo.position = PylonView.CRYSTAL * StopView.PYLON_SIZE
		_halo.scale *= 2.2
		add_child(_halo)

	func _process(_delta: float) -> void:
		var is_done := pylon.stage == WardPylon.Stage.SHUT
		_pylon_picture.frame = 0 if is_done else 1 if pylon.share() > 0.5 else 2
		_pylon_picture.position.y = PylonView.height() * StopView.PYLON_SIZE
		var breath := 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 500.0) * 0.06
		_halo.modulate = Color(PylonView.LIGHT_COLOR, 0.75 + breath if is_done else pylon.share() * 0.4)
		queue_redraw()

	func _draw() -> void:
		if pylon.is_building():
			StopView.draw_ring(self, pylon.share())


static func make(for_pylon: WardPylon, tile: float, reach: float) -> PortalView:
	var view := PortalView.new()
	view.pylon = for_pylon
	view.position = for_pylon.at * tile + Vector2(0, FOOT)
	view.ring.position = for_pylon.at * tile
	view.ring.radius = reach * tile
	view.ring.color = PylonView.LIGHT_COLOR
	return view


func _ready() -> void:
	y_sort_enabled = true
	_swirl.shader = SWIRL
	_picture.offset.y = -PORTAL.get_height() / 2.0
	var shadow := ContactShadow.make(SHADOW)
	shadow.scale /= Art.unit(PORTAL)
	_picture.add_child(shadow)
	add_child(_picture)


func _process(delta: float) -> void:
	var is_shut := pylon.stage == WardPylon.Stage.SHUT
	_picture.frame = SHUT if is_shut else OPEN
	_picture.material = null if is_shut else _swirl
	_swirl_left = 0.0 if is_shut else maxf(0, _swirl_left - delta)
	var glow := minf(1, _swirl_left / 0.3)
	if not GameState.calm:
		_turn = fposmod(_turn + lerpf(SLOW, FAST, glow) * delta, 1)
	_swirl.set_shader_parameter(&"turn", _turn * TAU)
	_swirl.set_shader_parameter(&"glow", glow)
	_bar.share = pylon.puff_share()
	_bar.color = Color("8fe07a") if pylon.puff_share() > 0.35 else Color("ffb84a")


## Someone steps out when this is over.
func swirl(seconds: float) -> void:
	_swirl_left = seconds


## The pylon appears where the rules put it, and Cakey and Cakey pop in beside it.
func build(tile: float) -> void:
	_site = Site.new()
	_site.pylon = pylon
	_site.position = pylon.stand * tile + Vector2(0, FOOT) - position
	add_child(_site)
	_bar.size = BAR
	_bar.position.y = -BAR_LIFT
	_bar.z_index = 1
	_site.add_child(_bar)
	for i in SpotView.CAKEYS.size():
		var builder := SpotView._person(SpotView.CAKEYS[i], Vector2.ZERO, 2)
		builder.position = _site.position + PLACES[i]
		builder.scale *= BUILDER_SIZE
		builder.work = [0, 1]
		builder.work_sec = 0.32 + 0.06 * i
		_builders.append(builder)
		add_child(builder)
		_puff(builder)


## Only a wobble. They are never hurt.
func wobble() -> void:
	if GameState.calm:
		return
	for builder in _builders:
		var tween := builder.create_tween()
		for turn: float in [0.14, -0.12, 0.07, 0]:
			tween.tween_property(builder, "rotation", turn, 0.08)


## The builders are off again in a puff of sparkles.
func send_off() -> void:
	for builder in _builders:
		_puff(builder)
		builder.queue_free()
	_builders.clear()
	_bar.hide()


## Where Seal-Light shines when it is done, in the parent's units.
func crystal() -> Vector2:
	return position + _site.position + PylonView.CRYSTAL * StopView.PYLON_SIZE


func _puff(builder: Person) -> void:
	var burst := Burst.make(builder.position + Vector2(0, -50), SPARKLES, 18)
	burst.z_index = 1
	add_child(burst)
