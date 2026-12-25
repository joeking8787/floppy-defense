# Godot slice 1: paths and cleanse

Brings the Godot version level with the live Phaser game, and adds sound and saving.

**She can:** tap Play, drag Familiars from the tray to the 3x5 paths and between spaces, watch corrupted friends drift out of the portal, and see the moss-glow cleanse send them home to Floppy.

**Done when**

- The rules and numbers match `src/config.js` and `src/sim/`, with the same checks ported to `project/tests/`.
- Placing, sparkles, cleansing and coming home each have motion and a soft sound.
- Placed Familiars and the welcomed count are still there after closing and reopening.
- It installs beside the live game, plays with no internet, and the download is under 20 MB.

**Made of**

- Scenes: `main`, `title_screen`, `game_world`, `familiar_view`, `corrupted_view`, `burst`.
- Data: `balance.tres`, 4 Familiars, 3 corrupted Familiars.
- `Defense` holds the rules with no drawing, and emits `arrived`, `sparkle_sent`, `sparkle_landed`, `cleansed` and `returned`.
- `EventBus` carries `familiar_placed` and `friend_welcomed`, which also trigger a save.

**Left for later slices:** Stardust, Cozy Nook nests, the Familiar House, waves, Shimmer, the spore bomb, Thornback, settings and save export. Until the Familiar House and waves exist, `balance.tres` holds a free starting tray and a fixed order of arrivals.

**Worth knowing**

- `tools/build_web.py` stores the engine gzipped (32 MB becomes 9.5 MB) and `web_template/index.html` unpacks it, so the whole game is about 13 MB. It also stamps `sw.js` with a version made from the files, so nothing needs bumping by hand.
- On the web Godot copies `user://` to IndexedDB file by file. The shader cache is off there because its entries slowed every save.
- The live game's service worker covers the whole site, so it has a line that leaves `familiars/` alone.
