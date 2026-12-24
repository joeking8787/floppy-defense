extends Node
## Keeps the game in user://save.json, which is IndexedDB in the browser.

const SAVE_VERSION := 8

var path := "user://save.json"

# JavaScriptBridge only holds callbacks weakly, so this keeps it alive.
var _on_visibility: JavaScriptObject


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
	GameState.from_save(OlderSaves.migrate(json.data, SAVE_VERSION))
	return true


func is_usable(saved: Variant) -> bool:
	if saved is not Dictionary or saved.get("save_version") is not float:
		return false
	for part: String in ["friends", "lumari", "eggs", "kinds", "skills", "promised", "asked", "found", "familiars", "rescued"]:
		if saved.get(part, []) is not Array:
			return false
	for part: String in ["names", "defeated", "academy", "map_stars", "battle", "expedition"]:
		if saved.get(part, {}) is not Dictionary:
			return false
	for part: String in ["welcomed", "stardust", "wave", "lesson", "best_wave", "open_stones"]:
		if saved.get(part, 0.0) is not float:
			return false
	# Each version's own list has to be there, so half a save isn't mistaken for an empty one.
	var version: float = saved["save_version"]
	return saved.has("friends" if version >= 6 else "lumari" if version >= 3 else "familiars")


## The iPad may close the game behind other apps without a word, so it saves as soon as it is hidden.
func _page_shown_or_hidden() -> void:
	if JavaScriptBridge.eval("document.visibilityState", true) == "hidden":
		save_game()
