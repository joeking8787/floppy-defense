# SLICE_C2A_SPEC: Multi-Room Cottage Rules, Wings & Room-Kind Picker (Code-First)

Status: agreed by the owner on 2026-12-30
Roadmap step: C2a. Size: one coding session.

> **Prerequisite check:** Verify `SaveManager.SAVE_VERSION` is `13` on `main` before starting. If another save-bumping slice merged first, use `CURRENT_VERSION + 1` everywhere `14` appears below.  
> **Art policy:** Zero new painted art required. Uses existing `shell.webp`, `doormat.webp`, C1b furniture/papers, and the existing `cottage.webp` sprite outside. Painted East/West wing sprites and Kitchen/Living/Dressing furniture sets ship separately in **C2b**.

---

## 1. Scope & Zero Repo Exploration Rules
Read/edit **only** these files:
- **Create:**
  - `project/scripts/resources/room_kind_data.gd`
  - `project/data/home/room_kinds/bedroom.tres`
  - `project/data/home/room_kinds/kitchen.tres`
  - `project/data/home/room_kinds/living_area.tres`
  - `project/data/home/room_kinds/dressing_room.tres`
- **Modify:**
  - `project/scripts/resources/catalog.gd`
  - `project/scripts/home/room.gd`
  - `project/scripts/home/cottage.gd`
  - `project/scripts/academy/academy.gd`
  - `project/scripts/autoload/game_state.gd`
  - `project/scripts/autoload/save_manager.gd`
  - `project/scripts/autoload/older_saves.gd`
  - `project/scripts/home_world.gd`
  - `project/tests/tests.gd` (append C2a tests matching existing helpers)

**Read-only references (if needed):**
- `project/data/home/room.tres`
- `project/scripts/resources/room_data.gd`
- `project/data/buildings/cottage.tres`
- `project/scripts/ui/choice_popup.gd`
- `project/scripts/ui/decor_tray.gd`
- `project/scripts/views/decorate_mode.gd`

**Do NOT read or search:** `docs/story-dossier.md`, `docs/game-lore-sheet.md`, `docs/GAME_SPINE.md`, `ROADMAP.md`, `docs/SLICE_MATRIX.md`, `docs/archive/**`, or any `grove/` / `expedition/` files.  
**Do NOT modify:** `ROADMAP.md`, `project/data/home/room.tres`, `project/data/buildings/cottage.tres`, `project/scripts/views/decorate_mode.gd`, or `project/scripts/ui/decor_tray.gd`.

---

## 2. Pinned Interfaces & Verified Code Facts

### `RoomData` (`project/scripts/resources/room_data.gd`) & `room.tres`
- `size = Vector2i(14, 6)`
- `wall_space = Rect2i(0, -4, 14, 4)`
- `doormat = Rect2i(6, 5, 2, 1)` (front door back to Academy)
- `kept_free = [Rect2i(6, 0, 2, 1), Rect2i(0, 3, 1, 2), Rect2i(13, 3, 1, 2)]`
  - `Rect2i(0, 3, 1, 2)` → **west doorway**
  - `Rect2i(13, 3, 1, 2)` → **east doorway**
  - `Rect2i(6, 0, 2, 1)` → reserved north doorway for R3 (**leave unused in C2a**)
- `wall = &"cream_plaster"`, `floor = &"warm_plank"`

### Existing C1b Paper IDs (all verified)
- **Walls (`is_floor = false`):** `blue_stripes`, `cream_plaster`, `evening_stars`, `green_ferns`, `lilac_dots`, `rose_blossom`
- **Floors (`is_floor = true`):** `honey_tiles`, `pale_plank`, `soft_check`, `warm_plank`

### `Room` (`project/scripts/home/room.gd`)
- `enum Fit { FITS, NO_ROOM, BLOCKS_THE_WAY }`
- `var data: RoomData`, `var walker: RoomWalker`, `var places: Array[Place]`, `var doormat: Place`
- `come_in() -> void`, `doormat_middle() -> Vector2`, `is_on_doormat(point: Vector2) -> bool`, `place_at(point: Vector2) -> Place`, `beside(place: Place) -> Vector2`
- `fit(kind, at, moving = null) -> Fit`, `put(kind, at) -> Place`, `shift(place, at) -> bool`, `take(place) -> void`, `put_back(were: Dictionary[Place, Rect2i]) -> void`

### `DecorateMode` & `DecorTray` (verified — zero edits needed)
Only access these members on `Cottage`:
- `room`, `wall`, `floor`, `tray`, `papers`
- `start_decorating()`, `can_undo()`, `can_take(kind)`, `is_for_sale(kind)`, `can_show(paper)`, `is_on_show(paper)`, `put_down(kind, at)`, `move(place, at)`, `put_away(place)`, `show_paper(paper)`, `undo()`

### `Academy` (`project/scripts/academy/academy.gd`)
- `const BRICKS := &"bricks"`
- `var bricks: int`, `var basket: Dictionary[StringName, int] = {}`
- `func spot(id: StringName) -> Spot`
- `func count(item: StringName) -> int` — reads `basket.get(item, 0)` (does **not** include `bricks`!)
- `func add(item: StringName, how_many := 1) -> void` — does **not** erase `<= 0` keys!
- `func has_all(needs: Dictionary[StringName, int]) -> bool` — checks `basket` only.
- `func _take(needs: Dictionary[StringName, int]) -> void` — subtracts from `basket` and erases `<= 0` keys.
- `Spot.space() -> Rect2i` returns `data.room if data.room.has_area() else data.footprint`.
- `Spot.walls() -> Array[Rect2i]` returns `[data.footprint]` for non-bridges.
- **Line 226 bug trap (`_has_room()`):**
  `return one.moved + by == Vector2i.ZERO or AcademyGround.is_free(space)`  
  When `cottage.moved == Vector2i.ZERO`, `_has_room()` skips `AcademyGround.is_free()`. **`can_fit_cottage_wing()` MUST always call `AcademyGround.is_free(world_wing)` unconditionally!**
- `cottage.tres`: `id = &"cottage"`, `footprint = Rect2i(81, 76, 8, 4)`, `door = Vector2(85, 81)`, `foot = Vector2(85, 80)`.

### `Catalog` (`project/scripts/resources/catalog.gd`)
- Pattern: `static var _papers := _load_folder("res://data/home/papers")` using `ResourceLoader.list_directory()`.

### `SaveManager` & `OlderSaves`
- `SaveManager.SAVE_VERSION := 13` → bump to **`14`**.
- `OlderSaves.migrate(saved: Dictionary, newest: int) -> Dictionary`: append `if saved["save_version"] < 14:`.

---

## 3. Concrete Feature Definition

### A. `RoomKindData` & 4 Room-Kind `.tres` Files
Create `project/scripts/resources/room_kind_data.gd`:
```gdscript
class_name RoomKindData
extends Resource

@export var id: StringName
@export var display_name := ""
@export var about := ""
@export var default_wall: StringName
@export var default_floor: StringName
@export var is_open := true
@export var number := 1
```
Create 4 `.tres` files under `project/data/home/room_kinds/`:

| File | `id` | `number` | `display_name` | `about` | `default_wall` | `default_floor` |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| `bedroom.tres` | `&"bedroom"` | `1` | `"Bedroom"` | `"A cosy place to rest."` | `&"cream_plaster"` | `&"warm_plank"` |
| `kitchen.tres` | `&"kitchen"` | `2` | `"Kitchen"` | `"A warm spot for tea and soup."` | `&"green_ferns"` | `&"honey_tiles"` |
| `living_area.tres` | `&"living_area"` | `3` | `"Living Area"` | `"A soft room for visiting friends."` | `&"blue_stripes"` | `&"pale_plank"` |
| `dressing_room.tres` | `&"dressing_room"` | `4` | `"Dressing Room"` | `"A corner for favourite outfits."` | `&"rose_blossom"` | `&"soft_check"` |

*(Rule: switching a room's kind updates `rooms[id].kind` only — it does **not** charge for or overwrite the room's current wall/floor, and loses zero furniture or owned papers.)*

Register in `project/scripts/resources/catalog.gd`:
```gdscript
static var _room_kinds := _load_folder("res://data/home/room_kinds")

static func room_kind(id: StringName) -> RoomKindData:
	return _room_kinds.get(id)

static func room_kinds() -> Array[RoomKindData]:
	var all: Array[RoomKindData] = []
	all.assign(_room_kinds.values())
	all.sort_custom(func(a: RoomKindData, b: RoomKindData) -> bool: return a.number < b.number)
	return all
```

### B. `Room` Doorway Helpers (`project/scripts/home/room.gd`)
Keep `come_in()` unchanged. Add:
```gdscript
const WEST_DOOR := Rect2i(0, 3, 1, 2)
const EAST_DOOR := Rect2i(13, 3, 1, 2)

## Moves Floppy straight to a doorway spawn point without altering come_in().
func place_walker(point: Vector2) -> void:
	walker.stop()
	walker.position = point

## Which doorway contains `point`: "doormat", "west", "east", or "".
## Wing rooms store their linking door as `data.doormat`, so `data.kept_free` is empty there.
func door_at(point: Vector2) -> String:
	if is_on_doormat(point):
		return "doormat"
	if WEST_DOOR in data.kept_free and Rect2(WEST_DOOR).has_point(point):
		return "west"
	if EAST_DOOR in data.kept_free and Rect2(EAST_DOOR).has_point(point):
		return "east"
	return ""
```

### C. `Academy` Spending Helpers & Dynamic Cottage Wings (`project/scripts/academy/academy.gd`)
1. **Safe spending helpers** (handles `BRICKS` separately from `basket` and reuses `has_all()` / `_take()`):
```gdscript
func can_afford(cost: Dictionary[StringName, int]) -> bool:
	var items: Dictionary[StringName, int] = {}
	for key in cost:
		if key == BRICKS:
			if bricks < cost[key]:
				return false
		else:
			items[key] = cost[key]
	return has_all(items)

func spend(cost: Dictionary[StringName, int]) -> bool:
	if not can_afford(cost):
		return false
	var items: Dictionary[StringName, int] = {}
	for key in cost:
		if key == BRICKS:
			bricks -= cost[key]
		else:
			items[key] = cost[key]
	_take(items)
	return true
```
2. **Single footprint source on `Academy.Spot`** (relative to `data.footprint.position` — **strictly local coordinates**):
   - Add `var extra_reach := Rect2i()` to `Academy.Spot`.
   - Update `Spot.space()`:
     ```gdscript
     func space() -> Rect2i:
     	if extra_reach.has_area():
     		return Rect2i(data.footprint.position + extra_reach.position, extra_reach.size)
     	return data.room if data.room.has_area() else data.footprint
     ```
   - Update `Spot.walls()`:
     ```gdscript
     func walls() -> Array[Rect2i]:
     	if not is_mended_bridge() and extra_reach.has_area():
     		return [space()]
     	# ...existing bridge/non-bridge code unchanged...
     ```
3. **Add on `Academy`:**
```gdscript
## Sets the cottage's local footprint reach relative to its main 8x4 footprint.
## Pass Rect2i() or Rect2i(0, 0, 8, 4) for no wings.
func set_cottage_wings(local_reach: Rect2i) -> void:
	var cottage_spot := spot(&"cottage")
	if not cottage_spot:
		return
	cottage_spot.extra_reach = local_reach
	_lay_ground()

## Checks if adding `local_wing` (relative to cottage's main 8x4 footprint) fits without
## overlapping another spot, hitting blocked terrain, or cutting off any walkway.
func can_fit_cottage_wing(local_wing: Rect2i) -> Fit:
	var cottage_spot := spot(&"cottage")
	if not cottage_spot:
		return Fit.NO_ROOM
	var world_wing := Rect2i(cottage_spot.data.footprint.position + local_wing.position, local_wing.size)
	for other in spots:
		if other != cottage_spot and world_wing.intersects(other.space()):
			return Fit.NO_ROOM
	# Unconditional: never skip AcademyGround.is_free() when cottage_spot.moved == Vector2i.ZERO.
	if not AcademyGround.is_free(world_wing):
		return Fit.NO_ROOM
	var base := cottage_spot.extra_reach if cottage_spot.extra_reach.has_area() else Rect2i(Vector2i.ZERO, cottage_spot.data.footprint.size)
	var saved_reach := cottage_spot.extra_reach
	cottage_spot.extra_reach = base.merge(local_wing)
	var open := _keeps_ways_open(cottage_spot, Vector2i.ZERO)
	cottage_spot.extra_reach = saved_reach
	return Fit.FITS if open else Fit.BLOCKS_THE_WAY
```
*(Moving the cottage carries all wings automatically because `spot.stand(tiles_away)` shifts `data.footprint.position`, and `extra_reach` is stored relative to it.)*

### D. Multi-Room `Cottage` (`project/scripts/home/cottage.gd` — Pure, Zero `GameState` Import)
Constants:
```gdscript
const CENTER := "center"
const WEST := "west"
const EAST := "east"
const WING_IDS: Array[String] = [WEST, EAST]
const MOST := 999
const WEST_WING := Rect2i(-3, 0, 3, 4)
const EAST_WING := Rect2i(8, 0, 3, 4)
const BASE_REACH := Rect2i(0, 0, 8, 4)
```
Internal class:
```gdscript
class RoomState:
	var id := CENTER
	var kind: StringName = &"bedroom"
	var room: Room
	var wall: StringName
	var floor: StringName
```
Fields & backwards-compatible property getters/setters:
```gdscript
var rooms: Dictionary[String, RoomState] = {}
var active_id := CENTER
var wings: Array[String] = []
var room: Room:
	get:
		return rooms[active_id].room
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
```
*(Store `_base_data: RoomData` passed in `_init(data: RoomData, academy: Academy)`. Keep `tray`, `papers`, `_academy`, `_steps`.)*

Exact helper methods:
- `static func wing_local_rect(wing: String) -> Rect2i`:
  - `WEST -> WEST_WING`, `EAST -> EAST_WING`, else `Rect2i()`.
- `func wing_reach() -> Rect2i`:
  - Start with `var reach := BASE_REACH`. For each `wing` in `wings`, `reach = reach.merge(wing_local_rect(wing))`. Return `reach`.
- `func room_data_for(room_id: String) -> RoomData`:
  - If `room_id == CENTER`, return `_base_data`.
  - Otherwise duplicate `_base_data`:
    ```gdscript
    var data := _base_data.duplicate() as RoomData
    data.pieces = {}
    data.gifts = {}
    data.kept_free = []
    data.doormat = Room.EAST_DOOR if room_id == WEST else Room.WEST_DOOR
    return data
    ```
- `func wing_cost(wing: String) -> Dictionary[StringName, int]`:
  - If `wing not in WING_IDS or wing in wings`, return `{}`.
  - If `wings.is_empty()` (first wing): return `{Academy.BRICKS: 25, &"stomp_stone": 2}`.
  - Else (second wing): return `{Academy.BRICKS: 35, &"thorn_timber": 2}`.
- `func can_buy_wing(wing: String, badgers_home: bool) -> bool`:
  - If `wing not in WING_IDS or wing in wings`: return `false`.
  - If `wings.is_empty() and not badgers_home`: return `false`.
  - Return `_academy.can_afford(wing_cost(wing))`.
- `func add_wing(wing: String, badgers_home: bool) -> bool`:
  - If `not can_buy_wing(wing, badgers_home)`: return `false`.
  - `var cost := wing_cost(wing)`
  - If `not _academy.spend(cost)`: return `false`.
  - `wings.append(wing)`
  - Create `RoomState`: `id = wing`, `kind = &"living_area"`, `room = Room.new(room_data_for(wing))`, `wall = _base_data.wall`, `floor = _base_data.floor`.
  - Ensure `_own(Catalog.paper(_base_data.wall))` and `_own(Catalog.paper(_base_data.floor))`.
  - Assign `rooms[wing] = state`. Return `true`.
- `func enter(room_id: String, from_side := "") -> bool`:
  - If `room_id not in rooms`: return `false`.
  - `_steps.clear()`
  - `active_id = room_id`
  - Exact spawn coordinates:
    - `room_id == CENTER and from_side == WEST`: `room.place_walker(Vector2(1.4, 4.0))`
    - `room_id == CENTER and from_side == EAST`: `room.place_walker(Vector2(12.6, 4.0))`
    - `room_id == WEST`: `room.place_walker(Vector2(12.6, 4.0))` (just inside east linking door)
    - `room_id == EAST`: `room.place_walker(Vector2(1.4, 4.0))` (just inside west linking door)
    - Otherwise (`CENTER`, `from_side == ""`): `room.come_in()`
  - Return `true`.
- `func set_room_kind(room_id: String, kind_id: StringName) -> bool`:
  - If `room_id not in rooms or not Catalog.room_kind(kind_id)`: return `false`.
  - `rooms[room_id].kind = kind_id`. Return `true`.
- `func room_kind_of(room_id: String) -> RoomKindData`:
  - Return `Catalog.room_kind(rooms[room_id].kind) if room_id in rooms else null`.
- `has_all_gifts()`: stays unchanged (checks `tray` against `_base_data.gifts`).
- `start_over()` (called in `_init()` and start of `from_save()`): clears `rooms` and `wings`, sets `active_id = CENTER`, creates `CENTER` with `kind = &"bedroom"`, starter pieces, gifts, wall, floor, and `papers = [wall, floor]`.
- `to_save() -> Dictionary`:
  ```gdscript
  func to_save() -> Dictionary:
  	var saved_rooms := {}
  	for room_id: String in rooms:
  		var state := rooms[room_id]
  		var furniture := state.room.places.map(
  			func(place: Room.Place) -> Dictionary: return {"id": place.data.id, "x": place.area.position.x, "y": place.area.position.y}
  		)
  		saved_rooms[room_id] = {"kind": state.kind, "wall": state.wall, "floor": state.floor, "furniture": furniture}
  	return {"rooms": saved_rooms, "wings": wings.duplicate(), "tray": tray, "papers": papers}
  ```
- `from_save(saved: Dictionary) -> void`:
  - Clear `_steps` and call `_start_over()`.
  - Load `tray` and `papers` using existing validation rules (skip unknowns, cap at `MOST`).
  - Read `saved.get("wings")`: for each valid string in `WING_IDS` not yet in `wings`, append to `wings` and create its empty `RoomState` with `room_data_for(wing)`.
  - `var saved_rooms: Variant = saved.get("rooms")`
  - If `saved_rooms is Dictionary`: for each `room_id` in `rooms`:
    - `var raw: Variant = saved_rooms.get(room_id)`
    - If `raw is not Dictionary`: continue.
    - Read `kind`: `var k := Catalog.room_kind(StringName(str(raw.get("kind", "bedroom"))))`; assign `state.kind = k.id if k else &"bedroom"`.
    - Read `"wall"` and `"floor"`: same `Catalog.paper` + `is_floor` validation as C1b; call `_own(paper)` and assign to `state.wall` / `state.floor`.
    - If `raw.get("furniture") is Array`: rebuild `state.room = Room.new(room_data_for(room_id))`, validate each dict entry; accept `(x is float or x is int) and (y is float or y is int)`; if unknown id skip, if `not state.room.put(kind, Vector2i(int(x), int(y)))` move to `tray` via `_count(kind.id, 1)`.
  - Always set `active_id = CENTER`.

### E. `GameState`, `SaveManager` & `OlderSaves` (`SAVE_VERSION := 14`)
- `SaveManager`: `const SAVE_VERSION := 14`.
- `OlderSaves.migrate(saved, newest)`:
  ```gdscript
  if saved["save_version"] < 14:
  	if saved.get("home") is Dictionary:
  		saved["home"]["wings"] = []
  		var rooms: Variant = saved["home"].get("rooms")
  		if rooms is Dictionary and rooms.get("center") is Dictionary:
  			rooms["center"]["kind"] = "bedroom"
  	saved["save_version"] = 14.0
  ```
- `GameState`:
  - Call `academy.set_cottage_wings(cottage.wing_reach())` at the end of `start_new_game()` and right after `cottage.from_save(...)` inside `from_save()`.
  - Add helper:
    ```gdscript
    func add_cottage_wing(wing: String) -> Academy.Fit:
    	var local_wing := Cottage.wing_local_rect(wing)
    	if not local_wing.has_area() or wing in cottage.wings:
    		return Academy.Fit.NO_ROOM
    	var check := academy.can_fit_cottage_wing(local_wing)
    	if check != Academy.Fit.FITS:
    		return check
    	if not cottage.add_wing(wing, &"badgers" in rescued):
    		return Academy.Fit.NO_ROOM
    	academy.set_cottage_wings(cottage.wing_reach())
    	EventBus.progress_made.emit()
    	return Academy.Fit.FITS
    ```

### F. `HomeWorld` Minimal UI (`project/scripts/home_world.gd`)
Zero new art, **no preloaded home textures**, all buttons/tap targets `>= 64x64` logical px.
1. Cache `_shell_tex: Texture2D` and `_doormat_tex: Texture2D` once in `_ready()` from `_room.data.shell` / `_room.data.doormat_picture` (freed automatically when `HomeWorld` exits).
2. Add `_static_room_nodes: Array[Node] = []` holding the shell, edge line, doormat sprite, and door markers so `_show_active_room()` cleanly `queue_free()`s old room chrome and builds fresh chrome without duplicates!
3. Add `_show_active_room()`:
   - Clears `_wanted = null`, `_about = ""`.
   - Sets `_room = _cottage.room`, `_floppy.walker = _room.walker`, `_floppy.position = _room.walker.position * SQUARE`.
   - Frees every node in `_views`, `_shadows`, and `_static_room_nodes`, clears dictionaries.
   - Re-runs `_paint_room()`, `_lay_out()`, `_hang_papers()`, and updates room-kind sign button label.
4. **Door markers & taps** (disabled while `_decorate.is_on` or `_popup != null`):
   - In `CENTER`:
     - Show compact tappable sign button (`>= 64x64`) beside `WEST_DOOR` and `EAST_DOOR`: if wing is built, shows wing's `RoomKindData.display_name`; if unbuilt, shows `"+ Room"`.
     - Walking to / tapping `WEST_DOOR` or `EAST_DOOR` calls `_use_side_door(side)`:
       - If built → `_cottage.enter(side)` + `_show_active_room()`.
       - If unbuilt → opens `_open_build_wing_popup(side)` (`ChoicePopup.new("Add a new room?")`):
         - Lists cost (`Bricks`, `Stomp Stones` or `Thorn Timber`).
         - If first wing and `&"badgers" not in GameState.rescued`: message `"Rescue the Badgers first to build a wing."`, disabled confirm button.
         - Else if `GameState.academy.can_fit_cottage_wing(Cottage.wing_local_rect(side)) != Academy.Fit.FITS`: message `"Move a nearby building to make room."`, disabled confirm button.
         - Else if `not _cottage.can_buy_wing(side, &"badgers" in GameState.rescued)`: message `"Gather a few more materials first."`, disabled confirm button.
         - Else: enabled `"Build"` button calling `GameState.add_cottage_wing(side)` → `_cottage.enter(side)` → `_show_active_room()`.
   - In `WEST` / `EAST`:
     - Tapping `doormat` calls `_cottage.enter(Cottage.CENTER, _cottage.active_id)` + `_show_active_room()` (returns to `CENTER` **without** exiting to the Academy!).
5. **Room-kind picker:**
   - One top-corner/wall sign `Button` (`custom_minimum_size >= Vector2(180, 64)`) showing the active room's `display_name` (hidden while `_decorate.is_on`).
   - Tapping opens `ChoicePopup.new("What is this room?")` with one answer per open `Catalog.room_kinds()` entry.
   - Selecting one calls `_cottage.set_room_kind(_cottage.active_id, kind.id)`, updates button text, emits `EventBus.progress_made`, and leaves all furniture/papers untouched.
6. **Note on Academy exterior visual in C2a:** Do **not** modify `SpotView` or `academy_world.gd` — outside still shows the single `cottage.webp` sprite while `Academy` enforces the real expanded wing footprint. Painted East/West wing visuals ship in **C2b**.

---

## 4. Strict Scope & Non-Goals
- **No** new painted wing art, furniture sets, or wallpapers (**C2b**).
- **No** `north_room` or `loft` (**R3/R4**).
- **No** edits to `decorate_mode.gd`, `decor_tray.gd`, `cottage.tres`, `room.tres`, `academy_world.gd`, or `ROADMAP.md`.
- **No** renaming `id = &"cottage"`.

---

## 5. Ordered Execution Steps
1. Create `project/scripts/resources/room_kind_data.gd`.
2. Create `project/data/home/room_kinds/{bedroom,kitchen,living_area,dressing_room}.tres` with exact verified paper IDs from Section 3.A.
3. Edit `project/scripts/resources/catalog.gd` to add `_room_kinds`, `room_kind()`, and `room_kinds()`.
4. Edit `project/scripts/home/room.gd` to add `WEST_DOOR`, `EAST_DOOR`, `place_walker()`, and `door_at()`.
5. Edit `project/scripts/academy/academy.gd` to add `can_afford()`, `spend()`, `Spot.extra_reach`, updated `Spot.space()`/`Spot.walls()`, `set_cottage_wings()`, and `can_fit_cottage_wing()` (checking `AcademyGround.is_free(world_wing)` unconditionally).
6. Edit `project/scripts/home/cottage.gd` to implement `RoomState`, `rooms`, `active_id`, `wings`, getters/setters (`room`, `wall`, `floor`), `wing_local_rect()`, `wing_reach()`, `room_data_for()`, `wing_cost()`, `can_buy_wing()`, `add_wing()`, `enter()`, `set_room_kind()`, `room_kind_of()`, and v14 `to_save()`/`from_save()` (accepting `int or float` coordinates).
7. Edit `project/scripts/autoload/save_manager.gd`: bump `SAVE_VERSION` to `14`.
8. Edit `project/scripts/autoload/older_saves.gd`: add `< 14` migration setting `wings = []` and `rooms.center.kind = "bedroom"`.
9. Edit `project/scripts/autoload/game_state.gd`: call `academy.set_cottage_wings(cottage.wing_reach())` in `start_new_game()` and `from_save()`, and add `add_cottage_wing(wing: String) -> Academy.Fit`.
10. Edit `project/scripts/home_world.gd`: add `_show_active_room()`, cached shell/mat textures, `_static_room_nodes` cleanup, doorway switching / `"Add a new room?"` popup, and room-kind sign + `"What is this room?"` popup.
11. Append C2a tests to `project/tests/tests.gd`:
    - `OlderSaves` migrates a v13 save to v14 with `wings == []`, `rooms.center.kind == "bedroom"`, and all furniture/tray/papers intact.
    - `Academy.spend()` deducts `BRICKS` + basket items and erases `0`-count basket keys.
    - Adding `east` wing succeeds when Badgers are home + materials owned + ground free; expands `cottage` `Spot.space()` from `8x4` to `11x4`; fails without spending when blocked or unaffordable.
    - Adding `west` wing on default starter position detects second dorm overlap (`Fit.NO_ROOM`) unconditionally even when `cottage.moved == Vector2i.ZERO`, without charging resources.
    - Moving the cottage shifts the cottage + wings together.
    - Switching `center <-> east` keeps each room's `wall`, `floor`, `kind`, and `furniture` isolated and clears undo stack.
    - Changing room kind loses zero furniture and zero papers.
    - Reloading a muddled v14 save (unknown `kind`, unknown `wing`, out-of-bounds piece) recovers cleanly (unknown kind → `&"bedroom"`, out-of-bounds piece → `tray`).

---

## 6. Testable Acceptance Criteria
- [ ] v13 saves migrate cleanly to v14 with zero lost furniture, tray items, or papers.
- [ ] `Academy.can_fit_cottage_wing()` blocks overlaps and unwalkable terrain even when `cottage.moved == Vector2i.ZERO`.
- [ ] `Academy.spend()` deducts `BRICKS` + materials cleanly with zero `0`-count leftover basket entries.
- [ ] Moving the cottage carries all unlocked wing footprints together.
- [ ] Switching between `center`, `west`, and `east` leaves zero duplicate sprites/shadows and keeps each room isolated.
- [ ] Changing room kind loses nothing.
- [ ] All popup/door/sign tap targets are `>= 64x64` logical px.
- [ ] `godot --headless --path project --script res://tools/check_project.gd` passes with zero errors.
- [ ] `godot --headless --path project res://tests/tests.tscn` passes.
- [ ] Zero banned words (`kill`, `damage`, `health`, `death`), zero network calls, zero preloaded home textures.
