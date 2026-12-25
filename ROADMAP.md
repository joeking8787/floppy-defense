# Roadmap

The one list of what the game can do and how far along each part is. **Update it in the same pull request as the feature.**

Last updated: 2026-12-25

## Locked decisions

Settled by the owner. Don't reopen one in passing: changing it takes what the last column says.

| Date | Decision | Why | What it takes to change it |
| --- | --- | --- | --- |
| 2026-12-23 | **Godot 4, exported for the web** and played offline on the iPad | One engine for battles, town building and the RPG to come | The owner's word, and a plan for rebuilding what exists and carrying saves over |
| 2026-12-24 | **Painted storybook art** with smooth (`Linear`) filtering, set once in `project.godot` | The owner compared it with pixel art and chose it for the whole game. The pixel art is gone | The owner's word after seeing both looks side by side in the game, and new art for everything on screen |
| 2026-12-25 | **Town building is the heart, and battles feed it** | Building is the part she enjoys most. Battles bring home what the Academy grows with: Bricks, materials and families | The owner's word, after watching her play |
| 2026-12-23 | **Upgrades come only from active play.** Nothing pays Stardust or eggs while the game is closed or between waves, and the Academy's timers stop while it is closed | The owner asked for it: upgrades should be earned, not waited for | The owner's word |

## Where things stand

- **Floppy Tales: Garland Academy** (called Familiars until 2026-12-24; the creatures are still Familiars) is the Godot game in `project/`, built one slice at a time and published at `/floppy-defense/`. The old address, `/floppy-defense/familiars/`, leads there (`web_template/familiars/`).
- The battle is **Clover Path**, the first of nine planned maps. She hatches unnamed Lumari on tower stones, grows them through three tiers with Stardust, and calls five waves when she is ready. Floppy goes where she is tapped and holds a dinosaur in her way until she is out of puff. Lights left in the Glow Lantern are worth up to 3 stars, and stars pay Bricks. If it goes out she tries the same wave again. In some waves Glow Weather drops wishing stars that make a tower shimmer. The plan is `docs/plans/2026-12-24-new-battle.md`.
- **Expeditions** are the second kind of battle: Floppy and Gregory walk through Badger Hollow as a squad, light five lanterns and bring a family home to the Academy. The way in is the Portal Circle. The rules are in `scripts/expedition/expedition.gd` and the plan is `docs/plans/2026-12-25-expeditions.md`. Clover Path will become the first Siege.
- **Every battle starts fresh.** What lasts belongs to the heroes and the Academy. Lumari from older saves are friends in the Lumari Book.
- Prism Lumari can be invited at the Observatory once Clover Path is won. Built but not met yet: Frost and Sunbeam Lumari, Floppy's skills, Shellbacks, Thornbacks and the Dragon. The test panel (three quick taps on the Stardust total) opens the Lumari and the skills.
- Beside it is **Garland Academy**: a map to walk, garden beds, Mushy's Café, orders, five buildings to rebuild, six garden plots to decorate, and the Portal Circle to the battle. Dinosaurs drop Dino Pebbles for it. Stars from orders raise the Academy to level 3, which opens more buildings. Once rebuilt, the Workshop adds Stardust and the Greenhouse adds a light to every new battle. The design and what is left are in `docs/plans/2026-12-24-academy.md`.
- The older Phaser game and the first lane game are gone from `main`. They are in Git history (`763a7b7`) if a number or a rule is ever needed.

## How mature is it?

| Level | What it means |
| --- | --- |
| **5. Settled** | Played on the iPad, adjusted after that, and tested |
| **4. Complete** | Plays from start to finish, is saved and tested, and has its painted art. Waiting for the owner's verdict on the iPad |
| **3. First version** | Playable in the live game, with parts still missing |
| **2. Built, not reachable** | The code works and is tested, but she can't meet it in the game yet |
| **1. Ready to build** | Designed, and its art is painted. No code |
| **0. Idea** | Not designed in detail |

Nothing is marked 5 until the owner says so.

## The Academy: building the town

| Feature | Level | What is there | What is missing |
| --- | --- | --- | --- |
| Walking the map | 4 | Tap, hold or joystick, and the whole map | |
| Growing | 4 | Glow Moss, Star Sap | More crops |
| Making | 4 | Moss Muffins at the Café, Glow Gear at the Workshop | More recipes |
| Orders | 4 | Three at a time, swapping, Bricks and stars | |
| Rebuilding | 3 | Five buildings, Academy levels 1 to 3 | Mill, Meadow, Owl Post, Senior Dorm, Alchemy Shop, Market, cottage, west bridge |
| Garden plots | 3 | Six plots, six decorations | Decorating anywhere |
| Students | 3 | Stroll, wave and have something on their mind | Friendship, wishes, their own stories |
| Rescued families | 3 | The Badgers move in after their Expedition, with a name she gives | A home to choose, wishes, more families |
| Decorate Anywhere | 0 | [Designed](https://claude.ai/artifact/WoXwX8V9TdLiDH5mPiwq3H) as the next Academy slice | Icons, code |
| Inside the Cozy Nook | 0 | In the same design | Furniture art, code |

## Expeditions: the hero squad

The plan is [docs/plans/2026-12-25-expeditions.md](docs/plans/2026-12-25-expeditions.md).

| Feature | Level | What is there | What is missing |
| --- | --- | --- | --- |
| The rescue mission | 4 | Badger Hollow: five lanterns, two crates, a hideout, starting again at the last lantern | More maps, each with one new idea |
| Moving the squad | 4 | Everyone together, one hero alone, or everyone on one dinosaur | Dragging from a hero to a place |
| Heroes | 3 | Floppy and Gregory, one skill each | Sydney (her walking art is painted), Mushy |
| Spell-casting animations | 1 | Nine casting and nine magic pictures each for Floppy, Gregory, Sydney and Mushy, and three each for Twinkle, Grizzla and Mariposa | Code |
| Dinosaurs that chase and bump | 3 | Pip-Raptor, Stomposaur, Shellback, with warning circles | Thornback, Ember |
| Gentle and Brave | 4 | In the Expedition's menu, gentle at first | |
| Building materials | 3 | Stomp Stone and Thorn Timber, wanted by orders | Shell Tile, Ember Glass (painted), things to build with them |
| Portal missions | 1 | The Blight portal and brambles are painted | Code |
| Lumari helper groups | 0 | In the design | Code |
| Charms and treats | 1 | Six charms and three treats are painted | Code |
| Hero levels and traits | 1 | Six trait pictures are painted | Code |
| Region map | 1 | The Woodland map and four markers are painted | Code |
| Hedgehog and owl families | 1 | Painted | Maps for them |

## Defending: Clover Path and Sieges

| Feature | Level | What is there | What is missing |
| --- | --- | --- | --- |
| Clover Path | 4 | Five waves she calls, up to three stars, trying a wave again | |
| Lumari on tower stones | 3 | Star and Prism, three tiers, glows and shimmers | |
| Glow Weather | 4 | Three weathers with wishing stars | |
| Frost and Sunbeam Lumari | 2 | Work in the test panel | A way to invite them |
| Floppy's three battle skills | 2 | Work in the test panel | A way to learn them |
| Shellbacks, Thornbacks and Ember | 2 | Work and are tested | A map that sends them |
| The Siege at the gate | 1 | The gate and its bell are painted | Code. Clover Path becomes the first one |

## Everything underneath

| Feature | Level | What is there |
| --- | --- | --- |
| Playing offline | 4 | Works with no internet after the first visit |
| Saving | 4 | Version 8, with older saves brought up to date |
| Painted art | 4 | Everything on screen. Packed by two scripts, which also outline the characters and soften the battle maps |
| Automatic checks | 4 | Every file loads, 88 tests, pretend players for battles and Expeditions |
| Sound effects | 3 | Sixteen effects, no music |

## Done

| Date | What |
| --- | --- |
| 2026-12-25 | Characters stand out: outlines, firmer shadows and calmer maps |
| 2026-12-25 | Expeditions, first slice: Badger Hollow with Floppy and Gregory |
| 2026-12-25 | 90 pictures for Expeditions and Sieges |
| 2026-12-25 | Gregory, Mushy and Headmistress Olivia repainted |
| 2026-12-24 | Garland Academy, parts 1 and 2 |
| 2026-12-24 | Clover Path, and painted art for the whole game |

## Next

1. The owner plays Badger Hollow on the iPad. If it isn't asked for again, fix that before adding more.
2. **Decorate Anywhere**, the part of the game she enjoys most.
3. A second rescue with a new idea, and the first portal mission.
4. Sydney joins the squad, with the first Lumari helper group.
