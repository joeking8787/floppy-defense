# Tech notes

Details a slice needs only when it touches that part. Read one section, not the whole file. The rules that always hold are in `CLAUDE.md`.

## iPad and web

- **Touch:** `canvas_items` stretch. Anything tappable is at least 64x64 logical pixels. `web_template/index.html` turns off pinch zoom, double-tap zoom and overscroll; keep it that way, and respect the safe areas.
- **Size:** there is no limit. The owner lifted the old one on 2026-12-24: make it look good first, and trim later if it's ever needed. `build_web.py` prints the size, so mention big jumps in the pull request. The 32 MB engine is stored gzipped and `index.html` unpacks it, so keep those two in step.
- **Offline cache:** `sw.js` stores every exported file at install. `build_web.py` stamps `CACHE_VERSION` from the files, so never bump it by hand. The site is shared with the owner's other apps, so only clear caches with this game's own prefixes.
- **Updates:** `updates` in `web_template/index.html` looks for a newer build before the game starts, for three seconds at most, and `UpdatePopup` does it by hand. Only reload the page before the game starts or on the title screen, where nothing unsaved is lost.
- **Saving:** write `user://save.json` every 10 seconds and after anything the player would hate to lose. On the web, listen for the page's `visibilitychange` through `JavaScriptBridge`: Godot sends `NOTIFICATION_APPLICATION_PAUSED` only in native Android and iOS apps.
- **Backup:** iPadOS can clear web storage, so Settings offers a save file download, a copyable code, and import. Check an imported save before it replaces the current one.
- **Sound:** starts with the first button tapped on the main menu. Web exports play sounds as samples, so audio bus effects and generated audio don't work: bake effects into the files.

## Architecture

- **Numbers live in data.** Anything you'd tune (costs, power, speeds, waves, timers, caps) goes in a typed `Resource` under `project/data/`. Layout and animation constants can stay in the scene.
- **Every place she walks about in is a map** (`MapData`), on the same code: `MapWorld` walks, taps, opens panels and draws the scenery, `AcademyGround` is the walking grid of one map, and `AcademyWorld` and `InteriorWorld` add what is theirs. The inside of a building is an `InteriorData` in `project/data/interiors/`, named by its path in `BuildingData.interior`. A new one is a map file, its pieces in `pieces/` and its people; the cottage alone has a scene of its own. A piece with `pots` is a growing table (`GrowingTableView`): all tables in a building show its one planting, so that building needs no keeper. A piece that `opens` is a door that fades while she is near (`GlassDoorView`). What changes as a building gets better is in `tiers` of its map (`InteriorTierData`): other walls or pieces for the same letters, or a letter that is nothing before. `InteriorWorld` furnishes itself again when a wish comes true.
- **A keeper's wish** is a file in `project/data/wishes/` (`WishData`). `Academy` keeps what she gave and raises the `tier` of the place; `GivePanel` shows it, as for a bridge. Recipes, items and a second harvest say from which tier they are there.
- **Autoloads:** `EventBus` (signals between modes), `GameState` (what's true now), `SaveManager` (load, save, migrate, export, import). Add another only when no scene can own the job.
- **Modes stay apart.** Defense, sanctuary and exploration talk through `EventBus` and `GameState`, never by reaching into each other's scenes. Inside one scene, direct calls and local signals are fine.
- **Rules apart from drawing.** Keep wave, fighting and earnings logic in plain scripts that can be tested without a scene.
- **Art stays apart from logic.** A character's picture sits in its own child node and comes from its data file, so it can be redrawn without touching the rules.
- Use typed GDScript. List data folders with `ResourceLoader.list_directory()`, because `DirAccess` sees different file names after export.
- The data types are in `project/scripts/resources/`, and each file says what it holds. An `id` is stored in saves, so never rename one without a migration.

## Art

New pictures are painted storybook art. Read `docs/painted-art.md` before adding or placing one: it has the look, the sizes the owner chose, the fonts and the packing steps. Change the painting in `art/`, never the packed picture in `project/assets/painted/`.

**Painting in Gemini:** use the skill `gemini-pictures` (`.claude/skills/`). Claude works the owner's own Chrome, which a **Local** session on their laptop and a thread in the Floppy Defense project can reach. A cloud session started on its own can't, so say that at once instead of trying other ways.

## Balance and build commands

```sh
godot --headless --path project res://tests/balance.tscn -- good       # fails if a map is too hard or easy. also: clumsy, still. add 2 or 3 for only that many heroes
godot --headless --path project res://tests/expedition_balance.tscn     # the same for Expeditions and Forays. -- gentle or -- brave plays one
python3 tools/build_web.py                                             # finished game in dist/
python3 tools/make_painted_art.py                                      # packs the paintings in art/ for the game
godot --headless --path project --script res://tools/measure_feet.gd    # after new Academy art: where things touch the ground
python3 tools/make_battle_art.py                                       # packs the battle's paintings, and draws its lights and the Home Screen icon
```

The Godot version is pinned in `tools/install_godot.sh`, which CI uses too.

## Planning documents

Start a longer design from `docs/plans/TEMPLATE.md`, which has the Spine section. When a plan no longer describes the game, `git mv` it to `docs/archive/` and add a row to the README there. On lore, `docs/story-dossier.md` wins, and `docs/game-lore-sheet.md` is its short version. Floppy, Sydney and Mushy are the same height; Gregory is taller. Story material the owner has kept out of the game stays out of it.
