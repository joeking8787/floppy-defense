# Familiars: Claude Code brief

A 2D sprite RPG, cozy sanctuary builder and lane-defense game for iPad, drawn in pixel art and set in a gentle kawaii woodland storybook world.
Built in Godot 4 (GDScript) and exported as an offline web app (PWA) on GitHub Pages. The player is about 8 years old.

**How to read this file.** "Must hold" rules protect the player, their save or the iPad build: ask before breaking one.
Everything else is a default. If something else serves the feature better, do that, say why in the pull request, and update this file.

## Where things stand

- **Familiars** is the Godot game in `project/`, built one slice at a time. It is published at `/floppy-defense/familiars/`.
- **Floppy Defense**, the older Phaser 3 game (`src/`, `build/`, `public/`, `tests/`, `index.html`), is still the live game at `/floppy-defense/`. Keep it working and deployed until the owner says to remove it. New features go in Godot.
- The Phaser game is a reference for rules and numbers (`src/sim/`, `src/config.js`), not for artwork: it keeps its storybook pictures.
- Update this section when any of that changes.

## Must hold

1. **Rescue, never harm.** Familiars cleanse the Dragon-Blight and everyone goes home healed. No violence, gore, wands or "game over". When a wave goes badly the player loses time or bonus, never progress.
2. **Kind words in code too.** Say `cleanse`, `blight`, `power`, not `damage`, `kill`, `health`: names leak into the UI.
3. **Canon** is `docs/game-lore-sheet.md`: names, looks, heights, tone. How things are drawn comes from `docs/pixel-art.md`. Floppy, Sydney and Mushy are the same height; Gregory is taller. Ask before inventing canon.
4. **This repository is public.** Never commit the full story dossier, or story material the owner has kept out of the game.
5. **Works with no internet** after the first visit. No CDNs, network fonts, analytics or runtime network calls.
6. **Saves survive updates.** Every save has a `save_version`. A change to its shape comes with a migration and a test that loads an older save.
7. **Runs on iPad Safari from GitHub Pages:** `gl_compatibility` renderer, Thread Support off, landscape.

## Roadmap

- **Phase 1 (now), lane defense:** 3x5 paths, hatching portal-eggs, cleansing, 8 Cozy Nook nests, Stardust earnings (also while away), Shimmer variants, Mushy's peppermint spore bomb, Thornback boss.
- **Phase 2, sanctuary:** build and decorate the Cozy Nook, habitats, gathering, the lost anti-Dragon tactics.
- **Phase 3, RPG:** walk around as the characters, befriend and quest, explore, Dragon mega-bosses.

Leave room for later phases, but don't build for them early: no empty folders, unused fields or managers with nothing to manage.

## How we work

Work in **vertical slices**: one small loop the owner can play on the iPad, with its data, logic, UI, feedback (sound and motion) and saving, before the next one starts.

1. **Outline first.** For a new slice, post a short plan: what the player can do, scenes, resources and signals touched, how we'll know it works. Then start. Wait for an answer only if it changes canon, the player's experience in a way nobody asked for, or a "must hold" rule.
2. **Small fixes** (a bug, a number, wording, swapped art) need no plan: fix, check, commit.
3. **Decide the details yourself:** node structure, naming, helpers, effects, balance tweaks. Mention the choices the owner would notice.
4. **Finish with a pull request; the owner merges.** Merging to `main` publishes the game. Include a screenshot for visible changes and the iPad steps below.

Save longer plans as `docs/plans/YYYY-MM-DD-<topic>.md`.

### Done means

- [ ] It plays from start to finish, and the project check and tests below pass.
- [ ] Progress is still there after closing and reopening, and an older save still loads.
- [ ] The exported build runs in a browser at iPad size with the network off. Say so if you couldn't test this.
- [ ] The pull request has 3 to 6 iPad steps covering touch, saving and offline. Never claim a real iPad test: only the owner can do one.

## Commands

Phaser build: `npm ci`, `npm run dev`, `npm test`, `npm run build`.

Godot (the version is pinned in `tools/install_godot.sh`, which CI uses too):

```sh
tools/install_godot.sh ~/godot && export PATH=~/godot:$PATH            # Linux, once
godot --headless --path project --import                               # first, on a fresh clone
godot --headless --path project --script res://tools/check_project.gd  # project check: does every file load?
godot --headless --path project res://tests/tests.tscn                 # rules and saving
python3 tools/build_web.py                                             # finished game in dist/familiars/
python3 tools/make_pixel_art.py                                        # redraws the pictures and icons
```

`godot --headless --quit` is **not** enough: it exits 0 even with a parse error, and never opens files the main scene doesn't use.

## Layout

```text
docs/                game-lore-sheet.md, pixel-art.md, plans/, screenshots/
project/             Godot root (res://)
  assets/            sprites/, fonts/, audio/
  data/              balance.tres, theme.tres, familiars/, enemies/ (later: buildings/, quests/)
  scenes/
  scripts/           autoload/, resources/ (data types), defense/ (rules), views/ (drawing)
  tests/, tools/     never exported
tools/               build_web.py, install_godot.sh, make_pixel_art.py, make_sounds.py, pixel_art/
web_template/        index.html, manifest.webmanifest, sw.js, icons/
```

Scripts, scenes and data files are `snake_case`; pictures are `kebab-case` (`glimmerbug-corrupted.png`); autoload and class names are `PascalCase`. Names are case-sensitive once exported.

## Pixel art

Everything on screen in the Godot game is pixel art. Read `docs/pixel-art.md` before drawing or placing anything. In short:

- One art pixel is 4 logical pixels in play, on 16x16 tiles. Draw at the final size; never shrink a painting into a sprite.
- Texture filtering is Nearest, set once in project settings. Move things by whole art pixels (`Art.snap`) and don't rotate them.
- `tools/make_pixel_art.py` draws every sprite and icon from `tools/pixel_art/`. Change the drawing there, not the PNG, or the next run overwrites it. The style page explains how to hand-paint one instead.

## Architecture

- **Numbers live in data.** Anything you'd tune (costs, power, speeds, waves, timers, caps) goes in a typed `Resource` under `project/data/`. Layout and animation constants can stay in the scene.
- **Autoloads:** `EventBus` (signals between modes), `GameState` (what's true now), `SaveManager` (load, save, migrate, export, import). Add another only when no scene can own the job.
- **Modes stay apart.** Defense, sanctuary and exploration talk through `EventBus` and `GameState`, never by reaching into each other's scenes. Inside one scene, direct calls and local signals are fine.
- **Rules apart from drawing.** Keep wave, cleanse and earnings logic in plain scripts that can be tested without a scene.
- **Art stays apart from logic.** A character's picture sits in its own child node and comes from its data file, so it can be redrawn without touching the rules.
- Use typed GDScript. List data folders with `ResourceLoader.list_directory()`, because `DirAccess` sees different file names after export.

### Data contracts

The planned shape, with starting values. The types live in `project/scripts/resources/`. Add each field when its feature is built; once it exists, the code and `.tres` files are the truth, not this table.

| Resource | Fields |
| --- | --- |
| `BalanceData` | `starting_stardust` 150 · `wave_duration_sec` 60 · `wave_blight_growth` 0.12 · `spawn_interval_start` 3.0, `_step` 0.1, `_min` 1.5 · `restock_interval_sec` 180 · `shimmer_chance` 0.05, `shimmer_multiplier` 4 · `offline_rate_mult` 0.25, `offline_cap_sec` 7200 · `spore_bomb_cleanse` 50, `spore_bomb_cooldown` 12 |
| `FamiliarData` | `id`, `display_name`, `rarity` (Common, Rare, Epic, Legendary), `cost`, `power`, `attack_interval`, `target_count`, `slow_percent`, `slow_duration`, `reach_spaces` (0 = whole path), `restock_count`, `restock_odds`, `sprite_texture` |
| `EnemyData` | `id`, `display_name`, `base_blight`, `sec_per_space`, `first_wave`, `is_boss`, `boss_wave_interval`, `stardust_per_sec` (once home in a nest), `sprite_texture` |
| `BuildingData` (Phase 2) | `id`, `display_name`, `footprint_size`, `build_cost`, `production_bonus`, `unlock_condition`, `sprite_texture` |

First Familiars: Twinkle, Mariposa, Grizzla, Princess Joy's Unicorn. First arrivals: Glimmerbug, Puffpaw, Shellsnail, and Thornback the boss.
An `id` is stored in saves, so never rename one without a migration.

## iPad and web

- **Touch:** `canvas_items` stretch. Anything tappable is at least 64x64 logical pixels. `web_template/index.html` turns off pinch zoom, double-tap zoom and overscroll; keep it that way, and respect the safe areas.
- **Size:** the whole build stays under 20 MB; `build_web.py` stops if it doesn't. It fits because the 32 MB engine is stored gzipped and `index.html` unpacks it, so keep those two in step.
- **Offline cache:** `sw.js` stores every exported file at install. `build_web.py` stamps `CACHE_VERSION` from the files, so never bump it by hand. Both games share one site: each service worker must leave the other's files and caches alone.
- **Saving:** write `user://save.json` every 10 seconds and after anything the player would hate to lose. On the web, listen for the page's `visibilitychange` through `JavaScriptBridge`: Godot sends `NOTIFICATION_APPLICATION_PAUSED` only in native Android and iOS apps.
- **Backup:** iPadOS can clear web storage, so Settings offers a save file download, a copyable code, and import. Check an imported save before it replaces the current one.
- **Sound:** starts on the title screen's Play tap. Web exports play sounds as samples, so audio bus effects and generated audio don't work: bake effects into the files.
