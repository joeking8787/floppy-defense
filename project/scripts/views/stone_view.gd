class_name StoneView
extends Node2D
## One tower stone, the portal-egg that opens on it, and the Lumari that steps out.

const STONE := preload("res://assets/sprites/tower-stone.png")
const SPOT := preload("res://assets/sprites/spot-open.png")
const EGG := preload("res://assets/sprites/egg.png")
const EGGS: Array[Texture2D] = [
	preload("res://assets/sprites/egg-common.png"),
	preload("res://assets/sprites/egg-rare.png"),
	preload("res://assets/sprites/egg-epic.png"),
	preload("res://assets/sprites/egg-legendary.png"),
]
## Nobody knows the glow until the egg is this close to opening, in seconds.
const SECRET_UNTIL := 0.6
const STAND := Vector2(0, -24)

var battle: Battle
var index := 0
## True to show that she can tap it to hatch someone.
var glowing := false

var _spot := Art.sprite(SPOT)
var _plus := Art.label(72, 100)
var _egg: PixelSprite
var _view: TowerView


static func make(in_battle: Battle, for_index: int) -> StoneView:
	var view := StoneView.new()
	view.battle = in_battle
	view.index = for_index
	return view


func _ready() -> void:
	add_child(Art.sprite(STONE))
	add_child(_spot)
	_plus.text = "+"
	_plus.add_theme_color_override("font_color", Color("fff3a0"))
	_plus.position = Vector2(20, -170)
	_plus.z_index = 1
	add_child(_plus)


func _process(_delta: float) -> void:
	var tower := battle.tower_at(index)
	_spot.visible = glowing and not tower
	_spot.modulate.a = 1.0 if GameState.calm else 0.65 + 0.35 * sin(Time.get_ticks_msec() / 180.0)
	_plus.visible = tower != null and _view != null and tower.grow_price() > 0 and battle.stardust >= tower.grow_price()
	if _view and _view.tower != tower:
		_view.queue_free()
		_view = null
	_show_egg(tower)
	if tower and not _view and tower.hatching_left <= 0:
		_view = TowerView.make(tower)
		_view.position = STAND
		if tower.grip:
			_view.post = (tower.grip.at - battle.stones[index]) * GroveWorld.TILE
		add_child(_view)
		move_child(_plus, -1)
	if _view and tower.grip:
		_view.is_called = not battle.in_reach(battle.stones[index], tower.kind.reach, false).is_empty()


func tower_view() -> TowerView:
	return _view


func _show_egg(tower: Tower) -> void:
	if not tower or tower.hatching_left <= 0:
		if _egg:
			_egg.queue_free()
			_egg = null
		return
	if not _egg:
		_egg = PixelSprite.new()
		_egg.hframes = 4
		_egg.loop = [0, 1, 2, 3]
		_egg.blinks = false
		_egg.scale = Art.PIXEL_SCALE
		add_child(_egg)
	_egg.texture = EGG if tower.hatching_left > SECRET_UNTIL else EGGS[tower.glow]
	var wobble := 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 40.0) * 8
	_egg.position = Vector2(Art.snap(wobble), -72)
