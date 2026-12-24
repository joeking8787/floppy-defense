class_name ExpeditionHud
extends CanvasLayer
## What is always on screen on an Expedition: lanterns lit, a portrait and a skill for each hero, and the menu.

signal menu_pressed
signal hero_pressed(hero: Expedition.Member)
signal skill_pressed(hero: Expedition.Member)

const GEAR := preload("res://assets/painted/ui/icon-gear.webp")
const PORTRAIT := Vector2(136, 148)
const SKILL := Vector2(136, 128)
const GAP := 10.0
const EDGE := 14.0

var hints := HintBar.new()
## Everything sits in here, centred on screens of any shape.
var page := Control.new()
## The one who goes alone, or null for everyone.
var chosen: Expedition.Member

var _expedition: Expedition
var _lit := PaperPopup.line("", 44)
var _portraits: Dictionary[Expedition.Member, Button] = {}
var _bars: Dictionary[Expedition.Member, LittleBar] = {}
var _skills: Dictionary[Expedition.Member, Button] = {}
var _waits: Dictionary[Expedition.Member, Label] = {}
var _banner := Art.label(92, 1180)
var _banner_tween: Tween


func _ready() -> void:
	page.size = PaperPopup.DESIGN_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	_expedition = GameState.expedition
	_add_lanterns()
	var gear := PaperPopup.button("", func() -> void: menu_pressed.emit(), Vector2(108, 92))
	gear.position = Vector2(1064, 8)
	page.add_child(gear)
	var picture := PaperPopup.picture(GEAR, 1, 3)
	picture.position = Vector2(18, 10)
	gear.add_child(picture)
	for i in _expedition.heroes.size():
		_add_portrait(_expedition.heroes[i], i)
		_add_skill(_expedition.heroes[i], i)
	page.add_child(hints)
	_banner.position = Vector2(0, 230)
	_banner.theme_type_variation = &"ForestTitle"
	_banner.hide()
	page.add_child(_banner)
	get_viewport().size_changed.connect(_centre)
	_centre()


func _process(_delta: float) -> void:
	_lit.text = "%d of %d" % [_expedition.lit(), _expedition.lanterns.size()]
	for hero in _expedition.heroes:
		_portraits[hero].self_modulate = hero.data.color.lightened(0.35) if hero == chosen else Color.WHITE
		_portraits[hero].modulate = Color(0.72, 0.7, 0.8) if hero.is_dizzy else Color.WHITE
		_bars[hero].share = hero.share()
		_bars[hero].color = Color("8fe07a") if hero.share() > 0.35 else Color("ffb84a")
		_skills[hero].disabled = not _expedition.can_use(hero)
		_waits[hero].text = str(ceili(hero.skill_left)) if hero.skill_left > 0 else ""


## A big word across the woods for a moment.
func announce(text: String, color := Color("fff3a0")) -> void:
	_banner.text = text
	_banner.add_theme_color_override("font_color", color)
	_banner.modulate.a = 0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.2)
	_banner_tween.tween_interval(1.4)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.4)
	_banner_tween.tween_callback(_banner.hide)


func _add_lanterns() -> void:
	var panel := Panel.new()
	panel.position = Vector2(8, 8)
	panel.size = Vector2(262, 92)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(panel)
	var lantern := PaperPopup.picture(LanternView.LANTERN, LanternView.FRAMES, 1)
	lantern.position = Vector2(16, 8)
	lantern.size = Vector2(60, 76)
	lantern.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	panel.add_child(lantern)
	_lit.position = Vector2(84, 8)
	_lit.size = Vector2(166, 46)
	panel.add_child(_lit)
	var note := PaperPopup.line("lanterns lit", 24)
	note.position = Vector2(84, 48)
	note.size = Vector2(166, 32)
	panel.add_child(note)


func _add_portrait(hero: Expedition.Member, number: int) -> void:
	var made := PaperPopup.button("", func() -> void: hero_pressed.emit(hero), PORTRAIT)
	made.position = Vector2(EDGE + number * (PORTRAIT.x + GAP), PaperPopup.DESIGN_SIZE.y - EDGE - PORTRAIT.y)
	page.add_child(made)
	var face := PaperPopup.picture(hero.data.portrait, hero.data.portrait_frames, 3.8)
	face.size = face.custom_minimum_size
	face.position = Vector2((PORTRAIT.x - face.size.x) / 2, 16)
	made.add_child(face)
	var bar := LittleBar.new()
	bar.size = Vector2(92, 12)
	bar.position = Vector2(PORTRAIT.x / 2, 117)
	made.add_child(bar)
	_portraits[hero] = made
	_bars[hero] = bar


func _add_skill(hero: Expedition.Member, number: int) -> void:
	var made := PaperPopup.button("", func() -> void: skill_pressed.emit(hero), SKILL)
	var from_right := _expedition.heroes.size() - number
	made.position = Vector2(PaperPopup.DESIGN_SIZE.x - EDGE - from_right * (SKILL.x + GAP) + GAP, PaperPopup.DESIGN_SIZE.y - EDGE - SKILL.y)
	page.add_child(made)
	var icon := PaperPopup.picture(hero.data.skill_icon, 1, 3.6)
	icon.size = icon.custom_minimum_size
	icon.position = (SKILL - icon.size) / 2
	made.add_child(icon)
	var wait := PaperPopup.line("", 60)
	wait.size = SKILL
	wait.theme_type_variation = &"ForestLabel"
	made.add_child(wait)
	_skills[hero] = made
	_waits[hero] = wait


func _centre() -> void:
	page.position = ((get_viewport().get_visible_rect().size - PaperPopup.DESIGN_SIZE) / 2).round()
