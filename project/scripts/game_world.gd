extends Node2D
## Shows the forest paths and handles dragging Familiars. The rules live in Defense.

const TRAY_SLOT := 112.0
const TRAY_HEIGHT := 132.0
const TRAY_SCALE := 0.92
## How far above the finger a dragged Familiar floats, so it can be seen.
const DRAG_LIFT := Vector2(0, -46)
## How many spaces of the path it takes to curve out of the portal.
const PORTAL_CURVE := 0.8
const NO_FINGER := -1
const PLACE_COLORS: Array[Color] = [Color.WHITE, Color("d3f0a0")]
const WELCOME_COLORS: Array[Color] = [Color("ffe27a"), Color.WHITE]

var _defense: Defense
var _familiar_views: Dictionary[Defense.Placed, FamiliarView] = {}
var _corrupted_views: Dictionary[Defense.Corrupted, CorruptedView] = {}
var _flying_home := 0
var _held: FamiliarView
var _finger := NO_FINGER
var _portal_pulse: Tween
var _hop: Tween

@onready var _board: Board = $Board
@onready var _portal: Sprite2D = $Portal
@onready var _portal_scale := _portal.scale
@onready var _floppy: Sprite2D = $Floppy
@onready var _floppy_y := _floppy.position.y
## Friends land at Floppy's open hand.
@onready var _home: Vector2 = $Home.position
@onready var _tray: Node2D = $Tray
@onready var _tray_panel: Panel = $Tray/Panel
@onready var _hint: Label = $Tray/Hint
@onready var _tray_empty: Label = $Tray/Empty
@onready var _familiars: Node2D = $Familiars
@onready var _corrupted: Node2D = $Corrupted
@onready var _effects: Node2D = $Effects
@onready var _count: Label = $Count/Label
@onready var _toast: Label = $Toast
@onready var _sounds: Sounds = $Sounds


func _ready() -> void:
	_defense = GameState.defense
	_defense.arrived.connect(_on_arrived)
	_defense.sparkle_sent.connect(_on_sparkle_sent)
	_defense.sparkle_landed.connect(func(target: Defense.Corrupted) -> void: _corrupted_views[target].squash())
	_defense.cleansed.connect(_on_cleansed)
	_defense.returned.connect(_on_returned)
	for familiar: Defense.Placed in _defense.tray + _defense.familiars:
		var view := FamiliarView.make(familiar)
		view.position = _tray.position
		_familiar_views[familiar] = view
		_familiars.add_child(view)
	for familiar in _defense.familiars:
		_settle(_familiar_views[familiar])
	_hint.visible = _defense.familiars.is_empty()
	_arrange_tray()
	_show_count()
	_announce_offline()


func _process(delta: float) -> void:
	_defense.step(minf(delta, Catalog.balance.max_step_sec))
	for target in _corrupted_views:
		_corrupted_views[target].position = _drift_point(target)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := make_input_local(event) as InputEventScreenTouch
		if touch.pressed:
			_pick_up(touch.position, touch.index)
		elif touch.index == _finger:
			_let_go(Defense.NOWHERE if touch.canceled else _board.space_at(touch.position))
	elif event is InputEventScreenDrag and event.index == _finger:
		_carry((make_input_local(event) as InputEventScreenDrag).position)


## A finger that leaves the app never reports being lifted.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _held:
		_let_go(Defense.NOWHERE)


func _pick_up(point: Vector2, finger: int) -> void:
	if _held:
		return
	var familiar := _familiar_under(point)
	if not familiar:
		return
	_finger = finger
	_held = _familiar_views[familiar]
	_held.stop_gliding()
	_held.z_index = 30
	_held.scale = Vector2.ONE * 1.12
	_board.show_open_spaces(_defense)
	_carry(point)


func _carry(point: Vector2) -> void:
	_held.position = point + DRAG_LIFT
	var space := _board.space_at(point)
	_board.aim(space if _defense.can_place(space) else Defense.NOWHERE, _held.familiar.data)


## Ends a drag. The Familiar settles wherever the rules say it is now.
func _let_go(space: Vector2i) -> void:
	var view := _held
	_held = null
	_finger = NO_FINGER
	_board.stop_aiming()
	var placed := _defense.place(view.familiar, space)
	if view.familiar.space != Defense.NOWHERE:
		_settle(view)
	else:
		view.z_index = 0
	_arrange_tray()
	if placed:
		_hint.hide()
		_sounds.place()
		_effects.add_child(Burst.make(_board.center_of(space) + Vector2(0, 20), PLACE_COLORS, 9))
		EventBus.familiar_placed.emit()


func _settle(view: FamiliarView) -> void:
	view.z_index = view.familiar.space.y
	view.glide_to(_board.center_of(view.familiar.space), 1.0)


func _familiar_under(point: Vector2) -> Defense.Placed:
	if absf(point.y - _tray.position.y) <= TRAY_HEIGHT / 2:
		for i in _defense.tray.size():
			if absf(point.x - _tray_point(i).x) <= TRAY_SLOT / 2:
				return _defense.tray[i]
		return null
	return _defense.familiar_at(_board.space_at(point))


func _tray_point(index: int) -> Vector2:
	return _tray.position + Vector2((index - (_defense.tray.size() - 1) / 2.0) * TRAY_SLOT, 0)


func _arrange_tray() -> void:
	for i in _defense.tray.size():
		var view := _familiar_views[_defense.tray[i]]
		if view != _held:
			view.glide_to(_tray_point(i), TRAY_SCALE)
	_tray_empty.visible = _defense.tray.is_empty()
	_tray_panel.size.x = maxf(4, _defense.tray.size()) * TRAY_SLOT + 60
	_tray_panel.position.x = -_tray_panel.size.x / 2


## Where a corrupted Familiar is drawn: it curves out of the portal onto its own path.
func _drift_point(target: Defense.Corrupted) -> Vector2:
	var left := clampf(target.x - (Defense.COLS - PORTAL_CURVE), 0, PORTAL_CURVE) / PORTAL_CURVE
	var on_path := _board.point_on_path(target.row, target.x)
	return on_path.lerp(_portal.position, left * left)


func _on_arrived(target: Defense.Corrupted) -> void:
	var view := CorruptedView.make(target)
	view.position = _drift_point(target)
	_corrupted_views[target] = view
	_corrupted.add_child(view)
	if _portal_pulse:
		_portal_pulse.kill()
	_portal_pulse = create_tween()
	_portal_pulse.tween_property(_portal, "scale", _portal_scale * 1.05, 0.16)
	_portal_pulse.tween_property(_portal, "scale", _portal_scale, 0.16)


func _on_sparkle_sent(familiar: Defense.Placed, target: Defense.Corrupted) -> void:
	var from := _familiar_views[familiar]
	var to := _corrupted_views[target]
	var data := familiar.data
	from.bounce()
	_sounds.sparkle()
	var sparkle := Sprite2D.new()
	sparkle.texture = data.sparkle_texture
	sparkle.scale = Art.fit(data.sparkle_texture, Vector2.ONE * data.sparkle_size)
	var start := from.position + Vector2(30, -8)
	sparkle.position = start
	_effects.add_child(sparkle)
	var aim := [to.position]
	var fly := func(t: float) -> void:
		if is_instance_valid(to):
			aim[0] = to.position
		sparkle.position = start.lerp(aim[0], t) + Vector2(0, -sin(t * PI) * 26)
		sparkle.rotation = t * 3
	var tween := create_tween()
	tween.tween_method(fly, 0.0, 1.0, Catalog.balance.sparkle_flight_sec)
	tween.tween_callback(
		func() -> void:
			_effects.add_child(Burst.make(sparkle.position, data.sparkle_colors, 5))
			sparkle.queue_free()
	)


func _on_returned(target: Defense.Corrupted) -> void:
	_corrupted_views[target].fade_away()
	_corrupted_views.erase(target)


func _on_cleansed(target: Defense.Corrupted) -> void:
	var view := _corrupted_views[target]
	_corrupted_views.erase(target)
	_flying_home += 1
	_sounds.cleanse()
	view.reached_home.connect(_on_reached_home.bind(target.data.id))
	view.cleanse(_home)


func _on_reached_home(kind: StringName) -> void:
	_flying_home -= 1
	_show_count()
	_sounds.welcome()
	_effects.add_child(Burst.make(_home, WELCOME_COLORS, 10))
	EventBus.friend_welcomed.emit(kind)
	if _hop and _hop.is_running():
		return
	_hop = create_tween().set_trans(Tween.TRANS_SINE)
	_hop.tween_property(_floppy, "position:y", _floppy_y - 16, 0.15).set_ease(Tween.EASE_OUT)
	_hop.tween_property(_floppy, "position:y", _floppy_y, 0.15).set_ease(Tween.EASE_IN)


func _show_count() -> void:
	_count.text = "Welcomed home: %d" % (GameState.welcomed - _flying_home)


## On the first visit, says when the page has finished storing the game for offline play.
func _announce_offline() -> void:
	_toast.modulate.a = 0
	if not OS.has_feature("web"):
		return
	while not JavaScriptBridge.eval("window.offlineNews === 'ready'", true):
		await get_tree().create_timer(1.0).timeout
	JavaScriptBridge.eval("window.offlineNews = 'told'", true)
	_toast.modulate.a = 1
	create_tween().tween_property(_toast, "modulate:a", 0.0, 0.8).set_delay(6)
