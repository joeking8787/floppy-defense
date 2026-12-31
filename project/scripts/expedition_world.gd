class_name ExpeditionWorld
extends Node2D
## An Expedition on screen: turns taps into orders and shows what the rules say happened.
## The rules live in Expedition. Points here are in the World node, where a tile is 128 wide.

signal academy_pressed
signal again_pressed

const TILE := 128.0
## Everyone stands as tall here as in a battle, and pictures from the Academy are made smaller to match.
const FRIEND_SCALE := GroveWorld.FLOPPY_SCALE
const TREE_SCALE := 0.86
const SOFT := preload("res://scenes/soft.gdshader")
const HIDEOUT := preload("res://assets/painted/academy/hideout.webp")
const TREES: Array[Texture2D] = [
	preload("res://assets/painted/small/woods-tree-round.webp"), preload("res://assets/painted/small/woods-tree-pine.webp"),
	preload("res://assets/painted/small/woods-tree-round.webp"), preload("res://assets/painted/small/woods-tree-small.webp"),
	preload("res://assets/painted/small/woods-tree-blossom.webp"), preload("res://assets/painted/small/woods-tree-pine.webp"),
]
const STONES: Array[Texture2D] = [
	preload("res://assets/painted/small/rock.webp"), preload("res://assets/painted/small/stump.webp"),
	preload("res://assets/painted/small/log.webp"),
]
const BUSHES: Array[Texture2D] = [preload("res://assets/painted/small/woods-bush.webp"), preload("res://assets/painted/small/woods-bush-flower.webp")]
const PLANTS: Array[Texture2D] = [
	preload("res://assets/painted/small/ferns.webp"), preload("res://assets/painted/small/tall-grass.webp"),
	preload("res://assets/painted/small/woods-glowcaps.webp"),
]
## One grass tile in this many has a plant she can walk over.
const PLANT_EVERY := 9
## Rows of trees above the map.
const SKY_ROWS := 3
## The heroes stand a little below the middle, because the hint covers the top.
const LOOK_UP := Vector2(0, -240)
const GOLD: Array[Color] = [Color("ffe27a"), Color.WHITE]
const SEAL_LIGHT: Array[Color] = [PylonView.LIGHT_COLOR, Color.WHITE]
## Dinosaurs slide to where a spell pushes them this fast, in tiles each second. Further than SLIDES they are simply there.
const SLIDE_SPEED := 14.0
const SLIDES := 2.0
const DUST: Array[Color] = [Color("e6d3b3"), Color("c4a884")]
const MENDING: Array[Color] = [AimView.MEND, Color.WHITE]
## The middle of a hero, seen from their feet.
const MENDS_AT := Vector2(0, -70)
const ARROW_MARGIN := Rect2(90, 220, 180, 400)
const NEARLY_SEEN := 110.0
const FAMILY_IDEAS: Array[String] = ["Bramble", "Clover", "Acorn", "Hazel", "Fern", "Thistle", "Willow", "Barley"]
const SEEN := "expedition"
## How far above what she goes to the arrow floats.
const ARROW_LIFT := 250.0
const ARROW_OVER_PORTAL := 390.0

var _expedition: Expedition
var _heroes: Dictionary[Expedition.Member, FloppyView] = {}
var _partners: Dictionary[Expedition.Member, PartnerView] = {}
var _rings: Dictionary[Expedition.Member, Node2D] = {}
var _beasts: Dictionary[Expedition.Beast, BeastView] = {}
var _stops: Dictionary[Expedition.Stop, StopView] = {}
var _portals: Dictionary[WardPylon, PortalView] = {}
## The casting and the magic pictures of each hero.
var _spells: Dictionary[Expedition.Member, Array] = {}
## The same for all scenery, so it is still drawn in one go.
var _soft := ShaderMaterial.new()
## Null on a Foray.
var _hideout: Sprite2D
var _popup: PaperPopup
var _is_ending := false
## She has moved, so the first hint can go.
var _has_moved := false
## The ring she aims in, or null while she doesn't aim.
var _aim: AimView
## The finger that aims, or -1, and where it is on the screen.
var _finger := -1
var _finger_at := Vector2.ZERO

@onready var _world: Node2D = $World
@onready var _flat: Node2D = $World/Flat
@onready var _things: Node2D = $World/Things
@onready var _effects: Node2D = $World/Effects
@onready var _arrow: Sprite2D = $World/Arrow
@onready var _camera: FollowCamera = $World/Camera
@onready var _hud: ExpeditionHud = $Hud
@onready var _sounds: Sounds = $Sounds


## A coloured ring under someone's feet, brighter for the one who goes alone.
class FootRing:
	extends Node2D
	var color := Color.WHITE
	var is_chosen := false:
		set(value):
			if value != is_chosen:
				is_chosen = value
				queue_redraw()

	func _draw() -> void:
		draw_set_transform(Vector2(0, -4), 0, Vector2(1, 0.42))
		draw_arc(Vector2.ZERO, 46, 0, TAU, 40, Color("3a2a34", 0.45), 11, true)
		draw_arc(Vector2.ZERO, 46, 0, TAU, 40, Color(color, 1.0 if is_chosen else 0.8), 10 if is_chosen else 6, true)


func _ready() -> void:
	_expedition = GameState.expedition
	_soft.shader = SOFT
	var map := _expedition.map
	var ground := GroundView.make(map.ground(), TILE / GroundView.TILE, true)
	ground.scale = Vector2.ONE * TILE / GroundView.TILE
	_flat.add_child(ground)
	_place_things(map)
	for lantern in _expedition.lanterns:
		_add_stop(lantern, false)
	for crate in _expedition.crates:
		_add_stop(crate, true)
	for pylon in _expedition.pylons:
		var view := PortalView.make(pylon, TILE, map.placing_reach)
		_portals[pylon] = view
		_flat.add_child(view.ring)
		_things.add_child(view)
	for beast in _expedition.beasts:
		_add_beast(beast)
	for hero in _expedition.heroes:
		_add_hero(hero)
	# Higher than the map, so what stands at its top isn't under the hint.
	_camera.bounds = Rect2(Vector2.ZERO, map.size() * TILE).grow_side(SIDE_TOP, SKY_ROWS * TILE)
	_camera.target = _middle() + LOOK_UP
	_camera.make_current()
	_camera.jump()
	_hud.menu_pressed.connect(_open_menu)
	_hud.debug_pressed.connect(_open_debug)
	_hud.quest_book_pressed.connect(_open_quest_book)
	_hud.home_pressed.connect(_ask_to_leave)
	_hud.place_pressed.connect(_place_pylon)
	_hud.hero_pressed.connect(func(hero: Expedition.Member) -> void: _hud.chosen = null if _hud.chosen == hero or hero.is_dizzy else hero)
	_hud.skill_pressed.connect(_expedition.press_skill)
	_expedition.dinosaur_woke.connect(_on_woke)
	_expedition.sparkle_sent.connect(_on_sparkle_sent)
	_expedition.partner_sent.connect(_on_partner_sent)
	_expedition.mended.connect(_on_mended)
	_expedition.warned.connect(func(beast: Expedition.Beast) -> void: _flat.add_child(WarnCircle.make(beast, TILE)))
	_expedition.bumped.connect(_on_bumped)
	_expedition.beaten.connect(_on_beaten)
	_expedition.pebble_found.connect(_on_pebble_found)
	_expedition.skill_used.connect(_on_skill_used)
	_expedition.skill_landed.connect(_on_skill_landed)
	_expedition.hero_dizzy.connect(_on_hero_dizzy)
	_expedition.hero_up.connect(func(hero: Expedition.Member) -> void: _heroes[hero].cheer())
	_expedition.lantern_lit.connect(_on_lantern_lit)
	_expedition.crate_opened.connect(_on_crate_opened)
	_expedition.pylon_placed.connect(_on_pylon_placed)
	_expedition.portal_swirled.connect(_on_portal_swirled)
	_expedition.stepped_out.connect(_on_stepped_out)
	_expedition.builders_bumped.connect(func(pylon: WardPylon) -> void: _portals[pylon].wobble())
	_expedition.portal_shut.connect(_on_portal_shut)
	_expedition.started_again.connect(_on_started_again)
	_expedition.ended.connect(_on_foray_won if map.is_foray() else _on_ended)
	_expedition.retreated.connect(_on_retreated)
	_hud.announce("Seal-Light Foray" if map.is_foray() else map.display_name)
	Music.play(&"foray" if map.is_foray() else &"rescue")


func _exit_tree() -> void:
	Engine.time_scale = 1


func _process(delta: float) -> void:
	if _popup or _is_ending:
		_expedition.aiming = null
	else:
		_expedition.step(minf(delta, Catalog.balance.max_step_sec))
	for hero in _heroes:
		var view := _heroes[hero]
		view.position = hero.walker.position * TILE
		view.is_dizzy_now = hero.is_dizzy
		var target := _expedition.aim_of(hero)
		if target and not hero.is_dizzy:
			view.wind_up(hero.cooldown, target.walker.position.x < hero.walker.position.x)
		_rings[hero].position = view.position
		if hero in _partners:
			_partners[hero].follow(view.position, view.looks_left(), delta)
		_rings[hero].is_chosen = _hud.chosen == hero
	for beast in _beasts:
		var there := beast.walker.position * TILE
		var is_near := _beasts[beast].position.distance_to(there) < SLIDES * TILE
		_beasts[beast].position = _beasts[beast].position.move_toward(there, SLIDE_SPEED * TILE * delta) if is_near else there
	if _hud.chosen and _hud.chosen.is_dizzy:
		_hud.chosen = null
	if _hideout:
		_hideout.frame = 1 if _expedition.is_hideout_open() else 0
	for pylon in _portals:
		_portals[pylon].ring.visible = pylon.stage == WardPylon.Stage.OPEN and not _expedition.building()
	_camera.target = _middle() + LOOK_UP
	_show_aim()
	_teach()


func _unhandled_input(event: InputEvent) -> void:
	if _popup or _is_ending:
		return
	var drag := event as InputEventScreenDrag
	if drag and drag.index == _finger:
		_finger_at = drag.position
	var touch := event as InputEventScreenTouch
	if not touch:
		return
	if touch.pressed and _expedition.aiming:
		if _finger < 0:
			_finger = touch.index
			_finger_at = touch.position
	elif touch.pressed:
		_tap(_to_world(touch.position))
	elif touch.index == _finger:
		_finger = -1
		# It lands where she lets go, so she can slide the circle to the right place first.
		if not touch.canceled:
			_expedition.aim_at(_to_world(touch.position) / TILE)


func _to_world(on_screen: Vector2) -> Vector2:
	return _world.get_global_transform_with_canvas().affine_inverse() * on_screen


## The ring and the circle, and a slower game, for as long as she aims.
func _show_aim() -> void:
	var hero := _expedition.aiming
	Engine.time_scale = _expedition.pace()
	if _aim and (not hero or _aim.hero != hero):
		_aim.queue_free()
		_aim = null
	if not hero:
		_finger = -1
		return
	if not _aim:
		_finger = -1
		_aim = AimView.make(hero, TILE)
		_flat.add_child(_aim)
	# Until she touches the ground, it waits on the nearest dinosaur.
	var beast := _expedition.nearest(hero.walker.position, hero.data.skill_reach)
	var landing := beast.walker.position if beast else hero.walker.position
	_aim.follow(_to_world(_finger_at) / TILE if _finger >= 0 else landing)


# Orders


func _tap(point: Vector2) -> void:
	_has_moved = true
	var front: Expedition.Beast
	for beast in _beasts:
		if _beasts[beast].area().has_point(point) and (not front or _beasts[beast].position.y > _beasts[front].position.y):
			front = beast
	if front and not _hud.chosen:
		_expedition.help_with(front)
		_beasts[front].squash()
		_effects.add_child(Burst.make(point, DUST, 6))
		return
	_expedition.go(point / TILE, _hud.chosen)
	_effects.add_child(Burst.make(point, GOLD, 5))


func _place_pylon() -> void:
	var pylon := _expedition.placeable()
	if pylon and not _popup and not _is_ending:
		_expedition.place(pylon)


## Where the camera looks: between those who can walk.
func _middle() -> Vector2:
	var up := _expedition.standing()
	if up.is_empty():
		up = _expedition.heroes
	var sum := Vector2.ZERO
	for hero in up:
		sum += hero.walker.position
	return sum / up.size() * TILE


# The map


func _place_things(map: ExpeditionData) -> void:
	for y in map.size().y:
		for x in map.size().x:
			# The same mix every time, but no rows of twins.
			var pick := (x * 7 + y * 13) % 30
			match map.rows[y][x]:
				"T": _add_thing(TREES[pick % TREES.size()], x, y, TREE_SCALE * (0.92 + 0.05 * (pick % 4)), pick % 5 < 2)
				"o": _add_thing(STONES[pick % STONES.size()], x, y, 0.8, false)
				"b": _add_thing(BUSHES[pick % BUSHES.size()], x, y, 0.8, pick % 2 == 0)
				".":
					if (x * 31 + y * 17) % PLANT_EVERY == 0:
						_add_thing(PLANTS[pick % PLANTS.size()], x, y, 0.62, pick % 2 == 0)
	for y in range(-SKY_ROWS, 0):
		for x in map.size().x:
			var pick := posmod(x * 7 + y * 13, 30)
			_add_thing(TREES[pick % TREES.size()], x, y, TREE_SCALE, pick % 5 < 2)
	if not map.has_hideout():
		return
	_hideout = Art.sprite(HIDEOUT, 2)
	_hideout.scale *= FRIEND_SCALE
	_hideout.offset.y = -HIDEOUT.get_height() / 2.0
	_hideout.position = (map.hideout() + Vector2(0, 0.6)) * TILE
	_things.add_child(_hideout)


func _add_thing(texture: Texture2D, x: int, y: int, share: float, flipped: bool) -> void:
	var thing := Art.sprite(texture)
	thing.scale *= share
	thing.flip_h = flipped
	thing.material = _soft
	thing.offset.y = -texture.get_height() / 2.0
	thing.position = Vector2(x + 0.5, y + 0.9) * TILE
	_things.add_child(thing)


func _add_stop(stop: Expedition.Stop, is_crate: bool) -> void:
	var view := StopView.make(stop, is_crate)
	view.position = stop.at * TILE
	_stops[stop] = view
	_things.add_child(view)


func _add_beast(beast: Expedition.Beast) -> BeastView:
	var view := BeastView.of(beast)
	view.position = beast.walker.position * TILE
	_beasts[beast] = view
	_things.add_child(view)
	return view


func _add_hero(hero: Expedition.Member) -> void:
	var view := FloppyView.new(hero.data)
	view.walker = hero.walker
	view.scale = Vector2.ONE * FRIEND_SCALE
	view.position = hero.walker.position * TILE
	_heroes[hero] = view
	_spells[hero] = [load(hero.data.cast_path), load(hero.data.magic_path)]
	_things.add_child(view)
	var ring := FootRing.new()
	ring.color = hero.data.color
	_rings[hero] = ring
	_flat.add_child(ring)
	if hero.data.partner_picture:
		var partner := PartnerView.make(hero.data)
		partner.scale = view.scale
		partner.follow(view.position, false, 0)
		_partners[hero] = partner
		_things.add_child(partner)


# What the rules say happened


func _on_woke(beast: Expedition.Beast) -> void:
	_sounds.play(&"horn")
	var view := _beasts[beast]
	_rise("!", view.position + Vector2(0, -150), Color("ffd27a"), 200)


func _on_sparkle_sent(hero: Expedition.Member, beast: Expedition.Beast) -> void:
	_sounds.play(&"throw")
	var view := _beasts[beast]
	var to_the_left := view.position.x < _heroes[hero].position.x
	var from := _heroes[hero].send(to_the_left)
	_send_bolt(from, beast, hero.data)


## A small sparkle to the friend who gets the puff.
func _on_partner_sent(hero: Expedition.Member, friend: Expedition.Member) -> void:
	_sounds.play(&"sparkle")
	var aim := func() -> Vector2: return _heroes[friend].position + MENDS_AT
	_effects.add_child(MagicBolt.make(_partners[hero].send(), aim, Catalog.balance.mend_flight_sec, hero.data.throw_picture, hero.data.magic_colors, hero.data.partner_sparkle))


func _on_mended(hero: Expedition.Member) -> void:
	_effects.add_child(Burst.make(_heroes[hero].position + MENDS_AT, MENDING, 18))
	_rise("Puff back!", _heroes[hero].position + Vector2(0, -150), AimView.MEND)


func _send_bolt(from: Vector2, beast: Expedition.Beast, data: HeroData) -> void:
	var view := _beasts[beast]
	var to_the_left := view.position.x < from.x
	var last := [Vector2.ZERO]
	var aim := func() -> Vector2:
		if is_instance_valid(view):
			last[0] = view.position + view.middle()
		return last[0]
	var land := func() -> void:
		_sounds.play(&"hit")
		if is_instance_valid(view):
			view.knock(-1 if to_the_left else 1, 1)
	_effects.add_child(MagicBolt.make(from, aim, Catalog.balance.sparkle_flight_sec, data.throw_picture, data.magic_colors, data.throw_size, land))


func _on_bumped(beast: Expedition.Beast) -> void:
	_beasts[beast].bump()
	_sounds.play(&"place")
	_effects.add_child(Burst.make(beast.aim * TILE, DUST, 12))


func _on_beaten(beast: Expedition.Beast) -> void:
	var view := _beasts[beast]
	_beasts.erase(beast)
	# The rules are ahead of the magic that beats it, which is still in the air.
	await get_tree().create_timer(Catalog.balance.sparkle_flight_sec).timeout
	view.crumble()
	_sounds.play(&"crumble")


func _on_pebble_found(beast: Expedition.Beast) -> void:
	_sounds.play(&"egg")
	_rise("Dino Pebble!", beast.walker.position * TILE + Vector2(0, -60))
	EventBus.progress_made.emit()


func _on_skill_used(hero: Expedition.Member) -> void:
	var at := hero.skill_at
	var beast := _expedition.nearest(hero.walker.position, hero.data.skill_reach, false)
	var looks_at := beast.walker.position if not hero.data.skill_aimed and beast else at
	var to_the_left := looks_at.x < hero.walker.position.x if looks_at != hero.walker.position else hero.walker.heading.x < 0
	_heroes[hero].cast(hero.data, _spells[hero][0], to_the_left)
	var magic := SpellView.make(hero.data, _spells[hero][1], to_the_left)
	# Just behind whoever stands in the middle of it.
	magic.position = at * TILE + Vector2(0, -1)
	_things.add_child(magic)
	_sounds.play(&"shimmer")


func _on_skill_landed(hero: Expedition.Member) -> void:
	var at := hero.skill_at * TILE
	var reach := _expedition.skill_width(hero)
	var color := hero.data.skill_color
	_sounds.play(hero.data.skill_sound)
	var words_at := at + Vector2(0, -hero.data.magic_lift - hero.data.magic_height / 2 - 60)
	if hero.data.skill_aimed:
		# Over whoever shouts it, because the magic can land close to the edge of the screen.
		words_at = _heroes[hero].position + Vector2(0, -hero.data.cast_height * FRIEND_SCALE - 90)
	_rise(hero.data.skill_words, words_at, color)
	_grow_ring(at, reach, color)
	_sounds.play(&"boom")
	_camera.shake()
	var bloom := MagicBloom.make(at + Vector2(0, -40), hero.data.magic_colors, reach * TILE * 2, 0.6)
	# Under everyone, so the painted magic stays in front.
	bloom.z_index = 0
	_flat.add_child(bloom)
	_effects.add_child(Burst.spray(at + Vector2(0, -60), hero.data.magic_colors, 44, Vector2.UP))
	for beast in _expedition.in_skill_reach(hero):
		_beasts[beast].knock(-1 if beast.walker.position.x < hero.skill_at.x else 1, 1.8)


func _on_hero_dizzy(hero: Expedition.Member) -> void:
	_sounds.play(&"dim")
	_hud.hints.note("%s is dizzy! They'll get up when it is calm" % hero.data.display_name)


func _on_lantern_lit(lantern: Expedition.Stop) -> void:
	_sounds.play(&"welcome")
	_stops[lantern].hop()
	_effects.add_child(Burst.make(lantern.at * TILE + PylonView.CRYSTAL * StopView.PYLON_SIZE, SEAL_LIGHT, 34))
	for hero in _expedition.standing():
		_heroes[hero].cheer()
	_hud.announce("The hideout is open!" if _expedition.is_hideout_open() else "Ward Pylon lit!")
	EventBus.progress_made.emit()


func _on_crate_opened(crate: Expedition.Stop) -> void:
	_sounds.play(&"egg")
	_stops[crate].hop()
	var map := _expedition.map
	var item := Catalog.item(map.crates[crate.index])
	var at := crate.at * TILE
	_rise("+%d %s" % [map.crate_count, item.in_words(map.crate_count)], at + Vector2(0, -150))
	_effects.add_child(Burst.make(at + Vector2(0, -60), GOLD, 24))
	for i in map.crate_count:
		var shown := Art.sprite(item.icon)
		shown.scale *= 2
		shown.position = at + Vector2(-40 + 80 * i, -60)
		_effects.add_child(shown)
		var tween := shown.create_tween()
		tween.tween_property(shown, "position:y", at.y - 190, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween.tween_interval(0.7)
		tween.tween_property(shown, "modulate:a", 0.0, 0.3)
		tween.tween_callback(shown.queue_free)
	EventBus.progress_made.emit()


func _on_pylon_placed(pylon: WardPylon) -> void:
	_sounds.play(&"place")
	_portals[pylon].build(TILE)


func _on_portal_swirled(pylon: WardPylon, _kind: EnemyData, _count: int) -> void:
	_sounds.play(&"weather")
	_portals[pylon].swirl(_expedition.map.swirl_sec)


## It slides out of the portal to where the rules have it already.
func _on_stepped_out(beast: Expedition.Beast, pylon: WardPylon) -> void:
	var view := _add_beast(beast)
	view.position = pylon.at * TILE
	view.modulate.a = 0
	view.create_tween().tween_property(view, "modulate:a", 1.0, 0.25)


## The Bricks are hers already.
func _on_portal_shut(pylon: WardPylon) -> void:
	_sounds.play(&"built")
	var view := _portals[pylon]
	view.send_off()
	_effects.add_child(Burst.make(view.crystal(), SEAL_LIGHT, 34))
	_effects.add_child(Burst.make(view.position + Vector2(0, -170), SEAL_LIGHT, 40))
	_grow_ring(pylon.stand * TILE, _expedition.map.placing_reach, PylonView.LIGHT_COLOR)
	for hero in _expedition.standing():
		_heroes[hero].cheer()
	_hud.announce("The portal is shut!")
	# She knows how it goes now.
	if SEEN not in GameState.asked:
		GameState.asked.append(SEEN)
	_rise("+%d Bricks" % GameState.portal_bricks, view.position + Vector2(0, -150))
	EventBus.progress_made.emit()


func _on_started_again() -> void:
	_sounds.play(&"over")
	_hud.chosen = null
	_hud.announce("Let's try again!", Color("ffd9a0"))
	_hud.hints.note("Everyone is rested. Beaten dinosaurs stay beaten")
	_camera.target = _middle() + LOOK_UP
	_camera.jump()


# The end


func _on_ended() -> void:
	_is_ending = true
	EventBus.progress_made.emit()
	_sounds.play(&"built")
	for hero in _heroes:
		hero.walker.stop()
		_heroes[hero].cheer()
	var map := _expedition.map
	var door := (map.hideout() + Vector2(0, 0.75)) * TILE
	_effects.add_child(Burst.make(door, GOLD, 40))
	for i in map.members.size():
		var one := Person.make(map.members[i])
		one._size *= FRIEND_SCALE
		one.position = door
		one.modulate.a = 0
		_things.add_child(one)
		var tween := one.create_tween()
		tween.tween_interval(0.35 * i)
		tween.tween_property(one, "modulate:a", 1.0, 0.2)
		tween.parallel().tween_property(one, "position", door + Vector2((i - 1) * 118, 74 + 16 * (i % 2)), 0.6)
		tween.tween_callback(one.wave.bind(4.0))
	await get_tree().create_timer(2.8).timeout
	_sounds.play(&"cheer")
	if "family:" + map.family in GameState.asked:
		_show_result()
	else:
		_name_family()


func _on_foray_won() -> void:
	_end_foray()
	_sounds.play(&"cheer")
	for hero in _heroes:
		_heroes[hero].cheer()
	await get_tree().create_timer(2.2).timeout
	_show_finds("You did it!")


func _on_retreated() -> void:
	_end_foray()
	_sounds.play(&"over")
	_portals[_expedition.building()].send_off()
	await get_tree().create_timer(1.2).timeout
	_show_finds("Time to go home!", "Cakey and Cakey are safe in the hamper,\nand you keep everything you found.")


func _end_foray() -> void:
	_is_ending = true
	EventBus.progress_made.emit()
	for hero in _heroes:
		hero.walker.stop()


func _show_finds(title: String, details := "") -> void:
	var popup := ChoicePopup.new(title, details)
	_add_find(popup, OrdersPanel.BRICK, "+%d Bricks", GameState.foray_bricks)
	var pebble := Catalog.item(GameState.PEBBLE)
	_add_find(popup, pebble.icon, "+%d " + pebble.in_words(GameState.foray_pebbles), GameState.foray_pebbles)
	for id in GameState.foray_finds:
		var item := Catalog.item(id)
		_add_find(popup, item.icon, "+%d " + item.in_words(GameState.foray_finds[id]), GameState.foray_finds[id])
	popup.add_answer("Go home", _leave_foray)
	popup.add_answer(
		"Go again",
		func() -> void:
			GameState.start_foray(GameState.foray_tier)
			again_pressed.emit()
	)
	_open(popup)


func _add_find(popup: PaperPopup, icon: Texture2D, words: String, count: int) -> void:
	if not count:
		return
	var row := popup.add_row()
	row.add_child(PaperPopup.picture(icon, 1, 4))
	row.add_child(PaperPopup.line(words % count, 37))


func _ask_to_leave() -> void:
	if _popup or _is_ending:
		return
	var popup := ChoicePopup.new("Go home now?", "You keep everything you found.")
	popup.add_answer("Go home", _leave_foray)
	popup.add_answer("Keep going")
	_open(popup)


func _leave_foray() -> void:
	# Nothing more happens while the screen darkens.
	_is_ending = true
	set_process(false)
	GameState.leave_foray()
	academy_pressed.emit()


func _family_picture() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	for member in _expedition.map.members:
		var shown := PaperPopup.picture(member, Person.FRAMES, 3)
		shown.size_flags_vertical = Control.SIZE_SHRINK_END
		row.add_child(shown)
	return row


func _name_family() -> void:
	var thing := "family:" + _expedition.map.family
	var popup := NamePopup.new("What is their family name?", GameState.family_name(_expedition.map), _family_picture(), FAMILY_IDEAS)
	popup.chosen.connect(func(given: String) -> void: GameState.names[thing] = given)
	popup.closed.connect(
		func() -> void:
			GameState.asked.append(thing)
			EventBus.progress_made.emit()
			_show_result.call_deferred()
	)
	_open(popup)


func _show_result() -> void:
	var map := _expedition.map
	var popup := ChoicePopup.new("You did it!", "The %s family is safe,\nand they live at the Academy now." % GameState.family_name(map))
	popup.add_row().add_child(_family_picture())
	popup.add_text("+%d Bricks for the Academy!" % GameState.expedition_bricks, 37)
	popup.add_answer("Go home", func() -> void: academy_pressed.emit())
	_open(popup)


# Popups, hints and effects


func _open(popup: PaperPopup) -> void:
	_popup = popup
	popup.closed.connect(
		func() -> void:
			if _popup == popup:
				_popup = null
	)
	_hud.page.add_child(popup)


func _open_menu() -> void:
	if _popup or _is_ending:
		return
	var menu := ExpeditionMenu.new()
	menu.home_pressed.connect(func() -> void: academy_pressed.emit())
	menu.debug_pressed.connect(_open_debug)
	menu.closed.connect(
		func() -> void:
			_expedition.is_gentle = GameState.gentle
			_expedition.helps_themselves = GameState.helps_themselves
			EventBus.progress_made.emit()
	)
	_open(menu)


func _open_quest_book() -> void:
	if not _popup and not _is_ending:
		_open(QuestBookPopup.new())


func _open_debug() -> void:
	if _popup or _is_ending:
		return
	var popup := DebugPopup.away()
	popup.chosen.connect(GameState.debug)
	_open(popup)


func _teach() -> void:
	var text := ""
	var is_foray := _expedition.map.is_foray()
	var is_placing := _expedition.building() != null or _expedition.placeable() != null
	var busy := _expedition.is_busy()
	if _expedition.aiming:
		text = "Tap inside the ring to cast. Tap outside it to save the spell"
	elif _expedition.beasts.any(func(beast: Expedition.Beast) -> bool: return beast.mood == Expedition.Mood.WARN) and SEEN not in GameState.asked:
		text = "Tap outside the circle to step away!"
	elif _expedition.building():
		text = "Keep Cakey and Cakey safe while they build!"
	elif _expedition.placeable():
		text = "This is a good place for a Ward Pylon"
	elif busy:
		text = "" if SEEN in GameState.asked else "They help by themselves. Tap a dinosaur to choose it"
	elif is_foray:
		text = "Walk up to the Blight Portal"
	elif _expedition.is_hideout_open():
		text = "The way is lit! Walk up to the little door"
	elif not _has_moved and _expedition.lit() == 0:
		text = "Tap the ground. Everyone walks there together"
	elif _expedition.lit() < 2:
		text = "Stand by the Ward Pylon to light the way home"
	if _expedition.lit() >= 2 and SEEN not in GameState.asked:
		GameState.asked.append(SEEN)
	_hud.hints.hint("" if _popup or _is_ending else text)
	_arrow.visible = not busy and not is_placing and not _popup and not _is_ending
	if _arrow.visible:
		_point_at(_expedition.next_goal() * TILE + Vector2(0, -ARROW_OVER_PORTAL if is_foray else -ARROW_LIFT))


## At the edge of the screen the arrow turns towards what she can't see yet.
func _point_at(at: Vector2) -> void:
	var to_screen := _world.get_global_transform_with_canvas()
	var room := Rect2(ARROW_MARGIN.position, get_viewport_rect().size - ARROW_MARGIN.size)
	var seen := to_screen * at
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
	_arrow.position = to_screen.affine_inverse() * held + Vector2(0, bounce).rotated(turn)


func _grow_ring(at: Vector2, reach: float, color: Color) -> void:
	var ring := Art.sprite(GroveWorld.WORD_RING)
	ring.position = at
	ring.modulate = color
	ring.scale = Vector2.ONE * 0.2
	_effects.add_child(ring)
	var full := reach * TILE * 2 / GroveWorld.WORD_RING.get_width() / GroveWorld.RING_FILLS
	var tween := ring.create_tween()
	tween.tween_property(ring, "scale", Vector2(full, full), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(ring, "modulate:a", 0.0, 0.35)
	tween.tween_callback(ring.queue_free)


func _rise(text: String, from: Vector2, color := Color.WHITE, width := 900.0) -> void:
	var words := Art.label(63, width)
	words.add_theme_color_override("font_color", color)
	words.text = text
	words.position += from
	_effects.add_child(words)
	var tween := words.create_tween().set_parallel()
	tween.tween_property(words, "position:y", words.position.y - 70, 0.9)
	tween.tween_property(words, "modulate:a", 0.0, 0.3).set_delay(0.6)
	tween.chain().tween_callback(words.queue_free)
