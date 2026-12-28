# Current slice: the bridge in the Quest Book

Status: draft, waiting for the owner's yes
Roadmap step: R1d, the last part of R1. Size: one coding session. The next slice is C1a, Floppy's front door.

## Goal
The Quest Book gets its sixth task, "The bridge we mend together". Friends tell her why the West Bridge matters, the book leads her to what it still needs, and everybody gathers beside it while it is mended.

## Fits the game
- **Pillar and loop:** "I can always see the next step" and "These are my friends". Leads to orders for Bricks and to Badger Hollow for Stomp Stones. It is the pattern for every later gate.
- **Locked decisions:** 7, no hurry. 9, what she gives stays given. 17, saves survive. 24, everyone works together.

## Files
Paths are under `project/`.
1. `data/quests/west_bridge.tres`, new, like `lost_book.tres`. `scripts/resources/quest_data.gd` (9), edit: a new goal, `MEND`, last in `Goal` because the files store its number.
2. `scripts/autoload/game_state.gd`, edit: `is_quest_done` (212), `quest_place` (230), `next_story` (239).
3. `scripts/ui/quest_panel.gd`, edit: `ROW` (9), `_init` (26), `help_for` (57). Room for six rows.
4. `scripts/views/spot_view.gd`, edit: `add_parts` (75), `_process` (134). `scripts/views/student_view.gd`, edit: the Badgers leave their stroll.
5. `scripts/resources/building_data.gd` and `data/buildings/west_bridge.tres`, edit: where friends stand.
6. `tests/tests.gd`, edit: 1919 to 2100. Several tests count five tasks. `mend_bridge` (1100) and `bridge_game` (1088) help.

## What to know
- **The words** are in `docs/plans/2026-12-28-quest-book.md`, lines 139 to 157, and nowhere else in that file. Copy the title, the book's line, the four "Before" and the four "After" lines exactly. The two lines after each gift are built already.
- **The task:** id `west_bridge`, number 6, target and place `west_bridge`. Picture `west-bridge.webp`, 2 frames, frame 1.
- **"Show me" and the green line,** the first that fits:
  1. Being mended: the bridge. "Cakey and Cakey are building it right now!"
  2. No family home yet: the Portal Circle. "Bring a family home first. They will help you mend it."
  3. She has something to give (`can_give`): the bridge. "You have something for the bridge. Every bit helps!"
  4. Bricks missing: the Order Board. "You need 12 more Bricks from orders."
  5. Stomp Stones missing: the Portal Circle. "You need 2 more Stomp Stones from Badger Hollow." Only the crates there have them.
- **Not like task 5:** `can_rebuild` is always false for a bridge, and its `build_cost` is not what it needs. Use `still_needs`.
- **Friends gather:** Olivia, Mushy, Gregory, Sydney and the three Badgers stand near the south end, around x 5 to 20 and y 31.5 to 33.5, leaving the way onto the bridge (x 11 to 13) free. The Cakeys hammer there already. They come with a small hop when mending starts, and go back once the words after it have been heard. They don't walk there: some live 50 tiles away.
- **Work it out, don't save it:** they are there while the bridge is `SCAFFOLD`, or `BUILT` with "quest:west_bridge:done" not yet in `asked`. So closing the game halfway just works.
- **Never in two places:** the screen shows about 48 by 34 tiles, so Gregory at the Order Board can be seen from the bridge. Hide each friend's usual figure while they gather. Give the bridge figures of its own, as `_builders` are, because moving the Café makes Mushy anew. A building may have been moved there, so place friends with `way_near`.
- **Room in the book:** the page already reaches y 790 of 820 with five rows. Rows of 64 save 40 and a sixth takes 68, so about 30 more must go. Suggested: put the Academy level under the title, in the row with the X. No scrolling.

## Out of scope
Clover Path as the finale and a second page (F7). Friends walking over, or a camera scene. Mushy really jumping. New paintings or sounds. The other gates.

## Saving
Shape unchanged, `save_version` stays 12. What was told goes in `asked`, as for the other tasks. The tests load a version 12 save with tasks 1 to 5 told and the bridge cracked, half given, and mended.

## Done means
- [ ] The book shows six tasks without scrolling. Every row and button is at least 64 high, and the page stays on the screen with the longest words.
- [ ] After task 5 she hears the four lines before task 6, once. "Read again" tells all eight when it is done.
- [ ] "Show me" and the green line are right in all five cases above, also when she opens task 6 before the others are done.
- [ ] While the bridge is mended, seven friends and both Cakeys are beside it, nobody is seen twice, and Floppy can still walk through.
- [ ] Once it is mended she hears the four lines after it, once. Then everybody is back in their usual place.
- [ ] Closing the game while it is mended, or between two bubbles, loses nothing: friends are there again and the words start over.
- [ ] A game whose bridge is mended already hears the words after it once, and the task is ticked. A half-given bridge keeps what was given.
- [ ] It works offline. Project check and tests pass, with new tests for the task, its five cases, the gathering and the older saves.
