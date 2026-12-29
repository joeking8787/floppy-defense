class_name Cottage
extends RefCounted
## What Floppy owns in her cottage, and where it is: her room, what waits in the tray, and her wallpapers and floors.
## Everything is paid for as it is first put down, and is hers from then on.

## The only room so far, as it is called in a save.
const CENTER := "center"
## More of one thing than this in a save is a muddle.
const MOST := 999

var room: Room
## How many of each wait in the tray.
var tray: Dictionary[StringName, int] = {}
## Every wallpaper and floor that is hers.
var papers: Array[StringName] = []
## What is on show.
var wall: StringName
var floor: StringName

var _academy: Academy
## What Undo goes back to, the last one last.
var _steps: Array[Step] = []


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
	room = Room.new(data)
	_start_over()


func _start_over() -> void:
	room = Room.new(room.data)
	for id in room.data.pieces:
		room.put(Catalog.furniture(id), room.data.pieces[id])
	tray = room.data.gifts.duplicate()
	wall = room.data.wall
	floor = room.data.floor
	papers = [wall, floor]


## Nobody has unpacked them yet.
func has_all_gifts() -> bool:
	return room.data.gifts.keys().all(func(id: StringName) -> bool: return tray.has(id))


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
	return place


## False where it doesn't fit, or when it is there already.
func move(place: Room.Place, at: Vector2i) -> bool:
	var before := _now()
	if at == place.area.position or not room.shift(place, at):
		return false
	_steps.append(before)
	return true


func put_away(place: Room.Place) -> void:
	_steps.append(_now())
	room.take(place)
	_count(place.data.id, 1)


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
	var furniture := room.places.map(
		func(place: Room.Place) -> Dictionary: return {"id": place.data.id, "x": place.area.position.x, "y": place.area.position.y}
	)
	return {"rooms": {CENTER: {"wall": wall, "floor": floor, "furniture": furniture}}, "tray": tray, "papers": papers}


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
	var rooms: Variant = saved.get("rooms")
	var center: Variant = rooms.get(CENTER) if rooms is Dictionary else null
	if center is not Dictionary:
		return
	for part: String in ["wall", "floor"]:
		var paper := Catalog.paper(str(center.get(part)))
		if paper and paper.is_floor == (part == "floor"):
			_own(paper)
			_hang(paper)
	if center.get("furniture") is not Array:
		return
	room = Room.new(room.data)
	for one: Variant in center["furniture"]:
		var kind := Catalog.furniture(str(one.get("id"))) if one is Dictionary else null
		if not kind:
			continue
		var x: Variant = one.get("x")
		var y: Variant = one.get("y")
		if not (x is float and y is float) or not room.put(kind, Vector2i(int(x), int(y))):
			_count(kind.id, 1)


func _own(paper: PaperData) -> void:
	if paper and paper.id not in papers:
		papers.append(paper.id)
