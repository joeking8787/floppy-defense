# Roadmap

The one list of what the game can do and how far along each part is. What the game is meant to be is in [the game spine](docs/GAME_SPINE.md). **Update it in the same pull request as the feature.**

Last updated: 2026-12-26

## Locked decisions

Decisions the owner has made. A build may not undo one without the owner's word; change a row only in a PR that says so. Dates are in 2026.

| # | Decision | Why | Decided |
| --- | --- | --- | --- |
| 1 | Godot 4, exported as an offline web app for iPad Safari (gl_compatibility, Thread Support off, landscape), published on GitHub Pages | Works offline on her iPad with no app store | Dec 23 |
| 2 | Hosting stays on GitHub Pages; the Cloudflare move is shelved | A working game comes first | Dec 24 |
| 3 | Painted storybook art with smooth (`Linear`) filtering, set once in `project.godot`; characters outlined and battle and mission maps calmed so characters stand out | Matches the books; owner picked "Outline and calmer map" | Dec 24 |
| 4 | Town building is the heart; battles and rescues feed it | The player loves the Academy build most | Dec 25 |
| 5 | The Academy is the home base; every mode is reached from a place on its map | Nothing hidden behind shortcuts | Dec 25 |
| 6 | One story spine (`docs/GAME_SPINE.md`); every spec has a Spine section | Keeps every slice tied to the whole game | Dec 25 |
| 7 | Active play only: nothing is earned or progresses while the game is closed; timers run only while it's open; nothing pays Stardust for waiting between waves | No waiting or nagging | Dec 24 |
| 8 | Gentle, never cruel: dinosaurs crumble into dust; no blood, injury or wands; gentle difficulty by default; a loss keeps progress and allows a retry | Made for an 8-year-old | Dec 23 |
| 9 | Nothing she owns is ever taken away: the heroes' own Lumari, friends named in older saves, Book pages, families, buildings. Lumari on tower stones and their shimmers were never hers to keep: they last one battle | Losing a favourite causes real upset, and every battle starts fresh | Dec 25 |
| 10 | Enemies are Blight-maddened dinosaurs, with Dragons as the big bosses; Floppy, the squad and the Lumari beat them | Owner's choice for the game | Dec 23 |
| 11 | Battles are tower defence on Clover Path: a Stardust purse per battle, Lumari hatched on tower stones, up to 3 stars; nests, eggs and levels removed | The approved new battle loop | Dec 24 |
| 12 | Lumari on tower stones have no names and go home after each battle. The Book keeps the kinds, glows and shimmers she has found, and her named friends from older saves. Bricks are the Academy's money; Stardust stays inside a battle | The owner chose "Keep battles as they are"; one clear job per currency | Dec 25 |
| 13 | Expeditions are hero-squad rescue missions that bring a named family to live at the Academy | Gives battles a reason that feeds the town | Dec 25 |
| 14 | The player names things: rescued families and dorms, but not the Lumari in battles | Ownership is what she loves | Dec 23 |
| 15 | Story docs may live in the public repo (lore sheet, dossier) so code sessions can always read them; `docs/story-dossier.md` wins on lore, and `docs/game-lore-sheet.md` is its short version for the game | Owner is fine with them being public, and wants one source of truth | Dec 25 |
| 16 | Single player and offline: no network calls after the first visit, no accounts, no ads, no paid currency, no timers to skip | Safe and calm for a child | Dec 23 |
| 17 | Saves survive updates: every shape change gets a save_version bump, a migration and an old-save test | Her progress must never be lost | Dec 23 |
| 18 | Three saved games, side by side. Continue opens the last one played, at the Academy; New Game takes a free place, and only replaces a game after a clear warning | A tap on New Game must not cost her an Academy | Dec 26 |
| 19 | The main menu shows one place by two lights: day from 6am and twilight from 6pm by the iPad's clock. Both paintings line up exactly | The owner asked for it | Dec 26 |

Two rows take more than the owner's word to change. **Row 1** also needs a plan for rebuilding what exists and carrying saves over. **Row 3** also needs both looks side by side in the game, and new art for everything on screen.

## Phases

- **Phase 1 (now), town building:** Garland Academy is the heart of the game. Rebuild and decorate it, the Cozy Nook, habitats, gathering, the lost anti-Dragon tactics.
- **Phase 2, battles that feed the town:** Expeditions and Sieges are how she fetches Bricks, materials and families for the Academy. A new battle feature should bring something home. Still to come: maps 1 to 3 with a map screen, the Dragon, Mushy's spore bomb and lasting skills for Floppy; then opening Lumari kinds and Gregory at the Academy, with a fourth tier; then the snow and marsh maps.
- **Phase 3, RPG:** walk around as the characters, befriend and quest, explore, Dragon mega-bosses.

The first slices of phases 1 and 2 are in the game. [The game spine](docs/GAME_SPINE.md) tells the same journey as chapters of the story.

## Where things stand

- **Floppy Tales: Garland Academy** (called Familiars until 2026-12-24; the creatures are still Familiars) is the Godot game in `project/`, built one slice at a time and published at `/floppy-defense/`. The old address, `/floppy-defense/familiars/`, leads there (`web_template/familiars/`).
- The battle is **Clover Path**, the first of nine planned maps. She hatches unnamed Lumari on tower stones, grows them through three tiers with Stardust, and calls five waves when she is ready. Floppy goes where she is tapped and holds a dinosaur in her way until she is out of puff. Lights left in the Glow Lantern are worth up to 3 stars, and stars pay Bricks. If it goes out she tries the same wave again. In some waves Glow Weather drops wishing stars that make a tower shimmer. The plan is `docs/plans/2026-12-24-new-battle.md`.
- **Expeditions** are the second kind of battle: Floppy and Gregory walk through Badger Hollow as a squad, light five lanterns and bring a family home to the Academy. The way in is the Portal Circle. The rules are in `scripts/expedition/expedition.gd` and the plan is `docs/plans/2026-12-25-expeditions.md`. Clover Path will become the first Siege.
- **Every battle starts fresh.** What lasts belongs to the heroes and the Academy. Lumari from older saves are friends in the Lumari Book.
- Prism Lumari can be invited at the Observatory once Clover Path is won. Built but not met yet: Frost and Sunbeam Lumari, Floppy's skills, Shellbacks, Thornbacks and the Dragon. The test panel (three quick taps on the Stardust total) opens the Lumari and the skills.
- Beside it is **Garland Academy**: a map to walk, garden beds, Mushy's Café, orders, five buildings to rebuild, six garden plots to decorate, and the Portal Circle to the battle. Dinosaurs drop Dino Pebbles for it. Stars from orders raise the Academy to level 3, which opens more buildings. Once rebuilt, the Workshop adds Stardust and the Greenhouse adds a light to every new battle. The design and what is left are in `docs/plans/2026-12-24-academy.md`.
- The older Phaser game and the first lane game are gone from `main`. They are in Git history (`763a7b7`) if a number or a rule is ever needed.

## Where the game doesn't match the spine yet

| The spine says | The game today |
| --- | --- |
| Olivia's Quest Book leads each chapter | Not built. Hints and orders lead the way |
| The Observatory opens in chapter 2 | It can be rebuilt from Academy level 1 |
| Academy perks for battles come later | The Workshop and the Greenhouse already help every new battle |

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
| Olivia's Quest Book | 0 | In the game spine: one page of 4 to 6 picture tasks for each chapter | Design, art, code |
| Decorate Anywhere | 0 | [Designed](https://claude.ai/artifact/WoXwX8V9TdLiDH5mPiwq3H) as the next Academy slice | Icons, code |
| Inside the Cozy Nook | 0 | In the same design | Furniture art, code |

## Expeditions: the hero squad

The plan is [docs/plans/2026-12-25-expeditions.md](docs/plans/2026-12-25-expeditions.md).

| Feature | Level | What is there | What is missing |
| --- | --- | --- | --- |
| The rescue mission | 4 | Badger Hollow: five lanterns, two crates, a hideout, starting again at the last lantern | More maps, each with one new idea |
| Moving the squad | 4 | Everyone together, one hero alone, or everyone on one dinosaur | Dragging from a hero to a place |
| Heroes | 3 | Floppy and Gregory, one skill each | Sydney (her walking art is painted), Mushy |
| Spell-casting animations | 3 | Floppy's golden lioness and Gregory's ice bear. Dinosaurs stop at the tap, and the spell works when the magic lands | Sydney, Mushy, Twinkle, Grizzla and Mariposa (all painted), and the Word on Clover Path |
| Smooth heroes and throws | 4 | Floppy and Gregory are puppets everywhere they appear: they run, wind up and throw from the paw, and the magic streaks and bursts. [The plan](docs/plans/2026-12-25-smooth-heroes.md) | Sydney and Mushy (their pieces are made), and the owner's verdict on the iPad |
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
| Main menu | 4 | Continue, New Game and up to three saved games, over a painting that follows the clock. The way back is in Settings at the Academy |
| Playing offline | 4 | Works with no internet after the first visit |
| Updates | 4 | Every start looks for a newer game and gets it before playing. One that arrives while she plays opens at the main menu. Updates on the main menu gets it by hand, or downloads this one again |
| Saving | 4 | Version 9, with older saves brought up to date |
| Painted art | 4 | Everything on screen. Packed by two scripts, which also outline the characters and soften the battle maps |
| Automatic checks | 4 | Every file loads, 94 tests, pretend players for battles and Expeditions |
| Sound effects | 3 | Nineteen effects, no music |

## Done

| Date | What |
| --- | --- |
| 2026-12-26 | The newest game arrives by itself at every start, and an Updates button on the main menu |
| 2026-12-26 | A new main menu: Continue, New Game, three saved games, and a day and a night painting |
| 2026-12-25 | Floppy and Gregory move smoothly and throw their magic, which lands harder |
| 2026-12-25 | Floppy and Gregory cast their spells in Expeditions |
| 2026-12-25 | Characters stand out: outlines, firmer shadows and calmer maps |
| 2026-12-25 | Expeditions, first slice: Badger Hollow with Floppy and Gregory |
| 2026-12-25 | 90 pictures for Expeditions and Sieges |
| 2026-12-25 | Gregory, Mushy and Headmistress Olivia repainted |
| 2026-12-24 | Garland Academy, parts 1 and 2 |
| 2026-12-24 | Clover Path, and painted art for the whole game |

## Next

1. The owner plays Badger Hollow on the iPad whenever it suits. New work doesn't wait for that, and what they notice comes first when it arrives.
2. **Decorate Anywhere**, the part of the game she enjoys most.
3. A second rescue with a new idea, and the first portal mission.
4. Sydney joins the squad, with the first Lumari helper group.
