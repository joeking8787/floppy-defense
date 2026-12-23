class_name Catalog
## Finds the game's data files. Dropping a new .tres in a folder is enough to add one.

static var balance: BalanceData = preload("res://data/balance.tres")
static var _familiars := _load_folder("res://data/familiars")
static var _enemies := _load_folder("res://data/enemies")


## Returns null for an id the game doesn't know.
static func familiar(id: StringName) -> FamiliarData:
	return _familiars.get(id)


static func enemy(id: StringName) -> EnemyData:
	return _enemies.get(id)


static func familiar_ids() -> Array:
	return _familiars.keys()


static func enemy_ids() -> Array:
	return _enemies.keys()


static func _load_folder(folder: String) -> Dictionary:
	var found := {}
	for file in ResourceLoader.list_directory(folder):
		var data := load(folder.path_join(file))
		found[data.id] = data
	return found
