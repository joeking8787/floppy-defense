# Current slice: three heroes, Sydney mends, aimed spells (F5b and F5c)

Status: agreed by the owner on 2026-12-31 (from their message, then "Push it" after seeing the defaults marked below). It replaces the first F5b brief (now in `docs/archive/`; PR 74 built it and is not merged: the challenge wasn't right).
Roadmap step: F5 of `docs/plans/2026-12-27-forays-steps.md`. One slice, two pull requests: **F5b** Sydney's new kit and aimed spells (Forays and rescues), then **F5c** three heroes on Clover Path. Mini Dragons come after, in `docs/plans/2026-12-31-mini-dragons.md` (F8).

## Goal
Every open hero comes into every battle: Floppy and Gregory always, Sydney once her Workshop and Library is mended. Sydney becomes the long-range helper who also mends: her sparkles reach far, Mariposa gives puff back, and her spell is aimed. Gregory's Frost Stomp is aimed too, at a shorter range. Floppy's Word of TRUTH stays a shout that pushes back everyone near her. Clover Path gets Gregory and Sydney and is rebalanced so it stays a challenge.

## Fits the game
- **Pillar and loop:** "These are my friends": each hero has a job (Floppy holds and shouts, Gregory holds and freezes, Sydney reaches and mends). Locked decisions 8 (mending is puff back, gentle words), 9, 11 (Clover Path stays a tower battle), 17 (save version up in F5c). None change.
- **The owner's change to canon:** Sydney was a sniper in the lore sheet; she is now a sniper who mends. Prism Flash is gone, because Gregory already stops dinosaurs.

## Files
Paths are under `project/`. **F5b:**
1. `data/heroes/sydney.tres`, `data/heroes/gregory.tres`, `scripts/resources/hero_data.gd` (edit): `Skill.PRISM` becomes Prism Light; new `skill_aimed`, `skill_mend`, `partner_mend` (no new art).
2. `scripts/expedition/expedition.gd` (edit): `skill_target` 237, `can_use` 303, `use` 310 becomes `use_at(hero, point)`, `_land` 341, the partner ray in `_step_hero` 369 to 405.
3. `scripts/expedition_world.gd` (125, `_tap` 188) and `scripts/ui/expedition_hud.gd` (`_add_skill` 173, 91) (edit): aiming.
4. `scripts/autoload/game_state.gd` (`squad` 260, `take_along` 265) and `scripts/ui/portal_picker.gd` (`_can_stay` 78) (edit): the stay-home tap goes.
5. `tests/tests.gd` (Sydney 4885 to 5040), `tests/expedition_balance.gd` (48, 84) (edit).

**F5c:** start from PR 74's branch `claude/relaxed-tesla-hn4rx3` for Sydney's lookout, picking with a tap and the battle's save key, then: `scripts/grove/battle.gd`, `scripts/grove/hero.gd`, `scripts/grove/grip.gd` (room 2 for Gregory), `scripts/grove_world.gd`, `scripts/ui/hud.gd`, `data/balance.tres` and its script, `scripts/autoload/save_manager.gd`, `older_saves.gd`, `data/buildings/library.tres`, `tests/balance.gd`. Close PR 74 once F5c's pull request is open.

## What to know
- **Who comes (default):** everyone open, always. The Portal Circle keeps the row of faces but loses the stay-home tap; Sydney's face stays pale with "Joins when her Workshop and Library is mended" until then. `squad()` stops reading `stay_home`.
- **Aiming (both modes):** a tap on a spell button shows a ring of the cast range round that hero and the landing circle at its true size under the finger. The battle runs at half speed while she aims. A tap inside the ring casts there; a tap outside it, the button again, 6 seconds, or the hero sitting dizzy cancels it, and nothing is spent. The button is pale only while the spell waits or the hero is dizzy. The magic lands 0.5 s after the tap, at the point, as today's spells do.
- **Floppy:** the Word of TRUTH stays as it is, round her, not aimed (Expeditions 2.8 tiles, Clover Path 2.4). She has no other spell, so nothing of hers is aimed.
- **Gregory, Frost Stomp (aimed, short):** Expeditions: cast up to 2.5 tiles from him; everyone within 2.0 of the point is dazed 3 s and loses 20; waits 16 s. Clover Path: up to 1.9 tiles; within 1.5, stopped 3 s (`_slow(dinosaur, 1.0, 3)`) and loses 40; waits 16 s.
- **Sydney, sparkles:** Expeditions reach 5.0, power 11 every 1.2 s (up from 9, since Mariposa no longer sends a ray). Clover Path reach 3.75, power 9 every 1.2 s.
- **Mariposa, mending:** every 2 s she gives 6 puff (Clover Path 5) to the hero within Sydney's reach with the smallest share of puff left, not dizzy and not full, Sydney included. A small sparkle flies to them. No ray at dinosaurs.
- **Sydney, Prism Light (aimed, long; a working name the owner can change):** cast up to 5.0 tiles (Clover Path 3.75). Dinosaurs within 1.5 (1.2) of the point lose 25 (50). Heroes within 2.0 (1.5) get 40 puff back, and a dizzy hero there gets up at once with half their puff. Waits 16 s. "PRISM!" rises over Sydney; her cast and magic frames as today.
- **Kind words:** "mend" and "puff back" in code and on screen, never "heal" or "health".
- **F5c, Clover Path:** Gregory starts beside Floppy, Sydney on PR 74's lookout. A tap that starts on a hero picks them (their foot ring lights) and the next tap sends them; every other tap moves Floppy. Gregory: puff 190, reach 1.2, power 10 every 0.9 s, walks 4.2, holds up to 2 dinosaurs (Floppy holds 1). Sydney never holds; dinosaurs within 0.7 of her tire her as in PR 74. Three spell buttons in a row by the Word, at least 64 x 64, clear of the card and the wave bubble, and a small puff bar under each hero.
- **F5c, the challenge:** every dinosaur's Blight goes up by `squad_blight` (first guess 0.25) for each hero after Floppy, so two heroes or three face harder waves. Tune it and the numbers above with `tests/balance.gd`.
- **Library news:** "Sydney and Mariposa will come along on Forays, rescues and Clover Path!"

## Out of scope
Mini Dragons and new enemies (F8). New art or sounds. Hero levels. A second spell for Floppy.

## Saving
F5b: shape unchanged (`stay_home` stays in the save, unread). F5c: version 16 to 17. The battle's save gets `"squad"`, the hero ids it started with (replacing PR 74's `"helper"`); she joins only while no wave has been called, and a battle restored from a save or retried keeps its squad. The migration sets `"squad": ["floppy"]` on a saved battle and empties `stay_home`. Tests load version 15 and 16 saves with a battle under way: Floppy alone, waves, towers and Stardust unchanged.

## Done means
**F5b**
- [ ] With the Workshop and Library mended, all three come on every Foray and rescue; no stay-home tap; before it, Floppy and Gregory with Sydney's face pale.
- [ ] Prism Light and Frost Stomp are aimed: ring, landing circle, half speed, cancel spends nothing; they land where tapped, never beyond their range.
- [ ] Floppy's Word still goes off at once round her.
- [ ] Mariposa gives puff to the most tired hero in reach; Prism Light gives 40 puff and gets a dizzy hero up; no daze from Sydney.
- [ ] Pretend players in targets in Badger Hollow and every Foray tier, Gentle and Brave, with two heroes and with three; careful slow players still shut every portal 9 times in 10; with three, the middle time is at most a quarter shorter than with two.

**F5c**
- [ ] On Clover Path, Gregory and Sydney (once open) come; a tap on a hero then the ground sends them; other taps move Floppy; Gregory holds up to 2, Sydney none.
- [ ] Three aimed or shouted spells work as above; puff bars show; mending shows.
- [ ] Pretend players on Clover Path with two heroes and with three: good players win every battle and 60 to 90% with 3 stars; clumsy players win every battle, 10 to 50% with 3 stars, at most 1 retry; still players never win. Today's numbers and PR 74's are written in the PR.
- [ ] Save version 17 with a migration; older saves with a battle under way carry on unchanged.
- [ ] Offline. Project check and tests pass, with new tests for aiming and cancelling, the ranges, mending, Prism Light, the squad without stay-home, Gregory's grip on Clover Path, `squad_blight` and the old saves.

## Build prompts
Paste into a new Claude Code session, one at a time; F5c after F5b is merged.

> Build F5b: read `docs/CURRENT_SLICE.md`, then only the F5b files it lists. Run `tests/expedition_balance.gd` on `main` first and note the numbers. One pull request into `main` with screenshots of aiming and 3 to 6 iPad steps (aim, cancel, mend, offline). Keep `ROADMAP.md` closed. Finish with `slice-wrap`.

> Build F5c: read `docs/CURRENT_SLICE.md`, then only the F5c files it lists. Start from the branch `claude/relaxed-tesla-hn4rx3` (PR 74), brought up to date with `main`. Run `tests/balance.gd -- good` and `-- clumsy` first and note the numbers. One pull request into `main` with screenshots of three heroes on Clover Path and 3 to 6 iPad steps (pick and send, aim, close and reopen mid-battle, offline). Keep `ROADMAP.md` closed. Finish with `slice-wrap`.
