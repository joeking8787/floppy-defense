# Current slice: Floppy's own front door

Status: agreed by the owner on 2026-12-28
Roadmap step: C1a, the first half of C1. Size: one coding session, **after the seven paintings are in `art/home/`** ([the list](plans/2026-12-28-floppy-room.md)). If they aren't there, stop and say so. C1b, decorating, comes next.

## Goal
She mends the cracked cottage with Bricks, taps its door and is inside Floppy's own room. She walks about, looks at her bed and her chest, and goes out again to the Academy.

## Fits the game
- **Pillar and loop:** "Floppy is me, and I walk everywhere". A new place to spend Bricks. C1b, C2 and C4 all happen in this room.
- **Locked decisions:** 5, reached from its place on the map. 7, nothing is earned inside. 17, saves survive. 21 and 26, the cottage can be moved but never taken down.

## Files
Paths are under `project/`, apart from the first.
1. `tools/make_painted_art.py`, edit: `REBUILT` (46) and `BUILDINGS` (50) for the cottage, and the new `home/` pictures. `scripts/views/art.gd`, edit: `Art.unit` for that folder.
2. `data/buildings/cottage.tres`, edit. `scripts/resources/building_data.gd` (7), edit: a new job, `COTTAGE`, last in `Job` because the files store its number.
3. `scripts/academy_world.gd`, edit: a signal beside `title_pressed` (8), `_use` (374), `_short_name` (601). `scripts/main.gd`, edit: show the room as `_show_grove` does, and come back with `_show_academy`.
4. `scenes/home_world.tscn` and `scripts/home_world.gd`, new: the room.
5. `scripts/resources/room_data.gd` and `furniture_data.gd`, new, with their files in `data/home/`. `scripts/resources/catalog.gd`, edit: find them.
6. `tests/tests.gd`, edit: `was_built` (3442) must leave out the cottage, because older saves have it cracked. `open_academy` (1595) and `touch` (1602) help.

## What to know
- **The cottage:** the `id` stays `cottage`, the name becomes "Floppy's Cottage". 30 Bricks, level 1, `bubble-heart.webp`, 2 frames from `cottage-cracked` and `cottage-mended`, 590 wide as now. Give its windows `lights` and run `measure_feet.gd`. Check that `door` (86.1, 81) is in front of the painted door in both frames. `HOME` is for students, so don't use it.
- **Words:** about, "It could be a home of Floppy's own". News, from Olivia: "You found a bed for everyone else first. This door is yours, Floppy." Bed: "Cakey and Cakey built it. It only squeaks a little." Chest: "Empty for now. There is plenty of room for something nice." `_short_name` has to drop "Floppy's " too, or Olivia says "the Floppy's Cottage".
- **Going in:** a tap on the mended cottage walks her to the door and in. With the joystick it takes the button, so walking past never pulls her in. `_cross_to` darkens the screen.
- **The room's size:** `docs/plans/2026-12-28-floppy-room.jpg`. 14 by 6 squares of 64 px on the 1180 x 820 screen, so one square is one finger. The floor's top left corner is at (142, 406) and the wall is 270 high. Floppy stands 160 tall: draw the world at 2/3, with squares of 96 units. It all fits, so nothing scrolls. A taller screen shows more of the painted surround, never an empty edge.
- **In squares from the floor's top left:** bed at (1, 0), 3 by 2. Chest at (11, 0), 2 by 1. Doormat at (6, 5), 2 by 1, flat. Window on the wall above 4 and 5. Doorways of later rooms stay free: (6, 0) 2 by 1, (0, 3) and (13, 3) 1 by 2. Keep these as data.
- **Layers:** the wall and the floor are pictures of their own behind the shell, so C1b can swap them. A piece is a picture and a data file (id, name, line, size in squares), never code.
- **Walking:** `Walker.make_grid` and a `Walker` of the room's own. About 3 squares a second, in the data. Tap, hold, joystick and arrow keys as outside. `FloppyView` needs only a walker; pieces and she sort by their feet.
- **Pieces:** a tap walks her over, the piece hops, and its line shows. The Calm setting turns off the hop.
- **Going out:** a tap on the doormat, or the button when she stands on it. `GameState.academy.walker` never moved, so put her at the cottage's `door` as it is now. Beds and builders outside go on by themselves (`main.gd`, `_process`).
- **Picture memory:** the Academy's pictures (about 190 MB) are let go as for a battle. Preload nothing from the room in the Academy, or the other way round.

## Out of scope
Placing and changing anything, and a tray (C1b). More rooms and a larger house outside (C2). Colours and crafts (C3). Outfits (C4). Visitors (C5). A task in the Quest Book. Resting in the bed. New sounds.

## Saving
Shape unchanged, `save_version` stays 12: the cottage's `stage` is saved already, and nothing in the room can change yet. C1b adds `home` with version 13. The tests load a version 12 save and an older one with the cottage cracked.

## Done means
- [ ] The cracked "Floppy's Cottage" asks for 30 Bricks. Cakey and Cakey mend it, it stands mended with lit windows, and Olivia says her line once.
- [ ] A tap on it takes her inside, wherever she has moved it. Walking past never does.
- [ ] Inside, Floppy walks by tap, hold and joystick, goes around the bed and chest, and passes in front of them and behind them correctly.
- [ ] The bed and the chest each hop and show their line. Everything she can tap is at least 64 x 64.
- [ ] The doormat brings her out at the cottage's door. What was growing outside went on meanwhile.
- [ ] Closing the game inside loses nothing: Continue opens the Academy, and the cottage is still mended. Older saves open with a cracked cottage and everything else as it was.
- [ ] The whole room fits on an iPad screen without scrolling. Picture memory is measured outside, inside and outside again: lower inside, and no higher after coming back.
- [ ] It works offline. Project check and tests pass, with new tests for mending, going in and out, the kept-free squares and the older saves.
