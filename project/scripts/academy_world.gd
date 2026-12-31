class_name AcademyWorld
extends MapWorld
## Garland Academy on screen: Floppy walks where she is sent and uses whatever she walks up to.
## The rules live in Academy. Points here are in the World node, where a tile is 64 wide.

signal grove_pressed
signal expedition_pressed
signal home_pressed
signal interior_pressed(building: StringName)

## The arrow stays this far from the edges of the screen.
const ARROW_MARGIN := Rect2(90, 220, 180, 330)
const NEARLY_SEEN := 110.0
const FOUNTAIN := Vector2(48, 47.4)
const FIRST_DORM := &"dorm_1"
const LEAF: Array[Color] = [Color("9be08a"), Color("d8ffd0"), Color.WHITE]
const DORM_IDEAS: Array[String] = ["Acorn House", "Bunny Burrow", "Star Cottage", "Clover Lodge", "Maple House", "Moonbeam Inn", "Honey Den"]
## How much room a building's picture has on a panel, and on a popup.
const PORTRAIT := Vector2(420, 300)
const SMALL_PORTRAIT := Vector2(200, 150)
## What a new game opens with, written like the lines in QuestData.
const PROLOGUE: PackedStringArray = [
	"olivia: The old Seals that keep Dragons out of Verdantis are failing. One Dragon has already come through.",
	"olivia: It cracked our Academy, and our families fled into the woods. While the Seals are weak, more Dragons may follow.",
	"floppy: The walls are cracked, the dorms are empty, and you have been up all night, Aunt Olivia.",
	"olivia: You always see what is true. Will you help us rebuild, so that everyone has a home to come back to?",
]
## How many tiles of a closed region she sees past its gate, before the mist hides it.
const PEEK := 6.0

## Only of the regions she is near.
var _views: Dictionary[Academy.Spot, SpotView] = {}
var _loader := RegionLoader.new(Catalog.map)
## The place she was sent to, to use it when she gets there.
var _wanted: Academy.Spot
## The place the Quest Book is showing her, until she gets there.
var _guide: Academy.Spot
var _next_teleport := 0
var _move := MoveMode.new()

@onready var _arrow: Sprite2D = $World/Arrow


func _ready() -> void:
	_come_to(Catalog.map, GameState.academy.walker)
	_world.add_child(GroundView.make(Catalog.map))
	_world.move_child(_world.get_child(-1), 0)
	for region in Catalog.map.closed_regions():
		_world.add_child(MistView.make(region))
		_world.move_child(_world.get_child(-1), _things.get_index() + 1)
		# Right of the world, or below it.
		_camera.bounds.size += Vector2(region.at.sign()) * PEEK * TILE
	_loader.came.connect(_show_region)
	_loader.went.connect(_hide_region)
	_loader.look(_academy.walker.position, true)
	_put_floppy()

	_move.academy = _academy
	_move.camera = _camera
	_world.add_child(_move)
	_world.move_child(_move, _things.get_index())

	_arrow.scale *= LARGER
	_look_at_floppy()

	_hud.settings_pressed.connect(_open_settings)
	_hud.act_pressed.connect(_act)
	_hud.debug_pressed.connect(_open_debug)
	_hud.quest_book_pressed.connect(_press_quest_book)
	_hud.move_pressed.connect(_start_moving)
	_hud.undo_pressed.connect(_move.undo)
	_hud.done_pressed.connect(_stop_moving)
	_move.lifted.connect(_on_lifted)
	_move.stood.connect(_on_stood)
	_move.said.connect(_hud.hints.note)
	EventBus.page_hidden.connect(_move.give_back)
	_academy.planted.connect(_on_planted)
	_academy.ripened.connect(_hop)
	_academy.collected.connect(_on_collected)
	_academy.made.connect(_on_made)
	_academy.order_sent.connect(_on_order_sent)
	_academy.scaffolded.connect(_on_scaffolded)
	_academy.built.connect(_on_built)
	_academy.gave.connect(_on_gave)
	if "academy" not in GameState.asked:
		_greet.call_deferred()
	Music.play(&"peaceful")


func _process(delta: float) -> void:
	_walk(delta)
	if not _move.is_on:
		_camera.target = _floppy.position + ABOVE_FEET
	_loader.look(_walker.position)
	_hide_what_is_far()
	_arrive()
	_look_around()
	_hud.can_undo = _move.can_undo()
	if _move.is_on:
		return
	_teach()
	_tell_news()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_move.give_back()


func _unhandled_input(event: InputEvent) -> void:
	if _popup:
		return
	var touch := event as InputEventScreenTouch
	if _move.is_on:
		if touch and touch.pressed and touch.index == 0:
			_move.settle()
			_move.take(touch.position, _view_at(_to_world(touch.position)))
		return
	_touch(event)


## Seen before any button can take it, so a finger lifted over a panel counts too.
func _input(event: InputEvent) -> void:
	var drag := event as InputEventScreenDrag
	if drag and drag.index == 0:
		_move.drag(drag.position)
	var touch := event as InputEventScreenTouch
	if touch and not touch.pressed and touch.index == 0:
		_is_held = false
		if touch.canceled or _hud.is_on_button(touch.position):
			_move.give_back()
		else:
			_move.drag(touch.position)
			_move.let_go()


# Moving her buildings


func _start_moving() -> void:
	if _popup or _move.is_on:
		return
	if _panel:
		_panel.close()
	_is_held = false
	_wanted = null
	_academy.walker.stop()
	_arrow.hide()
	_hud.let_go_of_joystick()
	_hud.is_moving = true
	_hud.hints.hint("Drag a building to move it")
	_move.start()


func _stop_moving() -> void:
	_move.finish()
	_hud.is_moving = false
	_hud.let_go_of_joystick()


func _on_lifted(view: SpotView) -> void:
	_hud.hints.hush()
	_sounds.play(&"place")
	var shown := _shown_with(view)
	shown.drop_still(view)
	view.drop_shadow(shown.shadows)


func _on_stood(spot: Academy.Spot, has_moved: bool) -> void:
	_redraw(spot)
	if not has_moved:
		return
	for shown: Shown in _shown.values():
		if shown.details:
			# Flowers give way, and come back where nothing stands any more.
			shown.details.queue_redraw()
		for node in shown.nodes:
			if node is StudentView:
				node.make_way()
	for view: SpotView in _views.values():
		view.place_friends()
	_sounds.play(&"built")
	if _view(spot):
		_hop(spot)
		_effects.add_child(Burst.make(spot.data.foot * TILE, SpotView.DUST, 20))
	EventBus.progress_made.emit()


## The old view and its parts go, and new ones come where the place stands now.
func _redraw(spot: Academy.Spot) -> void:
	var view := _view(spot)
	if view:
		var shown := _shown_with(view)
		shown.drop_still(view)
		view.drop_shadow(shown.shadows)
		for node: Node in [view] + view.parts():
			shown.nodes.erase(node)
			node.queue_free()
		_views.erase(spot)
	var region := Catalog.map.region_at(spot.data.foot)
	if region in _shown:
		_show_spot(spot, _shown[region])
	_seen = Rect2i()


func _shown_with(view: SpotView) -> Shown:
	for shown: Shown in _shown.values():
		if view in shown.nodes:
			return shown
	return null


# Walking and using things


func _tap(at: Vector2) -> void:
	var point := _to_world(at)
	for view: SpotView in _views.values():
		if view.is_bubble_tapped(point):
			_send_to(view.spot)
			return
	if GameState.joystick:
		return
	var tapped := _view_at(point)
	if tapped:
		_send_to(tapped.spot)
	else:
		_wanted = null
		_academy.walker.go_to(point / TILE)
		_effects.add_child(Burst.make(point, GOLD, 5))
	_hold(at)


func _is_busy() -> bool:
	return super() or _move.is_on


func _forget_wanted() -> void:
	_wanted = null


func _is_still_on_wanted(point: Vector2) -> bool:
	return _wanted != null and _view_at(point) == _view(_wanted)


## What is drawn at this point, the front one first. A mended bridge is only ground, so a tap there walks onto it.
func _view_at(point: Vector2) -> SpotView:
	var front: SpotView
	for view: SpotView in _views.values():
		if not view.spot.is_mended_bridge() and view.area().has_point(point) and (not front or view.position.y > front.position.y):
			front = view
	return front


## Null while she is far away from its region.
func _view(spot: Academy.Spot) -> SpotView:
	return _views.get(spot)


func _hop(spot: Academy.Spot) -> void:
	if _view(spot):
		_view(spot).hop()


func _send_to(spot: Academy.Spot) -> void:
	_wanted = spot
	_academy.walker.go_to(spot.data.door)


## She has stopped: use the place she was sent to.
func _arrive() -> void:
	if not _wanted or _academy.walker.is_running():
		return
	var spot := _wanted
	_wanted = null
	if _academy.is_for_later(spot):
		_tell_later(spot)
	elif _academy.walker.position.distance_to(spot.data.door) <= Catalog.academy.door_reach:
		_use(spot)


func _act() -> void:
	var spot := _academy.spot_at(_academy.walker.position)
	if spot and not _popup:
		_use(spot)


## Bubbles show at the door she stands at, and a panel closes once she walks off.
func _look_around() -> void:
	var near := _academy.spot_at(_academy.walker.position) if not _move.is_on else null
	for view: SpotView in _views.values():
		view.is_near = view.spot == near and not _panel
		view.is_quiet = _move.is_on
	_hud.offer(_view(near).bubble.texture if near and not _panel and not _academy.is_for_later(near) else null)
	if _panel and _academy.walker.position.distance_to(_panel_at) > Catalog.academy.leave_reach:
		_panel.close()


func _use(spot: Academy.Spot) -> void:
	if _academy.is_for_later(spot):
		_tell_later(spot)
		return
	if spot.stage != Academy.Stage.BUILT:
		_open_cracked(spot)
		return
	if spot.data.interior:
		interior_pressed.emit(spot.data.id)
		return
	match spot.data.job:
		BuildingData.Job.GROW: _tend(spot)
		BuildingData.Job.ORDERS: _open_orders(spot)
		BuildingData.Job.MAKE: _open_make(spot)
		BuildingData.Job.HOME: _open_home(spot)
		BuildingData.Job.HALL: _open_hall(spot)
		BuildingData.Job.PORTAL: _open_portal()
		BuildingData.Job.BOOK: _open_observatory(spot)
		BuildingData.Job.PLOT: _open_plot(spot)
		BuildingData.Job.COTTAGE: home_pressed.emit()


func _tell_later(spot: Academy.Spot) -> void:
	_sounds.play(&"place")
	_hud.hints.note("%s: %s" % [spot.data.display_name, spot.data.about])


func _tend(spot: Academy.Spot) -> void:
	if not _academy.collect(spot) and not _academy.plant(spot):
		_hud.hints.note("Growing! Ready in %d" % ceili(spot.left))


# Panels


func _open_orders(spot: Academy.Spot) -> void:
	var panel := OrdersPanel.new(spot)
	panel.send_pressed.connect(
		func(slot: int) -> void:
			if _academy.send(slot):
				panel.fill()
	)
	panel.swap_pressed.connect(
		func(slot: int) -> void:
			_academy.swap(slot)
			_sounds.play(&"scoop")
			panel.fill()
			EventBus.progress_made.emit()
	)
	_open_panel(panel)


func _open_cracked(spot: Academy.Spot) -> void:
	var data := spot.data
	if spot.stage == Academy.Stage.SCAFFOLD:
		_hud.hints.note("Cakey and Cakey are building! %d left" % ceili(spot.left))
	elif _academy.is_mendable(spot):
		_open_give(spot)
	elif not _academy.is_open(spot):
		_sounds.play(&"place")
		_hud.hints.note("%s opens at Academy level %d" % [data.display_name, data.level])
	else:
		var ask := TalkPanel.new(spot, data.display_name, _portrait(data, 0, PORTRAIT), data.about)
		ask.add_price(data.build_cost)
		ask.add_action("Rebuild it!", _rebuild.bind(spot), _academy.can_rebuild.bind(spot))
		_open_panel(ask)


## It stays open after the last gift, so she can read what a friend says.
func _open_give(spot: Academy.Spot) -> void:
	var panel := GivePanel.new(spot)
	panel.give_pressed.connect(
		func(what: StringName) -> void:
			if _academy.give(spot, what):
				panel.thank()
	)
	_open_panel(panel)


func _open_home(spot: Academy.Spot) -> void:
	var data := spot.data
	var home := TalkPanel.new(spot, GameState.place_name(data), _portrait(data, 1, PORTRAIT), "%d students live here" % data.students.size())
	home.add_action("Change name", _name_home.bind(spot))
	_open_panel(home)


## A building, cracked (0) or built (1), as large as fits.
func _portrait(data: BuildingData, frame: int, room: Vector2) -> TextureRect:
	var size := Art.size(data.sprite_texture, data.frames)
	var shown := SidePanel.frame_of(data.sprite_texture, data.frames, frame, 1)
	shown.custom_minimum_size = size * minf(room.x / size.x, room.y / size.y)
	return shown


func _open_observatory(spot: Academy.Spot) -> void:
	var panel := ObservatoryPanel.new(spot)
	panel.book_pressed.connect(_open_book)
	panel.invite_pressed.connect(
		func(kind: FamiliarData) -> void:
			if GameState.invite(kind):
				_welcome(kind)
	)
	_open_panel(panel)


func _welcome(kind: FamiliarData) -> void:
	_sounds.play(&"welcome")
	_floppy.cheer()
	_effects.add_child(Burst.make(_floppy.position + Vector2(0, -160), GOLD, 40))
	var popup := ChoicePopup.new("A new Lumari!")
	popup.add_picture(kind.tier_textures[0], FamiliarData.POSES, 7)
	popup.add_text("%s can hatch on your\ntower stones from now on." % kind.display_name, 33)
	popup.add_answer("Welcome!")
	_open_popup(popup)
	EventBus.progress_made.emit()


func _open_book(tab := 0) -> void:
	var book := BookPopup.new(tab)
	book.rename.connect(
		func(question: String, thing: String) -> void:
			var kind := Catalog.enemy(thing.trim_prefix("kind:"))
			var shown: TextureRect = PaperPopup.picture(kind.sprite_texture, EnemyData.POSES, 1.8 if kind.is_boss else 4.0) if kind else null
			var ideas := GroveWorld.DINO_IDEAS if kind else GroveWorld.NOOK_IDEAS if thing == "nook" else GroveWorld.DUST_IDEAS
			book.close()
			var popup := NamePopup.new(question, GameState.kind_name(kind) if kind else GameState.name_of(thing), shown, ideas)
			popup.chosen.connect(
				func(given: String) -> void:
					GameState.names[thing] = given
					if thing not in GameState.asked:
						GameState.asked.append(thing)
					EventBus.progress_made.emit()
			)
			_open_popup(popup)
			popup.closed.connect(_open_book.bind(2 if kind else 3), CONNECT_DEFERRED)
	)
	_open_popup(book)


func _open_plot(spot: Academy.Spot) -> void:
	var panel := PlotPanel.new(spot)
	panel.picked.connect(
		func(what: DecorationData) -> void:
			if _academy.decorate(spot, what):
				_sounds.play(&"built")
				_view(spot).hop()
				_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -90), LEAF, 20))
				EventBus.progress_made.emit()
	)
	panel.cleared.connect(
		func() -> void:
			_academy.clear_plot(spot)
			_sounds.play(&"place")
			EventBus.progress_made.emit()
	)
	_open_panel(panel)


func _rebuild(spot: Academy.Spot) -> void:
	if _academy.rebuild(spot):
		_panel.close()


func _open_hall(spot: Academy.Spot, chosen: QuestData = null) -> void:
	var panel := QuestPanel.new(spot, _advice(), chosen)
	panel.show_pressed.connect(
		func(quest: QuestData) -> void:
			_guide = GameState.quest_place(quest)
			panel.close()
	)
	panel.read_pressed.connect(
		func(quest: QuestData) -> void:
			var lines: PackedStringArray = quest.before + quest.after
			_speak(_quest_lines(quest, lines), "Next", _open_hall.bind(spot, quest))
	)
	_open_panel(panel)
	# From the button she can read it anywhere.
	if _academy.walker.position.distance_to(spot.data.door) > Catalog.academy.leave_reach:
		_panel_at = _academy.walker.position


## The button opens the book of Garland Hall wherever she is, and closes it again.
func _press_quest_book() -> void:
	if _popup or _move.is_on:
		return
	if _panel is QuestPanel:
		_panel.close()
		return
	_wanted = null
	_academy.walker.stop()
	_open_hall(_academy.spot(&"hall"))


func _quest_lines(quest: QuestData, lines: PackedStringArray) -> PackedStringArray:
	var named := PackedStringArray()
	for line in lines:
		named.append(GameState.quest_words(quest, line))
	return named


## What Olivia says about what to do next, once the Quest Book is done.
func _advice() -> String:
	var next := _academy.next_to_rebuild()
	if next and _academy.can_rebuild(next):
		return "You have enough Bricks to rebuild the %s!" % _short_name(next.data)
	if next:
		return "Next we could rebuild the %s. That takes %d Bricks." % [_short_name(next.data), next.data.build_cost]
	if _academy.next_level_at():
		return "Every order you send brings Academy stars. More of them open more buildings!"
	return "The Academy looks lovelier every day. You have sent %d orders!" % _academy.sent


## Without whose it is, so it reads well after "the".
func _short_name(data: BuildingData) -> String:
	return data.display_name.trim_prefix("Sydney's ").trim_prefix("Floppy's ")


## Someone who has just joined says hello first.
func _open_portal() -> void:
	var hero := GameState.next_hello()
	if not hero:
		_open_picker()
		return
	_sounds.play(&"welcome")
	var popup := ChoicePopup.speech(hero.id, hero.hello)
	popup.add_answer(
		"Come along!",
		func() -> void:
			_remember(GameState.hello_id(hero))
			_open_picker()
	)
	_open_popup(popup)


func _open_picker() -> void:
	var picker := PortalPicker.new()
	picker.foray_pressed.connect(_choose_foray)
	picker.rescue_pressed.connect(
		func(map: ExpeditionData) -> void:
			if GameState.resume_or_start_rescue(map):
				expedition_pressed.emit()
	)
	picker.battle_pressed.connect(func() -> void: grove_pressed.emit())
	_sounds.play(&"place")
	_open_popup(picker)


func _choose_foray() -> void:
	var popup := ChoicePopup.new("Which Foray?")
	var tiers := Catalog.forays.tiers
	for number in range(1, tiers.size() + 1):
		var tier := tiers[number - 1]
		var is_open := GameState.foray_tier_open(number)
		popup.add_answer("%s (%s)" % [tier.display_name, "I".repeat(number)], _set_out_on_foray.bind(number), is_open)
		popup.add_text(tier.brings, 26)
		if not is_open:
			popup.add_text(tier.opens_when, 26)
	popup.add_answer("Not now")
	_open_popup(popup)


func _set_out_on_foray(tier: int) -> void:
	GameState.start_foray(tier)
	expedition_pressed.emit()


# What the rules say happened


func _on_planted(spot: Academy.Spot) -> void:
	_sounds.play(&"place")
	_view(spot).hop()
	_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -60), LEAF, 12))
	EventBus.progress_made.emit()


func _comes_from(spot: Academy.Spot) -> Vector2:
	return _view(spot).position + Vector2(0, -80) if spot.data.job == BuildingData.Job.GROW else spot.data.door * TILE + Vector2(0, -260)


## Over the fountain.
func _parcel_from() -> Vector2:
	return FOUNTAIN * TILE + Vector2(0, -60)


func _on_gave(spot: Academy.Spot, _what: StringName, _count: int) -> void:
	_sounds.play(&"scoop")
	if _view(spot):
		_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -120), GOLD, 16))
	EventBus.progress_made.emit()


func _on_scaffolded(spot: Academy.Spot) -> void:
	_sounds.play(&"place")
	_view(spot).hop()
	_hud.hints.note("Cakey and Cakey are on their way!")
	_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -120), SpotView.DUST, 24))
	EventBus.progress_made.emit()


func _on_built(spot: Academy.Spot) -> void:
	if spot.is_mended_bridge():
		if _panel and _panel.spot == spot:
			_panel.close()
		_hud.hints.note("The %s is mended!" % spot.data.display_name)
	_sounds.play(&"built")
	_floppy.cheer()
	if _view(spot):
		_hop(spot)
		_effects.add_child(Burst.make(_view(spot).position + Vector2(0, -200), GOLD, 40))
		for student in _move_in(spot):
			student.greet()
	EventBus.progress_made.emit()


func _move_in(spot: Academy.Spot) -> Array[StudentView]:
	var moved: Array[StudentView] = []
	for i in spot.data.students.size():
		var fur := spot.data.student_furs[i] if i < spot.data.student_furs.size() else Color.WHITE
		var student := StudentView.make(spot.data.students[i], spot.data.door, i, fur, spot)
		_things.add_child(student)
		_shown[Catalog.map.region_at(spot.data.foot)].nodes.append(student)
		moved.append(student)
	return moved


func _welcome_family(map: ExpeditionData, shown: Shown) -> void:
	for i in map.members.size():
		var member := StudentView.make(map.members[i], map.home, i)
		_things.add_child(member)
		shown.nodes.append(member)


# Popups


func _greet() -> void:
	_speak(
		PROLOGUE,
		"Yes, I will!",
		func() -> void:
			_floppy.cheer()
			_sounds.play(&"welcome")
			_remember("academy")
	)


## A level or a building may have come while she was in a battle, so this keeps an eye out.
func _tell_news() -> void:
	if _popup or "academy" not in GameState.asked:
		return
	var level := _academy.level()
	if level > 1 and "level:%d" % level not in GameState.asked:
		_tell_level(level)
		return
	for spot in _academy.spots:
		if spot.stage != Academy.Stage.BUILT or String(spot.data.id) in GameState.asked:
			continue
		if spot.data.job == BuildingData.Job.HOME:
			_name_home(spot)
			return
		if spot.data.news:
			_tell_built(spot)
			return
	if not _panel:
		_tell_story()


## Why the next task matters, or what a finished one changed.
func _tell_story() -> void:
	var story := GameState.next_story()
	if not story:
		return
	if story.is_end:
		_sounds.play(&"welcome")
		_floppy.cheer()
	_speak(
		_quest_lines(story.quest, story.lines()),
		"Next" if story.is_end else "Let's go!",
		func() -> void:
			GameState.remember_story(story)
			EventBus.progress_made.emit()
	)


func _tell_level(level: int) -> void:
	var opens: Array[String] = []
	for spot in _academy.spots:
		if spot.data.level > 1 and _academy.is_open(spot):
			opens.append(spot.data.display_name)
	_sounds.play(&"built")
	_floppy.cheer()
	_effects.add_child(Burst.make(_floppy.position + Vector2(0, -160), GOLD, 60))
	var popup := ChoicePopup.new("Academy level %d!" % level)
	popup.add_picture(AcademyHud.STAR, 1, 9)
	if opens:
		popup.add_text("You can rebuild now:\n" + "\n".join(opens), 33)
	if not _academy.next_level_at():
		popup.add_text("That is the highest level for now. Thank you, Floppy!", 30)
	popup.add_answer("Hooray!")
	popup.closed.connect(_remember.bind("level:%d" % level))
	_open_popup(popup)


func _tell_built(spot: Academy.Spot) -> void:
	_sounds.play(&"welcome")
	if QuestData.speaker(spot.data.news) == &"olivia":
		_speak([spot.data.news], "Thank you!", _remember.bind(String(spot.data.id)))
		return
	var popup := ChoicePopup.new(spot.data.display_name)
	popup.add_row().add_child(_portrait(spot.data, 1, PORTRAIT))
	popup.add_text(spot.data.news)
	popup.add_answer("Lovely!")
	popup.closed.connect(_remember.bind(String(spot.data.id)))
	_open_popup(popup)


func _name_home(spot: Academy.Spot) -> void:
	var id := String(spot.data.id)
	var shown := _portrait(spot.data, 1, SMALL_PORTRAIT)
	var popup := NamePopup.new("What is this dorm called?", GameState.place_name(spot.data), shown, DORM_IDEAS)
	popup.chosen.connect(
		func(given: String) -> void:
			if id not in GameState.asked:
				GameState.asked.append(id)
			GameState.names[id] = given
			_sounds.play(&"welcome")
			EventBus.progress_made.emit()
	)
	_open_popup(popup)


func _open_debug() -> void:
	var popup := DebugPopup.new("%d orders sent" % _academy.sent, DebugPopup.ACADEMY_CHOICES)
	popup.chosen.connect(_debug)
	_open_popup(popup)


func _debug(what: StringName) -> void:
	match what:
		&"teleport":
			# Only to where she could have walked.
			for i in _academy.spots.size():
				var spot := _academy.spots[_next_teleport % _academy.spots.size()]
				_next_teleport += 1
				if _academy.walker.can_reach(spot.data.door):
					_academy.walker.stop()
					_academy.walker.position = spot.data.door
					_hud.hints.note(GameState.place_name(spot.data))
					break
		&"names":
			for spot in _academy.spots:
				GameState.names.erase(String(spot.data.id))
				GameState.asked.erase(String(spot.data.id))
			for level in range(2, _academy.data.level_stars.size() + 1):
				GameState.asked.erase("level:%d" % level)
		_:
			var were_home := GameState.rescued.duplicate()
			GameState.debug(what)
			for mission in Catalog.expeditions():
				var region := Catalog.map.region_at(mission.home)
				if mission.family in GameState.rescued and mission.family not in were_home and _shown.has(region):
					_welcome_family(mission, _shown[region])
	EventBus.progress_made.emit()


# First steps


## Points a bouncing arrow at the next thing to do until the first dorm stands, or where the Quest Book sends her.
func _teach() -> void:
	var to: Academy.Spot
	var text := ""
	var dorm := _academy.spot(FIRST_DORM)
	var here := _academy.spot_at(_academy.walker.position)
	# There is nothing to do at a bridge that was mended while she was on her way.
	if _guide and (_guide == here or _guide.is_mended_bridge()):
		_guide = null
	if _guide:
		to = _guide
		text = "Follow the arrow to the %s" % _short_name(_guide.data)
	elif _academy.can_rebuild(dorm):
		to = dorm
		text = "You have enough Bricks! Tap the cracked dorm to rebuild it"
	elif _academy.sent == 0 and _academy.has_all(Catalog.academy.first_needs):
		to = _academy.spot(&"order_board")
		text = "Take the Glow Moss to the Order Board"
	elif _academy.sent == 0:
		text = "It's growing! Look around while you wait"
		for spot in _academy.spots:
			if spot.data.grows == &"glow_moss" and spot.is_ripe():
				to = spot
				text = "Your Glow Moss is ready! Tap it to pick it"
		if _academy.spots.all(func(spot: Academy.Spot) -> bool: return not spot.is_planted or spot.data.grows != &"glow_moss"):
			to = _academy.spot(&"moss_bed_2")
			text = "Mushy would like some Glow Moss. Tap the bed to plant it"
	_hud.hints.hint(text)
	# At the door its bubble says enough.
	_arrow.visible = to != null and not _popup and not _panel and here != to
	if to and _arrow.visible:
		var view := _view(to)
		_point_at(view.top() + Vector2(0, -260 if view.bubble.visible else 0) if view else to.data.door * TILE)


## At the edge of the screen the arrow turns towards what she can't see yet.
func _point_at(at: Vector2) -> void:
	var screen := get_viewport_rect().size
	var room := Rect2(ARROW_MARGIN.position, screen - ARROW_MARGIN.size)
	var seen := _world.get_global_transform_with_canvas() * at
	var held := seen.clamp(room.position, room.end)
	var off := seen - held
	var turn := 0.0
	if off.length() < NEARLY_SEEN:
		pass
	elif absf(off.x) > absf(off.y):
		turn = -PI / 2 if off.x > 0 else PI / 2
	elif off.y < 0:
		turn = PI
	_arrow.rotation = turn
	var bounce := 0.0 if GameState.calm else absf(sin(Time.get_ticks_msec() / 260.0)) * -28
	_arrow.position = _to_world(held) + Vector2(0, bounce).rotated(turn)


# The map


func _show_region(region: RegionData) -> void:
	var shown := Shown.new()
	_shown[region] = shown
	var map := _map
	if region.details:
		var details := DetailsView.make(region)
		_flat.add_child(details)
		shown.nodes.append(details)
		shown.details = details
	_stand_scenery(region.area(), shown)
	for spot in _academy.spots:
		if map.region_at(spot.data.foot) != region:
			continue
		_show_spot(spot, shown)
		if spot.data.job == BuildingData.Job.HOME and spot.stage == Academy.Stage.BUILT:
			_move_in(spot)
	for mission in Catalog.expeditions():
		if mission.family in GameState.rescued and map.region_at(mission.home) == region:
			_welcome_family(mission, shown)
	_seen = Rect2i()


func _show_spot(spot: Academy.Spot, shown: Shown) -> void:
	var view := SpotView.make(spot)
	(_flat if spot.data.is_flat else _things).add_child(view)
	shown.nodes.append_array(view.add_parts(_things, _effects))
	shown.add_still(view, view.area())
	view.cast(shown.shadows)
	_views[spot] = view


func _hide_region(region: RegionData) -> void:
	for node in _shown[region].nodes:
		node.queue_free()
	_shown.erase(region)
	for spot: Academy.Spot in _views.keys():
		if Catalog.map.region_at(spot.data.foot) == region:
			_views.erase(spot)