> **Superseded on 2026-12-31. Don't build from this.** The owner tried it (PR 74, not merged) and the challenge wasn't right. The new brief is [`docs/CURRENT_SLICE.md`](../CURRENT_SLICE.md): three heroes always, Sydney mends, aimed spells.

# Current slice: Sydney helps on Clover Path (F5b)

Status: agreed by the owner on 2026-12-30 as the second pull request of F5. The one new build choice, the battle save remembering whether Sydney came (see Saving), was kept by the owner on 2026-12-31.
Roadmap step: F5b of `docs/plans/2026-12-27-forays-steps.md`. F5a (Forays and rescues) merged in PR 71. Size: one coding session, one pull request. I1 (Mushy's Café inside) merged first, in PR 73, so check the line numbers below against `main`.

## Goal
Once Sydney is open and not staying home, she and Mariposa come to Clover Path as a helper beside Floppy. Floppy still holds dinosaurs and goes where she is tapped. Sydney waits on a lookout by the Ward Pylon, goes where she is sent after a tap on her, sends sparkles from far away with Mariposa's smaller ray, and has a Prism Flash button beside the Word of TRUTH.

## Fits the game
- **Pillar and loop:** "These are my friends": the mended Workshop and Library gives Clover Path a third hero. Locked decisions 8 (her light goes through Mariposa, no wand), 9, 11 (Clover Path stays a tower battle; she helps, she isn't a tower), 17 (save version up, migration, old-save test). None change.

## Files
Paths are under `project/`.
1. `scripts/grove/battle.gd` (edit): `hero` 83 and 129, `step` 146, `retry` 288, `_snapshot` 302, `load_from` 324, `_hold` 419, `speak_word` 546 to 560, sparkles 575 to 609, `_slow` 650. Add `helper: Hero` (null when she isn't there), her sparkles, Mariposa's ray, `can_prism_flash()` and `prism_flash()`.
2. `scripts/grove/hero.gd` (edit): a helper takes her own puff and start point and uses the same walking grid. `scripts/grove/grip.gd` (read): she gets a `Grip` with room 0, so she never holds anyone.
3. `scripts/autoload/game_state.gd` (edit): `start_battle` 126, `squad()` 260, load 536 to 540. `scripts/resources/balance_data.gd` and `data/balance.tres` (edit): a "Helper on Clover Path" group.
4. `scripts/grove_world.gd` (edit): setup 92 to 134, `_process` 137, `_tap` 171 to 186, the Word 401. `scripts/ui/hud.gd` (edit): the Word button 111 to 121; the Prism Flash button beside it.
5. `scripts/autoload/save_manager.gd` (5), `scripts/autoload/older_saves.gd` (after 98), `data/buildings/library.tres` (26), edit.
6. `tests/tests.gd` (Clover Path battles near 44 and 339; `test_a_version_15_save_opens_with_and_without_sydney` 4627) and `tests/balance.gd` (`_ready` 28 to 43), edit.

## What to know
- **Who comes:** `GameState.squad()` has Sydney when she is open and not in `stay_home`. The battle in `GameState` lives from New Game on, so "built" is not "fresh": she joins (or is dropped after a tap at the Portal Circle) only while no wave has been called (`battle.wave == 0`). Work it out each time Clover Path opens and in `start_battle`. Once a wave is called, the battle keeps whoever it had until it ends.
- **Lookout:** the nearest walkable cell beside the Ward Pylon (end of `curve`), not on Floppy's start (`curve` end minus 3 tiles). Same walking grid as Floppy (`Hero.ROAM`, `TOP`, stones blocked).
- **Puff:** 70 from `sydney.tres`. She never stops a dinosaur. While an out, non-flying dinosaur is within `hold_reach` (0.7) of her, her puff goes down by its `kind.tires` each second; at 0 she sits dizzy `dizzy_sec` (5), then is full again, as Floppy does. Out of reach, she gets her breath back as Floppy does. `retry()` rests her too.
- **First numbers** (in data, tuned with `tests/balance.gd`; Clover Path's tiles are smaller, so Floppy's reach of 3.2 in Expeditions is 2.4 here): reach 3.75, power 7 every 1.2 s, walks 4.6 tiles/s (no Bunny Hop). Mariposa: power 2 every 1.5 s at Sydney's target, no puff, never touched. Prism Flash: nearest out dinosaur within 3.75 of Sydney; everyone within 1.5 of it is stopped 3 s with the slow that exists (`_slow(dinosaur, 1.0, 3)`, no new state) and loses 30 (the Word is 40 in Expeditions and 80 here); waits 15 s. No Twinkle Twins for her: that skill is Floppy's.
- **Button:** pale until a dinosaur is in her reach, while she's dizzy, and while it waits, so it is never wasted (as `Expedition.can_use`). Icon `skill-prism.webp`, beside the Word, at least 64 x 64, not covering the end card, the wave bubble or the top buttons. Hidden when she isn't there.
- **Taps:** the bubble and the stones first, as today. A tap that starts on Sydney (at least 64 x 64 round her) picks her: her foot ring lights. The next tap on the ground sends her there, snapped to the path as Floppy's is, and drops the pick; a tap on a stone opens it and drops the pick; a tap on her again drops it. Every other tap moves Floppy.
- **Looks:** `FloppyView.new(sydney)` at `FLOPPY_SCALE`, `PartnerView` for Mariposa, a `FootRing` in her colour, her prism sparkle, and her cast and magic frames as in `expedition_world.gd` (273 to 290). "FLASH!" rises over Sydney, not over the dinosaur. The sound is her `skill_sound` ("word"). Her sparkles need their own signal or a flag, because a null tower means Floppy today.
- **Library news:** line 26 becomes "Sydney and Mariposa will come along on Forays, rescues and Clover Path!"

## Out of scope
Sydney as a tower or holding dinosaurs. New sounds or art. F6, F7 (Clover Path as the finale). Hero levels. Bunny Hop or Twinkle Twins for her.

## Saving
Version 16 to 17. The battle's saved state gets `"helper"`: a hero id, or "" for none. A battle restored from a save keeps exactly that, and so does `retry()`. The migration sets `"helper": ""` on a saved battle, so an older battle carries on without her. Tests load a version 15 and a version 16 save with a Clover Path battle under way and the Workshop and Library mended: no helper, waves, towers and Stardust unchanged. The plan said battle saves need not change, but a reload rebuilds the battle, so without this key she would appear in, or vanish from, a battle under way.

## Done means
- [ ] With Sydney open and coming, a Clover Path battle with no wave called yet has her on the lookout, with Mariposa and the Prism Flash button. Locked, or left home: today's battle, no button.
- [ ] A tap on her then a tap on the ground sends her there, inside Floppy's area; every other tap still moves Floppy; stones still open.
- [ ] She never holds a dinosaur; dinosaurs walking past her tire her, and at 0 puff she sits dizzy, then gets up.
- [ ] Her sparkles and Mariposa's ray reach further than Floppy's and come from her; Prism Flash plays her cast, stops the dinosaurs near its target for 3 s, shows "FLASH!" over her, and stays pale with nothing in reach.
- [ ] A battle with a wave called keeps who it had; closing and reopening the game, or a retry, keeps her or keeps her away.
- [ ] Save version 17 with a migration; version 15 and 16 saves with a battle under way load unchanged and without her.
- [ ] `tests/balance.gd` also plays each map with her (good, clumsy, still): clumsy players still win every battle, still players still never win, and good players' share with 3 stars rises by at most a quarter of today's. Today's numbers are written in the PR.
- [ ] Offline. Project check and tests pass, with new tests for joining at wave 0 only, staying home, the tap to pick, puff and dizzy, Mariposa, Prism Flash, the button, the news line and the old saves.

## Build prompt
Paste into a new Claude Code session on this repository:

> Build F5b: read `docs/CURRENT_SLICE.md`, then only the files it lists. Run `tests/balance.gd -- good` and `-- clumsy` on `main` first and note the numbers. Build it in one pull request into `main`, with screenshots of Sydney on Clover Path and 3 to 6 iPad steps (tap her, send her, Prism Flash, close and reopen mid-battle, offline). Keep `ROADMAP.md` closed. Finish with `slice-wrap`.
