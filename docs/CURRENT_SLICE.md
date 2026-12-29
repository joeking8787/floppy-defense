# Current slice: a new Foray every time

Status: agreed by the owner on 2026-12-29
Roadmap step: F3 of `docs/plans/2026-12-27-forays-steps.md`. Size: one coding session.

## Goal
She picks Gentle Drift (I), Stirring Rift (II) or Heavy Breach (III) at the Portal Circle and finds a different clearing each visit. Higher tiers bring Stomp Stones and Thorn Timber, so Forays can pay for the town before replays of Badger Hollow stop (F4).

## Fits the game
- **Pillar and loop:** "The Academy is my place": clear, then collect. Takes the Badger rescue and a Clover Path star (they open tiers); gives Bricks, Dino Pebbles, Stomp Stones and Thorn Timber to the Academy.
- **Locked decisions:** 7, 8 (a retreat keeps everything), 12, 13 (Forays are the on-demand gathering mode), 16, 17. None change.

## Files
Paths are under `project/`, apart from the first.
1. `docs/plans/2026-12-29-foray-tiers.md`, read: the tiers, letters and walk-through.
2. `scripts/resources/foray_balance.gd`, `data/forays/foray_balance.tres`, `data/forays/clearing_2.tres`, `clearing_3.tres`, new. `data/forays/clearing.tres` and `scripts/resources/expedition_data.gd`, edit: spare-spot letters.
3. `scripts/expedition/foray_generator.gd`, new: `static func make(tier: int, seed: int) -> ExpeditionData`.
4. `scripts/autoload/game_state.gd` (137 to 155), edit: tier, payment, `foray_finds`, `foray_tier_open()`.
5. `scripts/academy_world.gd` (36, 599 to 626) and `scripts/expedition_world.gd` (494 to 506), edit: the tier popup and the finds rows.
6. `tests/tests.gd` (Forays, from 3813) and `tests/expedition_balance.gd` (28, 43), edit.

## What to know
- **The generator makes an ordinary `ExpeditionData`:** it copies a clearing's rows, writes the chosen `P`, `C` and `p` `s` `k` letters into them, and fills `waves`, `crates`, `crate_count`, `again_bricks` and `build_sec`. `Expedition`, `ExpeditionWorld` and the HUD stay as they are.
- **Spare spots:** `?` a portal may open, `c` a crate may stand, `d` a dinosaur may rest. Unchosen ones become grass. Each clearing: at least 5, 3 and 6, all reachable from `S`, 31 x 16 tiles.
- **Tiers** (first guesses, tune with pretend players): I, 2 portals, Pip-Raptors, 10 Bricks, no crates, today's clearing numbers. II, 3 portals, + Stomposaurs, 12 Bricks, a crate of 2 Stomp Stones. III, 3 or 4 portals, + Shellbacks, 15 Bricks, crates of 2 Stomp Stones and 2 Thorn Timber. Bricks are split across portals as today. Pebbles drop as today.
- **Gates:** I always. II when `&"badgers" in rescued`. III when `map_stars.has(&"clover_path")` and II is open.
- **Distances:** a portal at least 10 tiles from the start and 6 from another portal (in the `.tres`).
- **The popup:** `ChoicePopup` "Which Foray?", one answer per tier with a line of what it brings ("Bricks and Dino Pebbles", "more Bricks and Stomp Stones", "the most Bricks, Stomp Stones and Thorn Timber"). Locked: `enabled = false`, "Opens when the Badgers are home" / "Opens when Clover Path is defended". A way to close it. Buttons at least 64 x 64.
- **Finds popup:** a row per kind found, with its icon. Go again: new seed, same tier. The seed comes from `randi()`; the tests pass their own.
- An unfinished Badger rescue still waits behind a Foray (`waiting_rescue`), as today.

## The owner's answers (2026-12-29)
Tier II opens when the Badgers are home, Tier III when Clover Path has a star and II is open. Heavy Breach pays both Stomp Stones and Thorn Timber, plus 15 Bricks. She sees the names Gentle Drift, Stirring Rift and Heavy Breach, with I, II and III. Crates she hasn't opened pop open by themselves on a win, not on Go Home or a retreat (asked while building).

## Out of scope
Picture cards, Home Safe! and a timber crate in Tier II (F4). Sydney (F5). Pylons in a rescue (F6). Locking Clover Path (F7). A bonus chest, Shell Tiles, new dinosaurs, new art. Remembering the last tier.

## Saving
Shape unchanged, version 13. A Foray is never saved. The tests load a version 13 save and check the gates.

## Done means
- [ ] "Which Foray?" shows three tiers with what each brings; locked ones are pale and say what opens them; she can close it.
- [ ] A new game picks only Gentle Drift; II and III open as above.
- [ ] Each tier has its portals, dinosaurs, Bricks and crates, and three visits in a row don't all look the same.
- [ ] No portal opens near the start; no dinosaur below its tier. Same tier and seed, same Foray; 200 seeds per tier all valid and reachable.
- [ ] The finds popup lists every kind found after a win, Go Home or retreat; Go again keeps the tier; closing the game keeps everything.
- [ ] Pretend players in targets on every tier (Heavy Breach up to 5 minutes). Badger Hollow unchanged. Picture memory on Heavy Breach at or below Badger Hollow's.
- [ ] Offline. Project check and tests pass, with new tests for the generator, gates, payment and finds. A new clearing needs only a data file.
