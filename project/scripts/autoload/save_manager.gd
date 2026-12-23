extends Node
## Keeps the game in user://save.json, which is IndexedDB in the browser.

const SAVE_VERSION := 1

var path := "user://save.json"

# JavaScriptBridge only holds callbacks weakly, so this keeps it alive.
var _on_visibility: JavaScriptObject


func _ready() -> void:
	load_game()
	EventBus.familiar_placed.connect(save_game)
	EventBus.friend_welcomed.connect(func(_kind: StringName) -> void: save_game())
	var timer := Timer.new()
	timer.wait_time = Catalog.balance.autosave_sec
	timer.timeout.connect(save_game)
	add_child(timer)
	timer.start()
	if OS.has_feature("web"):
		_on_visibility = JavaScriptBridge.create_callback(func(_args: Array) -> void: save_game())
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
	return (
		saved is Dictionary
		and saved.get("save_version") is float
		and saved.get("welcomed", 0.0) is float
		and saved.get("familiars") is Array
	)


## Brings an older save up to date, one version at a time.
func migrate(saved: Dictionary) -> Dictionary:
	return saved
