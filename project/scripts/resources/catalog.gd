class_name Catalog
## Finds the game's data files. Dropping a new .tres in a folder is enough to add one.

static var balance: BalanceData = preload("res://data/balance.tres")
static var _familiars := _load_folder("res://data/familiars")
static var _enemies := _load_folder("res://data/enemies")
static var _skills := _load_folder("res://data/skills")
static var _weathers := _load_folder("res://data/weather")
static var _heroes := _load_folder("res://data/heroes")
static var _expeditions := _load_folder("res://data/expeditions")
static var _quests := _load_folder("res://data/quests")
static var _battle_maps := _load_folder("res://data/maps")

static var forays: ForayBalance = preload("res://data/forays/foray_balance.tres")
static var academy: AcademyData = preload("res://data/academy/academy.tres")
static var map: MapData = preload("res://data/academy/map.tres")
static var room: RoomData = preload("res://data/home/room.tres")
static var _furniture := _load_folder("res://data/home/furniture")
static var _papers := _load_folder("res://data/home/papers")
static var _room_kinds := _load_folder("res://data/home/room_kinds")
static var _items := _load_folder("res://data/items")
static var _recipes := _load_folder("res://data/recipes")
static var _wishes := _load_folder("res://data/wishes")
static var _buildings := _load_folder("res://data/buildings")
static var _interior_pieces := _load_folder("res://data/interiors/pieces")
static var _decorations := _load_folder("res://data/decorations")


## Returns null for an id the game doesn't know.
static func familiar(id: StringName) -> FamiliarData:
	return _familiars.get(id)


static func enemy(id: StringName) -> EnemyData:
	return _enemies.get(id)


static func skill(id: StringName) -> SkillData:
	return _skills.get(id)


static func weather(id: StringName) -> WeatherData:
	return _weathers.get(id)


## The weather that gives this shimmer.
static func shimmer(shimmer_id: StringName) -> WeatherData:
	for one in weathers():
		if one.shimmer_id == shimmer_id:
			return one
	return null


## Most common first.
static func weathers() -> Array[WeatherData]:
	var all: Array[WeatherData] = []
	all.assign(_weathers.values())
	all.sort_custom(func(a: WeatherData, b: WeatherData) -> bool: return a.likelihood > b.likelihood)
	return all


static func battle_map(id: StringName) -> BattleMapData:
	return _battle_maps.get(id)


## In the order she plays them.
static func battle_maps() -> Array[BattleMapData]:
	var all: Array[BattleMapData] = []
	all.assign(_battle_maps.values())
	all.sort_custom(func(a: BattleMapData, b: BattleMapData) -> bool: return a.number < b.number)
	return all


## Floppy first.
static func heroes() -> Array[HeroData]:
	var all: Array[HeroData] = []
	all.assign(_heroes.values())
	all.sort_custom(func(a: HeroData, b: HeroData) -> bool: return a.number < b.number)
	return all


static func expedition(id: StringName) -> ExpeditionData:
	return _expeditions.get(id)


## In the order she plays them.
static func expeditions() -> Array[ExpeditionData]:
	var all: Array[ExpeditionData] = []
	all.assign(_expeditions.values())
	all.sort_custom(func(a: ExpeditionData, b: ExpeditionData) -> bool: return a.number < b.number)
	return all


## In the order they stand in Olivia's Quest Book.
static func quests() -> Array[QuestData]:
	var all: Array[QuestData] = []
	all.assign(_quests.values())
	all.sort_custom(func(a: QuestData, b: QuestData) -> bool: return a.number < b.number)
	return all


static func familiars() -> Array[FamiliarData]:
	var all: Array[FamiliarData] = []
	all.assign(_familiars.values())
	all.sort_custom(func(a: FamiliarData, b: FamiliarData) -> bool: return a.number < b.number)
	return all


## Smallest first.
static func enemies() -> Array[EnemyData]:
	var all: Array[EnemyData] = []
	all.assign(_enemies.values())
	all.sort_custom(func(a: EnemyData, b: EnemyData) -> bool: return a.base_blight < b.base_blight)
	return all


static func skills() -> Array[SkillData]:
	var all: Array[SkillData] = []
	all.assign(_skills.values())
	return all


static func item(id: StringName) -> ItemData:
	return _items.get(id)


static func recipe(id: StringName) -> RecipeData:
	return _recipes.get(id)


static func building(id: StringName) -> BuildingData:
	return _buildings.get(id)


## In the order friends start asking for them, and always the same one: cards show their things in it.
static func items() -> Array[ItemData]:
	var all: Array[ItemData] = []
	all.assign(_items.values())
	all.sort_custom(
		func(a: ItemData, b: ItemData) -> bool:
			return [a.wanted_after, a.bricks, String(a.id)] < [b.wanted_after, b.bricks, String(b.id)]
	)
	return all


## What this building makes, the first thing first.
static func recipes(building_id: StringName) -> Array[RecipeData]:
	var all: Array[RecipeData] = []
	for one: RecipeData in _recipes.values():
		if one.building == building_id:
			all.append(one)
	all.sort_custom(func(a: RecipeData, b: RecipeData) -> bool: return [a.min_tier, a.seconds, String(a.id)] < [b.min_tier, b.seconds, String(b.id)])
	return all


## How this is made, or null for what grows or is found.
static func recipe_for(item_id: StringName) -> RecipeData:
	for one: RecipeData in _recipes.values():
		if one.makes == item_id:
			return one
	return null


static func wish(id: StringName) -> WishData:
	return _wishes.get(id)


static func wishes() -> Array[WishData]:
	var all: Array[WishData] = []
	all.assign(_wishes.values())
	all.sort_custom(func(a: WishData, b: WishData) -> bool: return [a.requires_tier, String(a.id)] < [b.requires_tier, String(b.id)])
	return all


## In the order they come.
static func wishes_for(building_id: StringName) -> Array[WishData]:
	return wishes().filter(func(one: WishData) -> bool: return one.building == building_id)


static func buildings() -> Array[BuildingData]:
	var all: Array[BuildingData] = []
	all.assign(_buildings.values())
	return all


static func furniture(id: StringName) -> FurnitureData:
	return _furniture.get(id)


## In the order of their cards.
static func all_furniture() -> Array[FurnitureData]:
	var all: Array[FurnitureData] = []
	all.assign(_furniture.values())
	all.sort_custom(func(a: FurnitureData, b: FurnitureData) -> bool: return a.number < b.number)
	return all


## A wallpaper or a floor.
static func paper(id: StringName) -> PaperData:
	return _papers.get(id)


## In the order of their cards.
static func papers() -> Array[PaperData]:
	var all: Array[PaperData] = []
	all.assign(_papers.values())
	all.sort_custom(func(a: PaperData, b: PaperData) -> bool: return a.number < b.number)
	return all


static func room_kind(id: StringName) -> RoomKindData:
	return _room_kinds.get(id)


## In the order she can choose them.
static func room_kinds() -> Array[RoomKindData]:
	var all: Array[RoomKindData] = []
	all.assign(_room_kinds.values())
	all.sort_custom(func(a: RoomKindData, b: RoomKindData) -> bool: return a.number < b.number)
	return all


## What stands or hangs inside a building. Floppy's furniture is something else.
static func interior_piece(id: StringName) -> InteriorPieceData:
	return _interior_pieces.get(id)


static func interior_pieces() -> Array[InteriorPieceData]:
	var all: Array[InteriorPieceData] = []
	all.assign(_interior_pieces.values())
	return all


static func decoration(id: StringName) -> DecorationData:
	return _decorations.get(id)


static func decorations() -> Array[DecorationData]:
	var all: Array[DecorationData] = []
	all.assign(_decorations.values())
	all.sort_custom(func(a: DecorationData, b: DecorationData) -> bool: return a.number < b.number)
	return all


static func _load_folder(folder: String) -> Dictionary:
	var found := {}
	for file in ResourceLoader.list_directory(folder):
		var data := load(folder.path_join(file))
		found[data.id] = data
	return found
