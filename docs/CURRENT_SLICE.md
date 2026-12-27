# Current slice: The first Foray

Status: agreed by the owner on 2026-12-27
Roadmap step: F2 of Seal-Light Forays (`docs/plans/2026-12-27-forays-steps.md`). Size: one coding session.

## Goal
She steps through the Portal Circle into a small clearing, places a Ward Pylon beside each of two Blight Portals, keeps Cakey and Cakey safe while they build, and brings home what she found. The rules (F1) are done, so this slice puts them on the screen.

## Fits the game
- **Pillar and loop:** "Everything I do helps the Academy"; clear, then collect. It gives Bricks and Dino Pebbles to the town.
- **Locked decisions:** 5, every mode starts from a place on the map. 8, gentle, and a loss keeps everything. 13, Forays are the repeatable way to gather.

## Files
1. `project/scripts/views/portal_view.gd`, new: one portal, its pylon, the builders, the rings and their bar. Its picture is one recipe line in `tools/make_painted_art.py`, beside "small/crate" (675).
2. `project/scripts/expedition_world.gd`, edit: `_ready` (87), `_place_things` (192), `_on_ended` (370), `_show_result` (423), `_open_menu` (451), `_teach` (465).
3. `project/scripts/ui/expedition_hud.gd`, edit: the counter (56, 81), the place button, Go Home.
4. `project/scripts/autoload/game_state.gd`, edit: `start_expedition` (109), `is_on_expedition` (128), `to_save` (198), `from_save` (242).
5. `project/scripts/academy_world.gd`, edit: `_open_portal` and `_set_out` (572 to 587).
6. `project/tests/tests.gd`, edit: beside the Foray tests (`make_foray`, 2334).

## What to know
- **Names:** Seal-Light Foray, Ward Pylon, Blight Portal, Cakey and Cakey. Seal-Light is pale blue (`PylonView.LIGHT_COLOR`), never gold.
- **The rules to show** (`Expedition`): `pylons`, `can_place`, `place`, `building`, and the signals `pylon_placed`, `portal_swirled`, `stepped_out`, `builders_bumped`, `portal_shut`, `ended`, `retreated`. A `WardPylon` has `at`, `stand`, `stage`, `share()` and `puff_share()`. The map is `data/forays/clearing.tres`; its `placing_reach` is the ring.
- **A Foray has no hideout, lanterns or family.** `map.hideout()` fails on it, and the world calls it in `_place_things` and `_on_ended`. The counter would read "0 of 0". Dinosaurs that step out need a `BeastView` too: today they are only made in `_ready`.
- **Pictures:** `art/expedition/blight-portal-open.webp` and `-shut.webp` still have to be packed, with `open_and_shut`. `battle-big/portal.webp` is the Academy's friendly portal, so don't use it. The pylon is `PylonView.PYLON`: frame 0 bright, 1 dim, 2 dark. The builders are `small/cakey-big` and `small/cakey-little`, hammering as in `spot_view.gd` (97). They pop in and out in a puff of sparkles. `ReachRing`, `LittleBar` and the ring in `StopView._draw` can be reused.
- **On screen:** the placement ring shows round an open portal while nothing is being built. One big button, "Place the Ward Pylon", appears bottom middle while `can_place` is true. The portal swirls and chimes at `portal_swirled`, 1.5 seconds before anyone steps out. If the builders are bumped, only their bar dips and they wobble.
- **Pay:** each portal pays its share of the map's `again_bricks` (10, so 5 each) the moment it shuts. Pebbles are paid when found, as today. `ended` must not pay again, add a family to `rescued`, or set `has_rescued`.
- **A rescue she is in the middle of must survive a Foray.** `GameState.expedition` is one variable, and it is what gets saved. Keep the rescue beside the Foray, save the rescue, and put it back afterwards.
- **Go Home** takes the gear's place in a Foray, and asks once: "Go home now? You keep everything you found."
- **The end:** "You did it!", or after a retreat "Time to go home!" with "Cakey and Cakey are safe in the hamper, and you keep everything you found." Both list what she found, with "Go home" and "Go again".
- **The Portal Circle** gets a third button, "Go on a Foray". The panel has 704 pixels of height and probably won't fit it as it is: let Twinkle's picture go first, and keep buttons at least 64 high.

## Out of scope
- **F3:** random Forays, tiers, crates and materials. **F4:** the three picture cards, spoken lines, Gentle or Brave inside a Foray (it follows her last choice). **F5:** Sydney. **F6:** portals in a rescue.

## Saving
Shape unchanged: `save_version` stays 11. A Foray isn't saved, but everything it paid is, at once.

## Done means
- [ ] From the Portal Circle she plays a whole Foray by touch and comes back to the Academy, also offline.
- [ ] She can place a pylon only when a hero is close to an open portal, and the ring and the button show when.
- [ ] Every group swirls and chimes before it steps out, and a shut portal looks shut.
- [ ] Shutting both portals pays 10 Bricks, 5 for each. Going home early or a retreat keeps every Brick and Pebble found.
- [ ] Closing the game in a Foray brings her back to the Academy with all of it, and an unfinished Badger Hollow rescue is still there, with its pylons lit.
- [ ] Cakey and Cakey are never shown hurt: a bump only dips their bar, and a retreat says they are safe.
- [ ] Badger Hollow plays and pays as before. Project check and tests pass, with new tests for the pay and the unfinished rescue.
