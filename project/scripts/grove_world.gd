extends Node2D
## Floppy's Grove on screen: turns taps into errands for Floppy and shows what the rules say happened.
## The rules live in Field, Nook and Shop. Points are in the World node, where a square is 128 wide.

const CELL := 128.0
const FIELD_CORNER := Vector2(288, 152)
const PORTAL_POINT := Vector2(1444, 336)
const HOUSE_POINT := Vector2(1444, 688)
const SYDNEY_POINT := Vector2(1420, 856)
const HOUSE_DOOR := Vector2(1236, 960)
const HOUSE_AREA := Rect2(1312, 540, 262, 436)
const SIGN_POINT := Vector2(120, 968)
const SIGN_AREA := Rect2(30, 890, 180, 160)
const LANTERN_POINT := Vector2(272, 552)
const NEST_COLUMNS: Array[float] = [72.0, 212.0]
const NEST_TOP := 264.0
const NEST_GAP := 184.0
const NEST_SIZE := Vector2(140, 184)
## Where Floppy stands to tend a nest, and how close counts as being there.
const NEST_SIDE := Vector2(84, 40)
const TENDING := 110.0
const PICK_UP := 88.0
const WALKABLE := Rect2(60, 220, 1450, 820)
const START := Vector2(860, 700)
## A sunny square near the way, for the first arrow.
const FIRST_SPOT := Vector2i(4, 2)
const PLANT_COLORS: Array[Color] = [Color.WHITE, Color("d3f0a0")]
const DUST_COLORS: Array[Color] = [Color("ffe27a"), Color.WHITE]
const HATCH_COLORS: Array[Color] = [Color("fff6b0"), Color.WHITE, Color("ffd3ee")]

enum Lesson { BUY, PLANT, HATCH, GRAB, SETTLE, SCOOP, HEDGE, DONE }

const GROVE_IDEAS: Array[String] = ["Floppy's Grove", "Clover Corner", "Sunny Hollow", "Bunny Meadow", "Moss Garden", "Star Glade", "Honey Hill"]
const KIND_IDEAS: Array[String] = ["Glowbug", "Fluffkin", "Mossback", "Twinklepaw", "Puffling", "Curlytail", "Blinkle", "Snuffle", "Wobbler", "Dozer"]


## Somewhere to go and something to do there. `act` returns false to wait and try again.
class Errand:
	var point: Vector2
	var act: Callable
	## The square something will be put on, or Field.NOWHERE.
	var space := Field.NOWHERE


var _field: Field
var _nook: Nook
var _floppy := FloppyView.new()
var _errands: Array[Errand] = []
var _moving: Field.Planted
var _popup: PaperPopup
var _familiar_views: Dictionary[Field.Planted, FamiliarView] = {}
var _walker_views: Dictionary[Field.Walker, CorruptedView] = {}
var _bubble_views: Dictionary[Field.Bubble, BubbleView] = {}
var _hedge_views: Dictionary[Vector2i, Sprite2D] = {}
var _nest_views: Array[NestView] = []
var _new_nest := Node2D.new()
var _new_nest_price := Label.new()

@onready var _world: Node2D = $World
@onready var _trail: TrailView = $World/Trail
@onready var _spots: SpotsView = $World/Spots
@onready var _things: Node2D = $World/Things
@onready var _effects: Node2D = $World/Effects
@onready var _arrow: Sprite2D = $World/Arrow
@onready var _lantern: Sprite2D = $World/Things/Lantern
@onready var _hud: Hud = $Hud
@onready var _sounds: Sounds = $Sounds


func _ready() -> void:
	_field = GameState.field
	_nook = GameState.nook
	_field.arrived.connect(_on_arrived)
	_field.sparkle_sent.connect(_on_sparkle_sent)
	_field.sparkle_landed.connect(func(walker: Field.Walker) -> void: _walker_views[walker].squash())
	_field.cleansed.connect(_on_cleansed)
	_field.floated_home.connect(_on_floated_home)
	_field.reached_nook.connect(_on_reached_nook)
	_field.hatched.connect(_on_hatched)
	_field.wave_started.connect(func(number: int) -> void: _hud.note("Wave %d is coming!" % number))
	_field.wave_finished.connect(_on_wave_finished)
	_field.changed.connect(_on_field_changed)
	GameState.shop.restocked.connect(func() -> void: _hud.note("Sydney has new eggs!"))
	EventBus.came_back.connect(_show_away_gift)
	_hud.hedge_pressed.connect(func() -> void: _choose(&"hedge"))
	_hud.egg_pressed.connect(_choose)
	_hud.wave_pressed.connect(_field.start_wave)

	_floppy.position = START
	_things.add_child(_floppy)
	_floppy.carry(GameState.carried)
	_floppy.arrived.connect(_do_errand)
	for familiar in _field.familiars:
		_show_familiar(familiar)
	for bubble in _field.bubbles:
		_show_bubble(bubble)
	_make_new_nest()
	_show_nests()
	_on_field_changed()
	_announce_offline()
	_open_first_popup.call_deferred()


func _process(delta: float) -> void:
	if not _popup or _popup is ShopPopup:
		GameState.step(minf(delta, Catalog.balance.max_step_sec))
	for walker in _walker_views:
		_walker_views[walker].position = _walker_point(walker)
	if _errands and not _floppy.is_going():
		_do_errand()
	_notice_what_is_close()
	_new_nest_price.modulate.a = 1.0 if _nook.stardust >= _nook.next_nest_price() else 0.6
	_lantern.frame = 1 if _nook.nests.any(func(nest: Nook.Nest) -> bool: return nest.dim) else 0
	_teach()


func _unhandled_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch and touch.pressed and not _popup:
		_tap(_world.make_input_local(touch).position)


# Points and squares


func center_of(space: Vector2i) -> Vector2:
	return _point_of(space)


func _point_of(spaces: Vector2) -> Vector2:
	return FIELD_CORNER + (spaces + Vector2(0.5, 0.5)) * CELL


func _space_at(point: Vector2) -> Vector2i:
	return Vector2i(((point - FIELD_CORNER) / CELL).floor())


func _is_field(space: Vector2i) -> bool:
	return Rect2i(0, 0, Field.COLS, Field.ROWS).has_point(space)


## They step out of the middle of the portal, which is a little to the side of its square.
func _walker_point(walker: Field.Walker) -> Vector2:
	if walker.from == Field.PORTAL:
		return PORTAL_POINT.lerp(center_of(walker.to), walker.along)
	return _point_of(walker.position())


func _nest_point(index: int) -> Vector2:
	return Vector2(NEST_COLUMNS[index % 2], NEST_TOP + index / 2 * NEST_GAP)


# Taps


func _tap(point: Vector2) -> void:
	var space := _space_at(point)
	if (_hud.chosen or _moving) and _is_field(space):
		_put_down(space)
		return
	_stop_choosing()
	for bubble in _bubble_views:
		if _bubble_views[bubble].position.distance_to(point) < CELL * 0.7 and not GameState.carried:
			_walk(_bubble_views[bubble].position)
			return
	if HOUSE_AREA.has_point(point):
		_walk(HOUSE_DOOR, _open_shop)
	elif SIGN_AREA.has_point(point):
		_walk(SIGN_POINT + Vector2(120, 20), _open_name_book)
	elif _tap_nest(point):
		pass
	elif _field.familiar_at(space):
		_open_familiar(_field.familiar_at(space))
	elif space in _field.hedges:
		_open_hedge(space)
	else:
		_walk(point)
		_effects.add_child(Burst.make(point, DUST_COLORS, 4))


func _tap_nest(point: Vector2) -> bool:
	var spots := _nook.nests.size() + (1 if _nook.next_nest_price() else 0)
	for i in spots:
		if not Rect2(_nest_point(i) - Vector2(NEST_SIZE.x / 2, 100), NEST_SIZE).has_point(point):
			continue
		if i < _nook.nests.size():
			_walk(_nest_point(i) + NEST_SIDE, _tend.bind(i, true))
		else:
			_buy_nest()
		return true
	return false


func _walk(point: Vector2, act := Callable()) -> void:
	_errands.clear()
	_add_errand(point.clamp(WALKABLE.position, WALKABLE.end), act)
	_show_spots()


func _add_errand(point: Vector2, act: Callable, space := Field.NOWHERE) -> void:
	var errand := Errand.new()
	errand.point = point
	errand.act = act
	errand.space = space
	_errands.append(errand)
	if _errands.size() == 1:
		_floppy.go_to(point)


func _do_errand() -> void:
	if _errands.is_empty():
		return
	var errand := _errands[0]
	if errand.act and errand.act.call() == false:
		return
	# Doing it may already have sent Floppy somewhere else.
	if _errands and _errands[0] == errand:
		_errands.pop_front()
		if _errands:
			_floppy.go_to(_errands[0].point)
	_show_spots()


# Putting things down


func _choose(what: StringName) -> void:
	_moving = null
	_hud.chosen = &"" if _hud.chosen == what else what
	if _hud.chosen:
		_hud.note("Tap a square")
	_show_spots()


func _stop_choosing() -> void:
	_moving = null
	_hud.chosen = &""
	_show_spots()


func _put_down(space: Vector2i) -> void:
	match _answer(space):
		Field.Answer.TAKEN:
			_hud.note("Something is there already")
			return
		Field.Answer.BLOCKS_THE_WAY:
			_hud.note("Leave them a way through!")
			return
	if _moving:
		if _field.move(_moving, space):
			_familiar_views[_moving].glide_to(center_of(space))
			_after_putting(space)
			_stop_choosing()
		else:
			_hud.note("Someone is walking there")
		return
	var what := _hud.chosen
	_add_errand(center_of(space) + Vector2(0, 40), _plant_or_hedge.bind(what, space), space)
	# Hedges are placed in rows, so that button stays chosen. An egg is one of a kind.
	if what != &"hedge":
		_hud.chosen = &""
	_show_spots()


## The answer from the rules, counting what Floppy is already on her way to put down.
func _answer(space: Vector2i) -> Field.Answer:
	if _errands.any(func(errand: Errand) -> bool: return errand.space == space):
		return Field.Answer.TAKEN
	return _field.ask(space, _moving)


func _plant_or_hedge(what: StringName, space: Vector2i) -> bool:
	match _field.ask(space):
		Field.Answer.BUSY:
			# Waits for whoever is walking there.
			return false
		Field.Answer.TAKEN, Field.Answer.BLOCKS_THE_WAY:
			_hud.note("Leave them a way through!")
			return true
	if what == &"hedge":
		if not _nook.spend(Catalog.balance.hedge_price):
			_hud.note("Not enough %s yet" % GameState.name_of("stardust"))
			return true
		_field.add_hedge(space)
		_learned(Lesson.HEDGE)
	elif what in GameState.basket:
		var data := Catalog.familiar(what)
		GameState.basket.erase(what)
		_show_familiar(_field.plant(data, space, GameState.hatch_sec(data)))
		_learned(Lesson.PLANT)
	_after_putting(space)
	return true


func _after_putting(space: Vector2i) -> void:
	_sounds.place()
	_effects.add_child(Burst.make(center_of(space) + Vector2(0, 40), PLANT_COLORS, 9))
	EventBus.progress_made.emit()


func _show_spots() -> void:
	var open: Array[Vector2] = []
	var closed: Array[Vector2] = []
	for errand in _errands:
		if errand.space != Field.NOWHERE:
			closed.append(center_of(errand.space))
	if _hud.chosen or _moving:
		for row in Field.ROWS:
			for col in Field.COLS:
				var space := Vector2i(col, row)
				if _answer(space) in [Field.Answer.YES, Field.Answer.BUSY]:
					open.append(center_of(space))
	_spots.show_spots(open, closed)
	if _moving:
		_spots.show_reach(center_of(_moving.space), _moving.data.reach_spaces * CELL)
	else:
		_spots.show_reach(Vector2.ZERO, 0)


func _on_field_changed() -> void:
	for space in _hedge_views.keys():
		if space not in _field.hedges:
			_hedge_views[space].queue_free()
			_hedge_views.erase(space)
	for space in _field.hedges:
		if space not in _hedge_views:
			var hedge := Sprite2D.new()
			hedge.texture = Hud.HEDGE
			hedge.scale = Art.PIXEL_SCALE
			hedge.position = center_of(space)
			hedge.offset.y = -2
			_things.add_child(hedge)
			_hedge_views[space] = hedge
	var points := PackedVector2Array()
	for space in _field.route():
		points.append(center_of(space))
	points[0] = PORTAL_POINT
	_trail.follow(points)
	_show_spots()


# What Floppy does when she gets there


## Bubbles and nests need no tap: being close is enough.
func _notice_what_is_close() -> void:
	if not GameState.carried:
		for bubble in _bubble_views:
			if _bubble_views[bubble].visible and _bubble_views[bubble].position.distance_to(_floppy.position) < PICK_UP:
				_pick_up(bubble)
				break
	for i in _nook.nests.size():
		var near := (_nest_point(i) + NEST_SIDE).distance_to(_floppy.position) < TENDING
		if near and not _popup and (GameState.carried == null or _nook.nests[i].friend == null):
			_tend(i, false)


func _pick_up(bubble: Field.Bubble) -> void:
	GameState.carried = bubble.friend
	_field.bubbles.erase(bubble)
	_effects.add_child(Burst.make(_bubble_views[bubble].position, DUST_COLORS, 12))
	_bubble_views[bubble].queue_free()
	_bubble_views.erase(bubble)
	_floppy.carry(bubble.friend)
	_sounds.welcome()
	_learned(Lesson.GRAB)
	EventBus.progress_made.emit()


## Wakes, scoops and settles, whichever this nest needs.
func _tend(index: int, asked: bool) -> void:
	var nest := _nook.nests[index]
	var at := _nest_point(index)
	if nest.dim:
		nest.dim = false
		_sounds.welcome()
		_effects.add_child(Burst.make(at + Vector2(0, -40), DUST_COLORS, 14))
		_hud.note("%s is awake again!" % GameState.friend_name(nest.friend))
	var scooped := _nook.scoop(nest) if asked or nest.heap >= maxf(1, nest.rate() * NestView.PILE_SEC[0]) else 0
	if scooped:
		_fly_stardust(at, scooped)
		if GameState.lesson >= Lesson.SCOOP:
			_learned(Lesson.SCOOP)
	if not GameState.carried:
		return
	if not nest.friend:
		_settle(index)
	elif asked:
		_ask_who_stays(index)


func _settle(index: int) -> void:
	var friend := GameState.carried
	var gift := _nook.settle(friend, _nook.nests[index])
	GameState.carried = null
	_floppy.carry(null)
	_floppy.cheer()
	_sounds.welcome()
	_effects.add_child(Burst.make(_nest_point(index), HATCH_COLORS, 16))
	if gift:
		_fly_stardust(_nest_point(index), gift)
	_learned(Lesson.SETTLE)
	if friend.kind.id not in GameState.met:
		GameState.met.append(friend.kind.id)
		var kind := friend.kind
		_ask_name(
			"A new friend! What are they called?",
			GameState.kind_name(kind),
			func(given: String) -> void: GameState.names["kind:" + kind.id] = given,
			KIND_IDEAS
		)
	EventBus.progress_made.emit()


func _ask_who_stays(index: int) -> void:
	var here := _nook.nests[index].friend
	var popup := ChoicePopup.new("Who sleeps here?")
	popup.add_friend(here, "+%s a second" % Hud.amount(here.rate()), "Stay here", Callable())
	popup.add_friend(GameState.carried, "+%s a second" % Hud.amount(GameState.carried.rate()), "Move in", _settle.bind(index))
	popup.add_text("The other goes home and leaves a gift.")
	_open(popup)


func _buy_nest() -> void:
	if not _nook.buy_nest():
		_hud.note("A new nest costs %s" % Hud.amount(_nook.next_nest_price()))
		return
	_sounds.place()
	_effects.add_child(Burst.make(_nest_point(_nook.nests.size() - 1), PLANT_COLORS, 14))
	_show_nests()
	EventBus.progress_made.emit()


# What the rules say happened


func _on_arrived(walker: Field.Walker) -> void:
	var view := CorruptedView.make(walker)
	view.position = PORTAL_POINT
	_walker_views[walker] = view
	_things.add_child(view)
	if walker.friend.shimmer:
		_hud.note("Look, a shimmery one!")


func _on_sparkle_sent(familiar: Field.Planted, walker: Field.Walker) -> void:
	var from := _familiar_views[familiar]
	var to := _walker_views[walker]
	from.bounce()
	_sounds.sparkle()
	var sparkle := NestView._sprite(familiar.data.sparkle_texture)
	var start := from.position + Vector2(0, -24)
	sparkle.position = start
	_effects.add_child(sparkle)
	var aim := [to.position]
	var fly := func(t: float) -> void:
		if is_instance_valid(to):
			aim[0] = to.position
		sparkle.position = start.lerp(aim[0], t) + Vector2(0, -sin(t * PI) * 26)
	var tween := create_tween()
	tween.tween_method(fly, 0.0, 1.0, Catalog.balance.sparkle_flight_sec)
	tween.tween_callback(
		func() -> void:
			_effects.add_child(Burst.make(sparkle.position, familiar.data.sparkle_colors, 5))
			sparkle.queue_free()
	)


func _on_cleansed(walker: Field.Walker, bubble: Field.Bubble) -> void:
	var view := _walker_views[walker]
	_walker_views.erase(walker)
	_sounds.cleanse()
	_show_bubble(bubble)
	_bubble_views[bubble].hide()
	view.healed.connect(
		func() -> void:
			if bubble in _bubble_views:
				_bubble_views[bubble].show()
	)
	view.cleanse()


func _on_floated_home(bubble: Field.Bubble) -> void:
	var view := _bubble_views[bubble]
	_bubble_views.erase(bubble)
	view.float_away()
	_fly_stardust(view.position, _nook.bubble_gift(bubble.friend))


func _on_reached_nook(walker: Field.Walker) -> void:
	_walker_views[walker].fade_away()
	_walker_views.erase(walker)
	if _nook.dim_one(_field.random):
		_sounds.dim()


func _on_hatched(familiar: Field.Planted) -> void:
	var view := _familiar_views[familiar]
	view.hatch()
	_sounds.cleanse()
	_effects.add_child(Burst.make(view.position, HATCH_COLORS, 26))
	_hud.note("%s hatched!" % GameState.familiar_name(familiar))
	_learned(Lesson.HATCH)
	if _field.familiars.size() == 1:
		# The very first one: nobody should wait to see what it does.
		_field.rest_left = minf(_field.rest_left, 3)
	EventBus.progress_made.emit()


func _on_wave_finished(number: int, safe: bool) -> void:
	if safe:
		var bonus := Catalog.balance.safe_wave_bonus * number
		_hud.note("Everyone is safe! +%s" % Hud.amount(bonus))
		_sounds.cleanse()
		_floppy.cheer()
	else:
		_hud.note("Wave %d is over" % number)
	EventBus.progress_made.emit()


func _show_familiar(familiar: Field.Planted) -> void:
	var view := FamiliarView.make(familiar)
	view.position = center_of(familiar.space)
	_familiar_views[familiar] = view
	_things.add_child(view)


func _show_bubble(bubble: Field.Bubble) -> void:
	var view := BubbleView.make(bubble)
	# One saved while Floppy carried it waits beside her.
	view.position = _point_of(bubble.position)
	_bubble_views[bubble] = view
	_things.add_child(view)


func _make_new_nest() -> void:
	_new_nest.add_child(NestView._sprite(preload("res://assets/sprites/nest-new.png")))
	_new_nest_price.theme_type_variation = &"ForestLabel"
	_new_nest_price.add_theme_font_size_override("font_size", 40)
	_new_nest_price.size = Vector2(150, 44)
	_new_nest_price.position = Vector2(-75, 44)
	_new_nest_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_new_nest.add_child(_new_nest_price)
	_things.add_child(_new_nest)


func _show_nests() -> void:
	for i in range(_nest_views.size(), _nook.nests.size()):
		var view := NestView.make(_nook.nests[i])
		view.position = _nest_point(i)
		_nest_views.append(view)
		_things.add_child(view)
	var price := _nook.next_nest_price()
	_new_nest.visible = price > 0
	_new_nest.position = _nest_point(_nook.nests.size())
	_new_nest_price.text = Hud.amount(price)


## Stars fly up to the total, with the number they are worth.
func _fly_stardust(from: Vector2, worth: int) -> void:
	_sounds.scoop()
	var goal := _world.to_local(_hud.to_global(Vector2(590, 50)))
	for i in clampi(worth / 5 + 3, 3, 10):
		var star := NestView._sprite(Hud.STARDUST)
		star.position = from
		_effects.add_child(star)
		var spread := from + Vector2(randf_range(-70, 70), randf_range(-70, 20))
		var tween := create_tween()
		tween.tween_property(star, "position", spread, 0.18).set_ease(Tween.EASE_OUT)
		tween.tween_property(star, "position", goal, 0.45 + i * 0.03).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_callback(star.queue_free)
	var number := Label.new()
	number.theme_type_variation = &"ForestLabel"
	number.add_theme_font_size_override("font_size", 60)
	number.text = "+" + Hud.amount(worth)
	number.position = from + Vector2(-40, -110)
	number.z_index = 30
	_effects.add_child(number)
	var rise := create_tween().set_parallel()
	rise.tween_property(number, "position:y", number.position.y - 80, 1.0)
	rise.tween_property(number, "modulate:a", 0.0, 0.4).set_delay(0.6)
	rise.chain().tween_callback(number.queue_free)


# Popups


func _open(popup: PaperPopup) -> void:
	if _popup:
		_popup.close()
	_popup = popup
	popup.closed.connect(
		func() -> void:
			if _popup == popup:
				_popup = null
	)
	add_child(popup)


func _ask_name(question: String, current: String, set_name: Callable, ideas := NamePopup.IDEAS) -> void:
	var popup := NamePopup.new(question, current, ideas)
	popup.chosen.connect(
		func(given: String) -> void:
			set_name.call(given)
			_sounds.welcome()
			EventBus.progress_made.emit()
	)
	_open(popup)


func _open_first_popup() -> void:
	if GameState.away_gift:
		_show_away_gift(GameState.away_gift)
	elif "grove" not in GameState.names and GameState.lesson == Lesson.BUY:
		_ask_name(
			"What is this place called?",
			GameState.name_of("grove"),
			func(given: String) -> void: GameState.names["grove"] = given,
			GROVE_IDEAS
		)


func _show_away_gift(gift: int) -> void:
	if _popup is ChoicePopup or _popup is NamePopup:
		_popup.close()
	var popup := ChoicePopup.new(
		"Welcome back to %s!" % GameState.name_of("grove"),
		"While you were away, your friends made\n%s %s" % [Hud.amount(gift), GameState.name_of("stardust")]
	)
	popup.add_answer(
		"Collect",
		func() -> void:
			_fly_stardust(Vector2(786, 540), GameState.away_gift)
			GameState.collect_away_gift()
			EventBus.progress_made.emit()
	)
	_open(popup)


func _open_shop() -> void:
	var shop := ShopPopup.new()
	shop.bought.connect(
		func(data: FamiliarData) -> void:
			GameState.basket.append(data.id)
			_sounds.place()
			_learned(Lesson.BUY)
			_hud.chosen = data.id
			_hud.note("Tap a square to plant it")
			_show_spots.call_deferred()
			EventBus.progress_made.emit()
	)
	_open(shop)


func _open_name_book() -> void:
	var book := NameBook.new()
	book.rename.connect(
		func(question: String, current: String, set_name: Callable) -> void: _ask_name.call_deferred(question, current, set_name)
	)
	_open(book)


func _open_familiar(familiar: Field.Planted) -> void:
	var data := familiar.data
	var details := "Hatches in %s" % Hud.clock(familiar.hatch_left) if familiar.is_egg() else _what_it_does(data)
	var popup := ChoicePopup.new(GameState.familiar_name(familiar), details)
	popup.add_answer(
		"Move",
		func() -> void:
			_moving = familiar
			_hud.chosen = &""
			_hud.note("Tap a new square")
			_show_spots()
	)
	if not familiar.is_egg():
		popup.add_answer(
			"Change name",
			func() -> void:
				_ask_name(
					"What should the name be?",
					GameState.familiar_name(familiar),
					func(given: String) -> void: familiar.own_name = given
				)
		)
	popup.add_answer("Done")
	_open(popup)
	if not data.reaches_everywhere():
		_spots.show_reach(center_of(familiar.space), data.reach_spaces * CELL)
		popup.closed.connect(_show_spots, CONNECT_DEFERRED)


func _what_it_does(data: FamiliarData) -> String:
	if data.reaches_everywhere():
		return "Helps friends anywhere in the grove."
	if data.slow_percent > 0:
		return "Strong frost that slows them down."
	if data.target_count > 1:
		return "Helps %d friends at once." % data.target_count
	return "Sends sparkles to friends nearby."


func _open_hedge(space: Vector2i) -> void:
	var popup := ChoicePopup.new("Hedge", "They have to walk around it.")
	popup.add_answer(
		"Pick up, get %d back" % Catalog.balance.hedge_price,
		func() -> void:
			if _field.remove_hedge(space):
				_nook.earn(Catalog.balance.hedge_price)
				_after_putting(space)
	)
	popup.add_answer("Leave it")
	_open(popup)


# First steps


func _learned(lesson: Lesson) -> void:
	# Doing something early counts for everything before it.
	if GameState.lesson <= lesson:
		GameState.lesson = lesson + 1


## Points a bouncing arrow at the next thing to do, and later at a nest that has gone dark.
func _teach() -> void:
	var at := Vector2.INF
	var text := ""
	match GameState.lesson:
		Lesson.BUY:
			at = HOUSE_POINT + Vector2(0, -210)
			text = "Tap Sydney's House to get a portal-egg"
		Lesson.PLANT:
			at = center_of(FIRST_SPOT) + Vector2(0, -90)
			text = "Tap the egg, then a square by the lights" if not _hud.chosen else "Plant it close to the lights"
		Lesson.HATCH:
			text = "Your egg is waking up..."
		Lesson.GRAB:
			for bubble in _bubble_views:
				at = _bubble_views[bubble].position + Vector2(0, -150)
				text = "You saved a friend! Go and get them"
		Lesson.SETTLE:
			for i in _nook.nests.size():
				if not _nook.nests[i].friend and GameState.carried:
					at = _nest_point(i) + Vector2(0, -90)
					text = "Carry your friend to a nest"
					break
		Lesson.SCOOP:
			at = _nest_point(0) + Vector2(0, -170)
			text = "Tap a nest to scoop up %s" % GameState.name_of("stardust")
		Lesson.HEDGE:
			if _field.wave > 1 and _nook.stardust >= Catalog.balance.hedge_price:
				at = _world.to_local(_hud.hedge_point())
				text = "Hedges make them walk further. Try one by the lights!"
	if GameState.lesson >= Lesson.HEDGE:
		for i in _nook.nests.size():
			if _nook.nests[i].dim:
				at = _nest_point(i) + Vector2(0, -170)
				text = "It went dark! Visit %s to wake them" % GameState.friend_name(_nook.nests[i].friend)
				break
	_hud.hint(text)
	_arrow.visible = at.is_finite() and not _popup
	if _arrow.visible:
		var bounce := 0.0 if GameState.calm else absf(sin(Time.get_ticks_msec() / 260.0)) * -28
		_arrow.position = at + Vector2(0, Art.snap(bounce))


## On the first visit, says when the page has finished storing the game for offline play.
func _announce_offline() -> void:
	if not OS.has_feature("web"):
		return
	while not JavaScriptBridge.eval("window.offlineNews === 'ready'", true):
		await get_tree().create_timer(1.0).timeout
	JavaScriptBridge.eval("window.offlineNews = 'told'", true)
	_hud.note("Ready to play offline")
