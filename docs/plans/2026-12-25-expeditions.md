# Expeditions: technical spec

**Goal:** a short hero-squad mission she can play from the Academy, start to finish. Floppy and Gregory light five lanterns through the woods, open a hideout and bring the Badger family home.

This is the first slice of the hero-squad design. It covers the core loop, not the whole battle system.

## What she does

1. At the Portal Circle she taps **Rescue a family**.
2. She taps the ground, and Floppy and Gregory walk there together. They attack by themselves, even while walking.
3. Dinosaurs wake when the heroes come near. A circle on the ground shows where each one is about to bump.
4. Standing by a lantern for 4 seconds lights it. That gives back half of everyone's puff and marks where the squad starts again.
5. Two crates along the way hold building materials.
6. When all five lanterns are lit, the hideout opens. The family follows the lights home.
7. She gets Bricks and materials, names the family, and finds them strolling about the Academy.

There is no clock, and nothing she finds is ever lost.

## In this slice, and later

| In this slice | Later |
| --- | --- |
| Floppy and Gregory | Sydney, Mushy and Lumari helper groups |
| One rescue map with five lanterns, two crates and a hideout | Portal missions, a region map and Sieges at the gate |
| One skill for each hero | Charms, treats, levels and traits |
| Pip-Raptors, Stomposaurs and Shellbacks | Thornbacks and Ember |
| Stomp Stone and Thorn Timber, wanted by orders | Crafting and small buildings that use materials |
| Clover Path stays as it is | Clover Path becomes the first Siege |

## Controls

| Touch | What happens |
| --- | --- |
| Tap the ground | Everyone goes there |
| Tap a dinosaur | Everyone helps with that one |
| Tap a portrait, then the ground | Only that hero goes. Tap the portrait again to gather up |
| Tap a skill button | Dinosaurs nearby stop straight away, and the spell works half a second later as the magic lands. No aiming |
| Tap the gear | Gentle or Brave dinosaurs, whether Gregory uses his skill by himself, and the way home |

Every button is at least 64 units wide and tall. The battle waits while a menu is open.

## Rules and first numbers

Distances are in tiles, and times in seconds. All of these live in data files, so they can change without touching code.

| Hero | Puff | Speed | Reach | Power | Every | Skill | Wait |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Floppy | 100 | 5.0 | 3.2 | 9 | 0.6 | Word of TRUTH: pushes back everyone within 2.8 | 14 |
| Gregory | 190 | 4.2 | 1.6 | 12 | 0.9 | Frost Stomp: everyone within 2.8 stops for 3 | 16 |

| Dinosaur | Blight | Speed | Bump | Warning | Circle |
| --- | --- | --- | --- | --- | --- |
| Pip-Raptor | 70 | 2.6 | 12 | 1.1 | 1.0 |
| Stomposaur | 220 | 1.6 | 22 | 1.5 | 1.6 |
| Shellback | 320 | 1.2 | 18 | 1.6 | 1.9 |

- **Waking:** a hero within 5 tiles wakes a dinosaur, and its whole group with it.
- **Choosing:** dinosaurs go to Gregory first, because he counts as closer than he is.
- **Turns:** only two dinosaurs prepare a bump at once. Without this they pile onto one spot.
- **Gentle is the starting setting.** Bumps take 40% less puff.
- **Dizzy:** a hero out of puff sits down, and gets up once the dinosaurs nearby are gone.
- **Everyone dizzy:** the squad starts again at the last lantern, rested. Beaten dinosaurs stay beaten.
- **Catching breath:** when nobody is chasing them, heroes get back a tenth of their puff each second.

## How it is built

The rules sit in one file with no drawing in it, like `Battle` and `Academy`. Pretend players can then test every change.

| File | What it does |
| --- | --- |
| `scripts/expedition/expedition.gd` | The rules: heroes, dinosaurs, lanterns, crates, the hideout, starting again and saving |
| `scripts/expedition_world.gd`, `scenes/expedition_world.tscn` | Turns taps into orders, and shows what the rules say happened |
| `scripts/resources/hero_data.gd`, `data/heroes/` | One file for each hero |
| `scripts/resources/expedition_data.gd`, `data/expeditions/` | One file for each map: its letters, its family and what it pays |
| `scripts/resources/enemy_data.gd` | Gains an Expeditions group: blight, speed, bump, warning and circle |
| `scripts/ui/expedition_hud.gd` | Portraits, skill buttons, the lantern count and the gear |
| `scripts/views/` | `HeroView`, `BeastView` and `StopView` |
| `tests/expedition_balance.tscn` | Pretend players, to see how hard a map is |

**Already there and used again:** `Walker` for finding the way, `GroundView` and its shader for the ground, `FollowCamera`, `FloppyView`, `PosedSprite`, the crumbling shader, sounds, popups and hints.

### A map in letters

One letter for each tile, like the Academy's map. A new map is a new file, with no code.

| Letter | Meaning | Letter | Meaning |
| --- | --- | --- | --- |
| `.` | Grass | `S` | Where the squad starts |
| `:` | Path | `L` | Lantern |
| `~` | Water | `C` | Supply crate |
| `T` | Tree | `H` | Hideout |
| `o` | Boulder | `p` `s` `k` | Pip-Raptor, Stomposaur, Shellback |
| `b` | Bush | | |

The ground under a thing is the same as the tile on its left. Lanterns count from left to right. A dinosaur belongs to the nearest lantern or hideout, and wakes with that group.

### What the rules announce

`dinosaur_woke`, `sparkle_sent`, `warned`, `bumped`, `beaten`, `skill_used`, `skill_landed`, `hero_dizzy`, `hero_up`, `lantern_lit`, `crate_opened`, `started_again` and `ended`. The scene listens and draws. It never decides anything.

## Saving

`save_version` goes from 7 to 8. Four things are new:

| Field | What it holds |
| --- | --- |
| `expedition` | A mission in progress: the map, lanterns lit, crates opened and dinosaurs beaten |
| `rescued` | Families who live at the Academy |
| `gentle` | True unless she chooses Brave |
| `helps_themselves` | True unless she turns off Gregory using his skill by himself |

- **An older save** gets no mission, no families and the gentle setting. Everything else stays as it was.
- **Closing the game in a mission** brings her back to the last lantern she lit.
- **Crates pay straight away,** so closing the game loses nothing.
- **A muddled save** keeps what makes sense and leaves out the rest, as now.

## What it pays

| When | What |
| --- | --- |
| Rescuing the family the first time | 30 Bricks, and the family |
| Playing the map again | 10 Bricks |
| The two crates, every time | 2 Stomp Stones and 2 Thorn Timbers |
| Each dinosaur beaten | Sometimes a Dino Pebble, as often as in a battle |

Friends start asking for the new materials in orders once the first family is home, so they are useful from the first day.

## Tests

- Every hero, map and dinosaur file is complete, and each map can be walked from start to hideout.
- Tapping moves everyone, and a chosen hero goes alone.
- Heroes attack while they walk.
- A warned circle only bumps those still inside it.
- Never more than two dinosaurs prepare a bump.
- Both skills do what they say, and wait their time.
- Lighting a lantern gives back puff and becomes the place to start again.
- The hideout stays shut until every lantern is lit.
- Rewards are paid once, and a replay pays less.
- A version 7 save loads. A mission in progress comes back.
- **Pretend players:** one who moves everyone as a group and reacts slowly should finish every time on gentle, in 1.5 to 3 minutes.

## Done means

- The project check, all tests and the web build pass.
- A mission plays from the Academy and back in a real browser at iPad size, by touch, with the network off.
- `ROADMAP.md` says what is finished and how mature it is.
- The owner tries it on the iPad. Only they can check how it feels and how fast it runs there.

## Choices worth knowing

- **It is added beside Clover Path,** and replaces nothing.
- **The badgers are a suggestion.** Their name is asked for, and changing the animal means changing three pictures.
- **Lighting the lanterns shows the family the way home.** That is why all five matter.
