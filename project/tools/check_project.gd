extends SceneTree
## Loads every script, scene and data file, because Godot itself only looks at the ones in use
## and reports success even when they are broken.
##   godot --headless --path project --script res://tools/check_project.gd

const KINDS: Array[String] = ["gd", "tscn", "tres"]

var _checked := 0
var _broken: Array[String] = []


func _initialize() -> void:
	_check("res://")
	for path in _broken:
		printerr("Broken: ", path)
	print("Checked %d files, %d broken." % [_checked, _broken.size()])
	quit(1 if _broken else 0)


func _check(folder: String) -> void:
	for entry in ResourceLoader.list_directory(folder):
		var path := folder.path_join(entry)
		if entry.ends_with("/"):
			_check(path)
		elif entry.get_extension() in KINDS and path != get_script().resource_path:
			_checked += 1
			var loaded := ResourceLoader.load(path)
			var works := loaded != null
			if loaded is GDScript:
				works = loaded.can_instantiate()
			elif loaded is PackedScene:
				works = loaded.can_instantiate()
			if not works:
				_broken.append(path)
