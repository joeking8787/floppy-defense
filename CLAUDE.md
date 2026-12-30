# Floppy Tales: Garland Academy

An offline storybook game for iPad: build a town, and defend it in gentle battles. Godot 4 (GDScript), exported as a web app (PWA) on GitHub Pages. The player is about 8.

## Context Discipline

1. **Start from the job.** If the prompt names a slice, read `docs/CURRENT_SLICE.md`, then only the files it lists. If the prompt is about something else, the prompt wins: ignore that file.
2. **The Vault is closed in coding sessions:** `docs/story-dossier.md`, `docs/game-lore-sheet.md`, `docs/GAME_SPINE.md`, `ROADMAP.md`, `docs/archive/`, `docs/screenshots/`. Don't open or search them, in any tool, unless the prompt or `docs/CURRENT_SLICE.md` names the file. The brief already holds the lines you need. If one is missing, ask.
3. **Open another file** only when a listed one leads there, such as a signal, a data type or a test. Search first, then read the lines you need. Never open a whole `.tscn` or log.
4. **Open these only when the slice touches them:** the matching section of `docs/tech-notes.md` (web and saving, architecture, art, balance), `docs/painted-art.md` (pictures), and one plan in `docs/plans/`.
5. **Planning sessions** (plan mode, or the skill `slice-brief`) may read the Vault. They write documents, not code. Start each one with `docs/SLICE_MATRIX.md`: what each remaining slice depends on, which files and save keys it owns, and what the owner still has to decide. Check it against `main`, and correct the rows of slices that have merged. Coding sessions leave it closed unless the prompt or `docs/CURRENT_SLICE.md` names it.

## Must hold

Ask the owner before breaking one of these.

1. **Gentle, never cruel.** Dinosaurs crumble into dust. No blood, injuries, gore or wands. A game over is allowed, but she keeps everything she earned and tries again.
2. **Kind words in code too.** Say `beat`, `blight`, `power`, `crumble`, not `kill`, `damage`, `health`, `death`: names leak into the UI.
3. **Don't invent canon.** Names, looks and story come from the brief. If it doesn't say, ask.
4. **This repository is public.** Never write the child's name in it: say "the player".
5. **Works offline** after the first visit. No CDNs, network fonts, analytics or runtime network calls.
6. **Saves survive updates.** A change to the save's shape needs a new `save_version`, a migration and a test that loads an older save. Never rename an `id` without a migration, and never change `custom_user_dir_name`.
7. **Runs on iPad Safari:** `gl_compatibility` renderer, Thread Support off, landscape. Anything tappable is at least 64x64 logical pixels.
8. **Numbers live in data.** Anything you'd tune goes in a typed `Resource` under `project/data/`. Rules stay in plain scripts, apart from drawing, so they can be tested.

## How we work

- **A new slice** needs `docs/CURRENT_SLICE.md` with acceptance criteria the owner has agreed, before any code. The skill `slice-brief` writes it.
- **One slice, one thread, one at a time.** A bug in the slice stays in its thread. Don't build early for later phases.
- **A small fix** (a bug, a number, wording, swapped art) needs no brief: fix, check, commit.
- **Details are yours:** node structure, naming, helpers, effects. Mention choices the owner would notice.
- **Finish with a pull request; the owner merges**, and merging to `main` publishes the game. Include a screenshot for visible changes, and 3 to 6 iPad steps covering touch, saving and offline. Only the owner can test on a real iPad, so never claim it.
- **Don't edit `ROADMAP.md`** in a coding session. The next `slice-brief` brings it up to date from the merged pull requests.
- **End** with the skill `slice-wrap`.

## Verify

Batch related edits, then run these once. After a failure, re-run only what failed.

```sh
tools/install_godot.sh ~/godot && export PATH=~/godot:$PATH            # Linux, once
godot --headless --path project --import                               # first, on a fresh clone
godot --headless --path project --script res://tools/check_project.gd  # does every file load?
godot --headless --path project res://tests/tests.tscn                 # rules and saving
```

`godot --headless --quit` is not enough: it exits 0 even with a parse error. If battle or Expedition numbers changed, also run the balance checks in `docs/tech-notes.md`.

## Where things are

`project/` is the Godot root (`res://`): `data/` (numbers), `scenes/`, `scripts/` (`autoload/`, `resources/` for data types, `grove/`, `academy/`, `home/` and `expedition/` for rules, `views/` for drawing, `ui/`), `tests/`, `tools/`. `art/` holds the paintings at full size, `web_template/` the web shell, `tools/` the build scripts.
Scripts, scenes and data are `snake_case`, pictures `kebab-case`, autoloads and classes `PascalCase`. Use typed GDScript.
