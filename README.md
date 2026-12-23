# Floppy Defense

An offline 2D idle tower defense game for iPad, set in the world of the Floppy Tales storybook.

Familiars guard three forest paths, wear the Dragon-Blight off corrupted Familiars drifting out of the portal, and send them home healed. Nobody is ever hurt or lost.

## Run it

```
npm install
npm run dev
```

`npm test` checks the rules. `npm run build` makes the finished game in `dist/`. Every push to `main` is tested and published to GitHub Pages, which needs **Settings > Pages > Source** set to **GitHub Actions**.

## The Godot version

The game is being rebuilt in Godot 4 as **Familiars**, one playable slice at a time. It is published beside the live game, at `/floppy-defense/familiars/`.

```
tools/install_godot.sh ~/godot && export PATH=~/godot:$PATH      # Linux; the pinned version is in the script
godot --headless --path project --import                         # first, on a fresh clone
godot --headless --path project --script res://tools/check_project.gd   # does every file load?
godot --headless --path project res://tests/tests.tscn           # rules and saving
python3 tools/build_web.py                                       # finished game in dist/familiars/
```

| Where | What |
| --- | --- |
| `project/data/` | Every number in the game: pacing in `balance.tres`, one file for each Familiar and corrupted Familiar |
| `project/scripts/defense/` | The rules of the paths, with no drawing in them |
| `project/scenes/`, `project/scripts/views/` | What is on screen |
| `project/scripts/autoload/` | Signals, game state and saving |
| `web_template/` | The page around the game, its offline storage and icons |
| `tools/make_sounds.py` | Makes the sound effects |
| `tools/make_pixel_art.py` | Draws the pictures and icons; the style is in `docs/pixel-art.md` |

## Find your way around the live game

| Where | What |
| --- | --- |
| `src/config.js` | Every number in the game |
| `src/sim/` | The rules, with no drawing in them |
| `src/scenes/` | What is on screen and how touch works |
| `src/art/files/` | The pictures; replace a file to change one |
| `build/` | Makes the service worker that lets the game run offline |
| `docs/game-lore-sheet.md` | Names, looks and tone |

`PREVIEW` in `src/config.js` holds the free starting tray and the order of arrivals. It stands in for the Familiar House and the waves until those are built.
