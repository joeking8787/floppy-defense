extends Node2D
## Floppy's Grove on screen: turns taps into orders and shows what the rules say happened.
## The rules live in Battle, Hero and Nook. Points here are in the World node, where a tile is 128 wide.

signal academy_pressed

const TILE := 128.0
const FIELD_CORNER := Vector2(288, 152)
const PORTAL_POINT := Vector2(1444, 336)
const HOUSE_POINT := Vector2(1444, 736)
const SYDNEY_POINT := Vector2(1320, 824)
const CAMP_AREA := Rect2(1240, 580, 340, 400)
const LANTERN_POINT := Vector2(152, 608)
const BASKET_POINT := Vector2(152, 960)
const BASKET_AREA := Rect2(30, 850, 250, 180)
const NESTS: Array[Vector2] = [
	Vector2(80, 236), Vector2(216, 236), Vector2(80, 376), Vector2(216, 376), Vector2(80, 784), Vector2(216, 784)
]
const NEST_AREA := Rect2(-68, -90, 136, 146)
const STONE_AREA := Rect2(-72, -110, 144, 170)
## What Floppy walks around besides the tower stones, in tiles.
const WALLS: Array[Rect2] = [
	Rect2(-2.1, -0.6, 1.4, 2.6), Rect2(-2.1, 4.1, 1.4, 2.6), Rect2(-1.8, 2.8, 0.9, 0.7), Rect2(8.1, 3, 2.3, 2.6), Rect2(8.1, -0.6, 2.3, 3)
]
const WORD_RING := preload("res://assets/sprites/word-ring.png")
const FLAME := preload("res://assets/sprites/flame.png")
const TAP_COLORS: Array[Color] = [Color("ffe27a"), Color.WHITE]
const DUST_COLORS: Array[Color] = [Color("ffe27a"), Color.WHITE]
const DIM_COLORS: Array[Color] = [Color("8a86a6"), Color("4c4870")]
const DEBUG_SPEED := 10

enum Lesson { HATCH, PLACE, START, RUN, GRAB, CAMP, DONE }

const NOOK_IDEAS: Array[String] = ["Cozy Nook", "Clover Corner", "Sunny Hollow", "Bunny Meadow", "Star Glade", "Honey Hill"]
const DUST_IDEAS: Array[String] = ["Stardust", "Sparkles", "Moonbeams", "Glitter", "Wishes", "Star Crumbs"]
const DINO_IDEAS: Array[String] = ["Chomper", "Stompy", "Zoomy", "Grumbles", "Bumpy", "Spike", "Rumble", "Wobbles", "Snapper"]

var _battle: Battle
var _nook: Nook
var _floppy := FloppyView.new()
var _lantern := LanternView.new()
var _basket := BasketView.new()
var _stones: Array[StoneView] = []
var _nests: Array[NestView] = []
var _dinosaurs: Dictionary[Battle.Dinosaur, DinosaurView] = {}
var _drops: Dictionary[Battle.Drop, DropView] = {}
var _wishes: Dictionary[Weather.Star, WishingStarView] = {}
var _sky := SkyView.new()
## The Lumari she is choosing a stone for.
var _placing: Lumari
var _popup: Control
## Kinds to name once the wave is over.
var _to_name: Array[EnemyData] = []
## The wave just ended and its card hasn't come up yet.
var _waiting_for_card := false
var _speed := 1
var _best_before := 0
## How often weather was called from the test panel.
var _weather_calls := 0

@onready var _world: Node2D = $World
@onready var _things: Node2D = $World/Things
@onready var _effects: Node2D = $World/Effects
@onready var _arrow: Sprite2D = $World/Arrow
@onready var _hud: Hud = $Hud
@onready var _sounds: Sounds = $Sounds


func _ready() -> void:
	_floppy.position = _point(GameState.battle.hero.position)
	for thing: Array in [[_floppy, _floppy.position], [_lantern, LANTERN_POINT], [_basket, BASKET_POINT]]:
		thing[0].position = thing[1]
		_things.add_child(thing[0])
	for i in Battle.STONES.size():
		var stone := StoneView.make(i)
		stone.position = _point(Battle.STONES[i])
		_stones.append(stone)
		_things.add_child(stone)
	for i in NESTS.size():
		var nest := NestView.make(i, i == NESTS.size() - 1)
		nest.position = NESTS[i]
		_nests.append(nest)
		_things.add_child(nest)
	_sky.z_index = 8
	add_child(_sky)
	_hud.start_pressed.connect(_start_wave)
	_hud.word_pressed.connect(func() -> void: _battle.speak_word())
	_hud.book_pressed.connect(_open_book)
	_hud.debug_pressed.connect(_open_debug)
	_hud.academy_pressed.connect(
		func() -> void:
			if not _popup and not _battle.running and not _waiting_for_card:
				academy_pressed.emit()
	)
	_follow_game()
	_announce_offline()
	_open_first_popups.call_deferred()


## Listens to the game in GameState. Called again when a new one starts.
func _follow_game() -> void:
	_battle = GameState.battle
	_nook = GameState.nook
	_floppy.walker = _battle.hero
	for wall in WALLS:
		_battle.hero.block(wall)
	_battle.dinosaur_arrived.connect(_on_dinosaur_arrived)
	_battle.sparkle_sent.connect(_on_sparkle_sent)
	_battle.sparkle_landed.connect(func(dinosaur: Battle.Dinosaur) -> void: _dinosaurs[dinosaur].squash())
	_battle.defeated.connect(_on_defeated)
	_battle.reached_lantern.connect(_on_reached_lantern)
	_battle.stardust_dropped.connect(_on_stardust_dropped)
	_battle.stardust_landed.connect(_on_stardust_landed)
	_battle.stardust_faded.connect(_on_stardust_faded)
	_battle.egg_popped.connect(_on_egg_popped)
	_battle.fire_breathed.connect(_on_fire_breathed)
	_battle.word_spoken.connect(_on_word_spoken)
	_battle.bumped.connect(_on_bumped)
	_battle.wave_ended.connect(_on_wave_ended)
	_battle.star_caught.connect(_on_star_caught)
	_battle.weather.came.connect(_on_weather_came)
	_battle.weather.cleared.connect(_sky.clear)
	_battle.weather.star_fell.connect(_on_star_fell)
	_battle.weather.star_faded.connect(_on_star_faded)


func _process(delta: float) -> void:
	if not _popup:
		var slice := minf(delta, Catalog.balance.max_step_sec)
		for i in _speed:
			_battle.step(slice)
	_floppy.position = _point(_battle.hero.position)
	for dinosaur in _dinosaurs:
		_dinosaurs[dinosaur].position = _point(dinosaur.position())
	var resting := _nook.resting()
	resting.sort_custom(func(a: Lumari, b: Lumari) -> bool: return a.cheer() > b.cheer())
	for nest in _nests:
		nest.show_from(resting)
	for stone in _stones:
		stone.glowing = _placing != null and stone.index < _nook.open_stones and _nook.guard_of(stone.index) != _placing
	_teach()


func _unhandled_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch and touch.pressed and not _popup and not _waiting_for_card:
		_tap(_world.make_input_local(touch).position)


func _point(tiles: Vector2) -> Vector2:
	return FIELD_CORNER + (tiles + Vector2(0.5, 0.5)) * TILE


func _tiles(point: Vector2) -> Vector2:
	return (point - FIELD_CORNER) / TILE - Vector2(0.5, 0.5)


# Taps


func _tap(point: Vector2) -> void:
	if not _battle.running and _tap_thing(point):
		return
	_placing = null
	_battle.hero.go_to(_tiles(point))
	_battle.hero.post = _battle.hero.goal()
	_effects.add_child(Burst.make(point, TAP_COLORS, 5))
	if _battle.running:
		_learned(Lesson.RUN)


func _tap_thing(point: Vector2) -> bool:
	for stone in _stones:
		if STONE_AREA.has_point(point - stone.position):
			_tap_stone(stone.index)
			return true
	if BASKET_AREA.has_point(point):
		_placing = null
		if _nook.eggs:
			_hatch()
		else:
			_hud.note("Eggs land here when dinosaurs drop %s" % GameState.name_of("stardust"))
		return true
	for nest in _nests:
		if NEST_AREA.has_point(point - nest.position) and nest.lumari:
			_placing = null
			if nest.is_last and _nook.resting().size() > _nests.size():
				_open_resting()
			else:
				_open_lumari(nest.lumari)
			return true
	if CAMP_AREA.has_point(point):
		_open_camp()
		return true
	return false


func _tap_stone(index: int) -> void:
	if index >= _nook.open_stones:
		_hud.note("Sydney can open this stone at her camp")
		return
	var guard := _nook.guard_of(index)
	if _placing and _placing != guard:
		_put_on_stone(_placing, index)
	elif guard:
		_placing = null
		_open_lumari(guard)
	elif _nook.resting():
		var pick := PickPopup.new("Who guards this stone?", "", _nook.resting())
		pick.picked.connect(_put_on_stone.bind(index))
		_open(pick)
	else:
		_hud.note("Hatch an egg first!")


func _put_on_stone(one: Lumari, index: int) -> void:
	_placing = null
	_nook.place(one, index)
	_sounds.play(&"place")
	_effects.add_child(Burst.make(_stones[index].position, [one.color(), Color.WHITE] as Array[Color], 14))
	_learned(Lesson.PLACE)
	EventBus.progress_made.emit()


func _choose_stone_for(one: Lumari) -> void:
	_placing = one


# A wave


func _start_wave() -> void:
	if _popup or _waiting_for_card:
		return
	_placing = null
	var boss := Catalog.boss()
	if _battle.is_boss_wave() and _should_ask("kind:" + boss.id):
		_name_kind(boss, "A Dragon is coming! Its name?", _start_wave)
		return
	_best_before = GameState.best_wave
	_battle.start_wave()
	_sounds.play(&"horn")
	_learned(Lesson.START)
	if _battle.is_boss_wave():
		_hud.note("%s the Dragon is coming!" % GameState.kind_name(boss))
	else:
		_hud.note("Here they come!")


func _on_dinosaur_arrived(dinosaur: Battle.Dinosaur) -> void:
	var view := DinosaurView.make(dinosaur)
	view.position = PORTAL_POINT
	_dinosaurs[dinosaur] = view
	_things.add_child(view)
	if dinosaur.kind.is_boss:
		view.z_index = 1
		_sounds.play(&"roar")


func _on_sparkle_sent(lumari: Lumari, dinosaur: Battle.Dinosaur) -> void:
	var data := lumari.kind if lumari else Catalog.familiar(&"twinkle")
	var start := _floppy.pop() if not lumari else _stones[lumari.stone].position + Vector2(0, -80)
	if lumari:
		_stones[lumari.stone].guard_view().bounce()
	_sounds.play(&"sparkle")
	var sparkle := Art.sprite(data.sparkle_texture)
	sparkle.position = start
	_effects.add_child(sparkle)
	var view := _dinosaurs[dinosaur]
	var lift := Vector2(0, -20 - dinosaur.kind.flies_at * Art.PIXEL)
	var aim := [view.position + lift]
	var fly := func(t: float) -> void:
		if is_instance_valid(view):
			aim[0] = view.position + lift
		sparkle.position = start.lerp(aim[0], t) + Vector2(0, -sin(t * PI) * 24)
	var tween := create_tween()
	tween.tween_method(fly, 0.0, 1.0, Catalog.balance.sparkle_flight_sec)
	tween.tween_callback(
		func() -> void:
			_effects.add_child(Burst.make(sparkle.position, data.sparkle_colors, 4))
			sparkle.queue_free()
	)


func _on_defeated(dinosaur: Battle.Dinosaur) -> void:
	var view := _dinosaurs[dinosaur]
	_dinosaurs.erase(dinosaur)
	view.crumble()
	_sounds.play(&"crumble")
	if dinosaur.kind not in _to_name and _should_ask("kind:" + dinosaur.kind.id):
		_to_name.append(dinosaur.kind)
	if dinosaur.kind.is_boss:
		_sounds.play(&"cheer")
		_floppy.cheer()
		_hud.note("You beat %s! Scoop it all up!" % GameState.kind_name(dinosaur.kind))


func _on_reached_lantern(dinosaur: Battle.Dinosaur) -> void:
	_dinosaurs[dinosaur].run_home()
	_dinosaurs.erase(dinosaur)
	_lantern.shake()
	_effects.add_child(Burst.make(LANTERN_POINT, DIM_COLORS, 10))
	_sounds.play(&"dim")


func _on_stardust_dropped(drop: Battle.Drop) -> void:
	var view := DropView.make(drop)
	view.position = _point(drop.position)
	_drops[drop] = view
	_things.add_child(view)


func _on_stardust_landed(drop: Battle.Drop, worth: int, caught: bool) -> void:
	var view := _drops[drop]
	_drops.erase(drop)
	if drop.is_pebble:
		_sounds.play(&"egg")
		_rise("Dino Pebble!", view.position)
		_effects.add_child(Burst.make(view.position, DUST_COLORS, 12))
		view.queue_free()
		return
	if caught:
		_sounds.play(&"scoop")
		_rise("+%d" % worth, view.position)
		_learned(Lesson.GRAB)
	_fly_star(view.position, _world.to_local(_hud.to_global(Hud.TOTAL_POINT)), randf_range(0, 0.1) if caught else randf_range(0, 0.4))
	view.queue_free()


func _on_stardust_faded(drop: Battle.Drop) -> void:
	var view := _drops[drop]
	_drops.erase(drop)
	var tween := view.create_tween()
	tween.tween_property(view, "modulate:a", 0.0, 0.3)
	tween.tween_callback(view.queue_free)


func _on_egg_popped() -> void:
	_sounds.play(&"egg")
	_hud.note("An egg popped out!")
	var egg := Art.sprite(BasketView.EGG, 4)
	egg.z_index = 30
	egg.position = _world.to_local(_hud.to_global(Hud.EGG_POINT))
	_effects.add_child(egg)
	var from := egg.position
	var fly := func(t: float) -> void: egg.position = from.lerp(BASKET_POINT, t) + Vector2(0, -sin(t * PI) * 90)
	var tween := create_tween()
	tween.tween_method(fly, 0.0, 1.0, 0.7)
	tween.tween_callback(
		func() -> void:
			egg.queue_free()
			_basket.hop()
			_effects.add_child(Burst.make(BASKET_POINT, DUST_COLORS, 10))
	)


func _on_fire_breathed(dragon: Battle.Dinosaur, lumari: Lumari) -> void:
	_sounds.play(&"roar")
	_hud.note("%s fell asleep!" % GameState.lumari_name(lumari))
	var from := _point(dragon.position()) + Vector2(-180, -150)
	var to := _stones[lumari.stone].position + Vector2(0, -70)
	for i in 9:
		var puff := Art.sprite(FLAME, 4)
		puff.position = from
		puff.modulate.a = 0
		_effects.add_child(puff)
		var tween := create_tween()
		tween.tween_interval(i * 0.06)
		tween.tween_property(puff, "modulate:a", 1.0, 0.02)
		tween.tween_property(puff, "position", to + Vector2(randf_range(-30, 30), randf_range(-24, 24)), 0.4)
		tween.parallel().tween_property(puff, "frame", 3, 0.4)
		tween.tween_property(puff, "modulate:a", 0.0, 0.25)
		tween.tween_callback(puff.queue_free)


func _on_word_spoken() -> void:
	_sounds.play(&"word")
	_floppy.cheer()
	_rise("BE GONE!", _floppy.position + Vector2(0, -200))
	var ring := Art.sprite(WORD_RING)
	ring.position = _floppy.position
	_effects.add_child(ring)
	var full := Catalog.balance.word_reach * TILE * 2 / WORD_RING.get_width()
	ring.scale = Vector2.ONE
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector2(full, full), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(ring, "modulate:a", 0.0, 0.35)
	tween.tween_callback(ring.queue_free)
	_effects.add_child(Burst.make(_floppy.position + Vector2(0, -60), DUST_COLORS, 30))


func _on_bumped() -> void:
	_sounds.play(&"dim")
	_hud.note("Whoa, dizzy!")


func _on_weather_came(weather: WeatherData) -> void:
	_sounds.play(&"weather")
	_sky.show_weather(weather)
	_hud.announce("%s!" % weather.display_name, weather.rim_colors[1].lightened(0.3))


func _on_star_fell(star: Weather.Star) -> void:
	var view := WishingStarView.make(star)
	view.position = _point(star.position)
	_wishes[star] = view
	_things.add_child(view)


func _on_star_faded(star: Weather.Star) -> void:
	var view := _wishes[star]
	_wishes.erase(star)
	view.set_process(false)
	var tween := view.create_tween()
	tween.tween_property(view, "modulate:a", 0.0, 0.3)
	tween.tween_callback(view.queue_free)


func _on_star_caught(star: Weather.Star, lumari: Lumari) -> void:
	var from := _wishes[star].position + WishingStarView.REST
	_wishes[star].queue_free()
	_wishes.erase(star)
	if _should_ask("stars"):
		GameState.asked.append("stars")
	_floppy.cheer()
	_effects.add_child(Burst.make(from, star.kind.rim_colors, 24))
	if not lumari:
		var worth := Catalog.balance.star_burst_stardust
		_sounds.play(&"scoop")
		_rise("+%d" % worth, from)
		for i in 5:
			_fly_star(from, _world.to_local(_hud.to_global(Hud.TOTAL_POINT)), i * 0.06)
		return
	_sounds.play(&"shimmer")
	var stone := _stones[lumari.stone]
	var to := stone.position + Vector2(0, -80)
	_beam(from, to, star.kind.rim_colors)
	stone.guard_view().flash()
	_effects.add_child(Burst.make(to, star.kind.rim_colors, 30))
	_hud.show_card(LumariPopup.portrait(lumari, 2), "%s is %s!" % [GameState.lumari_name(lumari), star.kind.shimmer_name])
	EventBus.progress_made.emit()


func _on_wave_ended(tally: Battle.Tally) -> void:
	for dinosaur in _dinosaurs:
		_dinosaurs[dinosaur].run_home()
	_dinosaurs.clear()
	EventBus.progress_made.emit()
	# A breath, so she sees the last of it before the card comes up.
	_waiting_for_card = true
	await get_tree().create_timer(0.9).timeout
	_waiting_for_card = false
	_sounds.play(&"cheer" if tally.lasted else &"over")
	if tally.lasted:
		_floppy.cheer()
	var card := TallyPopup.new(tally, tally.defeated > _best_before and _best_before > 0)
	card.closed.connect(_after_wave, CONNECT_DEFERRED)
	_open(card)


## Names for everyone new, one after another. The boss that ran away can still be named later in the book.
func _after_wave() -> void:
	_battle.lights = Catalog.balance.lantern_lights
	if _to_name:
		var kind: EnemyData = _to_name.pop_front()
		_name_kind(kind, "You beat a new dinosaur! Its name?", _after_wave)
	elif GameState.lesson >= Lesson.CAMP and not _nook.eggs and CampPopup.idea():
		_hud.note(CampPopup.idea())


# Effects


## A line of light from one point to another, made of little squares.
func _beam(from: Vector2, to: Vector2, colors: Array[Color]) -> void:
	var beam := Node2D.new()
	_effects.add_child(beam)
	var count := ceili(from.distance_to(to) / 12)
	for i in count + 1:
		var dot := ColorRect.new()
		dot.color = colors[i % colors.size()]
		dot.size = Vector2.ONE * Art.PIXEL * (4 if i % 2 else 3)
		dot.position = from.lerp(to, float(i) / maxi(1, count)).snappedf(Art.PIXEL) - dot.size / 2
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		beam.add_child(dot)
	var tween := beam.create_tween()
	tween.tween_interval(0.3)
	tween.tween_property(beam, "modulate:a", 0.0, 0.35)
	tween.tween_callback(beam.queue_free)


func _fly_star(from: Vector2, to: Vector2, wait: float) -> void:
	var star := Art.sprite(Hud.STARDUST)
	star.position = from
	star.z_index = 30
	_effects.add_child(star)
	var tween := create_tween()
	tween.tween_interval(wait)
	tween.tween_property(star, "position", to, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(star.queue_free)


func _rise(text: String, from: Vector2) -> void:
	var words := Art.label(56, 400)
	words.text = text
	words.position += from + Vector2(0, -70)
	# Below the counters, even when Floppy is at the top.
	words.position.y = maxf(words.position.y, 230)
	words.z_index = 30
	_effects.add_child(words)
	var tween := create_tween().set_parallel()
	tween.tween_property(words, "position:y", words.position.y - 70, 0.8)
	tween.tween_property(words, "modulate:a", 0.0, 0.3).set_delay(0.5)
	tween.chain().tween_callback(words.queue_free)


# Eggs and Lumari


func _hatch() -> void:
	var hatched := GameState.hatch()
	EventBus.progress_made.emit()
	var show := HatchPopup.new(hatched)
	show.opened.connect(_show_hatched.bind(hatched))
	_popup = show
	_hud.add_child(show)


func _show_hatched(one: Lumari) -> void:
	_popup = null
	_sounds.play(&"cheer")
	_learned(Lesson.HATCH)
	if one.shimmer:
		_sounds.play(&"shimmer")
	var full := GameState.full_name(one)
	var question := "It's %s %s!" % ["an" if full.begins_with("E") else "a", full]
	var after := func() -> void:
		for stone in _nook.open_stones:
			if not _nook.guard_of(stone):
				_choose_stone_for(one)
				return
	_ask_name(question, GameState.lumari_name(one), _give_name.bind(one), LumariPopup.portrait(one, 3), NamePopup.IDEAS, after)
	_hud.add_child(Burst.make(Vector2(590, 200), [one.color(), Color.WHITE] as Array[Color], 30))


func _give_name(given: String, one: Lumari) -> void:
	one.own_name = "" if given == GameState.short_name(one.kind) else given


func _open_lumari(one: Lumari) -> void:
	var card := LumariPopup.new(one)
	card.level_pressed.connect(
		func() -> void:
			if _nook.level_up(one):
				_celebrate_growth(one)
				card.refresh()
	)
	card.join_pressed.connect(
		func() -> void:
			var pick := PickPopup.new(
				"Who joins %s?" % GameState.lumari_name(one), "They become one, and grow a level.", _nook.spares(one)
			)
			pick.picked.connect(
				func(spare: Lumari) -> void:
					_nook.join(one, spare)
					_celebrate_growth(one)
					_open_lumari(one)
			)
			_open(pick)
	)
	card.move_pressed.connect(
		func() -> void:
			card.close()
			if one.stone == Lumari.RESTING:
				_choose_stone_for(one)
			else:
				_swap(one)
	)
	card.rest_pressed.connect(
		func() -> void:
			_nook.rest(one)
			card.close()
			EventBus.progress_made.emit()
	)
	card.rename_pressed.connect(
		func() -> void: _ask_name("A new name?", GameState.lumari_name(one), _give_name.bind(one), LumariPopup.portrait(one, 3))
	)
	_open(card)


## Picks someone else for this one's stone.
func _swap(one: Lumari) -> void:
	var others := _nook.lumari.filter(func(other: Lumari) -> bool: return other != one)
	if others.is_empty():
		_hud.note("Hatch another egg first!")
		return
	var pick := PickPopup.new("Who guards this stone?", "", others)
	pick.picked.connect(_put_on_stone.bind(one.stone))
	_open(pick)


func _open_resting() -> void:
	var pick := PickPopup.new("Resting Lumari", "Their cheering adds %s to what Floppy scoops" % Hud.percent(_nook.cheer()), _nook.resting())
	pick.picked.connect(_open_lumari, CONNECT_DEFERRED)
	_open(pick)


func _celebrate_growth(one: Lumari) -> void:
	_sounds.play(&"welcome")
	_hud.add_child(Burst.make(Vector2(400, 300), [one.color(), Color.WHITE] as Array[Color], 24))
	EventBus.progress_made.emit()


# Popups


func _open(popup: PaperPopup) -> void:
	if is_instance_valid(_popup) and _popup is PaperPopup:
		# Swapped quietly: whatever waits for the old one to close would open something of its own.
		_popup.queue_free()
	_popup = popup
	popup.closed.connect(
		func() -> void:
			if _popup == popup:
				_popup = null
	)
	_hud.add_child(popup)


func _should_ask(thing: String) -> bool:
	return thing not in GameState.asked


func _ask_name(
	question: String, current: String, give: Callable, shown: Control = null, ideas := NamePopup.IDEAS, after := Callable()
) -> void:
	var popup := NamePopup.new(question, current, shown, ideas)
	popup.chosen.connect(
		func(given: String) -> void:
			give.call(given)
			_sounds.play(&"welcome")
			EventBus.progress_made.emit()
	)
	if after:
		popup.closed.connect(after, CONNECT_DEFERRED)
	_open(popup)


func _name_thing(thing: String, question: String, ideas: Array[String], after := Callable()) -> void:
	GameState.asked.append(thing)
	var give := func(given: String) -> void: GameState.names[thing] = given
	_ask_name(question, GameState.name_of(thing), give, null, ideas, after)


func _name_kind(kind: EnemyData, question: String, after := Callable()) -> void:
	var thing := "kind:" + kind.id
	if _should_ask(thing):
		GameState.asked.append(thing)
	var give := func(given: String) -> void: GameState.names[thing] = given
	var shown := PaperPopup.picture(kind.sprite_texture, 4, 1 if kind.is_boss else 2)
	_ask_name(question, GameState.kind_name(kind), give, shown, DINO_IDEAS, after)


## The first time, she names her base and her treasure.
func _open_first_popups() -> void:
	if _should_ask("nook"):
		_name_thing("nook", "What is your base called?", NOOK_IDEAS, _open_first_popups)
	elif _should_ask("stardust"):
		_name_thing("stardust", "What is your treasure called?", DUST_IDEAS, _open_first_popups)


func _open_camp() -> void:
	_placing = null
	var camp := CampPopup.new()
	camp.bought.connect(
		func(_what: String) -> void:
			_sounds.play(&"cheer")
			_hud.add_child(Burst.make(Vector2(590, 420), DUST_COLORS, 30))
			EventBus.progress_made.emit()
	)
	_learned(Lesson.CAMP)
	_open(camp)


func _open_book(tab := 0) -> void:
	var book := BookPopup.new(tab)
	book.rename.connect(
		func(question: String, thing: String) -> void:
			var kind := Catalog.enemy(thing.trim_prefix("kind:"))
			if kind:
				_name_kind(kind, question, _open_book.bind(1))
			else:
				_name_thing(thing, question, NOOK_IDEAS if thing == "nook" else DUST_IDEAS, _open_book.bind(2))
	)
	_open(book)


func _open_debug() -> void:
	if _popup:
		return
	var state := "Speed %dx, guard mode %s, team power %s" % [_speed, "on" if _battle.guard_mode else "off", Hud.amount(roundi(_nook.team_strength()))]
	var popup := DebugPopup.new(state)
	popup.chosen.connect(_debug, CONNECT_DEFERRED)
	_open(popup)


func _debug(what: StringName) -> void:
	match what:
		&"stardust": _nook.earn(1000)
		&"egg": _nook.add_egg(0)
		&"weather": _call_weather()
		&"fast": _speed = 1 if _speed > 1 else DEBUG_SPEED
		&"guard":
			_battle.guard_mode = not _battle.guard_mode
			_battle.hero.post = _battle.hero.position
		&"names":
			GameState.names.clear()
			GameState.asked.clear()
			for one in _nook.lumari:
				one.own_name = ""
			_open_first_popups()
		&"boss":
			if not _battle.running:
				_battle.wave = Catalog.balance.waves_per_round * _battle.round_number()
		&"new":
			if not _battle.running:
				_ask_new_game()
	EventBus.progress_made.emit()


## The next of the weathers each time: right away in a wave, or early in the one that comes next.
func _call_weather() -> void:
	var all := Catalog.weathers()
	var wanted := all[_weather_calls % all.size()]
	_weather_calls += 1
	if _battle.running:
		_battle.weather.start(wanted)
	else:
		_battle.weather.call_for_next_wave(wanted)
		_hud.note("%s comes in the next wave" % wanted.display_name)


func _ask_new_game() -> void:
	var popup := ChoicePopup.new("Start a new game?", "This forgets every Lumari and all the %s." % GameState.name_of("stardust"))
	popup.add_answer("Keep playing")
	popup.add_answer(
		"Start again",
		func() -> void:
			GameState.start_new_game()
			_follow_game()
			_open_first_popups()
			EventBus.progress_made.emit()
	)
	_open(popup)


# First steps


func _learned(lesson: Lesson) -> void:
	# Doing something early counts for everything before it.
	if GameState.lesson <= lesson:
		GameState.lesson = lesson + 1


## Points a bouncing arrow at the next thing to do.
func _teach() -> void:
	var at := Vector2.INF
	var text := ""
	if _wishes and _should_ask("stars"):
		for star in _wishes:
			at = _wishes[star].position + Vector2(0, -110)
			break
		text = "Sydney: Wishing stars! Run Floppy to catch them."
	elif _battle.running:
		match GameState.lesson:
			Lesson.RUN:
				for dinosaur in _dinosaurs:
					if dinosaur.along > 1:
						at = _dinosaurs[dinosaur].position + Vector2(0, -150)
						text = "Tap near a dinosaur and Floppy runs there!"
						break
			Lesson.GRAB:
				for drop in _drops:
					at = _drops[drop].position + Vector2(0, -90)
					text = "Run over the %s to scoop it up!" % GameState.name_of("stardust")
					break
	elif _placing:
		text = "Tap a glowing stone for %s" % GameState.lumari_name(_placing)
		for stone in _stones:
			if stone.glowing and not _nook.guard_of(stone.index):
				at = stone.position + Vector2(0, -90)
				break
	elif _nook.eggs and (GameState.lesson == Lesson.HATCH or GameState.lesson >= Lesson.GRAB):
		at = BASKET_POINT + Vector2(0, -180)
		text = "Tap the egg to hatch it!" if GameState.lesson == Lesson.HATCH else "You have eggs to hatch!"
	elif GameState.lesson == Lesson.PLACE:
		at = _stones[1].position + Vector2(0, -90)
		text = "Tap a stone so your Lumari can guard it"
	elif GameState.lesson == Lesson.START:
		at = _world.to_local(_hud.to_global(_hud.start_point())) + Vector2(0, -40)
		text = "Ready? Start the wave!"
	elif GameState.lesson >= Lesson.GRAB and CampPopup.idea():
		text = "Sydney: %s" % CampPopup.idea()
		if GameState.lesson <= Lesson.CAMP:
			at = HOUSE_POINT + Vector2(-40, -250)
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
