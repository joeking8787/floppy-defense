class_name Cottage
extends RefCounted
## What Floppy owns in her cottage, and where it is: her rooms, what waits in the tray, and her wallpapers and floors.
## Everything is paid for as it is first put down, and is hers from then on.

## The rooms, as they are called in a save.
const CENTER := "center"
const WEST := "west"
const EAST := "east"
const WING_IDS: Array[String] = [WEST, EAST]
## The ground outside, in tiles from the top left corner of the cottage.
const BASE_REACH := Rect2i(0, 0, 8, 4)
const WEST_WING := Rect2i(-3, 0, 3, 4)
const EAST_WING := Rect2i(8, 0, 3, 4)
## Inside, the rooms are side by side with a wall between them, this many squares thick.
const ROOM_GAP := 2
## From the left edge of one room to the left edge of the next.
const ROOM_STRIDE := 16
## From left to right.
const ORDER: Array[String] = [WEST, CENTER, EAST]
## Where her feet go through a wall between two rooms, from the top left corner of that wall. It reaches half a square
## into each room, to where the floor begins.
const PASSAGE := Rect2(-0.5, 3.25, ROOM_GAP + 1, 1.5)
## More of one thing than this in a save is a muddle.
const MOST := 999

## Every room she has, by name.
var rooms: Dictionary[String, RoomState] = {}
## Floppy, walking through all her rooms. Her points are in squares of the whole house, from the top left corner of the
## middle room. A Room and its own walker count from the corner of that room.
var house_walker := Room.RoomWalker.new()
## The room she is in, or the one she decorates. She always starts in the middle.
var active_id := CENTER
## In the order she built them.
var wings: Array[String] = []
var room: Room:
	get:
		return rooms[active_id].room
## How many of each wait in the tray.
var tray: Dictionary[StringName, int] = {}
## Every wallpaper and floor that is hers.
var papers: Array[StringName] = []
## What is on show in the room she is in.
var wall: StringName:
	get:
		return rooms[active_id].wall
	set(value):
		rooms[active_id].wall = value
var floor: StringName:
	get:
		return rooms[active_id].floor
	set(value):
		rooms[active_id].floor = value

var _base_data: RoomData
var _academy: Academy
## What Undo goes back to, the last one last.
var _steps: Array[Step] = []


## One room, and what it looks like.
class RoomState:
	var id := CENTER
	var kind: StringName = &"bedroom"
	var room: Room
	var wall: StringName
	var floor: StringName


## How everything was before she changed something, and what that cost.
class Step:
	var areas: Dictionary[Room.Place, Rect2i] = {}
	var tray: Dictionary[StringName, int]
	var papers: Array[StringName]
	var wall: StringName
	var floor: StringName
	var paid := 0


## Bricks come from the Academy.
func _init(data: RoomData, academy: Academy) -> void:
	_academy = academy
	_base_data = data
	_start_over()


func _start_over() -> void:
	rooms.clear()
	wings.clear()
	active_id = CENTER
	_add_room(CENTER, &"bedroom")
	for id in _base_data.pieces:
		room.put(Catalog.furniture(id), _base_data.pieces[id])
	tray = _base_data.gifts.duplicate()
	papers = [wall, floor]
	rebuild_house_grid()
	come_in_house()


func _add_room(room_id: String, kind: StringName) -> void:
	var state := RoomState.new()
	state.id = room_id
	state.kind = kind
	state.room = Room.new(room_data_for(room_id))
	state.wall = _base_data.wall
	state.floor = _base_data.floor
	rooms[room_id] = state


## Nobody has unpacked them yet.
func has_all_gifts() -> bool:
	return _base_data.gifts.keys().all(func(id: StringName) -> bool: return tray.has(id))


# Rooms and wings


## The ground a wing stands on outside, or nothing for one the game doesn't know.
static func wing_local_rect(wing: String) -> Rect2i:
	match wing:
		WEST: return WEST_WING
		EAST: return EAST_WING
	return Rect2i()


## The ground the cottage takes up with all its wings.
func wing_reach() -> Rect2i:
	var reach := BASE_REACH
	for wing in wings:
		reach = reach.merge(wing_local_rect(wing))
	return reach


## A wing is like the first room, but empty, and its doormat is the door back.
func room_data_for(room_id: String) -> RoomData:
	if room_id == CENTER:
		return _base_data
	var data: RoomData = _base_data.duplicate()
	data.pieces = {}
	data.gifts = {}
	data.kept_free = []
	data.doormat = Room.EAST_DOOR if room_id == WEST else Room.WEST_DOOR
	return data


## Empty for one she has already. The first costs the same on either side, and so does the second.
func wing_cost(wing: String) -> Dictionary[StringName, int]:
	if wing not in WING_IDS or wing in wings:
		return {}
	if wings.is_empty():
		return {Academy.BRICKS: 25, &"stomp_stone": 2}
	return {Academy.BRICKS: 35, &"thorn_timber": 2}


## The Badgers build the first one. Whether it fits outside is up to Academy.can_fit_cottage_wing().
func can_buy_wing(wing: String, badgers_home: bool) -> bool:
	if wing not in WING_IDS or wing in wings or wings.is_empty() and not badgers_home:
		return false
	return _academy.can_afford(wing_cost(wing))


func add_wing(wing: String, badgers_home: bool) -> bool:
	if not can_buy_wing(wing, badgers_home) or not _academy.spend(wing_cost(wing)):
		return false
	_open_wing(wing)
	rebuild_house_grid()
	return true


func _open_wing(wing: String) -> void:
	wings.append(wing)
	_add_room(wing, &"living_area")
	_own(Catalog.paper(_base_data.wall))
	_own(Catalog.paper(_base_data.floor))


## This is the room she decorates or looks at now. Nobody walks anywhere, and what she changed before stays as it is.
func enter(room_id: String) -> bool:
	if room_id not in rooms:
		return false
	_steps.clear()
	active_id = room_id
	return true


## Only what it is called. Everything in it stays.
func set_room_kind(room_id: String, kind_id: StringName) -> bool:
	if room_id not in rooms or not Catalog.room_kind(kind_id):
		return false
	rooms[room_id].kind = kind_id
	return true


func room_kind_of(room_id: String) -> RoomKindData:
	return Catalog.room_kind(rooms[room_id].kind) if room_id in rooms else null


# The whole house


## Where the top left corner of a room's floor is.
static func room_offset(room_id: String) -> Vector2i:
	match room_id:
		WEST: return Vector2i(-ROOM_STRIDE, 0)
		EAST: return Vector2i(ROOM_STRIDE, 0)
	return Vector2i.ZERO


## From a square of a room to a square of the house.
static func to_house_square(room_id: String, local_square: Vector2i) -> Vector2i:
	return room_offset(room_id) + local_square


## The rooms she has, from left to right.
func rooms_in_order() -> Array[String]:
	return ORDER.filter(func(room_id: String) -> bool: return room_id in rooms)


## The floor of all her rooms and the walls between them.
func house_area() -> Rect2i:
	var there := rooms_in_order()
	return Rect2i(room_offset(there[0]), _base_data.size).merge(Rect2i(room_offset(there[-1]), _base_data.size))


## Whose floor this is. In the middle of a wall between two rooms one ends and the other begins.
func room_id_at_x(house_x: float) -> String:
	if WEST in rooms and house_x < -ROOM_GAP / 2.0:
		return WEST
	if EAST in rooms and house_x >= _base_data.size.x + ROOM_GAP / 2.0:
		return EAST
	return CENTER


## Call it after anything changed that she could bump into.
func rebuild_house_grid() -> void:
	var cells := _cells_of(Rect2(house_area()))
	var grid := Walker.make_grid(cells, Room.CELL, Vector2.ONE * Room.CELL / 2)
	grid.fill_solid_region(cells)
	var there := rooms_in_order()
	for room_id in there:
		# Each room knows its own floor.
		var shift := Vector2(room_offset(room_id))
		var walker := rooms[room_id].room.walker
		var here := _cells_of(Rect2(shift, _base_data.size))
		for y in range(here.position.y, here.end.y):
			for x in range(here.position.x, here.end.x):
				var cell := Vector2i(x, y)
				grid.set_point_solid(cell, not walker.is_open(grid.get_point_position(cell) - shift))
	for room_id in there.slice(1):
		var wall_at := room_offset(room_id) - Vector2i(ROOM_GAP, 0)
		grid.fill_solid_region(_cells_of(Rect2(Vector2(wall_at) + PASSAGE.position, PASSAGE.size)), false)
	house_walker.go_by(grid)


static func _cells_of(area: Rect2) -> Rect2i:
	return Rect2i(Vector2i((area.position / Room.CELL).round()), Vector2i((area.size / Room.CELL).round()))


## Over the front doormat, which is in the middle room.
func come_in_house() -> void:
	active_id = CENTER
	house_walker.stop()
	house_walker.position = safe_spot(CENTER)


## The only doormat that leads outside.
func is_on_front_doormat(house_point: Vector2) -> bool:
	return rooms[CENTER].room.is_on_doormat(house_point)


## What she stands at, as {"room_id", "place"}, or empty.
func place_at_house(house_point: Vector2) -> Dictionary:
	var nearest := room_id_at_x(house_point.x)
	var place := rooms[nearest].room.place_at(house_point - Vector2(room_offset(nearest)))
	return {"room_id": nearest, "place": place} if place else {}


## Where she stands to use something in this room. See Room.beside().
func beside_in_house(room_id: String, place: Room.Place) -> Vector2:
	var there := rooms[room_id].room
	var shift := Vector2(room_offset(room_id))
	var from := house_walker.position - shift
	# From another room she comes in through the doorway on that side.
	if not there.walker.is_open(from) and (from.x < 1 or from.x > there.data.size.x - 1):
		from = there.beside(Room.Place.new(Room.WEST_DOOR if from.x < 1 else Room.EAST_DOOR))
	there.walker.position = from
	return shift + there.beside(place)


## On the front doormat, or in the doorway of a wing. Nothing can be put on her there, and there is always a way to it.
func safe_spot(room_id: String) -> Vector2:
	return Vector2(room_offset(room_id)) + rooms[room_id].room.doormat_middle()


## Sends her out of the way of what is about to be moved in this room.
func park_for_decorating() -> void:
	house_walker.go_to(safe_spot(active_id))


## If she is still on her way there, she is there now.
func finish_parking() -> void:
	if house_walker.is_running():
		house_walker.stop()
		house_walker.position = safe_spot(active_id)


# Paying


## Is it in the tray, or can she buy one?
func can_take(kind: FurnitureData) -> bool:
	return tray.has(kind.id) or is_for_sale(kind) and _academy.bricks >= kind.cost


## What was hers from the start has no price, so there is no second one.
func is_for_sale(kind: FurnitureData) -> bool:
	return kind.cost > 0


func can_show(paper: PaperData) -> bool:
	return paper.id in papers or _academy.bricks >= paper.cost


func is_on_show(paper: PaperData) -> bool:
	return paper.id == (floor if paper.is_floor else wall)


# Decorating


## Undo goes back to here and no further.
func start_decorating() -> void:
	_steps.clear()


func can_undo() -> bool:
	return not _steps.is_empty()


## From the tray, or a new one for its price. Null, and nothing is paid, where it doesn't fit or she has too few Bricks.
func put_down(kind: FurnitureData, at: Vector2i) -> Room.Place:
	if not can_take(kind):
		return null
	var before := _now()
	var place := room.put(kind, at)
	if not place:
		return null
	if tray.has(kind.id):
		_count(kind.id, -1)
	else:
		before.paid = kind.cost
		_academy.bricks -= kind.cost
	_steps.append(before)
	rebuild_house_grid()
	return place


## False where it doesn't fit, or when it is there already.
func move(place: Room.Place, at: Vector2i) -> bool:
	var before := _now()
	if at == place.area.position or not room.shift(place, at):
		return false
	_steps.append(before)
	rebuild_house_grid()
	return true


func put_away(place: Room.Place) -> void:
	_steps.append(_now())
	room.take(place)
	_count(place.data.id, 1)
	rebuild_house_grid()


## Puts up a wallpaper or lays a floor. False when it is there already, or when she has too few Bricks.
func show_paper(paper: PaperData) -> bool:
	if is_on_show(paper) or not can_show(paper):
		return false
	var before := _now()
	if paper.id not in papers:
		before.paid = paper.cost
		_academy.bricks -= paper.cost
		papers.append(paper.id)
	_hang(paper)
	_steps.append(before)
	return true


## How many Bricks came back, or -1 when there is nothing to undo.
func undo() -> int:
	if _steps.is_empty():
		return -1
	var before: Step = _steps.pop_back()
	room.put_back(before.areas)
	rebuild_house_grid()
	tray = before.tray
	papers = before.papers
	wall = before.wall
	floor = before.floor
	_academy.bricks += before.paid
	return before.paid


func _now() -> Step:
	var step := Step.new()
	for place in room.places:
		step.areas[place] = place.area
	step.tray = tray.duplicate()
	step.papers = papers.duplicate()
	step.wall = wall
	step.floor = floor
	return step


func _hang(paper: PaperData) -> void:
	if paper.is_floor:
		floor = paper.id
	else:
		wall = paper.id


func _count(id: StringName, more: int) -> void:
	tray[id] = tray.get(id, 0) + more
	if tray[id] <= 0:
		tray.erase(id)


# Saving


func to_save() -> Dictionary:
	var saved_rooms := {}
	for room_id in rooms:
		var state := rooms[room_id]
		var furniture := state.room.places.map(
			func(place: Room.Place) -> Dictionary: return {"id": place.data.id, "x": place.area.position.x, "y": place.area.position.y}
		)
		saved_rooms[room_id] = {"kind": state.kind, "wall": state.wall, "floor": state.floor, "furniture": furniture}
	return {"rooms": saved_rooms, "wings": wings.duplicate(), "tray": tray, "papers": papers}


## Reads whatever makes sense. A piece that no longer fits goes to the tray, and one the game doesn't know is left out.
func from_save(saved: Dictionary) -> void:
	_steps.clear()
	_start_over()
	if saved.get("tray") is Dictionary:
		tray.clear()
		for id: Variant in saved["tray"]:
			var many: Variant = saved["tray"][id]
			if Catalog.furniture(str(id)) and (many is float or many is int) and many >= 1:
				tray[StringName(str(id))] = mini(int(many), MOST)
	if saved.get("papers") is Array:
		for id: Variant in saved["papers"]:
			_own(Catalog.paper(str(id)))
	if saved.get("wings") is Array:
		for wing: Variant in saved["wings"]:
			if wing is String and wing in WING_IDS and wing not in wings:
				_open_wing(wing)
	var saved_rooms: Variant = saved.get("rooms")
	if saved_rooms is Dictionary:
		for room_id in rooms:
			if saved_rooms.get(room_id) is Dictionary:
				_read_room(rooms[room_id], saved_rooms[room_id])
	rebuild_house_grid()


func _read_room(state: RoomState, saved: Dictionary) -> void:
	var kind := Catalog.room_kind(StringName(str(saved.get("kind"))))
	state.kind = kind.id if kind else &"bedroom"
	for part: String in ["wall", "floor"]:
		var paper := Catalog.paper(str(saved.get(part)))
		if paper and paper.is_floor == (part == "floor"):
			_own(paper)
			state.set(part, paper.id)
	if saved.get("furniture") is not Array:
		return
	state.room = Room.new(room_data_for(state.id))
	for one: Variant in saved["furniture"]:
		var piece := Catalog.furniture(str(one.get("id"))) if one is Dictionary else null
		if not piece:
			continue
		var x: Variant = one.get("x")
		var y: Variant = one.get("y")
		var makes_sense := (x is float or x is int) and (y is float or y is int)
		if not makes_sense or not state.room.put(piece, Vector2i(int(x), int(y))):
			_count(piece.id, 1)


func _own(paper: PaperData) -> void:
	if paper and paper.id not in papers:
		papers.append(paper.id)
