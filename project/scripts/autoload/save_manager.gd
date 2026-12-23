extends Node
## Keeps the game in user://save.json, which is IndexedDB in the browser.

const SAVE_VERSION := 2

var path := "user://save.json"

# JavaScriptBridge only holds callbacks weakly, so this keeps it alive.
var _on_visibility: JavaScriptObject
var _hidden_at := 0.0


func _ready() -> void:
	load_game()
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


func save_game() -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	var saved := GameState.to_save()
	saved["save_version"] = SAVE_VERSION
	saved["saved_at"] = Time.get_unix_time_from_system()
	file.store_string(JSON.stringify(saved))


## Returns false, leaving a new game ready to play, when there is nothing usable to load.
func load_game() -> bool:
	if not FileAccess.file_exists(path):
		return false
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if json.parse(text) != OK or not is_usable(json.data):
		# Kept, because the next save would otherwise replace the only copy.
		DirAccess.copy_absolute(path, path + ".unreadable")
		push_warning("The save could not be read, so a new game was started.")
		return false
	var saved := migrate(json.data)
	GameState.from_save(saved)
	if saved.has("saved_at"):
		GameState.welcome_back(Time.get_unix_time_from_system() - float(saved["saved_at"]))
	return true


func is_usable(saved: Variant) -> bool:
	if saved is not Dictionary or saved.get("save_version") is not float:
		return false
	for part: String in ["familiars", "nests", "hedges", "bubbles", "basket", "met"]:
		if saved.get(part, []) is not Array:
			return false
	for part: String in ["names", "stock"]:
		if saved.get(part, {}) is not Dictionary:
			return false
	for part: String in ["welcomed", "stardust", "wave", "lesson", "away_gift", "saved_at", "restock_left"]:
		if saved.get(part, 0.0) is not float:
			return false
	# Each version's own list has to be there, so half a save isn't mistaken for an empty grove.
	return saved.has("familiars") and (saved["save_version"] < 2 or saved.has("nests"))


## Brings an older save up to date, one version at a time.
func migrate(saved: Dictionary) -> Dictionary:
	if saved["save_version"] < 2:
		# The lane game: its Familiars were a free test set for paths that are gone.
		# She keeps her count of rescued friends and starts a new grove.
		GameState.start_new_game()
		var fresh: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
		fresh["welcomed"] = saved.get("welcomed", 0.0)
		fresh["save_version"] = 2
		saved = fresh
	return saved


## The iPad pauses the game behind other apps, so time away counts from when it was hidden.
func _page_shown_or_hidden() -> void:
	if JavaScriptBridge.eval("document.visibilityState", true) == "hidden":
		_hidden_at = Time.get_unix_time_from_system()
		save_game()
	elif _hidden_at > 0:
		GameState.welcome_back(Time.get_unix_time_from_system() - _hidden_at)
		_hidden_at = 0
