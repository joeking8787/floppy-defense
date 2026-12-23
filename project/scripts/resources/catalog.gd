class_name Catalog
## Finds the game's data files. Dropping a new .tres in a folder is enough to add one.

static var balance: BalanceData = preload("res://data/balance.tres")
static var _familiars := _load_folder("res://data/familiars")
static var _enemies := _load_folder("res://data/enemies")
static var _skills := _load_folder("res://data/skills")


## Returns null for an id the game doesn't know.
static func familiar(id: StringName) -> FamiliarData:
	return _familiars.get(id)


static func enemy(id: StringName) -> EnemyData:
	return _enemies.get(id)


static func skill(id: StringName) -> SkillData:
	return _skills.get(id)


## Cheapest first.
static func familiars() -> Array[FamiliarData]:
	var all: Array[FamiliarData] = []
	all.assign(_familiars.values())
	all.sort_custom(func(a: FamiliarData, b: FamiliarData) -> bool: return a.unlock_cost < b.unlock_cost)
	return all


## Smallest first.
static func enemies() -> Array[EnemyData]:
	var all: Array[EnemyData] = []
	all.assign(_enemies.values())
	all.sort_custom(func(a: EnemyData, b: EnemyData) -> bool: return a.base_blight < b.base_blight)
	return all


static func boss() -> EnemyData:
	return enemies().filter(func(kind: EnemyData) -> bool: return kind.is_boss)[0]


## Cheapest first.
static func skills() -> Array[SkillData]:
	var all: Array[SkillData] = []
	all.assign(_skills.values())
	all.sort_custom(func(a: SkillData, b: SkillData) -> bool: return a.cost < b.cost)
	return all


static func _load_folder(folder: String) -> Dictionary:
	var found := {}
	for file in ResourceLoader.list_directory(folder):
		var data := load(folder.path_join(file))
		found[data.id] = data
	return found
