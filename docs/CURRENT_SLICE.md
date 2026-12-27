# Current slice: Ward Pylon rules

Status: agreed by the owner on 2026-12-27
Roadmap step: F1, the first step of Seal-Light Forays (`docs/plans/2026-12-27-forays-steps.md`). Size: one coding session.

## Goal
The squad can close a Blight Portal: place a Ward Pylon, keep Cakey and Cakey safe while they build it, and see it shut. This slice is rules and pretend players only, so she sees nothing new yet. F2 puts it on the screen.

## Fits the game
- **Pillar and loop:** "Everything I do helps the Academy"; the clear step. Forays will bring Bricks and materials home.
- **Locked decisions:** 8, gentle, and a loss keeps everything. 13, Forays are the repeatable way to gather. 7, nothing goes on while the game is closed.

## Files
1. `project/scripts/expedition/ward_pylon.gd`, new: one portal and its pylon. No drawing.
2. `project/scripts/expedition/expedition.gd`, edit: `step` (126), `next_goal` (184), `_chase` (360), `_choose` (386), `_bump` (397), `_step_stops` (431) and `_add_beast` (499).
3. `project/scripts/resources/expedition_data.gd`, edit: the letter `P` for a portal, a "Ward Pylons" group of numbers, and maps without a hideout or a family.
4. `project/data/forays/clearing.tres`, new: the first clearing, an `ExpeditionData`. Not in `data/expeditions/`: everything there is a rescue, and `Catalog.expeditions()[0]` is used in many places.
5. `project/tests/tests.gd`, edit: beside the Expedition tests (from 2015). `make_expedition`, `meet` and `pass_time` are the helpers.
6. `project/tests/expedition_balance.gd`, edit: a pretend player who places pylons, and targets for the clearing.

## What to know
- **Names:** Ward Pylon, Blight Portal, Seal-Light, Cakey and Cakey. Say `puff` for the builders' bar, as for heroes.
- **One engine.** A Foray is an `Expedition` whose map has portals and no hideout. Badger Hollow has no `P`, so nothing changes there. F6 will put a portal in a rescue.
- **Placing:** `can_place(portal)` is true when a hero who isn't dizzy is within `placing_reach` of an open portal and no other pylon is being built. `place(portal)` stands the pylon on the nearest open tile beside the portal. Nobody comes out of a portal before that.
- **Building** takes `build_sec` and never stops or slows. The chimes also wake dinosaurs resting within `chime_reach`.
- **Waves** are a line for each portal, written like `BattleMapData.waves`: "2 pip_raptor, wait 4, 3 pip_raptor". `Battle.plan_wave` (213 in `grove/battle.gd`) shows how it is read. The portal swirls for `swirl_sec` before each group steps out, and announces it.
- **Who they go for:** `_choose` picks the closest hero, counting distance times `pull`. The builders count too, with a `builder_pull` of their own, so a hero in the way still draws them. `Beast.target` is a `Member` today, and `views/beast_view.gd` (38) reads it; keep it empty when they go for the builders.
- **A bump** takes builders' puff like a hero's, and `gentle_share` applies. Their puff is full again for the next pylon.
- **Shut:** when the build is done no one else comes out, the builders leave, and dinosaurs still about go for the heroes. The mission is won when every portal is shut and it is calm.
- **Retreat:** when the builders' puff is empty the mission is over, with a signal of its own. `ended` pays for a rescued family in `GameState.start_expedition` (109), so a retreat must never send it.
- **Everyone dizzy:** today `step` starts the squad again at once. While a pylon is being built it must not: the dinosaurs reach the builders instead. So there is one way to lose.
- **First numbers,** to tune with the pretend players: `build_sec` 16, `swirl_sec` 1.5, `placing_reach` 3, `chime_reach` 8, builders' puff 100, `builder_pull` 0.8. The clearing has two portals and only Pip-Raptors, and is about half as wide as Badger Hollow (62 tiles).

## Out of scope
- **F2:** anything on screen, the way in from the Portal Circle, Bricks, Go Home, `Catalog.forays()`.
- **F3:** random Forays and tiers. **F5:** Sydney. **F6:** portals in a rescue, and saving a mission that has them.

## Saving
Shape unchanged: `save_version` stays 11. A Foray isn't saved.

## Done means
- [ ] A pylon can only be placed close to an open portal, by a hero who isn't dizzy, and one at a time.
- [ ] A portal shuts when the build is finished. With every portal shut and all calm, the mission is won.
- [ ] Every group is announced 1.5 seconds before it steps out, and none comes before a pylon is placed or after the portal is shut.
- [ ] Dinosaurs go for the builders, and turn to a hero who stands in the way. If the heroes stay away, the builders run out of puff and it ends in a retreat, never as a win.
- [ ] Everything found before a retreat has already been announced, so F2 can pay it at once.
- [ ] On Gentle, every kind of pretend player shuts both portals in at least 9 of 10 games, in 1 to 4 minutes. On Brave, the careful one does in at least 7 of 10.
- [ ] Badger Hollow's results are the same as before, and its tests are unchanged.
- [ ] Project check, tests and both balance checks pass.
