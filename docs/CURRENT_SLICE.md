# Current slice: she moves her buildings with a finger

Status: built in PR 41 (agreed by the owner on 2026-12-27)
Roadmap step: G3b, the second half of G3. Size: one coding session. It builds on G3a (PR 39).

## Goal
She taps Move, drags any building to a new place and lets go. The ground shows green where it fits and amber where it doesn't. The town becomes hers to arrange, for free and as often as she likes.

## Fits the game
- **Pillar and loop:** "The Academy is my place"; the build step. Moving costs nothing and pays nothing, and battles don't change.
- **Locked decisions:** 21, every building can be moved and stand anywhere except on locked ground. 9, nothing she owns is ever taken away. 7, timers run while the game is open, so also while she moves things.

## Files
1. `project/scripts/views/move_mode.gd`, new: what is lifted, the coloured ground, dragging, the edge of the screen, and the list for Undo.
2. `project/scripts/academy_world.gd`, edit: `_process` (101), input (124 to 145), `_view_at` (195), `_advice` (433), `_move_in` (534), `_tell_news` (644), `_teach` (746), and `Shown` with `_show_region` (793 to 850).
3. `project/scripts/ui/academy_hud.gd`, edit: the Move, Undo and tick buttons.
4. `project/scripts/views/shadows_view.gd`, edit: it can only add shadows. It has to drop those of one place too.
5. `project/scripts/views/student_view.gd`, edit: making way, a new plan for the walk, and `_home`.
6. `project/tests/tests.gd`, edit: beside the G3a tests (1098 to 1330).

## What to know
- **The rules are done.** `Academy.fit(spot, by)` answers `FITS`, `NO_ROOM` or `BLOCKS_THE_WAY`, and `Academy.move(spot, by)` does it. `by` is in whole tiles from where the place stands now. Ask only when that tile changes: it takes 1 to 5 ms on a computer.
- **How it goes.** Move turns the mode on: "Drag a building to move it". Floppy stops and stands still, any panel closes, and the joystick, the gear, the arrow, the bubbles and Olivia's news wait. Tapping uses nothing. The tick ends the mode.
- **Dragging a place** lifts it: a little higher, slightly see-through, with its keeper, sign and builders. It follows in whole tiles from where she took hold. `spot.space()` and the tile of its door are coloured on the ground. Amber with two small feet means it blocks the way. Draw the feet in code; there is no new art.
- **Letting go on green** sets it down there and saves at once (`EventBus.progress_made`), so nothing is ever half done. **On amber** it glides back, with a note: "Something is in the way" or "Floppy and her friends need to get past". A fixed place only gets the note "This one stays here for now".
- **Dragging the ground** moves the view. Near the edge of the screen a dragged place moves it too, as the Hall is over half a screen wide. Set `_camera.target`, and keep it inside `bounds` or it gets stuck beyond the edge. The tick brings the view back to Floppy.
- **Undo** takes back the last move, then the one before, until the tick. It isn't saved. `Academy.move(spot, -by)` always fits, because it goes back in order and Floppy stood still.
- **Only one finger counts** (index 0). A finger lifted over a button, and the game going to the background, end the drag as on amber.
- **Redrawing a place:** `SpotView` sets its parts, grass and shadow once. Free the old nodes and make new ones for that place only, then update `_views`, `Shown` and `_seen`, and `queue_redraw()` its `DetailsView`, so flowers give way and come back.
- **People:** a student or a rescued family standing under the new spot, or shut in by it, steps to the nearest open tile Floppy can reach. Anyone walking plans again with `walker.go_to(walker.goal())`. Students of a dorm get its new door as `_home`.
- **Olivia** says the dorm is "past the Hall, by the trees!" (436). Leave that sentence out: she may have moved it.
- **Where:** Move goes in the bottom left corner, and Undo and the tick take its place. At least 92x92, with a word on it. The tick is `assets/painted/ui/icon-tick.webp`.

## Out of scope
- **G4:** trees and bushes that go back to a tray, and laying paths. Until then trees are in the way. **G5:** building and taking down. **R1:** the West Bridge and the three places behind it.
- Turning a building, and moving Floppy by dragging her.

## Saving
Shape unchanged: `save_version` stays 11, and G3a already saves where each place stands.

## Done means
- [ ] She taps Move, drags a building and lets go on green, and it stands there. All 23 movable places can be moved this way, also across the whole map in one drag.
- [ ] While she drags, the ground is green where it fits and amber where it doesn't, with small feet when it would block the way. Letting go on amber puts it back and says why.
- [ ] Keeper, sign, bubble, shadow, light and whatever is growing come along. Nothing is left behind at the old spot.
- [ ] Undo takes back every move since she tapped Move, one at a time. The tick ends it, and tapping walks Floppy again.
- [ ] Nobody is stuck: students and families step aside, and Floppy walks around the new spot and over the old one.
- [ ] After closing the game right after a move and opening it again, also offline, every building is where she left it.
- [ ] Every button is at least 64x64, and a drag never moves Floppy or opens a panel. It works with the joystick on, too.
- [ ] Project check and tests pass. The pull request has a screenshot of green, of amber with feet, and 3 to 6 iPad steps.
