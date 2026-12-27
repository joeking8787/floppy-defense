# Current slice: buildings can stand anywhere (the rules under moving)

Status: built in PR 39 (agreed by the owner on 2026-12-27)
Roadmap step: G3a, the first half of G3. Size: one coding session.

## Goal
Where a place stands moves out of the data files into the saved game, and the walking grid can change while she plays. The rules decide where a place fits. The Academy looks and plays as before: she starts dragging in G3b.

## Fits the game
- **Pillar and loop:** "The Academy is my place"; the build step. It takes nothing from battles and changes nothing for them.
- **Locked decisions:** 21, every building can be moved and stand anywhere except on locked ground. 9, nothing she owns is ever taken away. 17, saves survive updates.

## Files
1. `project/scripts/academy/academy.gd`, edit: `Spot` (24), `_init` (67), saving (376 to the end). The new rules go here.
2. `project/scripts/academy/academy_walker.gd`, edit: the shared grid is filled once, from the data files.
3. `project/scripts/resources/building_data.gd`, edit: two new fields, set in `project/data/buildings/` (see below).
4. `project/scripts/autoload/older_saves.gd` (58 to 63) and `save_manager.gd` (5), edit: version 11.
5. `project/scripts/views/details_view.gd` (202 to 206), edit: flowers give way to where places stand now.
6. `project/tests/tests.gd`, edit: `make_academy` (79), walking (971 to 1090), saves (1828 to 1877).

## What to know
- **A cheap way in:** give each `Spot` its own copy of its `BuildingData` and shift `foot`, `door`, `footprint`, `keeper_at` and `sign_at` together. `spot_view.gd`, `student_view.gd`, `tufts.gd` and `academy_world.gd` read `spot.data`, so they follow without a change. Leave a `sign_at` of zero at zero. Never shift the shared resource in `Catalog`.
- **Moves are whole tiles.** All 29 places keep their size and face south.
- **The grid is static and shared** by Floppy, the students and all three saved games. Starting or loading a game must bring it in line with that game. Freeing an old footprint must keep map tiles solid: the greenhouse overlaps one already.
- **Load in this order:** places, grid, then where Floppy stood (`_read_where` asks the grid).
- **Fixed for now**, a new field: `east_gate`, `south_gate` and `west_bridge` are part of the land. `barn`, `manor` and `owl_post` lie behind the cracked West Bridge, where nobody can walk until R1.
- **The Portal Circle** has no footprint, because she walks on it. A second field gives it the room it needs: the open tiles under its picture. Nothing else may stand there.
- **A place fits when** its tiles are in an open region, on ground letters in `MapData.OPEN` except `=` (bridges), and clear of `MapData.solid()`, other places and the portal's room. Roads and plazas are fine. Its original spot always fits if nothing has taken it.
- **Nothing is blocked when**, walking from Floppy, she can still reach the moved door, every door and keeper she could reach before, `Catalog.map.start` and each family's `home` (`Catalog.expeditions()`). None of these, nor Floppy, may end up inside a footprint.
- **The rules answer with a reason:** fits, no room, or blocks the way. G3b shows it as green, amber, or amber with small feet.
- The check runs while she drags in G3b, so keep it under 8 ms on a computer. One flood fill does it; a path to each door does not.

## Out of scope
- **G3b:** the Move button, dragging, green and amber, tick, undo, redrawing the place, and moving people out of the way.
- **G4:** laying paths, and trees and bushes that go back to a tray. Until then they are in the way. **G5:** building and taking down.
- `region_loader.gd` still reads the data files. That is right while only one region is open; R2 changes it.

## Saving
`save_version` 10 to 11. A moved place saves its foot under `places`; one that never moved saves none and follows the data files. The migration moves nothing. The test loads a version 10 save with everything built, named, planted and decorated. Check the saved spots together, not one by one, so two places that swapped both load. One that doesn't fit goes back where it began, and so does any place now standing there. Nothing else is lost.

## Done means
- [ ] The Academy looks and plays as before, and every place stands where it stood.
- [ ] In a test, each of the 23 movable places moves to another spot. Its door works there, and its name, plants, queue and decoration come along.
- [ ] The rules refuse water, cliffs, bridges, trees, other places, and any spot that shuts in Floppy or blocks a door. A test tries 500 random moves, and every door still works after each.
- [ ] Floppy and the students walk around the new spot, and over the old one.
- [ ] After saving and loading, moved places are where she left them. Another saved game isn't affected.
- [ ] A version 10 save opens with everything in it, and a muddled spot in a save loses nothing.
- [ ] Project check and tests pass, and the exported game still starts with the network off.
