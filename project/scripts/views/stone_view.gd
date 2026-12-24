class_name StoneView
extends Node2D
## One tower stone, the portal-egg that opens on it, and the Lumari that steps out.

const STONE := preload("res://assets/painted/battle/stone.webp")
const SPOT := preload("res://assets/painted/battle/spot.webp")
const SWIRL := preload("res://scenes/swirl.gdshader")
const EGG := preload("res://assets/painted/battle/egg.webp")
const EGGS: Array[Texture2D] = [
	preload("res://assets/painted/battle/egg-common.webp"),
	preload("res://assets/painted/battle/egg-rare.webp"),
	preload("res://assets/painted/battle/egg-epic.webp"),
	preload("res://assets/painted/battle/egg-legendary.webp"),
]
## Nobody knows the glow until the egg is this close to opening, in seconds.
const SECRET_UNTIL := 0.6
const STAND := Vector2(0, -16)

var battle: Battle
var index := 0
## True to show that she can tap it to hatch someone.
var glowing := false

var _spot := Art.sprite(SPOT)
var _plus := Art.label(72, 100)
var _egg: PosedSprite
var _view: TowerView


static func make(in_battle: Battle, for_index: int) -> StoneView:
	var view := StoneView.new()
	view.battle = in_battle
	view.index = for_index
	return view


func _ready() -> void:
	_spot.position.y = 12
	add_child(_spot)
	var stone := Art.sprite(STONE)
	stone.position.y = -2
	add_child(stone)
	_plus.text = "+"
	_plus.add_theme_color_override("font_color", Color("fff3a0"))
	_plus.position = Vector2(20, -170)
	_plus.z_index = 1
	add_child(_plus)


func _process(_delta: float) -> void:
	var tower := battle.tower_at(index)
	_spot.visible = glowing and not tower
	_spot.modulate = Color(1, 0.9, 0.5, 1.0 if GameState.calm else 0.65 + 0.35 * sin(Time.get_ticks_msec() / 180.0))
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
		_egg = PosedSprite.new()
		_egg.position = STAND
		var swirl := ShaderMaterial.new()
		swirl.shader = SWIRL
		swirl.set_shader_parameter("middle", Vector2(0.5, 0.52))
		swirl.set_shader_parameter("reach", Vector2(0.37, 0.36))
		swirl.set_shader_parameter("pace", 0.0 if GameState.calm else 3.0)
		_egg.material = swirl
		add_child(_egg)
	_egg.wear(EGG if tower.hatching_left > SECRET_UNTIL else EGGS[tower.glow], 1)
	_egg.rotation = 0.0 if GameState.calm else sin(Time.get_ticks_msec() / 60.0) * 0.08
