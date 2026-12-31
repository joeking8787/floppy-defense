class_name GroveWorld
extends Node2D
## A battle map on screen: turns taps into orders and shows what the rules say happened.
## The rules live in Battle. Points here are in the World node, where a tile is 128 wide.

signal academy_pressed

const TILE := 128.0
## What a tap on a stone, or on the Lumari standing on it, can land on.
const STONE_AREA := Rect2(-84, -136, 168, 200)
## What a tap on a hero can land on, seen from their feet.
const HERO_AREA := Rect2(-72, -164, 144, 190)
## A tap this close to the path sends a hero onto it, in tiles.
const PATH_SNAP := 0.6
## The portal stands a little behind the start of the path, and the Ward Pylon on its end.
const PORTAL_OFFSET := Vector2(56, -70)
const PYLON_OFFSET := Vector2(0, 28)
## How tall the ground is in the world. It is mirrored past its edges by this much of itself.
const GROUND_HEIGHT := 1640.0
const EDGE := 0.25
## Everyone is smaller here than at the Academy, so more of the map fits.
const FLOPPY_SCALE := 0.604
## How much of its picture the ring of light fills.
const RING_FILLS := 0.86
const WORD_RING := preload("res://assets/painted/battle/word-ring.webp")
const FLAME := preload("res://assets/painted/battle/flame.webp")
const TAP_COLORS: Array[Color] = [Color("ffe27a"), Color.WHITE]
const DUST_COLORS: Array[Color] = [Color("ffe27a"), Color.WHITE]
const DIM_COLORS: Array[Color] = [Color("8a86a6"), Color("4c4870")]
const DEBUG_SPEED := 4
const LEFTOVER_STARS := 8
const MENDING: Array[Color] = [AimView.MEND, Color.WHITE]
## The middle of a hero, seen from their feet.
const MENDS_AT := Vector2(0, -70)

enum Lesson { BUILD, CALL, MOVE, GROW, DONE }

const NOOK_IDEAS: Array[String] = ["Cozy Nook", "Clover Corner", "Sunny Hollow", "Bunny Meadow", "Star Glade", "Honey Hill"]
const DUST_IDEAS: Array[String] = ["Stardust", "Sparkles", "Moonbeams", "Glitter", "Wishes", "Star Crumbs"]
const DINO_IDEAS: Array[String] = ["Chomper", "Stompy", "Zoomy", "Grumbles", "Bumpy", "Spike", "Rumble", "Wobbles", "Snapper"]

var _battle: Battle
var _floppy := FloppyView.new()
## Everyone who is here, Floppy too, with the rings under their feet and the Lumari who fly with them.
var _heroes: Dictionary[Hero, FloppyView] = {}
var _rings: Dictionary[Hero, FootRing] = {}
var _partners: Dictionary[Hero, PartnerView] = {}
## The casting and the magic pictures of everyone whose spell is aimed.
var _spells: Dictionary[Hero, Array] = {}
## The next tap on the ground sends this hero. With null it sends Floppy.
var _picked: Hero:
	set(value):
		_picked = value
		for hero in _rings:
			_rings[hero].is_chosen = hero == value
## The ring she aims in, or null while she doesn't aim.
var _aim: AimView
## The finger that aims, or -1, and where it is on the screen.
var _finger := -1
var _finger_at := Vector2.ZERO
var _pylon := PylonView.new()
var _stones: Array[StoneView] = []
var _dinosaurs: Dictionary[Battle.Dinosaur, DinosaurView] = {}
var _drops: Dictionary[Battle.Drop, DropView] = {}
var _wishes: Dictionary[Weather.Star, WishingStarView] = {}
var _sky := SkyView.new()
var _bubble := WaveBubble.new()
var _reach := ReachRing.new()
var _popup: Control
## Kinds to name once the path is clear.
var _to_name: Array[EnemyData] = []
## The battle just ended and its card hasn't come up yet.
var _waiting_for_card := false
var _speed := 1
## How often weather was called from the test panel.
var _weather_calls := 0

@onready var _world: Node2D = $World
@onready var _ground: Sprite2D = $World/Ground
@onready var _portal: Node2D = $World/Portal
@onready var _things: Node2D = $World/Things
@onready var _effects: Node2D = $World/Effects
@onready var _arrow: Sprite2D = $World/Arrow
@onready var _hud: Hud = $Hud
@onready var _sounds: Sounds = $Sounds


func _ready() -> void:
	_floppy.scale = Vector2.ONE * FLOPPY_SCALE
	_things.add_child(_floppy)
	_things.add_child(_pylon)
	_reach.hide()
	_world.add_child(_reach)
	_sky.z_index = 8
	add_child(_sky)
	_bubble.pressed.connect(_call_wave)
	_hud.add_child(_bubble)
	_hud.skill_pressed.connect(
		func(id: StringName) -> void:
			if not _popup and not _waiting_for_card:
				_battle.press_skill(_battle.who_is(id))
	)
	_hud.book_pressed.connect(_open_book)
	_hud.debug_pressed.connect(_open_debug)
	_hud.academy_pressed.connect(
		func() -> void:
			if not _popup and _battle.is_calm() and not _waiting_for_card:
				_leave()
	)
	# Someone may have joined since she was here last.
	GameState.update_squad()
	_follow_battle()
	_announce_offline()
	_open_first_popups.call_deferred()
	Music.play(&"defense")


func _exit_tree() -> void:
	Engine.time_scale = 1


## Shows the battle in GameState. Called again when a new one starts.
func _follow_battle() -> void:
	_battle = GameState.battle
	var map := _battle.map
	_ground.texture = map.ground
	# Mirrored past its edges, for an iPad that is taller than the design.
	_ground.region_rect = Rect2(Vector2.ZERO, map.ground.get_size()).grow(EDGE * map.ground.get_height())
	_ground.scale = Vector2.ONE * GROUND_HEIGHT / map.ground.get_height()
	_portal.position = _point(_battle.curve.sample_baked(0)) + PORTAL_OFFSET
	_pylon.position = _point(_battle.curve.sample_baked(_battle.curve.get_baked_length())) + PYLON_OFFSET
	_show_heroes()
	for stone in _stones:
		stone.queue_free()
	_stones.clear()
	for i in _battle.stones.size():
		var stone := StoneView.make(_battle, i)
		stone.position = _point(_battle.stones[i])
		_stones.append(stone)
		_things.add_child(stone)
	_bubble.position = map.bubble
	_bubble.battle = _battle
	_bubble.forget()
	_battle.wave_called.connect(_on_wave_called)
	_battle.wave_cleared.connect(_on_wave_cleared)
	_battle.dinosaur_arrived.connect(_on_dinosaur_arrived)
	_battle.tower_hatched.connect(_on_tower_hatched)
	_battle.tower_grew.connect(_on_tower_grew)
	_battle.tower_left.connect(_on_tower_left)
	_battle.sparkle_sent.connect(_on_sparkle_sent)
	_battle.sparkle_landed.connect(func(dinosaur: Battle.Dinosaur) -> void: _dinosaurs[dinosaur].squash())
	_battle.burst.connect(_on_burst)
	_battle.defeated.connect(_on_defeated)
	_battle.reached_pylon.connect(_on_reached_pylon)
	_battle.stardust_dropped.connect(_on_stardust_dropped)
	_battle.stardust_landed.connect(_on_stardust_landed)
	_battle.fire_breathed.connect(_on_fire_breathed)
	_battle.word_spoken.connect(_on_word_spoken)
	_battle.hero_sent.connect(_on_hero_sent)
	_battle.partner_sent.connect(_on_partner_sent)
	_battle.hero_dizzy.connect(_on_hero_dizzy)
	_battle.skill_used.connect(_on_skill_used)
	_battle.skill_landed.connect(_on_skill_landed)
	_battle.mended.connect(_on_mended)
	_battle.out_of_puff.connect(_on_out_of_puff)
	_battle.star_caught.connect(_on_star_caught)
	_battle.ended.connect(_on_ended)
	_battle.weather.came.connect(_on_weather_came)
	_battle.weather.cleared.connect(_sky.clear)
	_battle.weather.star_fell.connect(_on_star_fell)
	_battle.weather.star_faded.connect(_on_star_faded)


func _show_heroes() -> void:
	for hero in _heroes:
		if _heroes[hero] != _floppy:
			_heroes[hero].queue_free()
		if hero in _partners:
			_partners[hero].queue_free()
		if hero in _rings:
			_rings[hero].queue_free()
	_heroes.clear()
	_rings.clear()
	_partners.clear()
	_spells.clear()
	_picked = null
	for hero in _battle.heroes:
		var is_floppy := hero == _battle.hero
		var view := _floppy if is_floppy else FloppyView.new(hero.data)
		view.walker = hero
		view.scale = Vector2.ONE * FLOPPY_SCALE
		view.position = _point(hero.position)
		_heroes[hero] = view
		if not is_floppy:
			_things.add_child(view)
			_spells[hero] = [load(hero.data.cast_path), load(hero.data.magic_path)]
		# Alone she needs none: every tap is for her.
		if _battle.heroes.size() > 1:
			_rings[hero] = FootRing.new()
			_rings[hero].color = hero.data.color
			_rings[hero].position = view.position
			_add_to_ground(_rings[hero])
		if hero.data.partner_picture:
			_partners[hero] = PartnerView.make(hero.data)
			_partners[hero].scale = view.scale
			_partners[hero].follow(view.position, false, 0)
			_things.add_child(_partners[hero])


## Under everyone.
func _add_to_ground(flat: Node2D) -> void:
	_world.add_child(flat)
	_world.move_child(flat, _things.get_index())


func _follow(hero: Hero, delta: float) -> void:
	var view := _heroes[hero]
	view.position = _point(hero.position)
	if hero in _rings:
		_rings[hero].position = view.position
	if hero in _partners:
		_partners[hero].follow(view.position, view.looks_left(), delta)
	var target := _battle.target_of(hero)
	if target:
		view.wind_up(hero.cooldown / _speed, target.position.x < hero.position.x)


func _process(delta: float) -> void:
	if _popup or _waiting_for_card:
		_battle.aiming = null
	if not _popup:
		var slice := minf(delta, Catalog.balance.max_step_sec)
		for i in _speed:
			_battle.step(slice)
	for hero in _heroes:
		_follow(hero, delta)
	if _picked and _picked.is_dizzy():
		_picked = null
	_show_aim()
	for dinosaur in _dinosaurs:
		_dinosaurs[dinosaur].position = _point(dinosaur.position)
	var can_build := _battle.stardust >= _cheapest()
	for stone in _stones:
		stone.glowing = can_build and (_battle.is_calm() or GameState.lesson == Lesson.BUILD)
	_teach()


func _unhandled_input(event: InputEvent) -> void:
	if _popup or _waiting_for_card:
		return
	var drag := event as InputEventScreenDrag
	if drag and drag.index == _finger:
		_finger_at = _in_world(drag)
	var touch := event as InputEventScreenTouch
	if not touch:
		return
	if touch.pressed and _battle.aiming:
		if _finger < 0:
			_finger = touch.index
			_finger_at = _in_world(touch)
	elif touch.pressed:
		_tap(_in_world(touch))
	elif touch.index == _finger:
		_finger = -1
		# It lands where she lets go, so she can slide the circle to the right place first.
		if not touch.canceled:
			_battle.aim_at(_in_world(touch) / TILE)


func _in_world(event: InputEvent) -> Vector2:
	return _world.make_input_local(event).position


## The ring and the circle, and a slower game, for as long as she aims.
func _show_aim() -> void:
	var hero := _battle.aiming
	Engine.time_scale = _battle.pace()
	if _aim and (not hero or _aim.walker != hero):
		_aim.queue_free()
		_aim = null
	if not hero:
		_finger = -1
		return
	if not _aim:
		_finger = -1
		_aim = AimView.make(hero, hero.data, TILE)
		_add_to_ground(_aim)
	# Until she touches the ground, it waits on the nearest dinosaur.
	var nearest := _battle.target_of(hero, true)
	var landing := nearest.position if nearest else hero.position
	_aim.follow(_finger_at / TILE if _finger >= 0 else landing)


func _point(tiles: Vector2) -> Vector2:
	return tiles * TILE


func _on_screen(point: Vector2) -> Vector2:
	return _hud.to_local(_world.to_global(point))


# Taps


func _tap(point: Vector2) -> void:
	# A tap where the bubble is about to be was meant for the bubble.
	if Rect2(_bubble.position - WaveBubble.SIZE / 2, WaveBubble.SIZE).has_point(_on_screen(point)):
		return
	for stone in _stones:
		if STONE_AREA.has_point(point - stone.position):
			_picked = null
			_open_stone(stone)
			return
	var under := _under(point)
	if under:
		# The next one behind, if two stand together. After the last nobody is picked.
		var next := under.find(_picked) + 1
		_picked = under[next] if next < under.size() else null
		_sounds.play(&"place")
		return
	var goal := point / TILE
	var on_path := _battle.curve.get_closest_point(goal)
	if on_path.distance_to(goal) < PATH_SNAP:
		goal = on_path
		if _dinosaurs and _picked in [null, _battle.hero]:
			_learned(Lesson.MOVE)
	(_picked if _picked else _battle.hero).go_to(goal)
	_picked = null
	_effects.add_child(Burst.make(point, TAP_COLORS, 5))


## The heroes a tap here is on, the one in front first. Nobody when Floppy is alone, because every tap is for her.
func _under(point: Vector2) -> Array[Hero]:
	var under: Array[Hero] = []
	under.assign(_rings.keys().filter(func(hero: Hero) -> bool: return HERO_AREA.has_point(point - _heroes[hero].position) and not hero.is_dizzy()))
	under.sort_custom(func(a: Hero, b: Hero) -> bool: return a.position.y > b.position.y)
	return under


func _open_stone(stone: StoneView) -> void:
	var tower := _battle.tower_at(stone.index)
	if tower and tower.hatching_left > 0:
		return
	var menu := StoneMenu.new(_battle, _on_screen(stone.position), tower, _open_kinds())
	if tower:
		_reach.position = stone.position
		_reach.radius = tower.kind.reach * TILE
		_reach.queue_redraw()
		_reach.show()
		menu.grow_pressed.connect(func() -> void: _battle.grow(tower))
		menu.home_pressed.connect(func() -> void: _battle.send_home(tower))
	else:
		menu.kind_picked.connect(func(kind: FamiliarData) -> void: _battle.build(kind, stone.index))
	menu.closed.connect(
		func() -> void:
			_popup = null
			_reach.hide()
	)
	_popup = menu
	_hud.add_child(menu)


func _open_kinds() -> Array[FamiliarData]:
	return Catalog.familiars().filter(func(kind: FamiliarData) -> bool: return kind.id in GameState.kinds)


func _cheapest() -> int:
	return _open_kinds().map(func(kind: FamiliarData) -> int: return kind.tier_prices[0]).min()


# Towers


func _on_tower_hatched(tower: Tower) -> void:
	_sounds.play(&"egg")
	_learned(Lesson.BUILD)
	_save_if_calm()
	var stone := _stones[tower.stone]
	# Welcomed when it steps out, unless she has sent it home or left by then.
	var tween := stone.create_tween()
	tween.tween_interval(_battle.balance.hatch_sec)
	tween.tween_callback(
		func() -> void:
			_sounds.play(&"cheer" if tower.glow else &"place")
			_effects.add_child(Burst.make(stone.position + Vector2(0, -60), [tower.color(), Color.WHITE] as Array[Color], 14 + 8 * tower.glow))
			if tower.glow:
				_rise("%s! +%d%%" % [Lumari.RARITY_NAMES[tower.glow], roundi(_battle.balance.glow_power[tower.glow] * 100)], stone.position + Vector2(0, -90), tower.color().lightened(0.4))
	)


func _on_tower_grew(tower: Tower) -> void:
	_sounds.play(&"welcome")
	_learned(Lesson.GROW)
	_save_if_calm()
	_effects.add_child(Burst.make(_stones[tower.stone].position + Vector2(0, -60), [tower.color(), Color.WHITE] as Array[Color], 24))


func _on_tower_left(tower: Tower, refund: int) -> void:
	_sounds.play(&"place")
	_save_if_calm()
	var at := _stones[tower.stone].position + Vector2(0, -60)
	_effects.add_child(Burst.make(at, [tower.color(), Color.WHITE] as Array[Color], 18))
	_rise("+%d" % refund, at)


func _save_if_calm() -> void:
	if _battle.is_calm():
		EventBus.progress_made.emit()


# A wave


func _call_wave() -> void:
	if _popup or _waiting_for_card:
		return
	_battle.call_wave()


func _on_wave_called(bonus: int) -> void:
	EventBus.progress_made.emit()
	_sounds.play(&"horn")
	_learned(Lesson.CALL)
	if bonus:
		_rise("+%d" % bonus, _portal.position + Vector2(-60, 160))
	_hud.note("The last wave!" if _battle.wave == _battle.map.waves.size() else "Here they come!")


func _on_wave_cleared() -> void:
	EventBus.progress_made.emit()
	_sounds.play(&"welcome")
	_hud.announce("Wave %d done!" % _battle.wave, Color("fff3a0"))
	_name_new_kinds()


func _on_dinosaur_arrived(dinosaur: Battle.Dinosaur) -> void:
	var view := DinosaurView.make(dinosaur)
	view.position = _point(dinosaur.position)
	_dinosaurs[dinosaur] = view
	_things.add_child(view)
	if dinosaur.kind.is_boss:
		view.z_index = 1
		_sounds.play(&"roar")
		_hud.note("%s the Dragon is coming!" % GameState.kind_name(dinosaur.kind))


func _on_sparkle_sent(tower: Tower, dinosaur: Battle.Dinosaur) -> void:
	var stone := _stones[tower.stone]
	var start := stone.position
	if stone.tower_view():
		start += stone.tower_view().middle()
		stone.tower_view().bounce()
	_sounds.play(&"sparkle")
	var texture := tower.kind.sparkle_texture
	_send_bolt(start, _dinosaurs[dinosaur], texture, _magic_colors(tower.kind.sparkle_colors), Art.size(texture).x, 0.3 if dinosaur.kind.is_boss else 0.6)


func _on_hero_sent(hero: Hero, dinosaur: Battle.Dinosaur) -> void:
	_sounds.play(&"throw")
	var view := _dinosaurs[dinosaur]
	var start := _heroes[hero].send(dinosaur.position.x < hero.position.x)
	_send_bolt(start, view, hero.data.throw_picture, hero.data.magic_colors, hero.data.throw_size, 0.3 if dinosaur.kind.is_boss else 1.0)


## `knocks` is how hard it rocks whoever it lands on.
func _send_bolt(start: Vector2, view: DinosaurView, texture: Texture2D, colors: Array[Color], across: float, knocks: float) -> void:
	var last := [Vector2.ZERO]
	var aim := func() -> Vector2:
		if is_instance_valid(view):
			last[0] = view.position + view.middle()
		return last[0]
	var land := func() -> void:
		_sounds.play(&"hit")
		if is_instance_valid(view):
			view.knock(signf(view.position.x - start.x), knocks)
	_effects.add_child(MagicBolt.make(start, aim, _battle.balance.sparkle_flight_sec, texture, colors, across, land))


## Light, main and deep, from the one or two colours a kind of Lumari has.
func _magic_colors(sparkles: Array[Color]) -> Array[Color]:
	var main := sparkles[0]
	return [main.lerp(Color.WHITE, 0.8), main, main.darkened(0.3)]


func _on_burst(at: Vector2, tower: Tower) -> void:
	_grow_ring(_point(at), tower.kind.burst_reach, tower.kind.sparkle_colors[0])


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
		_hud.note("You beat %s!" % GameState.kind_name(dinosaur.kind))


func _on_reached_pylon(dinosaur: Battle.Dinosaur) -> void:
	_dinosaurs[dinosaur].run_home()
	_dinosaurs.erase(dinosaur)
	_pylon.shake()
	_effects.add_child(Burst.make(_pylon.position + PylonView.CRYSTAL, DIM_COLORS, 10))
	_rise("-%d" % dinosaur.kind.lights_dimmed, _pylon.position + PylonView.CRYSTAL + Vector2(0, -80), Color("dcb0ff"))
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
	else:
		if caught:
			_sounds.play(&"scoop")
			_rise("+%d" % worth, view.position)
		_fly_star(view.position, _total_point(), 0)
	view.queue_free()


func _on_fire_breathed(dragon: Battle.Dinosaur, tower: Tower) -> void:
	_sounds.play(&"roar")
	_hud.note("%s fell asleep!" % tower.kind.display_name)
	var from := _dinosaurs[dragon].breathe_out()
	var to := _stones[tower.stone].position + Vector2(0, -70)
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
	_rise("BE GONE!", _floppy.position + Vector2(0, -150))
	_grow_ring(_floppy.position, _battle.balance.word_reach, Color.WHITE)
	_sounds.play(&"boom")
	var colors := FloppyView.FLOPPY.magic_colors
	_effects.add_child(MagicBloom.make(_floppy.position + Vector2(0, -60), colors, _battle.balance.word_reach * TILE * 1.4, 0.5))
	_effects.add_child(Burst.spray(_floppy.position + Vector2(0, -80), colors, 40, Vector2.UP))
	_effects.add_child(Burst.make(_floppy.position + Vector2(0, -60), DUST_COLORS, 30))


## A small sparkle to the friend who gets the puff.
func _on_partner_sent(hero: Hero, friend: Hero) -> void:
	_sounds.play(&"sparkle")
	var view := _heroes[friend]
	var last := [Vector2.ZERO]
	var aim := func() -> Vector2:
		if is_instance_valid(view):
			last[0] = view.position + MENDS_AT
		return last[0]
	_effects.add_child(MagicBolt.make(_partners[hero].send(), aim, _battle.balance.mend_flight_sec, hero.data.throw_picture, hero.data.magic_colors, hero.data.partner_sparkle))


func _on_mended(hero: Hero) -> void:
	_effects.add_child(Burst.make(_heroes[hero].position + MENDS_AT, MENDING, 18))
	_rise("Puff back!", _heroes[hero].position + Vector2(0, -80), AimView.MEND)


func _on_hero_dizzy(hero: Hero) -> void:
	_sounds.play(&"dim")
	_hud.note("%s is out of puff!" % hero.data.display_name)


func _on_skill_used(hero: Hero) -> void:
	var to_the_left := hero.skill_at.x < hero.position.x
	_heroes[hero].cast(hero.data, _spells[hero][0], to_the_left)
	var magic := SpellView.make(hero.data, _spells[hero][1], to_the_left)
	# Just behind whoever stands in the middle of it.
	magic.position = _point(hero.skill_at) + Vector2(0, -1)
	_things.add_child(magic)
	_sounds.play(&"shimmer")


func _on_skill_landed(hero: Hero) -> void:
	var data := hero.data
	var at := _point(hero.skill_at)
	_sounds.play(data.skill_sound)
	_sounds.play(&"boom")
	_rise(data.skill_words, _heroes[hero].position + Vector2(0, -data.cast_height * FLOPPY_SCALE + 20), data.skill_color)
	_grow_ring(at, data.skill_spread, data.skill_color)
	_effects.add_child(MagicBloom.make(at + Vector2(0, -40), data.magic_colors, data.skill_spread * TILE * 1.4, 0.5))
	_effects.add_child(Burst.spray(at + Vector2(0, -60), data.magic_colors, 40, Vector2.UP))
	for dinosaur in _battle.in_skill_reach(hero):
		_dinosaurs[dinosaur].knock(-1 if dinosaur.position.x < hero.skill_at.x else 1, 0.3 if dinosaur.kind.is_boss else 1.8)


func _on_out_of_puff(tower: Tower) -> void:
	_sounds.play(&"dim")
	_hud.note("%s is out of puff!" % tower.kind.display_name)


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


func _on_star_caught(star: Weather.Star, tower: Tower) -> void:
	var from := _wishes[star].position + WishingStarView.REST
	_wishes[star].queue_free()
	_wishes.erase(star)
	if _should_ask("stars"):
		GameState.asked.append("stars")
	_floppy.cheer()
	_effects.add_child(Burst.make(from, star.kind.rim_colors, 24))
	if not tower:
		_sounds.play(&"scoop")
		_rise("+%d" % _battle.balance.star_burst_stardust, from)
		for i in 5:
			_fly_star(from, _total_point(), i * 0.06)
		return
	_sounds.play(&"shimmer")
	var stone := _stones[tower.stone]
	var to := stone.position + Vector2(0, -70)
	_beam(from, to, star.kind.rim_colors)
	if stone.tower_view():
		stone.tower_view().flash()
	_effects.add_child(Burst.make(to, star.kind.rim_colors, 30))
	var shown := PaperPopup.picture(tower.kind.tier_textures[tower.tier - 1], FamiliarData.POSES, 2.2)
	shown.material = Shimmer.material(tower.shimmer)
	_hud.show_card(PaperPopup.framed(shown, tower.color(), 6), "A %s is %s!" % [tower.kind.display_name, star.kind.shimmer_name])
	EventBus.progress_made.emit()


# How it ends


func _on_ended(won: bool) -> void:
	for dinosaur in _dinosaurs:
		_dinosaurs[dinosaur].run_home()
	_dinosaurs.clear()
	for drop in _drops:
		_drops[drop].queue_free()
	_drops.clear()
	EventBus.progress_made.emit()
	# A breath, so she sees the last of it before the card comes up.
	_waiting_for_card = true
	if won:
		_floppy.cheer()
		# What is left over pours into the Ward Pylon.
		for i in LEFTOVER_STARS:
			_fly_star(_total_point(), _pylon.position + PylonView.CRYSTAL, i * 0.08)
	await get_tree().create_timer(1.3 if won else 0.9).timeout
	_waiting_for_card = false
	_sounds.play(&"cheer" if won else &"over")
	var card := ResultPopup.new(_battle, GameState.won_bricks)
	card.retry_pressed.connect(
		func() -> void:
			_battle.retry()
			_bubble.forget()
			EventBus.progress_made.emit()
	)
	card.again_pressed.connect(_start_map_again)
	card.academy_pressed.connect(
		func() -> void:
			GameState.start_battle(_battle.map)
			academy_pressed.emit()
	)
	card.closed.connect(_name_new_kinds, CONNECT_DEFERRED)
	_open(card)


func _start_map_again() -> void:
	_battle.weather.stop()
	GameState.start_battle(_battle.map)
	_follow_battle()
	EventBus.progress_made.emit()


func _leave() -> void:
	_battle.weather.stop()
	academy_pressed.emit()


## Names for everyone new, one after another.
func _name_new_kinds() -> void:
	if _to_name and not _popup:
		_name_kind(_to_name.pop_front(), "You beat a new dinosaur! Its name?", _name_new_kinds)


# Effects


func _total_point() -> Vector2:
	return _world.to_local(_hud.to_global(Hud.TOTAL_POINT))


## A ring that opens until it reaches as far as the light does, in tiles.
func _grow_ring(at: Vector2, reach: float, color: Color) -> void:
	var ring := Art.sprite(WORD_RING)
	ring.position = at
	ring.modulate = color
	ring.scale = Vector2.ONE * 0.2
	_effects.add_child(ring)
	var full := reach * TILE * 2 / WORD_RING.get_width() / RING_FILLS
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector2(full, full), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(ring, "modulate:a", 0.0, 0.35)
	tween.tween_callback(ring.queue_free)


## A line of light from one point to another.
func _beam(from: Vector2, to: Vector2, colors: Array[Color]) -> void:
	var beam := Node2D.new()
	_effects.add_child(beam)
	var rainbow := Gradient.new()
	rainbow.colors = PackedColorArray(colors)
	rainbow.offsets = PackedFloat32Array(range(colors.size()).map(func(i: int) -> float: return i / maxf(1, colors.size() - 1)))
	for part: Array in [[34.0, 0.35], [18.0, 0.9], [6.0, 1.0]]:
		var line := Line2D.new()
		line.points = [from, to]
		line.width = part[0]
		line.modulate.a = part[1]
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		if part[0] > 10:
			line.gradient = rainbow
		beam.add_child(line)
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


func _rise(text: String, from: Vector2, color := Color.WHITE) -> void:
	var words := Art.label(67, 700)
	words.add_theme_color_override("font_color", color)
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


func _ask_name(question: String, current: String, give: Callable, shown: Control, ideas: Array[String], after := Callable()) -> void:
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
	var shown := PaperPopup.picture(kind.sprite_texture, EnemyData.POSES, 1.8 if kind.is_boss else 4.0)
	_ask_name(question, GameState.kind_name(kind), give, shown, DINO_IDEAS, after)


## News for someone with an older game, and the first time she names her treasure.
func _open_first_popups() -> void:
	if GameState.moved_bricks >= 0:
		_tell_what_moved()
	elif _should_ask("stardust"):
		_name_thing("stardust", "What is your treasure called?", DUST_IDEAS)


func _tell_what_moved() -> void:
	var news := ChoicePopup.new("Something new!", "Dinosaurs now come to whole maps, and each battle starts fresh.")
	if GameState.friends:
		news.add_text("Your Lumari friends live at the Academy now.\nFind them in the Lumari Book.")
	if GameState.moved_bricks:
		news.add_text("Your %s became %d Bricks for the Academy!" % [GameState.name_of("stardust"), GameState.moved_bricks])
	news.add_answer("Let's go!")
	news.closed.connect(
		func() -> void:
			GameState.moved_bricks = -1
			EventBus.progress_made.emit()
			_open_first_popups.call_deferred()
	)
	_open(news)


func _open_book(tab := 0) -> void:
	var book := BookPopup.new(tab)
	book.rename.connect(
		func(question: String, thing: String) -> void:
			var kind := Catalog.enemy(thing.trim_prefix("kind:"))
			if kind:
				_name_kind(kind, question, _open_book.bind(2))
			else:
				_name_thing(thing, question, NOOK_IDEAS if thing == "nook" else DUST_IDEAS, _open_book.bind(3))
	)
	_open(book)


func _open_debug() -> void:
	if _popup:
		return
	var popup := DebugPopup.new("Speed %dx" % _speed)
	popup.chosen.connect(_debug, CONNECT_DEFERRED)
	_open(popup)


func _debug(what: StringName) -> void:
	match what:
		&"stardust": _battle.stardust += 500
		&"weather": _call_weather()
		&"fast": _speed = 1 if _speed > 1 else DEBUG_SPEED
		&"kinds":
			for kind in Catalog.familiars():
				if kind.id not in GameState.kinds:
					GameState.kinds.append(kind.id)
		&"skills":
			for skill in Catalog.skills():
				if skill.id not in GameState.skills:
					GameState.skills.append(skill.id)
		&"names":
			GameState.names.clear()
			GameState.asked.clear()
			_open_first_popups()
		&"map":
			if _battle.is_calm() and not _waiting_for_card:
				_start_map_again()
		&"new":
			if _battle.is_calm() and not _waiting_for_card:
				_ask_new_game()
	EventBus.progress_made.emit()


## The next of the weathers each time: right away in a wave, or early in the one that comes next.
func _call_weather() -> void:
	var all := Catalog.weathers()
	var wanted := all[_weather_calls % all.size()]
	_weather_calls += 1
	if _battle.is_calm():
		_battle.weather.call_for_next_wave(wanted)
		_hud.note("%s comes in the next wave" % wanted.display_name)
	else:
		_battle.weather.start(wanted)


func _ask_new_game() -> void:
	var popup := ChoicePopup.new("Start a new game?", "This forgets everything, the Academy too.")
	popup.add_answer("Keep playing")
	popup.add_answer(
		"Start again",
		func() -> void:
			_battle.weather.stop()
			GameState.start_new_game()
			_follow_battle()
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
	if _battle.aiming:
		text = "Tap inside the ring to cast. Tap outside it to save the spell"
	elif _wishes and _should_ask("stars"):
		at = _wishes.values()[0].position + Vector2(0, -110)
		text = "Sydney: Wishing stars! Run Floppy to catch them."
	else:
		match GameState.lesson:
			Lesson.BUILD:
				at = _stones[0].position + Vector2(0, -100)
				text = "Tap a tower stone to hatch a Lumari!"
			Lesson.CALL:
				at = _world.to_local(_hud.to_global(_battle.map.bubble)) + Vector2(0, -170)
				text = "Hatch more, or tap here to start!"
			Lesson.MOVE:
				for dinosaur in _dinosaurs:
					if dinosaur.is_out():
						at = _point(_battle.curve.sample_baked(dinosaur.along + 2)) + Vector2(0, -70)
						text = "Tap the path! Floppy can stand in their way."
						break
			Lesson.GROW:
				for tower in _battle.towers:
					if tower.hatching_left <= 0 and tower.grow_price() and _battle.stardust >= tower.grow_price():
						at = _stones[tower.stone].position + Vector2(0, -230)
						text = "Tap this Lumari to help it grow!"
						break
	_hud.hint(text if not _popup else "")
	_arrow.visible = at.is_finite() and not _popup
	if _arrow.visible:
		var bounce := 0.0 if GameState.calm else absf(sin(Time.get_ticks_msec() / 260.0)) * -28
		_arrow.position = at + Vector2(0, bounce)


## On the first visit, says when the page has finished storing the game for offline play.
func _announce_offline() -> void:
	if not OS.has_feature("web"):
		return
	while not JavaScriptBridge.eval("window.offlineNews === 'ready'", true):
		await get_tree().create_timer(1.0).timeout
	JavaScriptBridge.eval("window.offlineNews = 'told'", true)
	_hud.note("Ready to play offline")
