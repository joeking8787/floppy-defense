# Floppy Tales: Garland Academy

An offline hero-defense game for iPad in painted storybook art, set in the world of the Floppy Tales storybook. Built in Godot 4 and published at `/floppy-defense/`.

Floppy runs wherever she is tapped and fights the Blight-maddened dinosaurs marching on her Glow Lantern. The Lumari she hatches guard the tower stones along the path. Beaten dinosaurs crumble into dust and drop Stardust, enough Stardust pops a portal-egg, and on every fifth wave a Dragon comes.

## Run it

```
tools/install_godot.sh ~/godot && export PATH=~/godot:$PATH      # Linux; the pinned version is in the script
godot --headless --path project --import                         # first, on a fresh clone
godot --headless --path project --script res://tools/check_project.gd   # does every file load?
godot --headless --path project res://tests/tests.tscn           # rules and saving
python3 tools/build_web.py                                       # finished game in dist/
```

Every push to `main` is tested and published to GitHub Pages, which needs **Settings > Pages > Source** set to **GitHub Actions**.

For testing, tap the Stardust total three times quickly: it opens a panel that adds Stardust and eggs, calls Glow Weather, skips to the Dragon and speeds up time.

## Find your way around

| Where | What |
| --- | --- |
| `project/data/` | Every number in the game: pacing in `balance.tres`, one file for each Lumari, dinosaur, skill and weather |
| `project/scripts/grove/` | The rules, with no drawing in them |
| `project/scenes/`, `project/scripts/views/`, `project/scripts/ui/` | What is on screen |
| `project/scripts/autoload/` | Signals, game state and saving |
| `web_template/` | The page around the game, its offline storage and icons |
| `tools/make_painted_art.py`, `tools/make_battle_art.py`, `tools/make_sounds.py` | Make the pictures, icons and sounds |
| `docs/` | The lore sheet, the painted art style and plans |
