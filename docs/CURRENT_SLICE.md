# Current slice: keepers' wishes and tier 2 upgrades (U1)

Status: agreed by the owner, and built on 2027-01-02. I3 merged before it.
Roadmap step: U1. Size: one coding session.

## Goal
Keepers inside Mushy's Café and the Bio-Arcana Greenhouse share cozy multi-step wishes. Giving items a little at a time—with no deadlines—visibly upgrades each building to Tier 2, adding a double-deck oven with Star Sap Tea and Moon-berry Tarts at the Café and a sunlit sky-glass wall with two extra tables and Moon-berries at the Greenhouse.

## Fits the game
- **Pillar and loop:** turns walkable interiors (`I1`, `I2`) into the Academy's core upgrade loop without any hurry or punishment.
- **Locked decisions:** 7 (timers only run while open), 9 (nothing given is ever lost), 29 (keepers and jobs live inside), and gentle wording (`beat`, `blight`, `power`, `crumble`).
- **Depends on:** `I2` merged on `main`; `ART_INT_07` Part A paintings (`cafe-oven-big.png`, `wall-glass-hall-sunroof.png`) and the 3 small icons (`item-moon-berry`, `item-star-sap-tea`, `item-moon-berry-tart`) in `art/`.

## Files
Paths are under `project/`.
1. `scripts/resources/wish_data.gd` (new) and `data/wishes/{cafe_big_oven,greenhouse_sunroof}.tres` (new); `scripts/resources/catalog.gd` (edit: `wishes()`).
2. `scripts/academy/academy.gd` (edit: `Spot.tier`, `wishes` dict, wish gifting helpers, save/load).
3. `scripts/autoload/save_manager.gd` (edit: `SAVE_VERSION` +1) and `scripts/autoload/older_saves.gd` (edit: migration).
4. `scripts/ui/give_panel.gd` (edit: reuse for `WishData`), `scripts/ui/make_panel.gd` (edit: switch unlocked recipes by `min_tier`).
5. `scripts/resources/{recipe_data,item_data,interior_data,interior_piece_data}.gd`, `scripts/interior_world.gd`, `data/interiors/{cafe_map,greenhouse_map}.tres`, `data/items/`, `data/recipes/` (edit/new).
6. `../tools/make_painted_art.py` (pack oven, sunroof wall, 3 item icons; run `measure_feet.gd`) and `tests/tests.gd` (edit: migration, wish engine, recipe/order gating, Tier 2 swaps).

## What to know
- **Reusable WishData:** `id`, `title`, `building`, `keeper`, `requires_tier`, `requires_rescued`, `grants_tier`, `needs`, `gifts`, `ask`, `thanks`, `complete_lines`.
- **Wishes:**
  - `cafe_big_oven`: Café Tier 1 -> 2 (`25 Bricks`, `3 Moss Muffins`, `2 Star Sap`). Unlocks `Star Sap Tea` and `Moon-berry Tart` at Café (`MakePanel` recipe switcher).
  - `greenhouse_sunroof`: Greenhouse Tier 1 -> 2 once Badgers are rescued (`30 Bricks`, `6 Glow Moss`, `2 Stomp Stones`). Swaps Glass Hall wall to sunroof, adds 2 growing tables, yields `+2 Moon-berries` per harvest (`+4` golden).
- **Order safety:** Tier 1 saves never receive orders asking for `moon_berry`, `star_sap_tea`, or `moon_berry_tart`. A tart takes both buildings at Tier 2.
- **Lines (<= 120 chars):** see exact speaker-prefixed lines in the U1 build prompt; Mushy's wish must never block normal muffin baking.

## Out of scope
Hall wishes (`I3`), Student Dorms & Selmeena's wish chain (`I4`), hidden daily finds & Pantry shelf (`W2`), Tier 3 upgrades (`L3`), standalone Hartwood lessons beyond his wish lines.

## Saving
`SaveManager.SAVE_VERSION` bumps by **+1** relative to current `main`. Adds `"tier"` (default `1`) inside `academy.places[id]` and `"wishes"` (`{ wish_id: { "given": {...}, "done": bool } }`) inside `academy`. `OlderSaves.migrate()` initializes both safely; test loads a `SAVE_VERSION - 1` save.

## Done means
- [ ] Pre-bump save migrates cleanly with every building at Tier 1 and nothing lost.
- [ ] Partial wish gifts deduct accurately, show rotating thank-you lines, save immediately, and survive reload.
- [ ] Completing Mushy's wish swaps in `cafe-oven-big` and unlocks Star Sap Tea and Moon-berry Tart in `MakePanel` while keeping Moss Muffins working.
- [ ] Completing Hartwood's wish (available only after rescuing Badgers) swaps in the sunlit sunroof wall, opens 2 extra tables, and grants Moon-berries on harvest.
- [ ] Tier 1 orders never ask for Tier 2-only items; all touch targets are >= 64 x 64; zero interior textures stay loaded outside.
- [ ] `check_project.gd` and all `tests.tscn` pass (including migration, wish gating, and Tier 2 room walkability); offline play works.
