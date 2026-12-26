# Floppy Tales: Garland Academy: Claude Code brief

A 2D sprite RPG, cozy sanctuary builder and hero-defense game for iPad, in painted storybook art, set in a gentle kawaii woodland storybook world.
Built in Godot 4 (GDScript) and exported as an offline web app (PWA) on GitHub Pages. The player is about 8 years old.

**How to read this file.** "Must hold" rules protect the player, their save or the iPad build: ask before breaking one.
Everything else is a default. If something else serves the feature better, do that, say why in the pull request, and update this file.

## Read these first

- **`docs/GAME_SPINE.md`**: what the game is, its loop and its story. A slice that can't say how it fits waits.
- **`ROADMAP.md`**: what is built, what comes next, and the locked decisions. Update it in the same pull request as the work.
- **`docs/plans/`**: how the parts in the game now were designed. `docs/archive/` is only for looking back, so never build from it.

## Must hold

1. **Gentle, never cruel.** Floppy and her Lumari beat dinosaurs, which crumble into dust. No blood, injuries, gore or wands. There can be a game over, but she keeps everything she earned and tries the same wave again.
2. **Kind words in code too.** Say `beat`, `blight`, `power`, `crumble`, not `kill`, `damage`, `health`, `death`: names leak into the UI.
3. **Canon** is `docs/story-dossier.md`, and it wins on lore. `docs/game-lore-sheet.md` is the short version for the game, plus what the dossier doesn't cover: clothes, dinosaurs, tone. How things are drawn comes from `docs/painted-art.md`. Floppy, Sydney and Mushy are the same height; Gregory is taller. Search the dossier instead of reading it all, and ask before inventing canon or bringing anything new from it into the game.
4. **This repository is public.** Never write the child's name anywhere in it: say "the player". The owner asked for the full story dossier to be here (2026-12-25), but story material they have kept out of the game stays out of the game.
5. **Works with no internet** after the first visit. No CDNs, network fonts, analytics or runtime network calls.
6. **Saves survive updates.** Every save has a `save_version`. A change to its shape comes with a migration and a test that loads an older save. Saves sit in the folder of the first title (`custom_user_dir_name` in `project.godot`), so never change that either.
7. **Runs on iPad Safari from GitHub Pages:** `gl_compatibility` renderer, Thread Support off, landscape.

## How we work

Work in **vertical slices**: one small loop the owner can play on the iPad, with its data, logic, UI, feedback (sound and motion) and saving, before the next one starts.

1. **Outline first.** For a new slice, post a short plan: what the player can do, scenes, resources and signals touched, and the acceptance criteria: how we'll know it works. Agree those criteria with the owner before writing code. After that, wait for an answer only if something changes canon, the player's experience in a way nobody asked for, or a "must hold" rule.
2. **Small fixes** (a bug, a number, wording, swapped art) need no plan: fix, check, commit.
3. **Decide the details yourself:** node structure, naming, helpers, effects, balance tweaks. Mention the choices the owner would notice.
4. **Finish with a pull request; the owner merges.** Merging to `main` publishes the game. Include a screenshot for visible changes and the iPad steps below.

Start a spec from `docs/plans/TEMPLATE.md`, which has the Spine section. When a plan no longer describes the game, `git mv` it to `docs/archive/` and add a row to the README there.

Leave room for later phases, but don't build for them early: no empty folders, unused fields or managers with nothing to manage.

### Which session does what

The owner agreed this on 2026-12-26. It keeps each session small, which makes it cheaper and more accurate.

- **One roadmap step, one new thread** in the Floppy Defense project. A bug in that step stays in the same thread. A small, unrelated fix can be a single Claude Code session. Ideas and wording can be talked over in any chat, and code comes from a thread.
- **One step at a time.** The next step starts after the owner merges the last one, because new threads start from `main`.
- **Write it down here.** A new thread can't see older chats. Decisions go in `ROADMAP.md`, and a step's brief goes in `docs/plans/`: the goal, the files, what the owner decided and the finish line.
- **Match the model to the job:** the strongest for hard steps such as the big grid (G2) and moving buildings (G3), a smaller one for simple work.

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
godot --headless --path project --script res://tools/measure_feet.gd    # after new Academy art: where things touch the ground
python3 tools/make_battle_art.py                                       # packs the battle's paintings, and draws its lights and the Home Screen icon
```

`godot --headless --quit` is **not** enough: it exits 0 even with a parse error, and never opens files the main scene doesn't use.

## Layout

```text
.claude/skills/      gemini-pictures: how to paint in Gemini through the owner's Chrome
art/                 the paintings, cut out, at full size
docs/                GAME_SPINE.md, game-lore-sheet.md, story-dossier.md, painted-art.md, plans/, archive/, art/ (the owner's concept art), screenshots/
project/             Godot root (res://)
  assets/            painted/ (maps/ holds the grounds), fonts/, audio/
  data/              balance.tres, theme.tres, one folder for each kind of thing: familiars/, enemies/, heroes/, maps/, expeditions/, academy/, buildings/ and more
  scenes/
  scripts/           autoload/, resources/ (data types), grove/, academy/ and expedition/ (rules), views/ (drawing), ui/ (counters and cards)
  tests/, tools/     never exported
tools/               build_web.py, install_godot.sh, make_painted_art.py, make_battle_art.py, make_sounds.py, paint-with-gemini.cmd
web_template/        index.html, manifest.webmanifest, sw.js, icons/, familiars/ (the old address)
```

Scripts, scenes and data files are `snake_case`; pictures are `kebab-case` (`pip-raptor.png`); autoload and class names are `PascalCase`. Names are case-sensitive once exported.

## Art

New pictures are painted storybook art. Read `docs/painted-art.md` before adding or placing one: it has the look, the sizes the owner chose, the fonts and the packing steps. Change the painting in `art/`, never the packed picture in `project/assets/painted/`.

**Painting in Gemini:** use the skill `gemini-pictures` (`.claude/skills/`). Claude works the owner's own Chrome, which a **Local** session on their laptop and a thread in the Floppy Defense project can reach. A cloud session started on its own can't, so say that at once instead of trying other ways.

## Architecture

- **Numbers live in data.** Anything you'd tune (costs, power, speeds, waves, timers, caps) goes in a typed `Resource` under `project/data/`. Layout and animation constants can stay in the scene.
- **Autoloads:** `EventBus` (signals between modes), `GameState` (what's true now), `SaveManager` (load, save, migrate, export, import). Add another only when no scene can own the job.
- **Modes stay apart.** Defense, sanctuary and exploration talk through `EventBus` and `GameState`, never by reaching into each other's scenes. Inside one scene, direct calls and local signals are fine.
- **Rules apart from drawing.** Keep wave, fighting and earnings logic in plain scripts that can be tested without a scene.
- **Art stays apart from logic.** A character's picture sits in its own child node and comes from its data file, so it can be redrawn without touching the rules.
- Use typed GDScript. List data folders with `ResourceLoader.list_directory()`, because `DirAccess` sees different file names after export.
- The data types are in `project/scripts/resources/`, and each file says what it holds. An `id` is stored in saves, so never rename one without a migration.

## iPad and web

- **Touch:** `canvas_items` stretch. Anything tappable is at least 64x64 logical pixels. `web_template/index.html` turns off pinch zoom, double-tap zoom and overscroll; keep it that way, and respect the safe areas.
- **Size:** there is no limit. The owner lifted the old one on 2026-12-24: make it look good first, and trim later if it's ever needed. `build_web.py` prints the size, so mention big jumps in the pull request. The 32 MB engine is stored gzipped and `index.html` unpacks it, so keep those two in step.
- **Offline cache:** `sw.js` stores every exported file at install. `build_web.py` stamps `CACHE_VERSION` from the files, so never bump it by hand. The site is shared with the owner's other apps, so only clear caches with this game's own prefixes.
- **Updates:** `updates` in `web_template/index.html` looks for a newer build before the game starts, for three seconds at most, and `UpdatePopup` does it by hand. Only reload the page before the game starts or on the title screen, where nothing unsaved is lost.
- **Saving:** write `user://save.json` every 10 seconds and after anything the player would hate to lose. On the web, listen for the page's `visibilitychange` through `JavaScriptBridge`: Godot sends `NOTIFICATION_APPLICATION_PAUSED` only in native Android and iOS apps.
- **Backup:** iPadOS can clear web storage, so Settings offers a save file download, a copyable code, and import. Check an imported save before it replaces the current one.
- **Sound:** starts with the first button tapped on the main menu. Web exports play sounds as samples, so audio bus effects and generated audio don't work: bake effects into the files.
