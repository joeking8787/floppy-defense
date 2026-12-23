# Floppy Defense

An offline 2D idle tower defense game for iPad, set in the world of the Floppy Tales storybook.

Familiars guard three forest paths, wear the Dragon-Blight off corrupted Familiars drifting out of the portal, and send them home healed. Nobody is ever hurt or lost.

## Run it

```
npm install
npm run dev
```

`npm test` checks the rules. `npm run build` makes the finished game in `dist/`. Every push to `main` is tested and published to GitHub Pages, which needs **Settings > Pages > Source** set to **GitHub Actions**.

## Find your way around

| Where | What |
| --- | --- |
| `src/config.js` | Every number in the game |
| `src/sim/` | The rules, with no drawing in them |
| `src/scenes/` | What is on screen and how touch works |
| `src/art/files/` | Drop real artwork here to replace a placeholder |
| `build/` | Makes the service worker that lets the game run offline |
| `docs/game-lore-sheet.md` | Names, looks and tone |

`PREVIEW` in `src/config.js` holds the free starting tray and the order of arrivals. It stands in for the Familiar House and the waves until those are built.
