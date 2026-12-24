extends Node
## Keeps the game in user://save.json, which is IndexedDB in the browser.

const SAVE_VERSION := 5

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
	GameState.from_save(migrate(json.data))
	return true


func is_usable(saved: Variant) -> bool:
	if saved is not Dictionary or saved.get("save_version") is not float:
		return false
	for part: String in ["lumari", "eggs", "kinds", "skills", "promised", "asked", "found", "familiars"]:
		if saved.get(part, []) is not Array:
			return false
	for part: String in ["names", "defeated", "academy"]:
		if saved.get(part, {}) is not Dictionary:
			return false
	for part: String in ["welcomed", "stardust", "wave", "lesson", "best_wave", "open_stones"]:
		if saved.get(part, 0.0) is not float:
			return false
	# Each version's own list has to be there, so half a save isn't mistaken for an empty one.
	return saved.has("lumari" if saved["save_version"] >= 3 else "familiars")


## Brings an older save up to date, one version at a time.
func migrate(saved: Dictionary) -> Dictionary:
	if saved["save_version"] < 3:
		# The lane game (1), and a grove that was never published (2). Their Familiars were a free test set for
		# paths that are gone, so she starts afresh, with a little Stardust for every friend she rescued.
		var rescued := int(saved.get("welcomed", 0.0))
		GameState.start_new_game()
		var fresh: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save()))
		fresh["stardust"] = float(mini(rescued, GameState.MOST_THANKS))
		fresh["save_version"] = float(SAVE_VERSION)
		saved = fresh
	if saved["save_version"] < 4:
		# Before Glow Weather an egg was only its luck, and no Lumari had a shimmer.
		saved["eggs"] = saved.get("eggs", []).map(func(luck: Variant) -> Dictionary: return {"luck": luck, "shimmer": ""})
		for one: Variant in saved["lumari"]:
			if one is Dictionary:
				one["shimmer"] = ""
		saved["save_version"] = 4.0
	if saved["save_version"] < 5:
		# Before the Academy: everything there is still cracked, and the basket is empty.
		saved["academy"] = {}
		saved["joystick"] = false
		saved["save_version"] = 5.0
	return saved


## The iPad may close the game behind other apps without a word, so it saves as soon as it is hidden.
func _page_shown_or_hidden() -> void:
	if JavaScriptBridge.eval("document.visibilityState", true) == "hidden":
		save_game()
