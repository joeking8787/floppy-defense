extends Node2D
## Switches between the title, the grove, the Academy, the inside of its buildings and Expeditions. Its camera keeps the 1180 x 820 design area centred.

const GROVE := preload("res://scenes/grove_world.tscn")
const ACADEMY := preload("res://scenes/academy_world.tscn")
const EXPEDITION := preload("res://scenes/expedition_world.tscn")
const HOME := preload("res://scenes/home_world.tscn")
const INTERIOR := preload("res://scenes/interior_world.tscn")
const FADE_SEC := 0.3

var _world: Node2D

@onready var _title: Node2D = $TitleScreen
@onready var _camera: Camera2D = $Camera
@onready var _curtain: ColorRect = $Curtain/Shade


func _ready() -> void:
	_title.play_pressed.connect(_show_academy)


## The Academy's timers run while she plays, wherever she is.
func _process(delta: float) -> void:
	if _world:
		GameState.academy.step(minf(delta, Catalog.balance.max_step_sec))


func _show_grove() -> void:
	var world := GROVE.instantiate()
	world.academy_pressed.connect(_cross_to.bind(_show_academy))
	_show_world(world)
	_camera.make_current()


func _show_academy() -> void:
	var world := ACADEMY.instantiate()
	world.grove_pressed.connect(_cross_to.bind(_show_grove))
	world.expedition_pressed.connect(_cross_to.bind(_show_expedition))
	world.title_pressed.connect(_cross_to.bind(_show_title))
	world.home_pressed.connect(_cross_to.bind(_show_home))
	world.interior_pressed.connect(func(building: StringName) -> void: _cross_to(_show_interior.bind(building)))
	_show_world(world)


func _show_home() -> void:
	var world := HOME.instantiate()
	world.academy_pressed.connect(_cross_to.bind(_leave_home))
	world.title_pressed.connect(_cross_to.bind(_show_title))
	_show_world(world)
	_camera.make_current()


func _leave_home() -> void:
	_leave_building(&"cottage")


func _show_interior(building: StringName) -> void:
	var world := INTERIOR.instantiate()
	world.building = building
	world.academy_pressed.connect(func() -> void: _cross_to(_leave_building.bind(building, world.guide)))
	world.title_pressed.connect(_cross_to.bind(_show_title))
	_show_world(world)


## She comes out of the door where the building stands now. The Quest Book may have shown her a place to go on to.
func _leave_building(building: StringName, guide: Academy.Spot = null) -> void:
	var walker := GameState.academy.walker
	walker.stop()
	walker.position = GameState.academy.spot(building).data.door
	_show_academy()
	(_world as AcademyWorld).guide = guide


## Everything starts over, so nothing of this game is left when she picks another.
func _show_title() -> void:
	SaveManager.leave_game()
	get_tree().reload_current_scene()


func _show_expedition() -> void:
	var world := EXPEDITION.instantiate()
	world.academy_pressed.connect(_cross_to.bind(_show_academy))
	world.again_pressed.connect(_cross_to.bind(_show_expedition))
	_show_world(world)


func _show_world(world: Node2D) -> void:
	if _world:
		_world.queue_free()
	_world = world
	add_child(world)
	# Behind the title while that fades.
	move_child(world, 1)


## Darkens the screen while one world makes way for the other.
func _cross_to(show_next: Callable) -> void:
	if _curtain.visible:
		return
	EventBus.progress_made.emit()
	_curtain.modulate.a = 0
	_curtain.show()
	var tween := create_tween()
	tween.tween_property(_curtain, "modulate:a", 1.0, FADE_SEC)
	tween.tween_callback(show_next)
	# Loading a song holds the game up for a moment, so it stays dark until that is done.
	tween.tween_callback(
		func() -> void:
			if Music.is_changing():
				tween.pause()
				Music.changed.connect(tween.play, CONNECT_ONE_SHOT)
	)
	tween.tween_interval(0.1)
	tween.tween_property(_curtain, "modulate:a", 0.0, FADE_SEC)
	tween.tween_callback(_curtain.hide)
