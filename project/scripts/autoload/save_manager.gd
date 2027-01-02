extends Node
## Keeps up to three games in user://, which is IndexedDB in the browser. The first is in save.json, where the only
## game used to be, so whoever played before finds it there.

const SAVE_VERSION := 18
const PLACES := 3

## Where the game she is playing is kept, or empty while the title is up and there is nothing to save.
var path := ""

# JavaScriptBridge only holds callbacks weakly, so this keeps it alive.
var _on_visibility: JavaScriptObject


func _ready() -> void:
	EventBus.progress_made.connect(save_game)
	var timer := Timer.new()
	timer.wait_time = Catalog.balance.autosave_sec
	timer.timeout.connect(save_game)
	add_child(timer)
	timer.start()
	if OS.has_feature("web"):
		_on_visibility = JavaScriptBridge.create_callback(func(_args: Array) -> void: _page_shown_or_hidden())
		JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _on_visibility)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		save_game()


## What the title tells about a game without starting it.
class SavedGame:
	var place := 1
	## Seconds since 1970, or 0 for a game from before that was written down.
	var played_at := 0.0
	var level := 1
	var stars := 0
	var bricks := 0


## Every game that can be played on, the last one played first.
func games() -> Array[SavedGame]:
	var all: Array[SavedGame] = []
	for place in range(1, PLACES + 1):
		var saved := _read(path_of(place))
		if saved.is_empty():
			continue
		var academy := Academy.new(Catalog.academy)
		academy.from_save(saved["academy"])
		var game := SavedGame.new()
		game.place = place
		game.played_at = saved["played_at"]
		game.level = academy.level()
		game.stars = academy.stars
		game.bricks = academy.bricks
		all.append(game)
	all.sort_custom(func(a: SavedGame, b: SavedGame) -> bool: return a.played_at > b.played_at)
	return all


## The first place without a game, or 0 when all are taken.
func free_place() -> int:
	var taken := games().map(func(game: SavedGame) -> int: return game.place)
	for place in range(1, PLACES + 1):
		if place not in taken:
			return place
	return 0


func path_of(place: int) -> String:
	return "user://save.json" if place == 1 else "user://save-%d.json" % place


func continue_game(place: int) -> void:
	path = path_of(place)
	load_game()


## Starts from the beginning in this place. A game that is there already is gone for good.
func start_game(place: int) -> void:
	path = path_of(place)
	if FileAccess.file_exists(path) and _read(path).is_empty():
		_keep_unreadable()
	GameState.start_new_game()
	save_game()


## Back to the title, where nothing is being played.
func leave_game() -> void:
	save_game()
	path = ""


func save_game() -> void:
	if not path:
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	var saved := GameState.to_save()
	saved["save_version"] = SAVE_VERSION
	saved["played_at"] = Time.get_unix_time_from_system()
	file.store_string(JSON.stringify(saved))


## Returns false, leaving a new game ready to play, when there is nothing usable to load.
func load_game() -> bool:
	if not FileAccess.file_exists(path):
		return false
	var saved := _read(path)
	if saved.is_empty():
		_keep_unreadable()
		push_warning("The save could not be read, so a new game was started.")
		return false
	GameState.from_save(saved)
	return true


## A save brought up to date, or empty when there is none or it makes no sense.
func _read(from: String) -> Dictionary:
	if not FileAccess.file_exists(from):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(from)) != OK or not is_usable(json.data):
		return {}
	return OlderSaves.migrate(json.data, SAVE_VERSION)


## The next save would otherwise replace the only copy.
func _keep_unreadable() -> void:
	DirAccess.copy_absolute(path, path + ".unreadable")


func is_usable(saved: Variant) -> bool:
	if saved is not Dictionary or saved.get("save_version") is not float:
		return false
	for part: String in ["friends", "lumari", "eggs", "kinds", "skills", "promised", "asked", "found", "familiars", "rescued", "stay_home"]:
		if saved.get(part, []) is not Array:
			return false
	for part: String in ["names", "defeated", "academy", "map_stars", "battle", "expedition"]:
		if saved.get(part, {}) is not Dictionary:
			return false
	for part: String in ["welcomed", "stardust", "wave", "lesson", "best_wave", "open_stones", "played_at"]:
		if saved.get(part, 0.0) is not float:
			return false
	# Each version's own list has to be there, so half a save isn't mistaken for an empty one.
	var version: float = saved["save_version"]
	return saved.has("friends" if version >= 6 else "lumari" if version >= 3 else "familiars")


## The iPad may close the game behind other apps without a word, so it saves as soon as it is hidden.
func _page_shown_or_hidden() -> void:
	if JavaScriptBridge.eval("document.visibilityState", true) == "hidden":
		EventBus.page_hidden.emit()
		save_game()
	else:
		EventBus.page_shown.emit()
