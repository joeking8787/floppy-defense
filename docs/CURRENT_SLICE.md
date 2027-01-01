# Current slice: walk into Academy Hall, ground floor (I3)

Status: agreed by the owner on 2027-01-01. Built before U1 and W2, so wishes, tiers and finds stay out.
Roadmap step: I3. Size: one coding session.

## Goal
She taps Academy Hall and walks inside its ground floor: the Entrance Hall (with Headmistress Olivia, the Quest Lectern, four Clan Banners, and roped-off stairs up), the Great Hall dining room with its hearth and floating candles, and the Training Hall where Commander India teaches kinetic balance. Talking to Olivia opens the Quest Book panel here inside the Hall.

## Fits the game
- **Pillar and loop:** Academy Hall is the heart of rebuilding (`"I can always see the next step"`). Outside's HUD Quest Book button remains a shortcut, while walking inside puts Olivia and the Quest Lectern in the town's main building.
- **Locked decisions:** 29 (jobs and keepers move inside buildings once mended/walkable), 30 (Wolf Clan banner stays off the wall until Selmeena's `I4` wish chain finishes), and 14/25 (no wands; gentle tone: beat/blight/power/crumble).
- **Depends on:** `I1` (InteriorWorld), `ART_INT_02` (29 PNGs in `art/`). Note: designed for after `I2`/`U1`/`W2`; if merged before `U1`/`W2`, keep wishes, tiers, and finds out of scope cleanly.

## Files
Paths are under `project/`.
1. `data/interiors/hall_map.tres` and pieces in `data/interiors/pieces/*.tres` (new; mirror `cafe_map.tres`); `data/buildings/hall.tres` (edit: `interior`).
2. `scripts/interior_world.gd` (edit: `_open_job` 273 to handle `BuildingData.Job.HALL`, `_open_hall`, clean `"Show me"` exit/hint); `scripts/academy_world.gd` / `scripts/map_world.gd` (share `_advice`, `_short_name`, `_quest_lines`).
3. `scripts/ui/orders_panel.gd` (edit: add `&"prof_kinetic"` to `FACES` 12).
4. `../tools/make_painted_art.py` (edit: `PEOPLE` for `prof-kinetic`, `INTERIOR_PIECES`, `INTERIOR_WALLS`, `INTERIOR_FLOORS`; pack `door-back-stone` at `128x170`, pack `stairs-down-stone` in `interiors/shared/`; run `tools/measure_feet.gd`).
5. `tests/tests.gd` (edit: `test_every_inside_is_complete` coverage for Hall, room connectivity, Olivia `Job.HALL`, save/reload).

## What to know
- **Rooms (one continuous `InteriorData` map, `|` wall tops, `=` doorways, 4-tile `W` back walls, `HEADROOM := 1.0`):**
  - *Entrance Hall* (`floor-hall-flagstone`, `wall-hall-stone`): doormat (`doormat` + `start`), `quest-lectern` (`2x1`) beside Headmistress Olivia (`who = &"olivia"`, `is_keeper = true`), 4 wall banners (`banner-lioness`, `banner-bear`, `banner-raven`, `banner-stag` with empty gap reserved for Wolf Clan in `I4`), `chandelier`, `stairs-up-stone` (`4x1`) roped off by `rope-barrier` (`3x1`).
  - *Great Hall* (`floor-hall-flagstone`, `wall-great-hall`): `high-table` (`5x1`), `long-table` (`6x1`), `great-hearth` (`4x1`, warm `WarmLight` rects), `window-arched`, `floating-candles`. Leave >= 2 tiles clear around tables.
  - *Training Hall* (`floor-training-boards`, `wall-training`): `practice-mat` (`place = LIES` so she walks onto it), `balance-beam` (`4x1`), `breathing-chimes` (`2x1`), Commander India (`who = &"prof_kinetic"`, `is_keeper = false`).
- **Textures:** zero `preload()` on interior sprites/maps (`Art.PAINTED["interiors/"] = 0.75`). Pack `prof-kinetic` from `-stand`, `-blink`, `-wave` (leave `-talk`, `-act-1`, `-act-2` in `art/`).
- **Lines (<= 120 chars):**
  - Hello (`inside:hall`): `"olivia: Welcome inside Garland Hall! The Great Hall and Training Hall are open. The stairs up are roped off for now."`
  - Commander India: `"prof_kinetic: I am Commander India. A steady breath and quiet feet are half of every defense."` / `"prof_kinetic: We do not need wands here. Balance, honest courage, and your Lumari will carry you through."`

## Out of scope
Hall First Floor (`I5`: Valkyrie Margot, infirmary/archive/staircase open), Hall Second Floor & Tower (`I6`), Wolf Clan banner (`I4` Selmeena wish chain), Professor pose expansion (`talk`/`act-1`/`act-2`), Hall keeper wishes/building list (`U1`/`G5` unless already on `main`), hidden finds (`W2` unless already on `main`).

## Saving
Shape unchanged (keep current `SaveManager.SAVE_VERSION` on `main`). Only uses `asked` (`inside:hall`). Test loads an existing save, walks into Academy Hall (including after moving the Hall), opens Olivia's Quest Book, and exits at Hall's front door.

## Done means
- [ ] Tapping Academy Hall walks Floppy into the Entrance Hall; the doormat returns to Hall's front door (even after moving Hall).
- [ ] She walks freely across the Entrance Hall, Great Hall, and Training Hall without passing through walls, tables, the hearth, beams, chimes, or the roped-off stairs.
- [ ] Talking to Headmistress Olivia inside opens Olivia's Quest Book panel with advice, `"Read again"`, and `"Show me"` without crashing; HUD Quest Book still works outside and inside.
- [ ] Commander India is in the Training Hall with her two lines and portrait; Entrance Hall displays the 4 Clan Banners (without Wolf Clan yet) and the `great-hearth` glows softly.
- [ ] Every tappable target is >= 64 x 64 on screen, and no Hall interior texture stays loaded in memory after leaving.
- [ ] An existing save opens cleanly, Hall state persists across reload, and Web/offline build checks + `check_project.gd` + all `tests.tscn` pass.
