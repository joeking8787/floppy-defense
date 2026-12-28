# Current slice: she mends the West Bridge

Status: agreed by the owner on 2026-12-28, built
Roadmap step: R1c. Size: one coding session. The next slice is R1d, the bridge as task 6 in the Quest Book.

## Goal
She brings Bricks and Stomp Stones to the cracked West Bridge, a few at a time. Once it has enough, Cakey and Cakey mend it, and she can walk to the northwest block and move her buildings there.

## Fits the game
- **Pillar and loop:** "These are my friends". Takes Bricks from orders and Stomp Stones from Badger Hollow. Gives new land. It is the practice run for the gates between regions.
- **Locked decisions:** 7, no deadlines. 9, what she gives stays given. 17, saves survive. 24, a family opens the way.

## Files
Paths are under `project/`.
1. `scripts/academy/academy.gd`, edit: `Spot` (28), `_has_room` (191), `_footprints` (238), `is_open` to `rebuild` (423), `to_save` to `_read_place` (509), `_shut_ways` (605).
2. `scripts/resources/building_data.gd` and `data/buildings/west_bridge.tres`, edit: a new job, last in `Job`, and what it needs. Its picture, below.
3. `scripts/resources/map_data.gd` (7), `data/academy/map.tres` (the ground rows for 24 to 28) and `scripts/academy/academy_ground.gd` (6 to 12, 129), edit: the deck.
4. `scripts/academy_world.gd`, edit: `_use` (371), `_open_cracked` (450), `_on_built` (663). New: `scripts/ui/give_panel.gd`, from `SidePanel`. `scripts/views/spot_view.gd`, edit: sign, scaffold (126) and bubble (214).
5. `scripts/autoload/save_manager.gd` (5) and `older_saves.gd` (66), edit.
6. `tests/tests.gd`, edit: beside lines 1079, 1238 and 3022. Lines 3005 and 3048 expect every place with a job to be built in an old save, and the bridge isn't.

## What to know
- **Numbers, in data:** 40 Bricks and 4 Stomp Stones. One tap gives 10 Bricks, or what she has or the bridge still needs if that is less. One tap gives 1 Stomp Stone.
- **When:** once a family is `home`. Until then it says what it says today: "It is cracked. We can mend it one day".
- **The panel:** a row each for Bricks and Stomp Stones, with "10/40" and a Give button. No total to save up for, and no way to take back. After each gift one of these, in turn, with the speaker's picture: Badger dad, "That's a good, honest stone. It goes right here." Little Cakey, "More! More! It's nearly a bridge! It's bridge-ish!" Pictures are in `OrdersPanel.FACES`.
- **Mending:** the last gift starts the usual `SCAFFOLD` stage (`build_sec`, 10) with both Cakeys. The stretched scaffold picture may look odd on a flat bridge; leave it out if so. Then the usual cheer and "The West Bridge is mended!"
- **Not a normal building:** any job but `LATER` counts as something to rebuild with Bricks. Keep the bridge out of `next_to_rebuild` and `can_rebuild`, or Olivia advises it for 0 Bricks.
- **Picture:** `bridge-cracked.webp` is 330 by 620 and `bridge-down.webp` 330 by 500, same bottom edge. Put them side by side, bottoms level, in one new two-frame picture: `SpotView` then shows frame 1 when built. Keep `bridge-cracked.webp`, because the south gate uses it.
- **The deck:** 3 tiles wide, x 11 to 13. Water fills rows 24 to 28 there. Give those 15 tiles a new ground letter that can be walked on, counts as `Land.BRIDGE`, and is left out of `GroundView.LOW`, so water still shows through the crack. The footprint closes them until it is mended. Then only the walls stay closed (x 10 and 14, rows 24 to 29).
- **Two traps:** a building moved to row 30 could cover the south end, so give the bridge a `room` of `Rect2i(10, 24, 5, 8)`. And `_shut_ways` compares with where everything began, so a mended bridge has to be open in both halves, or a building across the river can shut in the doors there unseen.

## Out of scope
R1d: task 6, its story, friends gathering, and room for a sixth row in the book. The Senior Dorm, Lumari Meadow and Owl Post stay cracked and fixed. No new paintings. The other gates stay shut.

## Saving
`save_version` 11 to 12. The bridge's entry in `places` gains what was given. The migration starts it at nothing. The test loads a version 11 save with moved buildings, Badgers home and things in the basket. Too much, too little or nonsense is tidied, and a full but cracked bridge starts mending.

## Done means
- [ ] Before a family is home the bridge only says it is cracked. Afterwards she can open it and give Bricks and Stomp Stones with buttons of at least 64 by 64.
- [ ] Each tap takes only what it gives, never more than she has or the bridge needs. A friend says something after each gift.
- [ ] What she gave is still there after closing the game, also halfway through mending.
- [ ] With 40 Bricks and 4 Stomp Stones given, the Cakeys mend it. It then looks whole and stays so.
- [ ] She can walk across, by tap and joystick, and never through its walls or the water. Closing the game on the far side leaves her there.
- [ ] Buildings can be moved to the northwest block and are still there after a reload. None can stand on the bridge or shut either end.
- [ ] A version 11 save opens with everything where it was. A building standing in the bridge's way goes back to its first spot, and nothing is lost.
- [ ] It works offline. Project check and tests pass, with new tests for giving, crossing, moving and the older save.
