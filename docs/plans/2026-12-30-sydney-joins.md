# Sydney joins the squad

> **2026-12-31:** F5a is built (PR 71). Everything here about Clover Path, Prism Flash, the stay-home tap and Mariposa's ray is replaced by [`docs/CURRENT_SLICE.md`](../CURRENT_SLICE.md) (F5b and F5c).

Status: agreed by the owner on 2026-12-30, with the defaults at the end. Roadmap step: F5 of [the Forays steps](2026-12-27-forays-steps.md). Size: two pull requests in one slice: **F5a** Forays and rescues, then **F5b** Clover Path. Save version up by one (16 if `main` is still at 15). Art: all in the repository since 2026-12-30.

## Why

Since the Workshop and Library can be mended, the story says Sydney joins the squad there, and the game doesn't do it yet. Mending her building only adds Glow Gears and Stardust. The game spine puts it in chapter 1: "dorms, Greenhouse, Workshop and Library, which brings Sydney into the squad". The Forays plan names her as the long-range friend who helps from behind Floppy and Gregory.

Why now: F3 and F4 are built (PRs 65 and 68), so Forays are where materials come from, and they are about to be played a lot. A third hero gives the same clearings a new way to play. All her art is in the repository since 2026-12-30: four puppet sheets and a portrait, beside her walking pictures, dizzy picture and Prism Flash frames from 2026-12-26. F5 depends only on F2, and touches no file that G4 owns apart from the save version, so it can run before G4. The alternative next step is G4, paths and ground, which has no brief yet and changes the save too.

## Spine

1. **Pillar:** "These are my friends" and "The Academy is my place, and everything I do helps it." Mending a building brings a friend into every battle.
2. **Loop step:** build, then unlock. Then defend and rescue with her.
3. **Takes from:** the Academy: Sydney's Workshop and Library, mended (already saved as the building's stage).
4. **Gives to:** Forays, rescues and Clover Path: a third hero and a third spell, so every battle mode plays in a new way.
5. **Story:** chapter 1. No new Quest Book task. The book of lost tactics she finds in the Library is not in this slice.
6. **Where she finds it:** the Workshop and Library's news when it is mended, then a row of faces on the Portal Circle's popup, then the squad in every Foray, rescue and Clover Path battle.
7. **Decisions:** 8 (no wands: her light goes through Mariposa), 9 (once open she stays open), 10, 11 (Clover Path stays a tower battle; she helps the towers, she isn't one), 13, 16 and 17 (a save change, with a migration and an old-save test). It changes none of them.

## What she can do

1. Before the Workshop and Library is mended, the Portal Circle shows a row of faces under the cards: Floppy and Gregory lit, Sydney pale with a small lock and "Joins when her Workshop and Library is mended". Every battle mode has its heroes of today.
2. She mends the Workshop and Library. Its news adds: "Sydney and Mariposa will come along on Forays, rescues and Clover Path!"
3. The next time she opens the Portal Circle, Sydney says hello once: "Oh! The Workshop's finished! Mariposa and I can help from way back here. Sorry, I'm rambling again, aren't I?"
4. Sydney's face is lit and marked as coming. A tap on it leaves her at home (her face goes pale with "Staying home"), and another tap brings her again. Floppy's and Gregory's faces can't be tapped away. The game remembers the choice.
5. In a Foray or a rescue, three heroes arrive. Along the bottom are three portraits with puff bars and three spell buttons.
6. Sydney walks as a puppet, the same height as Floppy, and sends prism sparkles from further away than the others. Mariposa flies beside her and sends a smaller ray of her own every so often at the same dinosaur.
7. She has the least puff. If a dinosaur reaches her she soon sits down dizzy, and gets up like the others.
8. She taps Sydney's spell button, **Prism Flash**. Sydney casts with her painted frames, the magic lands on the nearest dinosaur in reach, and every dinosaur close to it is dazzled for a few seconds: they stop and blink. "FLASH!" shows as the spell lands.
9. Going home, a retreat, or closing the game keep everything found, as today. An unfinished rescue goes on with whoever is in the squad now.
10. **On Clover Path (F5b):** Sydney starts on a lookout beside the Ward Pylon. Floppy still goes where she is tapped and holds dinosaurs, as today. A tap on Sydney picks her, and the next tap on the ground sends her there, inside the same area Floppy can walk; any other tap moves Floppy. Sydney never holds a dinosaur. She sends sparkles from her long reach, Mariposa adds her ray, and a Prism Flash button sits beside the Word of TRUTH button. If a dinosaur reaches her she sits dizzy for a moment, as Floppy does. A battle already started before she opened carries on without her and she joins the next one.

## First numbers

For the pretend players to tune. Floppy and Gregory are there to compare.

| | Puff | Speed (tiles/s) | Reach (tiles) | Power | Every (s) | Pull |
| --- | --- | --- | --- | --- | --- | --- |
| Floppy (today) | 100 | 5.0 | 3.2 | 9 | 0.6 | 1.0 |
| Gregory (today) | 190 | 4.2 | 1.6 | 12 | 0.9 | 0.45 |
| **Sydney** | 70 | 4.6 | 5.0 | 14 | 1.2 | 1.5 |
| **Mariposa's ray** | | | 5.0, Sydney's target | 5 | 1.5 | |

**Clover Path** uses the same file. Its tiles are smaller (Floppy's reach there is 2.4), so the coding session scales her reach by the same share (Floppy 3.2 in Expeditions to 2.4 on Clover Path gives Sydney about 3.75) and tunes power with the battle's pretend players.

**Prism Flash:** reach 5 tiles to the target; dazzles every dinosaur within 2 tiles of it for 3 seconds; power 15 on each; waits 15 seconds. A higher `pull` makes dinosaurs less keen to walk to her, so Gregory and Floppy stay in front.

## What is touched

Paths are under `project/` unless they start with `art/` or `tools/`.

- **Art, before code:** cut the two sheets `art/sydney/sydney-puppet-front.webp` and `sydney-puppet-back.webp` into pieces in `art/puppets/sydney/`, named as Gregory's are (`front-head`, `front-body`, `front-arm`, `front-leg-left`, `front-leg-right`, `back-head`, `back-body`, `back-arm`, `back-leg`). Wings, pinafore and tail stay part of the body. Cut the side sheet and the heads sheet the same way (see Art needed). Pack her in `tools/make_painted_art.py`: `PUPPETS` (147), `CASTERS` (37, from `art/spells/sydney/`), `puppets/sydney-dizzy` from `art/sydney/dizzy.webp` (beside 996), `ui/face-sydney` from `art/sydney/sydney-portrait.webp` (beside 1001), and the skill button from `art/battle/skills/prism-flash.webp`. The throw is `battle/sparkle-prism.webp`, and Mariposa is `battle/mariposa.webp`, both already packed.
- **New:** `data/heroes/sydney.tres` (`number = 3`), `data/puppets/sydney.tres` (made by the script).
- `scripts/resources/hero_data.gd`: `Skill.PRISM`; `skill_spread` (tiles around the target that a spell reaches, 0 for today's spells); a Partner group (`partner_picture`, `partner_power`, `partner_every_sec`, `partner_size`); `opens_with: StringName` (a building id, empty for always open).
- `scripts/expedition/expedition.gd`: `use()` (293) and `_land()` (323): a PRISM spell aims at the nearest dinosaur within `skill_reach` and reaches every dinosaur within `skill_spread` of it, with the daze dinosaurs already have; no new dinosaur state. `_step_hero()` (350 to 380): a partner sends its own ray at the hero's target on its own countdown, through a new signal `partner_sent(hero, beast)`. Mariposa is not a `Member`: no puff, no button, never bumped.
- `scripts/autoload/game_state.gd`: `stay_home: Array[StringName]`; `hero_open(hero)` (true when `opens_with` is empty or that building is BUILT); `squad()` (every open hero not in `stay_home`, ordered by `number`, so `heroes[0]` is always Floppy); `_set_out()` (250) uses `squad()` instead of `Catalog.heroes()`; save and load (around 425 and 470).
- `scripts/autoload/save_manager.gd` (5) and `scripts/autoload/older_saves.gd` (after 91): one version up, adding `stay_home = []`.
- `scripts/views/puppet_rig.gd` (`of()`, 82): a rig for Sydney. `HeroPose`: she uses the `PITCH` throw, so no new movement.
- `scripts/expedition_world.gd` (270 to 340): her view, spells and Mariposa beside her (a sprite that follows a little behind and above her, and a small `MagicBolt` for each `partner_sent`).
- `scripts/ui/expedition_hud.gd` (61, 150 to 180): three portraits and three skills fit on the iPad's landscape screen.
- `scripts/ui/portal_picker.gd` (from 33) and `scripts/academy_world.gd` (`_open_portal`, 621): the row of faces, the tap to leave Sydney at home, the one-time hello (an id in `asked`).
- `data/buildings/library.tres`: the line added to `news`.
- **Clover Path (F5b):** `scripts/grove/battle.gd` (one `hero` at 83 and 129 today): an optional `helper: Hero` built from Sydney's `HeroData` when she is in `GameState.squad()`, sending sparkles (beside the hero's at 588 to 608), Mariposa's ray, and `prism_flash()` beside `speak_word()` (546 to 560). `scripts/grove/hero.gd`: a helper uses the same walking area, with no grip on dinosaurs and her own puff. `scripts/grove_world.gd` (taps at 154 to 185, Floppy's view at 100 to 145, the Word at 401): her view, Mariposa, picking her with a tap, and the Prism Flash effect. `scripts/ui/hud.gd` (the Word button, 111): a Prism Flash button beside it. Whether she comes is worked out while no wave has been called; the battle's save then keeps it in a new `"helper"` key (save version 17), because a reload rebuilds the battle. See `docs/CURRENT_SLICE.md` (F5b, 2026-12-31).
- `scripts/ui/debug_popup.gd` (`ACADEMY_CHOICES`, 18): "Sydney joins now", which mends the Workshop and Library, so the owner can try her quickly.
- **Tests:** `tests/tests.gd` (heroes, 3934 to 3990; Forays, 4234 to 4363), `tests/expedition_balance.gd` (13, 29, 121) and, for F5b, `tests/balance.gd` (Clover Path's pretend players). Tests that mean "the two heroes of today" ask for them by id. `Catalog.heroes()` stays the list of every hero file.
- **Saving:** version up by one. New key `stay_home`, a list of hero ids, empty by default. Whether she is open comes from the Workshop and Library's stage, which is already saved. The hello uses `asked`, which is already saved. Tests load a version 15 save with the Workshop and Library mended (Sydney open and coming) and one without (locked).

## Done means

On the iPad:

1. Before the Workshop and Library is mended, every battle mode has only today's heroes, and the Portal Circle shows Sydney's face pale with what opens her.
2. Once it is mended, its news says Sydney will come along, she says hello once at the Portal Circle, and she comes on the next Foray or rescue. An older save with it already mended has her open straight away.
3. A tap on her face leaves her at home, and another brings her back. The choice is kept after closing and opening the game. Floppy and Gregory always go. Every face and button is at least 64 x 64.
4. In Forays and rescues with Sydney along, three portraits, puff bars and spell buttons fit along the bottom without covering each other, Go Home or the Quest Book button.
5. Sydney walks smoothly from the side, front and back, outlined, the same height as Floppy, and sits dizzy when out of puff.
6. She sends sparkles from further away than Floppy, and Mariposa flies beside her and sends a smaller ray at the same dinosaur. Mariposa is never bumped.
7. Prism Flash plays her painted cast, lands on a dinosaur ahead, and dazzles the dinosaurs near it for a few seconds; "FLASH!" shows as it lands.
8. On Clover Path she starts by the Ward Pylon, goes where she is sent after a tap on her, never holds a dinosaur, and helps with sparkles, Mariposa's ray and a Prism Flash button beside the Word of TRUTH. Taps that don't start on her still move Floppy.
9. A Clover Path battle already started carries on as it was, and a version 15 save with a battle in it opens unchanged.
10. Offline, by touch. A version 15 save opens with nothing lost, and an unfinished rescue goes on.

In the coding session:

11. Sydney is locked until the Workshop and Library is built, and open after. `squad()` keeps Floppy first and Sydney last, and leaves out anyone in `stay_home`. Her reach is longer than any dinosaur's bump distance.
12. Pretend players stay in their targets in Badger Hollow and on every Foray tier, Gentle and Brave, with and without Sydney. Gentle careful and slow players still shut every portal at least 9 times in 10. With her, the middle time is no more than a quarter shorter than without.
13. Clover Path's pretend players stay in their targets with and without her: Gentle careful players still win, and the share who earn 3 stars rises by no more than a quarter.
14. Save version up by one with a migration, and tests for a version 15 save with and without the Workshop and Library mended. Picture memory on Heavy Breach with Sydney stays within 15 MB of Heavy Breach today.
15. Project check and tests pass, with new tests for opening, the squad, staying home, Prism Flash's spread, Mariposa's ray, the HUD with three heroes, and Sydney on Clover Path.

## Art needed

All in the repository as of 2026-12-30: her walking pictures and dizzy picture, portrait, Prism Flash cast and magic (`art/spells/sydney/`), the Prism Flash button, the prism sparkle, Mariposa, and four puppet sheets in `art/sydney/`:

- `sydney-puppet-front.webp` and `sydney-puppet-back.webp`: head, body (with wings, pinafore and tail), arms and legs.
- `sydney-puppet-side.webp` (magenta taken out): `side-head`, `side-head-shout`, `side-body`, `side-skirt`, `side-wing`, `side-tail`, `side-arm`, `side-arm-open`, `side-leg`. The skirt, wing and tail are separate pieces, as Floppy's skirt and tail are.
- `sydney-puppet-heads.webp`: `side-head-blink`, `front-head-blink`, `front-head-laugh`. These came at a larger size than the other sheets, so scale them to match the heads on the side and front sheets when cutting.

Cut every piece to `art/puppets/sydney/` with those names before packing.

## Not in this slice

- Sydney at the Academy as a walking puppet (she stays the Workshop and Library's keeper).
- The book of lost tactics she finds in the Library.
- Mushy joining, and choosing which three go.
- Pylons in a rescue (F6). Clover Path as the finale (F7). Hero levels and traits.
- New sounds: Prism Flash uses a sound the game already has.

## For the owner to decide

| # | Question | If nothing is said |
| --- | --- | --- |
| 1 | Who goes along? | Floppy and Gregory always; Sydney too once open, with a tap at the Portal Circle to leave her at home, remembered |
| 2 | What does Prism Flash do? | Lands on the nearest dinosaur up to 5 tiles away and dazzles every dinosaur within 2 tiles of it for 3 seconds, with a little power |
| 3 | Is Mariposa a hero of her own? | No: she flies with Sydney, has no puff bar or button, and is never bumped |
| 4 | The first numbers | As in the table above |
| 5 | Sydney's hello and the spell's shout | The hello in step 3, and "FLASH!" |
| 6 | How does she move on Clover Path? | Tap her, then tap where to go; any other tap moves Floppy |
| 7 | One slice or two? | One slice in two pull requests: F5a (Forays and rescues), then F5b (Clover Path) |

## What the owner answered

| Question | Answer (2026-12-30) |
| --- | --- |
| Where can she come? | Every battle mode, Clover Path too |
| Is the art ready? | Yes: side sheet and the three heads were added to `art/sydney/` |
| Questions 1 to 7 above | Agreed as written, with her hello and "FLASH!" |
