<!-- Kept from docs/CURRENT_SLICE.md on 2026-12-30, when the owner chose to build I1 (Mushy's Café) before F5b. Copy it back to docs/CURRENT_SLICE.md to build F5b. -->

# Current slice: Sydney joins the squad

Status: agreed by the owner on 2026-12-30. F5a (Forays and rescues) is built. **F5b (Clover Path) is next.**
Roadmap step: F5 of `docs/plans/2026-12-27-forays-steps.md`. One slice, two pull requests: **F5a** Forays and rescues, then **F5b** Clover Path.
Art: all in `art/sydney/` since 2026-12-30.

## Goal
Once Sydney's Workshop and Library is mended, Sydney and Mariposa come into every battle mode: Forays and rescues as a third hero who helps from far away, and Clover Path as a helper beside Floppy. Her spell is Prism Flash. A tap at the Portal Circle leaves her at home, and the game remembers it.

## Fits the game
- **Pillar and loop:** "These are my friends": build, then unlock. Takes the mended Workshop and Library from the Academy; gives a third hero to every battle mode.
- **Locked decisions:** 8 (her light goes through Mariposa, no wand), 9 (once open she stays open), 10, 11 (Clover Path stays a tower battle), 13, 16, 17 (save version up, migration, old-save test). None change.

## Files
Paths are under `project/`, apart from the first two.
1. `docs/plans/2026-12-30-sydney-joins.md`, read: the walk-through, numbers and art.
2. `tools/make_painted_art.py` (37 `CASTERS`, 147 `PUPPETS`, beside 996 and 1001), edit. `art/puppets/sydney/`, new: pieces cut from the four sheets in `art/sydney/` (`sydney-puppet-front`, `-back`, `-side`, `-heads`).
3. `data/heroes/sydney.tres`, new. `scripts/resources/hero_data.gd`, edit: `Skill.PRISM`, `skill_spread`, Partner group, `opens_with`.
4. `scripts/expedition/expedition.gd` (`use` 293, `_land` 323, `_step_hero` 350 to 380), edit: the PRISM spell and the partner ray (`partner_sent`).
5. `scripts/autoload/game_state.gd` (`_set_out` 250, save around 425, load around 470), `scripts/autoload/save_manager.gd` (5), `scripts/autoload/older_saves.gd` (after 91), edit.
6. `scripts/views/puppet_rig.gd` (`of`, 82), `scripts/expedition_world.gd` (270 to 340), `scripts/ui/expedition_hud.gd` (61, 150 to 180), edit.
7. `scripts/ui/portal_picker.gd` (from 33), `scripts/academy_world.gd` (`_open_portal` 621), `scripts/ui/debug_popup.gd` (18), `data/buildings/library.tres`, edit.
8. **F5b:** `scripts/grove/battle.gd` (`hero` 83 and 129, sparkles 588 to 608, `speak_word` 546 to 560, `to_save` 317), `scripts/grove/hero.gd`, `scripts/grove_world.gd` (taps 154 to 185, Floppy's view 100 to 145, the Word 401), `scripts/ui/hud.gd` (111), edit.
9. `tests/tests.gd` (3934 to 3990, 4234 to 4363), `tests/expedition_balance.gd` (13, 29, 121), `tests/balance.gd` (F5b), edit.

## What to know
- **`Catalog.heroes()` loads every file in `data/heroes/`.** Adding `sydney.tres` would put her in every Expedition and break the tests that expect two heroes. So `_set_out` uses a new `GameState.squad()`: every open hero not in `stay_home`, ordered by `number`. `heroes[0]` stays Floppy. Tests that mean today's pair ask for Floppy and Gregory by id.
- **Open:** `hero_open(hero)` is true when `opens_with` is empty or that building's stage is BUILT. Sydney's `opens_with = &"library"`.
- **Sydney** (first numbers, tune with pretend players): puff 70, 4.6 tiles/s, reach 5.0, power 9 every 1.2 s (14 made every trip too easy), pull 1.5, `steps_up = false`, throw `PITCH` with `battle/sparkle-prism.webp`, `number = 3`.
- **Mariposa** is part of Sydney, not a `Member`: no puff, no button, never bumped. Her ray: power 3 every 1.5 s at Sydney's target, picture `battle/mariposa.webp`. Don't touch `data/familiars/mariposa.tres`: that is the Prism Lumari kind for tower stones.
- **Prism Flash:** aims at the nearest dinosaur within `skill_reach` 5; every dinosaur within `skill_spread` 2 of it is dazed 3 s (the daze that exists, no new dinosaur state) and loses 15; waits 15 s; shout "FLASH!"; a sound the game already has. Cast frames from `art/spells/sydney/`; frame 6 starts as it lands (a test checks it).
- **Cutting the sheets:** the side sheet's magenta is already taken out. The heads sheet came larger than the others: scale its heads to match the side and front sheets. Pieces: front and back (head, body with wings, pinafore and tail, arms, legs); side (`side-head`, `side-head-shout`, `side-head-blink`, `side-body`, `side-skirt`, `side-wing`, `side-tail`, `side-arm`, `side-arm-open`, `side-leg`); `front-head-blink`, `front-head-laugh`.
- **The Portal Circle:** a row of three faces under the cards, for every mode. Floppy and Gregory can't be tapped away. Sydney: pale with a lock and "Joins when her Workshop and Library is mended", or lit ("Coming along") and pale ("Staying home") on a tap. At least 64 x 64. One-time hello (an id in `asked`): "Oh! The Workshop's finished! Mariposa and I can help from way back here. Sorry, I'm rambling again, aren't I?"
- **Library news** gets "Sydney and Mariposa will come along on Forays, rescues and Clover Path!" F5a says "on Forays and rescues!", so F5b puts in the longer line.
- **Test panel:** "Sydney joins now" mends the Workshop and Library.
- **HUD:** three portraits, bars and skills fit on the landscape iPad screen without covering Go Home or the Quest Book button.
- **Clover Path (F5b):** an optional `helper: Hero` in `Battle`, built from Sydney's `HeroData` when she is in `squad()`. She starts on a lookout beside the Ward Pylon, walks the same area as Floppy, never grips a dinosaur, has her own puff and sits dizzy when reached. A tap that starts on her picks her and the next tap sends her; every other tap moves Floppy. Her reach is scaled to the battle's tiles (Floppy 3.2 to 2.4, so about 3.75), power tuned with `tests/balance.gd`. Mariposa's ray as above. Prism Flash button beside the Word of TRUTH. Whether she comes is worked out when the battle is built, so battle saves don't change; a battle already under way carries on without her.

## What F5a left for F5b
- `GameState.squad()` says who comes, and `HeroData` has the partner and `skill_spread`. `PartnerView` draws Mariposa.
- `Expedition.can_use()` keeps Prism Flash pale until a dinosaur is in reach, so it is never wasted. Do the same on Clover Path.
- "FLASH!" shows over Sydney, not over the dinosaur, because the magic can land at the edge of the screen.
- Her puppet and spell frames are packed small to stay within 15 MB (14.97 on Heavy Breach). See `PUPPET_DETAILS` and `NARROW_SPELLS`.

## The owner's answers
All agreed on 2026-12-30: every battle mode, Clover Path too; Floppy and Gregory always go, Sydney too once open with a tap to leave her home; Prism Flash as above; Mariposa part of Sydney; numbers as above; the hello above and "FLASH!"; on Clover Path, tap her then tap where to go; two pull requests.

## Out of scope
Sydney walking at the Academy. The book of lost tactics. Mushy and picking three of four. F6, F7. Hero levels and traits. New sounds.

## Saving
Version up by one (16 if `main` is at 15). New key `stay_home` (hero ids, default empty), with a migration. Open comes from the Workshop and Library's saved stage; the hello uses `asked`. Tests load a version 15 save with and without the Workshop and Library mended, and one with a Clover Path battle under way.

## Done means
Ticked in F5a where it can be checked without an iPad.
- [x] Before the Workshop and Library is mended: today's heroes in every mode, and Sydney's face pale with what opens her.
- [x] After: the news line, a hello once, and she comes along. An older save with it mended has her open straight away.
- [x] A tap leaves her at home or brings her back, kept after closing the game. Floppy and Gregory always go. 64 x 64 at least.
- [x] In Forays and rescues, three portraits, bars and spell buttons fit without covering Go Home or the Quest Book button.
- [x] She walks smoothly from every side, outlined, Floppy's height, and sits dizzy when out of puff.
- [x] She reaches further than Floppy; Mariposa flies with her, sends a smaller ray and is never bumped.
- [x] Prism Flash plays her cast and dazzles the dinosaurs near its target for a few seconds; "FLASH!".
- [ ] On Clover Path she starts by the Ward Pylon, moves after a tap on her, never holds a dinosaur, and helps with sparkles, Mariposa and a Prism Flash button; other taps still move Floppy.
- [ ] A Clover Path battle already under way, and a version 15 save with one, carry on unchanged.
- [x] Locked until the Workshop and Library is built; `squad()` keeps Floppy first and leaves out `stay_home`.
- [x] Pretend players in targets in Badger Hollow and every Foray tier, Gentle and Brave, with and without her; careful slow players still shut every portal 9 times in 10; with her, the middle time is at most a quarter shorter.
- [ ] Clover Path's pretend players in targets with and without her; Gentle careful players still win; the share with 3 stars rises by at most a quarter.
- [x] Save version up with a migration and old-save tests. Picture memory on Heavy Breach with her within 15 MB of today.
- [ ] Offline. Project check and tests pass, with new tests for opening, squad, staying home, Prism Flash, Mariposa, the HUD and Clover Path.
