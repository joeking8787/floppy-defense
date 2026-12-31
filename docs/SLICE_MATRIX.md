# Floppy Tales: Remaining Slices Dependency & Decision Matrix

**Baseline:** `main` at `SAVE_VERSION := 16` (C1a, C1b, C2a, C2b, F1 to F4, F5a, G1–G3, I1, R1a–d complete). Last updated 2026-12-31, with I1 (PR 73) and the Interiors and Reward Loop plan.  
**Purpose:** Single lookup table for planning, sequencing, and preventing save/file collisions across remaining slices.  
**Rule for coding agents:** Do **not** read this file during a coding session unless the prompt or `docs/CURRENT_SLICE.md` explicitly names it.

---

## 1. Slice Matrix

| Slice | Goal (1 line) | Hard Dependencies | Parallelizable With | Art Prerequisites | Open Owner Decisions | Owned Files (Primary) | Save Keys Owned / Version Policy |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **G4** | Academy paths, ground repainting, free outdoor decor placement, Market job | G3 *(done)*; soft wait on F3 *(done)*, **F4** for material flow | C2b, F5 | Ground/path tile brushes & outdoor decor icons (as needed) | Save shape for painted ground tiles; undo depth; Market sell/buy job rules | `scripts/academy/{academy.gd,academy_ground.gd}`, `scripts/academy_world.gd`, `scripts/ui/` (outdoor tray), `data/buildings/market.tres`, `save_manager.gd`, `older_saves.gd` | **+1 bump** (`academy.ground_edits`, `academy.decor`). |
| **G5** | Build extra Academy buildings & take down with full refund | **G4**, F3 *(done)*, **F4** (materials) | C2b, F5 | None beyond existing building sprites (unless new dorm variants) | Per-building build caps, cost/refund formulas, resident reassignment when removing a dorm | `scripts/academy/academy.gd`, `scripts/academy_world.gd`, `data/buildings/`, `save_manager.gd`, `older_saves.gd` | **+1 bump** (`academy.built_extra` / dynamic spots list). |
| **F7** | Clover Path as Chapter 1 finale (one-time win `Defended!`, unlocks via Quest Book) | F3 *(done)*, **F4**, R1 *(done)* | C2b, G4, G5 | None | (1) Can player retry for 3 stars before accepting finale? (2) Where does `ember` appear (default: not in Chapter 1)? | `academy_world.gd`, `grove_world.gd`, `game_state.gd`, `data/quests/`, `data/maps/clover_path.tres` | Uses existing `map_stars` + `asked` (no bump unless retry-acceptance flag added). |
| **F5** | Sydney (+ Mariposa) in every battle. *F5a done (PR 71). Reworked 2026-12-31: **F5b** Sydney mends and spells are aimed (Forays, rescues), then **F5c** three heroes on Clover Path, in `docs/CURRENT_SLICE.md`. PR 74 (old F5b) not merged.* | F2 *(done)* | Anytime after F2 once art lands | Sydney front/back puppet parts + portrait (side walking art exists outside repo; must be added) | Confirm max squad size (default: all 3, toggle to leave Sydney home) & Mariposa ray tuning | `data/heroes/sydney.tres`, `scripts/expedition/expedition.gd`, `academy_world.gd` (squad picker), `game_state.gd`, `save_manager.gd`, `older_saves.gd` | **+1 bump** (`squad` / selected hero IDs). |
| **F8** | Mini Dragons: elite ranged fire on Clover Path and Forays II and III; ideas for more kinds | **F5c** | Anything not touching `battle.gd` or `expedition.gd` | Mini Dragon dinosaur sheet, fire puff, elite ring | Look and story line (defaults in the plan); which later kinds | `data/enemies/`, `enemy_data.gd`, `battle.gd`, `expedition.gd`, `clover_path.tres`, `foray_balance.tres` | None. [The plan](plans/2026-12-31-mini-dragons.md) |
| **I2, U1, W2, I3–I8, L3** | Walkable insides for every mended building, and the reward loop: keepers' wishes (one wish engine), finds, the Pantry, golden harvests, wish chains with keepsakes, Selmeena's chain. Order and briefs in `docs/plans/2026-12-31-interiors-and-reward-loop.md` | I1 *(done)*; U1 needs I2; W2 needs U1; I3 needs U1; I4 needs I3 and W2; I5 to I8 need I3 | G4, G5, F7 between slices | Per slice in the plan (199 in all, 10 done) | None: the owner took every default on 2026-12-31 | `scripts/interior_world.gd`, `data/interiors/`, `data/wishes/` (U1), `scripts/academy/academy.gd` (U1), `scripts/ui/give_panel.gd` (U1) | **U1 only: +1 bump** (`tier` per place, wishes keyed by wish id). Every other slice: no bump (`asked`, cottage `tray`) |
| **R2 + F6** | Forest region, brambles, foraging, Carpenter's Lodge, Owl Post quick travel, Hedgehog rescue w/ Ward Pylons | F2 *(done)*, **G4/G5** recommended, C2a *(done)* for house tie-in | C3, C4 (parallel once R2 starts) | Forest region painted scenery/buildings, brambles, Carpenter's Lodge, Hedgehog sprites/keep-sakes, `west_bridge` unlock visuals | Forest tile layout, Hedgehog rescue map & wave balance, whether `barn`/`manor`/`owl_post` become movable | `data/academy/regions/`, `data/expeditions/hedgehog_*.tres`, `data/items/`, `data/quests/`, `scripts/academy/`, `scripts/expedition/` | **+1 bump** (region unlock flags, brambles cleared, owl post / Carpenter state). |
| **C3** | Family crafts (Badgers & Hedgehogs), 8-tint color system, keepsakes, battle trophies, interactive lamps | C2a *(done)*, **R2** (for Hedgehog craft) | C4, R3 | Neutral-light tintable furniture sets (12 Badger, 12 Hedgehog), keepsakes, Clover Path trophy window | Tint palette (8 colors), set-bonus friend comment rules, interactive prop reactions | `scripts/home/`, `scripts/resources/furniture_data.gd`, `data/home/`, `scripts/ui/decor_tray.gd`, `save_manager.gd`, `older_saves.gd` | **+1 bump** (`furniture.color`, `trophies` / `keepsakes`). |
| **C4** | Floppy outfits from rescued families (visible in all modes incl. spell & dizzy frames) | C2a *(done)*, **R2** (for Hedgehog tailor) | C3, R3 | Per outfit: up to 10 puppet pieces + **9 Word of TRUTH spell frames + 1 dizzy frame** (start with 2–3 outfits) | Which 2–3 outfits ship first; whether wardrobe works from day 1 at starter chest | `data/home/outfits/`, `scripts/views/{floppy_view.gd,hero_puppet.gd,spell_view.gd}`, `scripts/home_world.gd`, `game_state.gd`, `save_manager.gd`, `older_saves.gd` | **+1 bump** (`outfit`, `outfits_owned`). |
| **R3** | River & Beach region, Otters, fishing, beachcombing, Tide-Pool House, south bridge, **North Room** cottage stage, Ch. 3 Siege | **R2**, C2a *(done)* | C5 | River/Beach terrain & buildings, Otters, fishing props, `Shell Tiles`, `north_room` exterior wing + Bathroom/Study sets | Fishing minigame rules, south bridge repair costs, Siege roster & rewards | `data/academy/regions/`, `data/items/shell_tile.tres`, `data/expeditions/`, `data/home/`, `scripts/academy/`, `scripts/home/` | **+1 bump** (region, fishing/bridge state, `north_room`). |
| **R4** | Farmland region, farming family, big fields, Lumari Meadow/Hut helpers, Mill, Alchemy Shop, **Loft** cottage stage, Black Dragon climax | **R3** | C5 | Farmland terrain & buildings, farming family art, `loft` exterior roof (must not occlude North Room!), Plant Room & farming sets, Black Dragon | Farming family species; final region names; Black Dragon fate/ending mechanics | `data/academy/regions/`, `data/expeditions/`, `data/home/`, `data/maps/`, `scripts/grove/`, `scripts/academy/`, `scripts/home/` | **+1 bump** (region, Lumari helpers, `loft`, finale state). |
| **C5** | Friends visit Floppy's Cottage & react to rooms/sets | C2a *(done)* (better after **C3**) | R3, R4 | None (reuses existing family/friend sprites) | Dialogue lines, visitor scheduling rules, how many friends visit at once | `scripts/home/`, `scripts/home_world.gd`, `data/home/` | **No bump** (unless last-seen reactions persisted). |

### Done since this file began

| Slice | What it left for later slices |
| :--- | :--- |
| **F3** (PR 65) | Foray tiers I to III and seeded clearings. Tier III crates hold Thorn Timber. Tier II doesn't yet: that is F4. |
| **C2a** (PR 66) | `Cottage.rooms`, `wings` and room kinds; `Academy.set_cottage_wings()`, `can_fit_cottage_wing()` and `spend()`; `Spot.extra_reach`. Save version 14. First wing: 25 Bricks and 2 Stomp Stones, once the Badgers are home. Second: 35 Bricks and 2 Thorn Timbers. Outside, wings take up ground but have no picture until **C2b**. Where the cottage first stands neither wing fits: a dorm is in the west, and blocked land in the east. |
| **C2b** (PR 67) | Painted east and west wings and the Kitchen, Living and Dressing sets. No save change. |
| **F4** (PR 68) | Three cards at the Portal Circle, Home Safe! and Thorn Timber in Tier II crates. No save change. |
| **F5a** (PR 71) | Sydney and Mariposa in Forays and rescues. Save version 16. |
| **I1** (PR 73) | `interior_world.gd`, `InteriorFloorView`, walls view, `AcademyGround` one instance per map, `data/interiors/cafe_map.tres` and pieces. Friends with open orders sit at the Café's tables. No save change. |

---

## 2. Save-Version Rule (Never Pre-Assign Numbers)
Multiple slices can be built in flexible order (for example, **C2b** before **G4**, or **F5** anytime). **Do not hardcode future version numbers here.**  
When a slice begins:
1. Check `SaveManager.SAVE_VERSION` on current `main`.
2. Bump by **+1** only if the slice persists new data.
3. Add the corresponding `if saved["save_version"] < NEW_VERSION:` block to `OlderSaves.migrate()`.
4. Add an old-save migration test in `project/tests/tests.gd`.

---

## 3. Shared Hotspots (Merge Care)
- `project/scripts/autoload/game_state.gd`: touched by **F5**, **F7**, **C4**. Avoid running two PRs simultaneously that both edit `game_state.gd` without rebasing carefully.
- `project/scripts/academy_world.gd`: touched by **F4**, **G4**, **G5**, **F7**, **F5**.
- `project/scripts/autoload/save_manager.gd` & `older_saves.gd`: any two save-bumping slices must merge sequentially (rebase the second onto the first and re-bump its version).
- `project/data/forays/foray_balance.tres`: made by F3 *(done)*, patched once by **F4** (adds `thorn_timber` to Tier II crates when Badger Hollow replays close).
