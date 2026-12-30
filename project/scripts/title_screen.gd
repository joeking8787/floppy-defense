extends Node2D
## The main menu: play on, start a new game, or pick one of the saved games. The painting follows the clock of her
## iPad. The first tap is also what lets a web page start making sound.

signal play_pressed

const DAY := preload("res://assets/painted/title-day.webp")
const NIGHT := preload("res://assets/painted/title-night.webp")
const STAR := preload("res://assets/painted/ui/item-academy-star.webp")
const BRICK := preload("res://assets/painted/ui/item-brick.webp")
## The hours at which it becomes day and night.
const MORNING := 6
const EVENING := 18
## Behind the title and the buttons, so they stand out.
const DAY_SHADE := Color("4a2a127a")
const NIGHT_SHADE := Color("101834a8")
const SUNLIT_DUST := Color("ffe9b0")
const FIREFLY := Color("ffd76a")
## Where the lantern on the wall burns in the night painting, as a share of its size.
const LANTERN := Vector2(0.864, 0.785)
const DAY_SEC := 86400.0

var _is_night := false

@onready var _picture: Sprite2D = $Picture
@onready var _lantern: Sprite2D = $Picture/Lantern
@onready var _shade: TextureRect = $Shade
@onready var _specks: CPUParticles2D = $Specks
@onready var _continue: Button = $Buttons/Continue
@onready var _new: Button = $Buttons/New
@onready var _saved: Button = $Buttons/Saved
@onready var _updates: Button = $Updates


func _ready() -> void:
	Music.stop()
	_continue.pressed.connect(_play_on)
	_new.pressed.connect(_ask_for_new)
	_saved.pressed.connect(_show_saved)
	_updates.pressed.connect(func() -> void: _open(UpdatePopup.new()))
	_updates.visible = OS.has_feature("web")
	$Clock.timeout.connect(_look_at_clock)
	$UpdateCheck.timeout.connect(_use_newer_game)
	_paint(is_night(_hour()))
	var games := SaveManager.games()
	_continue.visible = not games.is_empty()
	_saved.visible = games.size() > 1
	if GameState.calm:
		_specks.hide()
	else:
		var flicker := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		flicker.tween_property(_lantern, "modulate:a", 0.35, 1.7)
		flicker.tween_property(_lantern, "modulate:a", 0.6, 1.3)


static func is_night(hour: int) -> bool:
	return hour < MORNING or hour >= EVENING


static func _hour() -> int:
	return Time.get_time_dict_from_system()["hour"]


## The title may be left open past sunset.
func _look_at_clock() -> void:
	if is_night(_hour()) != _is_night:
		_paint(not _is_night)


## A newer game that arrived while she played is opened here, where nothing is lost. The timer also gives the browser
## time to store the save she just left. Never while she is choosing something.
func _use_newer_game() -> void:
	if _continue.disabled or get_children().any(func(child: Node) -> bool: return child is PaperPopup):
		return
	UpdatePopup.use_if_ready()


func _paint(night: bool) -> void:
	_is_night = night
	_picture.texture = NIGHT if night else DAY
	_lantern.visible = night
	_lantern.position = (LANTERN - Vector2(0.5, 0.5)) * NIGHT.get_size()
	_shade.modulate = NIGHT_SHADE if night else DAY_SHADE
	_specks.color = FIREFLY if night else SUNLIT_DUST


func _play_on() -> void:
	_play(SaveManager.games()[0].place)


func _play(place: int) -> void:
	SaveManager.continue_game(place)
	_start()


func _ask_for_new() -> void:
	var games := SaveManager.games()
	if games.is_empty():
		_begin(1)
		return
	var free := SaveManager.free_place()
	if not free:
		_ask_which_to_replace(games)
		return
	var ask := ChoicePopup.new("Start a new game?", "The Academy you have now stays safe.\nYou can go back to it from this page.")
	ask.add_answer("Start a new game", _begin.bind(free))
	ask.add_answer("Not now")
	_open(ask)


func _ask_which_to_replace(games: Array[SaveManager.SavedGame]) -> void:
	var pick := _picker("All three places are full", games, _ask_to_replace)
	pick.add_text("Pick one to give its place to a new game.", 28)
	_add_close(pick)
	_open(pick)


func _ask_to_replace(place: int) -> void:
	var ask := ChoicePopup.new("Replace Game %d?" % place, "Everything in it will be gone,\nand it can't come back.")
	ask.add_answer("Keep it")
	ask.add_answer("Replace it", _begin.bind(place))
	_open(ask)


func _show_saved() -> void:
	var pick := _picker("Saved games", SaveManager.games(), _play)
	_add_close(pick)
	_open(pick)


func _add_close(popup: PaperPopup) -> void:
	popup.add_row().add_child(PaperPopup.button("Not now", popup.close, Vector2(300, 84)))


## A card for every game, in the order of their places.
func _picker(title: String, games: Array[SaveManager.SavedGame], action: Callable) -> PaperPopup:
	var pick := PaperPopup.new(title, 940)
	games.sort_custom(func(a: SaveManager.SavedGame, b: SaveManager.SavedGame) -> bool: return a.place < b.place)
	var row := pick.add_row(18)
	for game in games:
		var choose := func() -> void:
			pick.close()
			action.call(game.place)
		row.add_child(_card(game, choose))
	return pick


func _card(game: SaveManager.SavedGame, action: Callable) -> Button:
	var card := PaperPopup.card_button(action, Vector2(284, 270))
	card.name = "Game%d" % game.place
	var inside := card.get_child(0)
	inside.add_child(PaperPopup.line("Game %d" % game.place, 37))
	inside.add_child(PaperPopup.line("Academy level %d" % game.level, 26))
	var owned := HBoxContainer.new()
	owned.alignment = BoxContainer.ALIGNMENT_CENTER
	owned.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for thing: Array in [[STAR, game.stars], [BRICK, game.bricks]]:
		owned.add_child(PaperPopup.picture(thing[0], 1, 2))
		owned.add_child(PaperPopup.line(str(thing[1]), 28))
	inside.add_child(owned)
	inside.add_child(PaperPopup.line(when(game.played_at, Time.get_unix_time_from_system()), 23))
	return card


## How long ago she played, counted in the days of her own clock.
static func when(played_at: float, now: float) -> String:
	if not played_at:
		return "Played before"
	var bias: float = Time.get_time_zone_from_system()["bias"] * 60.0
	var days := int(floorf((now + bias) / DAY_SEC) - floorf((played_at + bias) / DAY_SEC))
	if days <= 0:
		return "Played today"
	return "Played yesterday" if days == 1 else "Played %d days ago" % days


func _begin(place: int) -> void:
	SaveManager.start_game(place)
	_start()


func _open(popup: PaperPopup) -> void:
	add_child(popup)


func _start() -> void:
	for button: Button in [_continue, _new, _saved, _updates]:
		button.disabled = true
	$Tap.play()
	play_pressed.emit()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
