# Floppy Tales: Garland Academy: Claude Code brief

A 2D sprite RPG, cozy sanctuary builder and hero-defense game for iPad, in painted storybook art, set in a gentle kawaii woodland storybook world.
Built in Godot 4 (GDScript) and exported as an offline web app (PWA) on GitHub Pages. The player is about 8 years old.

**How to read this file.** "Must hold" rules protect the player, their save or the iPad build: ask before breaking one.
Everything else is a default. If something else serves the feature better, do that, say why in the pull request, and update this file.

## Where things stand

**`ROADMAP.md` says what is built, what comes next and which decisions are locked.** Read it before starting, and update it in the same pull request as the work. The owner asked for both.

## Must hold

1. **Gentle, never cruel.** Floppy and her Lumari beat dinosaurs, which crumble into dust. No blood, injuries, gore or wands. There can be a game over, but she keeps everything she earned and tries the same wave again.
2. **Kind words in code too.** Say `beat`, `blight`, `power`, `crumble`, not `kill`, `damage`, `health`, `death`: names leak into the UI.
3. **Canon** is `docs/game-lore-sheet.md`: names, looks, heights, tone. How things are drawn comes from `docs/painted-art.md`. Floppy, Sydney and Mushy are the same height; Gregory is taller. Ask before inventing canon.
4. **This repository is public.** Never commit the full story dossier, or story material the owner has kept out of the game.
5. **Works with no internet** after the first visit. No CDNs, network fonts, analytics or runtime network calls.
6. **Saves survive updates.** Every save has a `save_version`. A change to its shape comes with a migration and a test that loads an older save. Saves sit in the folder of the first title (`custom_user_dir_name` in `project.godot`), so never change that either.
7. **Runs on iPad Safari from GitHub Pages:** `gl_compatibility` renderer, Thread Support off, landscape.

## Roadmap

- **Phase 1 (now), town building:** Garland Academy is the heart of the game. Rebuild and decorate it, the Cozy Nook, habitats, gathering, the lost anti-Dragon tactics.
- **Phase 2, battles that feed the town:** Expeditions and Sieges are how she fetches Bricks, materials and families for the Academy. A new battle feature should bring something home. Still to come: maps 1 to 3 with a map screen, the Dragon, Mushy's spore bomb and lasting skills for Floppy; then opening Lumari kinds and Gregory at the Academy, with a fourth tier; then the snow and marsh maps.
- **Phase 3, RPG:** walk around as the characters, befriend and quest, explore, Dragon mega-bosses.

The first slices of phases 1 and 2 are in the game already. `ROADMAP.md` has the order of what comes next.

Leave room for later phases, but don't build for them early: no empty folders, unused fields or managers with nothing to manage.

## How we work

Work in **vertical slices**: one small loop the owner can play on the iPad, with its data, logic, UI, feedback (sound and motion) and saving, before the next one starts.

1. **Outline first.** For a new slice, post a short plan: what the player can do, scenes, resources and signals touched, and the acceptance criteria: how we'll know it works. Agree those criteria with the owner before writing code. After that, wait for an answer only if something changes canon, the player's experience in a way nobody asked for, or a "must hold" rule.
2. **Small fixes** (a bug, a number, wording, swapped art) need no plan: fix, check, commit.
3. **Decide the details yourself:** node structure, naming, helpers, effects, balance tweaks. Mention the choices the owner would notice.
4. **Finish with a pull request; the owner merges.** Merging to `main` publishes the game. Include a screenshot for visible changes and the iPad steps below.

Save longer plans as `docs/plans/YYYY-MM-DD-<topic>.md`.

### Done means

- [ ] It plays from start to finish, and the project check and tests below pass.
- [ ] Progress is still there after closing and reopening, and an older save still loads.
- [ ] The exported build runs in a browser at iPad size with the network off. Say so if you couldn't test this.
- [ ] `ROADMAP.md` says what changed and how mature it is now.
- [ ] The pull request has 3 to 6 iPad steps covering touch, saving and offline. Never claim a real iPad test: only the owner can do one.

## Commands

Godot (the version is pinned in `tools/install_godot.sh`, which CI uses too):

```sh
tools/install_godot.sh ~/godot && export PATH=~/godot:$PATH            # Linux, once
godot --headless --path project --import                               # first, on a fresh clone
godot --headless --path project --script res://tools/check_project.gd  # project check: does every file load?
godot --headless --path project res://tests/tests.tscn                 # rules and saving
godot --headless --path project res://tests/balance.tscn -- good       # fails if a map is too hard or easy. also: clumsy, still
godot --headless --path project res://tests/expedition_balance.tscn     # the same for Expeditions. -- gentle or -- brave plays one
python3 tools/build_web.py                                             # finished game in dist/
python3 tools/make_painted_art.py                                      # packs the paintings in art/ for the game
python3 tools/make_battle_art.py                                       # packs the battle's paintings, and draws its lights and the Home Screen icon
```

`godot --headless --quit` is **not** enough: it exits 0 even with a parse error, and never opens files the main scene doesn't use.

## Layout

```text
art/                 the paintings, cut out, at full size
docs/                game-lore-sheet.md, painted-art.md, art/ (the owner's concept art), plans/, screenshots/
project/             Godot root (res://)
  assets/            painted/ (maps/ holds the grounds), fonts/, audio/
  data/              balance.tres, theme.tres, familiars/, enemies/, skills/, weather/, maps/, academy/ (numbers and map), buildings/, items/, recipes/ (later: quests/)
  scenes/
  scripts/           autoload/, resources/ (data types), grove/ and academy/ (rules), views/ (drawing), ui/ (counters and cards)
  tests/, tools/     never exported
tools/               build_web.py, install_godot.sh, make_painted_art.py, make_battle_art.py, make_sounds.py
web_template/        index.html, manifest.webmanifest, sw.js, icons/, familiars/ (the old address)
```

Scripts, scenes and data files are `snake_case`; pictures are `kebab-case` (`pip-raptor.png`); autoload and class names are `PascalCase`. Names are case-sensitive once exported.

## Art

New pictures are painted storybook art. Read `docs/painted-art.md` before adding or placing one. In short:

- Cut-outs live in `art/`. `tools/make_painted_art.py` and `tools/make_battle_art.py` pack them into `project/assets/painted/`; change the painting, not the packed picture.
- Show a painting with `Art.sprite`. Its folder says how big it is in the world.
- Characters are sheets of poses standing on one line. The code adds the hops and sways.
- In battle, characters stand 8 to 10% of the screen's height, and Dragons are much larger. At the Academy Floppy stands 10 to 12%, so she sees more of the map. The owner chose both.
- Letters are **Clara** for titles and **Jost** for everything else, chosen by the owner. The styles are in `data/theme.tres`.

## Architecture

- **Numbers live in data.** Anything you'd tune (costs, power, speeds, waves, timers, caps) goes in a typed `Resource` under `project/data/`. Layout and animation constants can stay in the scene.
- **Autoloads:** `EventBus` (signals between modes), `GameState` (what's true now), `SaveManager` (load, save, migrate, export, import). Add another only when no scene can own the job.
- **Modes stay apart.** Defense, sanctuary and exploration talk through `EventBus` and `GameState`, never by reaching into each other's scenes. Inside one scene, direct calls and local signals are fine.
- **Rules apart from drawing.** Keep wave, fighting and earnings logic in plain scripts that can be tested without a scene.
- **Art stays apart from logic.** A character's picture sits in its own child node and comes from its data file, so it can be redrawn without touching the rules.
- Use typed GDScript. List data folders with `ResourceLoader.list_directory()`, because `DirAccess` sees different file names after export.

### Data contracts

The types live in `project/scripts/resources/`, and the code and `.tres` files are the truth.

| Resource | Holds |
| --- | --- |
| `BalanceData` | Lantern and stars, retrying, calling early, glows and tiers, holding, Floppy, the Word of TRUTH, when weather comes |
| `BattleMapData` | a battle map: its picture, path, tower stones, wave bubble, purse and waves |
| `FamiliarData` | a kind of Lumari: power, pace, reach, a price for each tier, holding, look |
| `EnemyData` | a dinosaur or Dragon: Blight, speed, Stardust, lights it dims, hard shell, how it tires a holder, look |
| `SkillData` | something Floppy learns |
| `WeatherData` | a Glow Weather: how often, its sky, and the shimmer it gives (`shimmer_id` is what saves store) |
| `BuildingData` | a place at the Academy: where it stands, its door, what happens there (`job`), its pictures, its cost and Academy level, what it adds to a battle |
| `DecorationData` | something for a garden plot: its picture and price |
| `ItemData`, `RecipeData` | what she carries and how often friends ask for it; what a building makes |
| `AcademyData`, `MapData` | walking, orders and queues; the map as letters, one for each tile |

An `id` is stored in saves, so never rename one without a migration.

## iPad and web

- **Touch:** `canvas_items` stretch. Anything tappable is at least 64x64 logical pixels. `web_template/index.html` turns off pinch zoom, double-tap zoom and overscroll; keep it that way, and respect the safe areas.
- **Size:** there is no limit. The owner lifted the old one on 2026-12-24: make it look good first, and trim later if it's ever needed. `build_web.py` prints the size, so mention big jumps in the pull request. The 32 MB engine is stored gzipped and `index.html` unpacks it, so keep those two in step.
- **Offline cache:** `sw.js` stores every exported file at install. `build_web.py` stamps `CACHE_VERSION` from the files, so never bump it by hand. The site is shared with the owner's other apps, so only clear caches with this game's own prefixes.
- **Saving:** write `user://save.json` every 10 seconds and after anything the player would hate to lose. On the web, listen for the page's `visibilitychange` through `JavaScriptBridge`: Godot sends `NOTIFICATION_APPLICATION_PAUSED` only in native Android and iOS apps.
- **Backup:** iPadOS can clear web storage, so Settings offers a save file download, a copyable code, and import. Check an imported save before it replaces the current one.
- **Sound:** starts on the title screen's Play tap. Web exports play sounds as samples, so audio bus effects and generated audio don't work: bake effects into the files.
