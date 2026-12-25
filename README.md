# Floppy Tales: Garland Academy

A cosy town-building game for iPad with battles and rescues, in painted storybook art, set in the world of the Floppy Tales storybook. Built in Godot 4 and published at `/floppy-defense/`.

Floppy walks around Garland Academy, grows and bakes things, and rebuilds what the Dragon cracked. On Clover Path she and the Lumari on the tower stones keep the Glow Lantern lit against Blight-maddened dinosaurs, which crumble into dust. On Expeditions she and Gregory light the way home for families hiding in the woods. Battles and rescues bring back what the Academy needs.

Start with [the game spine](docs/GAME_SPINE.md) for what the game is, and [the roadmap](ROADMAP.md) for what is built and what comes next.

## Run it

```
tools/install_godot.sh ~/godot && export PATH=~/godot:$PATH      # Linux; the pinned version is in the script
godot --headless --path project --import                         # first, on a fresh clone
godot --headless --path project --script res://tools/check_project.gd   # does every file load?
godot --headless --path project res://tests/tests.tscn           # rules and saving
godot --headless --path project res://tests/balance.tscn -- good # is the battle as hard as it should be?
python3 tools/build_web.py                                       # finished game in dist/
```

Every push to `main` is tested and published to GitHub Pages, which needs **Settings > Pages > Source** set to **GitHub Actions**.

For testing, tap the Stardust total three times quickly: it opens a panel that adds Stardust, opens every Lumari and skill, calls Glow Weather and speeds up time. Three taps on the Bricks at the Academy open one for the Academy.

## Find your way around

| Where | What |
| --- | --- |
| `project/data/` | Every number in the game: pacing in `balance.tres`, one file for each Lumari, dinosaur, hero, map, building and weather |
| `project/scripts/grove/`, `academy/`, `expedition/` | The rules of each mode, with no drawing in them |
| `project/scenes/`, `project/scripts/views/`, `project/scripts/ui/` | What is on screen |
| `project/scripts/autoload/` | Signals, game state and saving |
| `web_template/` | The page around the game, its offline storage and icons |
| `tools/make_painted_art.py`, `tools/make_battle_art.py`, `tools/make_sounds.py` | Make the pictures, icons and sounds |
| `docs/` | The game spine, the lore sheet, the full story dossier, the painted art style, plans, and an archive of what is out of date |
