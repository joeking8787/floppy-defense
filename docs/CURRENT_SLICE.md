# Current slice: walk into the Greenhouse, and golden harvests (I2)

Status: agreed by the owner on 2026-12-31. Its 20 paintings come first (requests I2-2 to I2-5 in [the plan](plans/2026-12-31-interiors-and-reward-loop.md)); don't start the code before they are in `art/`.
Roadmap step: I2. Size: one coding session, one pull request.

## Goal
She walks into the mended Greenhouse and finds a long Glass Hall, where she plants and picks Glow Moss at its growing tables, and a classroom behind it with Professor Hartwood. Now and then a harvest comes up golden and gives double.

## Fits the game
- **Pillar and loop:** the town is the heart; this is the "grow" step. It takes nothing new and gives Glow Moss for orders, muffins and (next, in U1) wishes. The Greenhouse's extra light in battles stays.
- **Locked decisions:** 29 (jobs and keepers move inside), 7 (growing only while the game is open), 9 (a harvest that isn't golden loses nothing). None change.

## Files
Paths are under `project/`. The Café (I1) is the pattern to follow.
1. `data/interiors/greenhouse_map.tres` and its pieces in `data/interiors/pieces/` (new; read `cafe_map.tres`); `data/buildings/greenhouse.tres` (edit: `interior`, `about`).
2. `scripts/resources/interior_data.gd`, `interior_person_data.gd`, `interior_piece_data.gd` (edit): tables to tend, who has to have moved in first, a door that opens.
3. `scripts/interior_world.gd` (edit: `_ready` 41, `_keeper` 165, `_tap` 175, `_arrive` 228, `_open_job` 273, `_hop` 325) and a new `scripts/views/growing_table_view.gd`.
4. `scripts/academy/academy.gd` (edit: `collect` 376), `scripts/resources/academy_data.gd`, `building_data.gd`, `data/academy/academy.tres`, `data/buildings/moss_bed_1.tres`, `moss_bed_2.tres` (edit), `scripts/map_world.gd` (`_on_collected` 253): golden harvests.
5. `scripts/ui/orders_panel.gd` (edit: `FACES` 12) and `../tools/make_painted_art.py` (edit: `PEOPLE`, `INTERIOR_PIECES` 113, `INTERIOR_WALLS` 118, `INTERIOR_FLOORS` 122; then `measure_feet.gd`).
6. `tests/tests.gd` (edit: insides 1951 to 2215, growing 3811).

## What to know
- **The map:** 56 x 30 tiles, scrolls both ways at 0.6. Rows from the top: Classroom wall face 0 to 3 and floor 4 to 13 (columns 19 to 36, black beside it); a wall top `|` in row 14; Glass Hall wall face 15 to 18 and floor 19 to 28 (all 56 columns); front wall 29 with the doormat at 27 to 29. The way to the Classroom is `=` in columns 27 to 29, rows 14 to 18. The plan said 27 rows, which didn't count the walls. Both rooms have the flagstone floor.
- **The glass door** hangs in that opening and fades to see-through while Floppy is within 3 tiles, so she never walks through a shut door. Pack it 128 x 170, not 128 x 200, so it fits a wall 4 tiles tall.
- **Glass Hall:** 8 growing tables (3 squares, so 5 x 1 tiles) in two rows, two on each side of the middle in each row, with at least 2 free rows around them. Leave room for the two more tables U1 adds. Along the back wall: potting bench, seed drawers, watering can, hanging baskets, the cottage's `fern-pot`. **Classroom:** teacher's desk, 4 student desks, chalkboard, mushroom terrarium, root chart.
- **Tending:** the Greenhouse stays one planting with one timer (30 s, 4 Glow Moss), so all tables show the same and a tap on any of them plants or picks everything, by `_academy.collect` and `plant` as `AcademyWorld._tend` (326) does. The table is painted with three empty pots; the game draws `glow-moss` in each: nothing, then growing with `spot.growth()`, then full size with a soft glow. The one bubble (seed, sleep or ready) floats over the table nearest to Floppy. Moss flies out of the table she used.
- **No keeper here:** `_hop` and `_comes_from` use the table instead, and `test_every_inside_is_complete` accepts tables in place of a keeper.
- **Outside**, the ready bubble still shows over the Greenhouse. A tap on it leads in; nothing is picked outside any more.
- **Golden harvest:** at the moment of picking, `golden_chance` (0.1) decides once for the whole harvest, with `Academy.random`. Golden gives double: 8 from the Greenhouse, 4 from a bed. The icons shimmer gold, more sparkles, and "Golden harvest! +8 Glow Moss" rises. It holds for the Greenhouse and both moss beds, not the Star Sap tree. The number goes in `academy.tres`; the plan said `balance.tres`, but that file is for battles.
- **Who is there:** Professor Hartwood, always, at his desk. Pip (the mouse) in the Classroom once `dorm_1` is mended. Hollyhock (Badger mum) in the Glass Hall and Tansy (Badger child) in the Classroom once `badgers` is in `GameState.rescued`. New `FACES`: `hartwood` "Professor Hartwood" (`small/prof-bio-arcana`), `pip` "Pip" (`small/mouse`), `hollyhock` "Hollyhock" (`small/badger-mum`), `tansy` "Tansy" (`small/badger-child`). The old `mouse` and `badger_mum` stay for orders.
- **Lines** (defaults; 120 letters at most):
  - Hello, once: "hartwood: Welcome to the Glass Hall! Tap a table to plant Glow Moss. When it glows, tap again to pick it."
  - Hartwood: "I'm Professor Hartwood. Glow Moss draws the Dragon's Blight out of whatever it touches." / "It needs warmth and a little water. Without them, even magic can't make it grow."
  - Pip: "I'm Pip! I helped paint the roots on that chart. My paws were green for a week." / "The Professor says plants talk to each other through their roots. I'm listening!"
  - Hollyhock: "The Blight took our garden at the Hollow. It's good to have soil on my paws again." / "Now and then a harvest comes up golden. Keep planting, dear!"
  - Tansy: "Mama says don't poke the moss. I only poked it once!" / "When I'm big, I'll grow a carrot as tall as Gregory."

## Out of scope
The sunroof, moon-berries, the Badgers' wish and Hartwood's lesson (U1). Finds under the tables (W2). Tansy's swing (I4). Golden Star Sap. Each table growing by itself.

## Saving
Shape unchanged, `save_version` stays 17. The hello is `inside:greenhouse` in `asked`; golden is never saved. A test loads a version 17 save with moss growing in the Greenhouse, walks in, picks it, and comes out at its door.

## Done means
- [ ] A tap on the mended Greenhouse leads into the Glass Hall, and the doormat leads back to its door, wherever she has moved it. Cracked, it still shows its mend panel.
- [ ] She walks the whole hall and through the glass door into the Classroom, never through a wall or a table; the view follows her and shows only black past the walls.
- [ ] A tap on any table plants, shows it growing, and picks 4 Glow Moss when it glows, in the same 30 seconds as today. It keeps growing while she is in or out.
- [ ] About 1 harvest in 10 is golden and gives double, here and in the two moss beds, with a gold shimmer and its own words. The others give what they give today.
- [ ] Professor Hartwood says hello once. Pip is there only once the Student Dorm is mended, Hollyhock and Tansy only once the Badgers are home; each says two lines.
- [ ] Everything she taps is at least 64 x 64, and no picture of the Greenhouse's inside stays in memory outside it, apart from the Professor's small one.
- [ ] Close and reopen while moss grows: it goes on from there, outside at the Academy. An older save works. It plays offline.
- [ ] The project check and all tests pass, with new tests for the tables, golden and plain harvests, who is there, and the version 17 save.

## Build prompt
> Build I2: read `docs/CURRENT_SLICE.md`, then only the files it lists. Check first that the 20 paintings are in `art/`; if not, stop and say so. One pull request into `main` with screenshots of the Glass Hall, the Classroom and a golden harvest, and 3 to 6 iPad steps (touch, saving, offline). Keep `ROADMAP.md` closed. Finish with `slice-wrap`.
