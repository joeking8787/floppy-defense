# Familiars: Claude Code brief

A 2D sprite RPG, cozy sanctuary builder and lane-defense game for iPad, set in a gentle kawaii woodland storybook world.
Built in Godot 4 (GDScript) and exported as an offline web app (PWA) on GitHub Pages. The player is about 8 years old.

**How to read this file.** "Must hold" rules protect the player, their save or the iPad build: ask before breaking one.
Everything else is a default. If something else serves the feature better, do that, say why in the pull request, and update this file.

## Where things stand

- **Live today:** a Phaser 3 + Vite build (`src/`, `build/`, `public/`, `tests/`, `package.json`), deployed from `main`.
- **Target:** the Godot project in `project/`. If `project/project.godot` doesn't exist, the port hasn't started and the Godot paths below are the plan, not files to look for.
- Until the port replaces it, keep the Phaser build working and deployed. Remove it only when the owner says so. Reuse its numbers (`src/config.js`), rules (`src/sim/`) and artwork (`src/art/files/`).
- Update this section when any of that changes.

## Must hold

1. **Rescue, never harm.** Familiars cleanse the Dragon-Blight and everyone goes home healed. No violence, gore, wands or "game over". When a wave goes badly the player loses time or bonus, never progress.
2. **Kind words in code too.** Say `cleanse`, `blight`, `power`, not `damage`, `kill`, `health`: names leak into the UI.
3. **Canon** is `docs/game-lore-sheet.md`: names, looks, heights, tone. Floppy, Sydney and Mushy are the same height; Gregory is taller. Ask before inventing canon.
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

Godot, once `project/` exists (pin one Godot version, the same in CI as locally):

```sh
godot --headless --path project --import                               # first, on a fresh clone
godot --headless --path project --script res://tools/check_project.gd  # project check
godot --headless --path project --export-release "Web" ../dist/index.html
```

`godot --headless --quit` is **not** enough: it exits 0 even with a parse error, and never opens files the main scene doesn't use.
The first Godot slice adds `check_project.gd`, a `SceneTree` script that loads every `.gd`, `.tscn` and `.tres` and calls `quit(1)` if any fails.
Do the work in `_initialize()`, not `_init()`, or scripts that use autoloads fail falsely. Run it in CI too.

## Layout (Godot target)

```text
CLAUDE.md
docs/                      game-lore-sheet.md, plans/
art/                       reference/ and source/ files, outside res:// so they never ship
project/                   Godot root (res://)
  assets/                  sprites/, fonts/, audio/
  data/                    balance.tres, familiars/, enemies/ (later: buildings/, quests/)
  scenes/                  main, title_screen, game_world, ui/
  scripts/                 autoload/, resources/
  tools/                   check_project.gd (exclude from export)
  tests/
web_template/              index.html, manifest.webmanifest, sw.js
.github/workflows/         deploy.yml
```

File names are `snake_case` and case-sensitive once exported (`event_bus.gd`); autoload and class names are `PascalCase` (`EventBus`).

## Architecture

- **Numbers live in data.** Anything you'd tune (costs, power, speeds, waves, timers, caps) goes in a typed `Resource` under `project/data/`. Layout and animation constants can stay in the scene.
- **Autoloads:** `EventBus` (signals between modes), `GameState` (what's true now), `SaveManager` (load, save, migrate, export, import). Add another only when no scene can own the job.
- **Modes stay apart.** Defense, sanctuary and exploration talk through `EventBus` and `GameState`, never by reaching into each other's scenes. Inside one scene, direct calls and local signals are fine.
- **Rules apart from drawing.** Keep wave, cleanse and earnings logic in plain scripts that can be tested without a scene.
- **Art can be swapped.** Characters are scenes whose visuals sit in their own child node, so cutouts can become sprite sheets without touching logic. Set texture filtering once, in project settings.
- Use typed GDScript. List data folders with `ResourceLoader.list_directory()`, because `DirAccess` sees different file names after export.

### Data contracts

The starting shape. Add fields when a feature needs them. Once a `.tres` exists, it is the truth, not this table.

| Resource | Fields |
| --- | --- |
| `BalanceData` | `starting_stardust` 150 · `wave_duration_sec` 60 · `wave_blight_growth` 0.12 · `spawn_interval_start` 3.0, `_step` 0.1, `_min` 1.5 · `restock_interval_sec` 180 · `shimmer_chance` 0.05, `shimmer_multiplier` 4 · `offline_rate_mult` 0.25, `offline_cap_sec` 7200 · `spore_bomb_cleanse` 50, `spore_bomb_cooldown` 12 |
| `FamiliarData` | `id`, `display_name`, `rarity` (Common, Rare, Epic, Legendary), `cost`, `power`, `attack_interval`, `target_count`, `slow_percent`, `slow_duration`, `reach_spaces` (0 = whole path), `restock_count`, `restock_odds`, `sprite_texture` |
| `EnemyData` | `id`, `display_name`, `base_blight`, `sec_per_space`, `first_wave`, `is_boss`, `boss_wave_interval`, `stardust_per_sec` (once home in a nest), `sprite_texture` |
| `BuildingData` (Phase 2) | `id`, `display_name`, `footprint_size`, `build_cost`, `production_bonus`, `unlock_condition`, `sprite_texture` |

First Familiars: Twinkle, Mariposa, Grizzla, Princess Joy's Unicorn. First arrivals: Glimmerbug, Puffpaw, Shellsnail, and Thornback the boss.
An `id` is stored in saves, so never rename one without a migration.

## iPad and web

- **Touch:** `canvas_items` stretch. Anything tappable is at least 64x64 logical pixels. Turn off pinch zoom, double-tap zoom and overscroll in `web_template/index.html`, and respect the safe areas.
- **Size:** keep the game's own files (`index.pck`) under 20 MB. The Godot engine file adds about 32 MB (about 10 MB to download), so a whole build can't fit in 20 MB.
- **Offline cache:** `sw.js` stores every exported file at install, the `.wasm` included. `CACHE_VERSION` must change with every deploy. Have the deploy workflow stamp it; until it does, bump it by hand.
- **Saving:** write `user://save.json` every 10 seconds and after anything the player would hate to lose. On the web, listen for the page's `visibilitychange` through `JavaScriptBridge`: Godot sends `NOTIFICATION_APPLICATION_PAUSED` only in native Android and iOS apps.
- **Backup:** iPadOS can clear web storage, so Settings offers a save file download, a copyable code, and import. Check an imported save before it replaces the current one.
- **Sound:** starts on the title screen's Play tap. Web exports play sounds as samples, so audio bus effects and generated audio don't work: bake effects into the files.
