# A new Foray every time

Status: agreed by the owner on 2026-12-29, with the three answers below. Roadmap step: F3 of [the Forays steps](2026-12-27-forays-steps.md). Size: one coding session. Save shape unchanged (version 13). No new art.

## Why

Today there is one Foray, always the same clearing, and it pays only Bricks and Dino Pebbles. Stomp Stones and Thorn Timber still come only from replaying Badger Hollow, a rescue she has already finished. Forays have to pay for the town before F4 stops those replays and before G5 lets her build with materials. The roadmap puts F3 and F4 straight after Floppy's room (C1), which is finished now that C1b merged (PR 64). The alternative next step is G4, paths and ground, which comes after F3 and F4.

## Spine

1. **Pillar:** "The Academy is my place, and everything I do helps it." She goes out when she wants something for the town, and she can see which tier brings which material.
2. **Loop step:** clear, then collect.
3. **Takes from:** the Badger rescue (opens Tier II) and a win on Clover Path (opens Tier III), both already saved as `rescued` and `map_stars`.
4. **Gives to:** the Academy: Bricks for rebuilding and Floppy's room, Stomp Stones and Thorn Timber for orders now and building in G5.
5. **Story:** chapter 1, on demand. No new Quest Book task; "shut a Blight Portal" is met by a Foray of any tier.
6. **Where she finds it:** the Portal Circle, as today.
7. **Decisions:** 7, 8, 12, 13, 16 and 17. It changes none of them.

## What she can do

1. She taps **Go on a Foray** at the Portal Circle, as today.
2. A paper popup asks **Which Foray?**: **Gentle Drift (I)**, **Stirring Rift (II)**, **Heavy Breach (III)**, each with a line of what it brings.
3. In a new game only Gentle Drift can be picked. The others are pale and say what opens them: "Opens when the Badgers are home", "Opens when Clover Path is defended".
4. She arrives in one of three hand-made clearings, with portals, crates and resting dinosaurs in new spots each visit.
5. She plays it as today: place the Ward Pylon, keep Cakey and Cakey safe, watch the portal shut. Stomposaurs come from Tier II, Shellbacks from Tier III.
6. On Tiers II and III, crates pop open with Stomp Stones or Thorn Timber when someone walks up.
7. Shut every portal, Go Home, or a retreat: the finds popup lists Bricks, Dino Pebbles, Stomp Stones and Thorn Timber. She keeps all of it.
8. **Go again** starts a fresh Foray of the same tier.

| Tier | Name | Opens | Portals | Dinosaurs | Bricks (all shut) | Crates |
| --- | --- | --- | --- | --- | --- | --- |
| I | Gentle Drift | From the start | 2 | Pip-Raptors | 10 | None |
| II | Stirring Rift | Badgers home | 3 | Pip-Raptors, Stomposaurs | 12 | 2 Stomp Stones |
| III | Heavy Breach | Clover Path defended, and Tier II open | 3 or 4 | Pip-Raptors, Stomposaurs, Shellbacks | 15 | 2 Stomp Stones, 2 Thorn Timber |

Dino Pebbles drop from beaten dinosaurs in every tier. All numbers are first guesses for the pretend players to tune. Tier I starts from today's clearing numbers, so it plays like F2.

## What is touched

Paths are under `project/`.

- **New:** `scripts/resources/foray_balance.gd` and `data/forays/foray_balance.tres` (per tier: name, portal count, build seconds, wave lines, resting dinosaur kinds and count, Bricks, crate items; shared: least tiles from a portal to the start, suggest 10, and between portals, suggest 6; the clearings). `scripts/expedition/foray_generator.gd`, plain rules: `static func make(tier: int, seed: int) -> ExpeditionData`. `data/forays/clearing_2.tres` and `clearing_3.tres`, 31 x 16 like today's.
- **How it fits:** the generator copies a clearing's rows, writes the chosen `P`, `C`, `p` `s` `k` letters into them, and fills `waves`, `crates`, `crate_count`, `again_bricks` and `build_sec`. `Expedition`, `ExpeditionWorld` and the HUD play it unchanged.
- **Spare-spot letters:** `?` a portal may open here, `c` a crate may stand here, `d` a dinosaur may rest here. Unchosen spots become grass. Each clearing has at least 5, 3 and 6 of them, all reachable from `S`. Today's `clearing.tres` is reworked with spare spots.
- `scripts/resources/expedition_data.gd`: knows the spare-spot letters.
- `scripts/autoload/game_state.gd` (`start_foray`, 137 to 155): takes the tier, pays from the generated map, counts crate finds in a new `foray_finds`; new `foray_tier_open(tier)`.
- `scripts/academy_world.gd` (`_open_portal`, `_set_out_on_foray`, 599 to 626): the tier popup from `ChoicePopup` (`add_answer` with `enabled`). The `FORAY` preload (36) goes.
- `scripts/expedition_world.gd` (`_show_finds`, 494 to 506): rows for materials; Go again uses a new seed and the same tier.
- `tests/tests.gd` (Forays, from 3813), `tests/expedition_balance.gd` (`FORAY_TARGETS` 28, `FORAYS` 43): generated Forays for every tier.
- **Saving:** unchanged at version 13. A Foray is never saved and the tier is picked fresh. The tests load a version 13 save and check the tier gates.

## Done means

On the iPad:

1. **Go on a Foray** opens "Which Foray?" with the three tiers, each saying what it brings. Every button is at least 64 x 64, and she can close it without going.
2. A new game can pick only Gentle Drift. Stirring Rift opens when the Badgers are home; Heavy Breach when Clover Path has a star and Stirring Rift is open. Locked tiers are pale and say what opens them.
3. Three Gentle Drift Forays in a row don't all look the same: at least two differ in clearing or portal places.
4. Gentle Drift: 2 portals, Pip-Raptors only, 10 Bricks. Stirring Rift: 3 portals, Stomposaurs can come, 12 Bricks, 2 Stomp Stones in a crate. Heavy Breach: 3 or 4 portals, Shellbacks can come, 15 Bricks, 2 Stomp Stones and 2 Thorn Timber in crates.
5. No portal opens close to the start, and no dinosaur appears below its tier.
6. The finds popup lists every kind found, after a win, Go Home or a retreat. She keeps all of it. Go again keeps the tier.
7. Closing the game mid-Foray brings her back to the Academy with everything found, and an unfinished Badger rescue still waits.
8. Works offline, by touch, on any tier.

In the coding session:

9. Same tier and seed, same Foray. For each tier, 200 seeds all pass: every portal, crate and resting dinosaur reachable from the start, distances kept, only that tier's dinosaurs.
10. Pretend players in their targets on every tier, Gentle and Brave. Gentle careful and slow players shut every portal at least 9 times in 10. Tiers I and II take 1 to 4 minutes in the middle, Tier III up to 5.
11. Badger Hollow plays and pays as before. A version 13 save opens unchanged and the gates read `rescued` and `map_stars`. Picture memory on Heavy Breach stays at or below Badger Hollow's.
12. Project check and tests pass, with new tests for the generator, gates, payment and finds. A new clearing needs only a data file.

## Not in this slice

- Picture cards at the Portal Circle, Home Safe!, and a Thorn Timber crate in Tier II (F4).
- Locking Clover Path behind the chapter (F7). Sydney (F5). Pylons in a rescue (F6).
- A bonus chest for shutting every portal, Shell Tiles, Ember Glass, new dinosaurs, new paintings.
- Remembering the last tier picked, which would change the save.

## What the owner answered

| Question | Answer (2026-12-29) |
| --- | --- |
| When do Tiers II and III open? | II when the Badgers are home; III when Clover Path has a star and II is open |
| Does Heavy Breach pay both Stomp Stones and Thorn Timber? | Yes, plus 15 Bricks, a little more than replaying Badger Hollow |
| What happens to crates she hasn't opened when the last portal shuts? | They pop open by themselves on a win. On Go Home or a retreat they stay shut (asked while building) |
| Are Gentle Drift, Stirring Rift and Heavy Breach the names she sees? | Yes, with I, II and III beside them, as in the Forays plan |
