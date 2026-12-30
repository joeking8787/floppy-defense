# SLICE_C2B_SPEC: Painted Exterior Cottage Wings & 3 Room Interior Sets

> **Baseline:** **C2a is built and merged on `main`** (`SAVE_VERSION := 14`, `RoomKindData`, `Cottage.rooms` / `Cottage.wings`, `Academy.Spot.extra_reach`, doorway switching).  
> **Prerequisites:** All 32 C2b source paintings exist as `.webp` files in `art/academy/` (`cottage-east-wing.webp`, `cottage-west-wing.webp`) and `art/home/` (24 furniture cutouts + 6 seamless walls/floors). If only `.png` files are on disk, run the WebP conversion first per `CLAUDE_ART_INGEST_PROMPT.md`.  
> **Save impact:** **Zero bump** (`SAVE_VERSION` stays `14`; C2b adds only `.tres` data, packed `.webp` art, `feet.tres` measurements, and exterior wing rendering in `SpotView`).

---

## 1. Scope & Zero Repo Exploration Rules
Read/edit **only** these files:
- **Inspect first on disk (omitted from static docs):**
  - `tools/make_painted_art.py` (inspect existing `FURNITURE` / `ROOM_FILLS` / `ACADEMY` / `BUILDINGS` / `SOFT_SCENERY` packing dicts and follow their exact pixel targets and helpers!)
- **Create (Art & Data):**
  - `art/academy/cottage-{east,west}-wing.webp` → packed to `project/assets/painted/academy/cottage-{east,west}-wing.webp` (+ `.webp.import`)
  - 24 `art/home/*.webp` furniture cutouts → packed to `project/assets/painted/home/*.webp` (+ `.webp.import`)
  - 6 `art/home/{wall,floor}-*.webp` seamless papers → packed to `project/assets/painted/home/{wall,floor}-*.webp` + `swatch-{wall,floor}-*.webp` (+ `.webp.import`)
  - 24 new `FurnitureData` `.tres` files under `project/data/home/furniture/`
  - 6 new `PaperData` `.tres` files under `project/data/home/papers/`
- **Modify:**
  - `tools/make_painted_art.py`
  - `project/data/feet.tres` *(via `tools/measure_feet.gd` — never hand-edit!)*
  - `project/data/home/room_kinds/{kitchen,living_area,dressing_room}.tres` *(update `default_wall` / `default_floor` to matching C2b paper IDs)*
  - `project/scripts/views/feet.gd`
  - `project/scripts/views/tufts.gd`
  - `project/scripts/views/region_loader.gd`
  - `project/scripts/views/spot_view.gd`
  - `project/scripts/academy_world.gd` *(only if cottage view needs wing refresh after returning / rebuilding — verify and add a single targeted call if needed)*
  - `project/tests/tests.gd` *(append C2b asset/catalog/wing-view tests using existing helpers)*

**Do NOT read or search:** `docs/story-dossier.md`, `docs/game-lore-sheet.md`, `docs/GAME_SPINE.md`, `ROADMAP.md`, `docs/SLICE_MATRIX.md`, `docs/archive/**`, `grove/`, or `expedition/`.  
**Do NOT modify:** `ROADMAP.md`, `project/scripts/autoload/save_manager.gd`, `project/scripts/autoload/older_saves.gd`, `project/scripts/home/cottage.gd`, `project/scripts/home/room.gd`, `project/scripts/ui/decor_tray.gd`, or `project/scripts/views/decorate_mode.gd`.

---

## 2. Pinned Interfaces & Verified Repo Facts

### Art Scale & Packing (`Art.PAINTED` in `project/scripts/views/art.gd`, `docs/painted-art.md`)
- `"academy/"`: `1.0` world unit/px (`1` tile = `64` px).
  - Existing `cottage.webp`: `2` frames (`592` px per frame wide; `feet.tres` foot = `Vector3(38, 556, 0)` → `518` px wall width ≈ `8` tiles = `512` px + slight base chamfer).
  - A `3`-tile wing (`Cottage.WEST_WING` / `Cottage.EAST_WING`, `Rect2i(..., 3, 4)`) spans **`192` world units** (`3 * 64`) of ground footprint width!
  - Therefore pack `cottage-east-wing.webp` and `cottage-west-wing.webp` (`1` frame, single built exterior wing) so its solid grounded wall base measures **`~192–204` px** wide (with outer eave/margin protruding only on the outer side, **straight flush seam on the inner wall edge**), and its roof eave/ridge height matches the scale of `cottage.webp`! Run `soft_ink()` on both wings just like all other Academy buildings.
- `"home/"`: `0.75` world unit/px (`SQUARE := 96.0` world units per tile → **`128` px per tile**).
  - `1x1` standing item = fits within `~128` px width.
  - `2x1` standing/hanging item = fits within `~256` px width.
  - `3x1` standing item (`plush_sofa`) = fits within `~384` px width.
  - `3x2` flat rug (`kitchen_rug`, `large_floral_rug`, `oval_dressing_rug`) = `~384 x 256` px.
  - Wallpapers & floors (`wall-*`, `floor-*`) + `swatch-{wall,floor}-*`: pack at exact size & swatch dimensions already used by `tools/make_painted_art.py` for C1b papers.
- **Zero `preload()` rule (`docs/painted-art.md`):** Never `preload()` Home furniture, Home papers, or exterior wing sprites. Load via `RegionLoader` / `ResourceLoader.exists()` + `load()`.

### `Catalog` Existing Numbers (Verified on `main`)
- **Existing Furniture `number`s:** `1..25` plus starter pieces `30` (`starter_bed`) and `31` (`wardrobe_chest`).  
  → **All 24 new C2b pieces use `32..55`** (zero overlap, no renumbering of C1b!).
- **Existing Paper `number`s:** `1..10`.  
  → **All 6 new C2b papers use `11..16`**.
- **Kind-words rule:** Never use `kill`, `damage`, `health`, or `death` anywhere in `.tres` descriptions (`about`), comments, or test names.

### `Feet` & `ShadowsView` & `Tufts` (Verified)
- `Feet.standing()` & `Feet.grounded()` (`project/scripts/views/feet.gd`) populate `project/data/feet.tres` when running `measure_feet.gd`.
- `ShadowsView.add(sprite, at)` automatically uses `Feet.edge(sprite.texture, sprite.hframes, sprite.frame)` to paint soft ground contact shadows along building wall bases!
- `ShadowsView.drop(sprite)` disconnects `frame_changed` cleanly and removes the building shadow when picked up.
- `SpotView.area()` & `SpotView.carry()` & `SpotView.hop()`: moving/tapping/bouncing the cottage must include active wing sprites cleanly.

---

## 3. Concrete Feature Definition

### A. Exterior Wing Packing & Window Glow Measurements (`make_painted_art.py`)
1. Inspect `tools/make_painted_art.py` to match exact function signatures (`soft_ink`, `FURNITURE`, `ROOM_FILLS`, building resize table).
2. Add `"cottage-west-wing"` and `"cottage-east-wing"` to Academy building packing (`art/academy/` → `project/assets/painted/academy/`, `soft_ink()`, single frame, base wall width `~192` px, inner vertical edge cleanly trimmed/flush, matching vertical scale with `cottage.webp` frame `1`).
3. Measure the window pane bounding `Rect2` (in packed pixel coordinates of each packed `cottage-{west,east}-wing.webp`) so `WarmLight.hang(wing_sprite, [window_rect], ...)` places warm golden window light accurately on each wing's window at runtime!
4. Pack all **24 furniture pieces** (`art/home/*.webp` → `project/assets/painted/home/*.webp`) and **6 wallpapers/floors** (`art/home/{wall,floor}-*.webp` → `project/assets/painted/home/{wall,floor}-*.webp` + `swatch-{wall,floor}-*.webp`), stripping any residual edge alpha haze cleanly.

### B. Exterior Wings in `Feet`, `Tufts`, `RegionLoader`, & `SpotView`

1. **Constant paths & helper (`project/scripts/views/spot_view.gd` / `feet.gd`):**
   - Define `const COTTAGE_WINGS: Dictionary[String, String] = { "west": "res://assets/painted/academy/cottage-west-wing.webp", "east": "res://assets/painted/academy/cottage-east-wing.webp" }`.
2. **`project/scripts/views/feet.gd`:**
   - In `grounded()` and `standing()`, include each wing path from `SpotView.COTTAGE_WINGS.values()` **when `ResourceLoader.exists(path)`** (`1` frame).
   - Run `godot --headless --path project --script res://tools/measure_feet.gd` so `feet.tres` records both wing `feet` and `edges` entries!
3. **`project/scripts/views/tufts.gd`:**
   - Currently `Tufts.along(building, frame)` reads `Feet.edge(building.sprite_texture, ...)`.
   - Extend `Tufts.grow_along(sprite: Sprite2D, building: BuildingData, frames := -1, for_texture: Texture2D = null)` (backwards-compatible default args!) and `Tufts.along(...)` so passing a wing sprite's texture & `frames = 1` grows grass tufts along the wing's measured bottom edge cleanly!
4. **`project/scripts/views/region_loader.gd`:**
   - In `pictures(region: RegionData)`, when `building.id == &"cottage"` belongs to `region`, also append each wing path in `SpotView.COTTAGE_WINGS.values()` (when `ResourceLoader.exists(path)`) so wings stream in with the cottage's region and unload cleanly when Floppy walks far away (zero global `preload()`!).
5. **`project/scripts/views/spot_view.gd`:**
   - Store wing window light rects cleanly (measured in Step A.3):
     ```gdscript
     const WING_LIGHTS: Dictionary[String, Array] = {
     	"west": [Rect2(...)], # exact packed pixel rect on cottage-west-wing.webp
     	"east": [Rect2(...)], # exact packed pixel rect on cottage-east-wing.webp
     }
     ```
   - Add `_wings: Dictionary[String, Sprite2D] = {}` and `_wing_lights: Array[WarmLight] = []`.
   - In `_ready()` when `spot.data.id == &"cottage"`:
     - Build `"west"` and `"east"` wing `Sprite2D`s (only if `ResourceLoader.exists(path)`):
       - `Art.dress(wing, tex, 1)`
       - `Feet.stand(wing)`
       - Horizontal flush alignment using `Feet.of(...)` (zero hardcoded magic widths!):
         ```gdscript
         var main_feet := Feet.of(_picture.texture)
         var main_w := _picture.texture.get_width() / float(_picture.hframes)
         var wing_feet := Feet.of(tex)
         var wing_w := float(tex.get_width())
         if side == "west":
         	var main_left := (main_feet.x - main_w / 2.0) * Art.unit(_picture.texture)
         	var wing_right := (wing_feet.y - wing_w / 2.0) * Art.unit(tex)
         	wing.position.x = main_left - wing_right + 2.0
         else:
         	var main_right := (main_feet.y - main_w / 2.0) * Art.unit(_picture.texture)
         	var wing_left := (wing_feet.x - wing_w / 2.0) * Art.unit(tex)
         	wing.position.x = main_right - wing_left - 2.0
         ```
         *(Visually verify seam & height overlap on `cottage` frame 1; adjust subtle vertical `wing.position.y` offset only if baseline plaster sits slightly higher/lower than main cottage plinth.)*
       - Attach `Tufts.grow_along(wing, spot.data, 1, tex)` if `Feet.edge(tex)` is non-empty.
       - Attach `WarmLight.hang(wing, WING_LIGHTS[side], spot.data.light_strength)` (setting `.lit` synced with `spot.stage == Academy.Stage.BUILT`).
       - Add as child **behind** `_picture` (`wing.show_behind_parent = true` or `add_child(wing); move_child(wing, 0)`) so the main cottage eave overlaps the seam neatly!
       - Call `sync_wings()` to set `wing.visible = (side in GameState.cottage.wings) and spot.stage == Academy.Stage.BUILT`.
   - Update `_process(delta)`:
     - Sync `_wing_lights` `.lit` with `spot.stage == Academy.Stage.BUILT` just like `_light`.
     - Call `sync_wings()` if built wing membership changes while viewing Academy.
   - Update `cast(shadows)` & `drop_shadow(shadows)`:
     - Loop over `_wings.values()`: when `wing.visible` and not `spot.data.is_flat`, `shadows.add(wing, position + wing.position)` / `shadows.drop(wing)`.
   - Update `area()`:
     - Merge each visible wing's world rect into `all` before applying `LEAST_AREA`.
   - Update `hop()`:
     - Tween each visible wing in `_wings.values()` with the same squash-and-stretch factor as `_picture`.
   - *(Note on `carry()`: because wing `Sprite2D`s are children of `SpotView` (`self`), moving `self.position` in `_stood` carries all visible wings automatically! Verify in `academy_world.gd` whether `_on_dropped` re-calls `view.cast(shown.shadows)` — if it recreates `SpotView`, wings cast shadows immediately; if not, call `sync_wings()` + shadow update cleanly.)*

---

### C. 24 New `FurnitureData` Resources (`project/data/home/furniture/`)

Schema (`project/scripts/resources/furniture_data.gd`):
- `Place.STANDS = 0`, `Place.LIES = 1`, `Place.HANGS = 2`
- `picture = "res://assets/painted/home/<kebab-name>.webp"`

Create all **24 `.tres` files** with these exact pinned values (kind, cosy 8-year-old storybook `about` copy — **no banned words**):

#### Kitchen Set (`number` `32..39`)
| File | `id` | `display_name` | `picture` | `size` | `place` | `cost` | `number` | `about` |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `kitchen_counter.tres` | `&"kitchen_counter"` | `"Kitchen Counter"` | `kitchen-counter.webp` | `Vector2i(2, 1)` | `0` | `15` | `32` | `"A wide cream counter with a little flour jar ready for baking."` |
| `pantry_cupboard.tres` | `&"pantry_cupboard"` | `"Pantry Cupboard"` | `pantry-cupboard.webp` | `Vector2i(2, 1)` | `0` | `20` | `33` | `"Tidy shelves of jam jars, flour tins, and wooden bowls."` |
| `bread_oven.tres` | `&"bread_oven"` | `"Bread Oven"` | `bread-oven.webp` | `Vector2i(2, 1)` | `0` | `20` | `34` | `"A rounded stone oven made for warm morning loaves."` |
| `checkered_cafe_table.tres` | `&"checkered_cafe_table"` | `"Kitchen Table"` | `checkered-cafe-table.webp` | `Vector2i(2, 1)` | `0` | `15` | `35` | `"A sturdy oak table dressed in a woven runner."` |
| `wooden_stool.tres` | `&"wooden_stool"` | `"Wooden Stool"` | `wooden-stool.webp` | `Vector2i(1, 1)` | `0` | `5` | `36` | `"Just the right height for helping stir a pot of soup."` |
| `kitchen_rug.tres` | `&"kitchen_rug"` | `"Kitchen Braided Rug"` | `kitchen-rug.webp` | `Vector2i(3, 2)` | `1` | `10` | `37` | `"A soft oval rug spun in sage, cream, and clay."` |
| `soup_pot_shelf.tres` | `&"soup_pot_shelf"` | `"Soup Pot Shelf"` | `soup-pot-shelf.webp` | `Vector2i(2, 1)` | `2` | `10` | `38` | `"Enamel pots above, with a copper ladle hanging ready."` |
| `herb_drying_rack.tres` | `&"herb_drying_rack"` | `"Herb Drying Rack"` | `herb-drying-rack.webp` | `Vector2i(2, 1)` | `2` | `10` | `39` | `"Sweet sage, lavender, and chamomile drying in the breeze."` |

#### Living Area Set (`number` `40..47`)
| File | `id` | `display_name` | `picture` | `size` | `place` | `cost` | `number` | `about` |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `plush_sofa.tres` | `&"plush_sofa"` | `"Plush Sofa"` | `plush-sofa.webp` | `Vector2i(3, 1)` | `0` | `25` | `40` | `"Soft oatmeal cushions with plenty of room for friends."` |
| `stone_fireplace.tres` | `&"stone_fireplace"` | `"Stone Fireplace"` | `stone-fireplace.webp` | `Vector2i(2, 1)` | `0` | `25` | `41` | `"Warm rounded stones and a wide oak mantel for keepsakes."` |
| `hearth_log_basket.tres` | `&"hearth_log_basket"` | `"Hearth Log Basket"` | `hearth-log-basket.webp` | `Vector2i(1, 1)` | `0` | `5` | `42` | `"A woven basket stacked neat with smooth birch logs."` |
| `coffee_table.tres` | `&"coffee_table"` | `"Coffee Table"` | `coffee-table.webp` | `Vector2i(2, 1)` | `0` | `10` | `43` | `"A low honey-oak oval table for tea cups and storybooks."` |
| `floor_lamp_shade.tres` | `&"floor_lamp_shade"` | `"Standing Lamp"` | `floor-lamp-shade.webp` | `Vector2i(1, 1)` | `0` | `10` | `44` | `"A tall turned-wood lamp with a pleated linen shade."` |
| `quilt_rack.tres` | `&"quilt_rack"` | `"Quilt Rack"` | `quilt-rack.webp` | `Vector2i(2, 1)` | `0` | `10` | `45` | `"Holds a patchwork quilt stitched in soft sunlit squares."` |
| `window_bench.tres` | `&"window_bench"` | `"Window Bench"` | `window-bench.webp` | `Vector2i(2, 1)` | `0` | `15` | `46` | `"A cosy cushioned seat with woven baskets tucked below."` |
| `large_floral_rug.tres` | `&"large_floral_rug"` | `"Floral Living Rug"` | `large-floral-rug.webp` | `Vector2i(3, 2)` | `1` | `15` | `47` | `"A wide cream woven rug bordered in gentle sage leaves."` |

#### Dressing Room Set (`number` `48..55`)
| File | `id` | `display_name` | `picture` | `size` | `place` | `cost` | `number` | `about` |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `tall_wardrobe.tres` | `&"tall_wardrobe"` | `"Tall Wardrobe"` | `tall-wardrobe.webp` | `Vector2i(2, 1)` | `0` | `20` | `48` | `"Double cream doors carved with tiny morning flowers."` |
| `dress_form.tres` | `&"dress_form"` | `"Tailor's Form"` | `dress-form.webp` | `Vector2i(1, 1)` | `0` | `15` | `49` | `"Stitched linen waiting for a favourite ribbon or cloak."` |
| `hat_rack.tres` | `&"hat_rack"` | `"Hat & Coat Rack"` | `hat-rack.webp` | `Vector2i(1, 1)` | `0` | `10` | `50` | `"Keeps a woven sunhat perched high and ready for a walk."` |
| `vanity_table.tres` | `&"vanity_table"` | `"Vanity Table"` | `vanity-table.webp` | `Vector2i(2, 1)` | `0` | `20` | `51` | `"An oval mirror and smooth ivory drawers for little treasures."` |
| `vanity_stool.tres` | `&"vanity_stool"` | `"Vanity Stool"` | `vanity-stool.webp` | `Vector2i(1, 1)` | `0` | `5` | `52` | `"A plump blush-quilted seat with turned wooden legs."` |
| `shoe_cubby.tres` | `&"shoe_cubby"` | `"Shoe Cubby"` | `shoe-cubby.webp` | `Vector2i(2, 1)` | `0` | `10` | `53` | `"Six tidy cubbies, with soft cloth slippers in the corner."` |
| `oval_dressing_rug.tres` | `&"oval_dressing_rug"` | `"Scalloped Oval Rug"` | `oval-dressing-rug.webp` | `Vector2i(3, 2)` | `1` | `10` | `54` | `"Soft scalloped crochet rings warm under bare feet."` |
| `ribbon_shelf.tres` | `&"ribbon_shelf"` | `"Ribbon & Spool Shelf"` | `ribbon-shelf.webp` | `Vector2i(2, 1)` | `2` | `10` | `55` | `"Jars of pearl buttons beside neat rolls of pastel ribbon."` |

---

### D. 6 New `PaperData` Resources (`project/data/home/papers/`) & Room-Kind Default Update

Create all **6 `.tres` files** (`picture` & `swatch` under `res://assets/painted/home/`):

| File | `id` | `display_name` | `picture` | `swatch` | `is_floor` | `cost` | `number` |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| `kitchen_sage.tres` | `&"kitchen_sage"` | `"Sage Beadboard"` | `wall-kitchen-sage.webp` | `swatch-wall-kitchen-sage.webp` | `false` | `10` | `11` |
| `living_buttercream.tres` | `&"living_buttercream"` | `"Buttercream Sprig"` | `wall-living-buttercream.webp` | `swatch-wall-living-buttercream.webp` | `false` | `10` | `12` |
| `dressing_peach.tres` | `&"dressing_peach"` | `"Peach Linen"` | `wall-dressing-peach.webp` | `swatch-wall-dressing-peach.webp` | `false` | `10` | `13` |
| `terracotta_tile.tres` | `&"terracotta_tile"` | `"Terracotta Tiles"` | `floor-terracotta-tile.webp` | `swatch-floor-terracotta-tile.webp` | `true` | `15` | `14` |
| `slate_stone.tres` | `&"slate_stone"` | `"Dove Flagstone"` | `floor-slate-stone.webp` | `swatch-floor-slate-stone.webp` | `true` | `15` | `15` |
| `blush_weave.tres` | `&"blush_weave"` | `"Blush Sisal"` | `floor-blush-weave.webp` | `swatch-floor-blush-weave.webp` | `true` | `15` | `16` |

Update `default_wall` / `default_floor` in C2a's `project/data/home/room_kinds/`:
- `kitchen.tres`: `default_wall = &"kitchen_sage"`, `default_floor = &"terracotta_tile"`
- `living_area.tres`: `default_wall = &"living_buttercream"`, `default_floor = &"slate_stone"`
- `dressing_room.tres`: `default_wall = &"dressing_peach"`, `default_floor = &"blush_weave"`

---

## 4. Strict Scope & Non-Goals
- **No** `SAVE_VERSION` bump (keep at `14`).
- **No** F4 Portal cards, Desert biome wiring, or F5 Sydney puppets (those assets sit in `art/ui/`, `art/biomes/desert/`, `art/sydney/` until their own slices run).
- **No** colour tinting system (`C3`), lamps glowing indoors (`C3`), or friend visitors (`C5`).
- **No** `preload()` of furniture, papers, or wings anywhere in GDScript.

---

## 5. Ordered Execution Steps
1. Verify all 32 C2b source paintings exist as `.webp` files in `art/academy/` and `art/home/` with clean transparent backgrounds on cutouts (and opaque full-bleed on walls/floors).
2. Inspect `tools/make_painted_art.py`; add entries for `cottage-east-wing`, `cottage-west-wing` (with `soft_ink()`), the 24 furniture pieces (`0.75` scale = `128 px/tile`), and the 6 walls/floors + swatches.
3. Run `python3 tools/make_painted_art.py` and `godot --headless --path project --import`.
4. Measure exact window rects inside packed `project/assets/painted/academy/cottage-{west,east}-wing.webp` and verify wall-base pixel widths (~`192` px) match `3` Academy tiles cleanly.
5. Update `project/scripts/views/feet.gd` (`grounded()` & `standing()` include existing `SpotView.COTTAGE_WINGS` paths), run `godot --headless --path project --script res://tools/measure_feet.gd`, and inspect the generated `cottage-west-wing.webp` / `cottage-east-wing.webp` entries in `project/data/feet.tres`.
6. Update `project/scripts/views/tufts.gd` and `project/scripts/views/region_loader.gd` to support wing textures cleanly without `preload()`.
7. Update `project/scripts/views/spot_view.gd` (and `academy_world.gd` only if rebuilding/returning needs a shadow/wing sync hook) to attach flush-aligned `_wings` sprites behind `_picture`, add `WarmLight` + `Tufts`, include visible wings in `cast()`/`drop_shadow()`/`area()`/`hop()`, and bind visibility to `GameState.cottage.wings`.
8. Create all **24 `FurnitureData` `.tres`** (`number = 32..55`) and **6 `PaperData` `.tres`** (`number = 11..16`), and update `kitchen.tres`, `living_area.tres`, `dressing_room.tres` `default_wall` / `default_floor`.
9. Append C2b automated tests to `project/tests/tests.gd`:
   - All `Catalog.all_furniture()` and `Catalog.papers()` entries load with unique IDs, unique `number`s, existing `picture` (and `swatch`) files, `cost >= 0`, valid `size` (`>= Vector2i.ONE`), and zero banned words in `display_name`/`about`.
   - `Catalog.room_kind(...)` defaults resolve to real `PaperData` IDs matching `is_floor`.
   - `Feet.of(...)` and `Feet.edge(...)` resolve real measured bounds for `cottage-west-wing.webp` and `cottage-east-wing.webp`.
   - `RegionLoader.pictures(cottage_region)` includes both wing `.webp` paths when packed.
   - `SpotView` with 0, 1, or 2 wings builds/cleans shadows cleanly and `area()` expands when a wing becomes visible.
   - `SaveManager.SAVE_VERSION` remains `14`.
10. Run final verification:
    - `godot --headless --path project --script res://tools/check_project.gd`
    - `godot --headless --path project res://tests/tests.tscn`

---

## 6. Testable Acceptance Criteria
- [ ] Building the West or East Cottage wing shows the matching painted wing flush against `Floppy's Cottage` outside at the Academy with soft ground shadow, tufts, and lit evening window glow.
- [ ] Lifting and moving the Cottage carries attached wings together without duplicate or leftover shadows.
- [ ] All 24 Kitchen, Living Area, and Dressing Room furniture items and 6 wallpapers/floors appear cleanly in `DecorTray` in `32..55` / `11..16` order, purchase with Bricks, and place/save/reload accurately in v14 saves.
- [ ] Zero `preload()` calls for Home items or Cottage wings; `check_project.gd` and `tests.tscn` pass cleanly with zero banned words.
