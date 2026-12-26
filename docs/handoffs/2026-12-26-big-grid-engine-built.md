# Handoff: the big grid's engine (G2a) is built

**Done:** G2a of `docs/plans/2026-12-26-big-grid.md`. G2b waits until the owner has merged this and tried it on the iPad.

- **Map:** `map.tres` holds regions (`RegionData`). `MapData.ground` and `things` are the letters of the whole world, joined from them. Where no region is drawn it is rock.
- **Pictures:** `RegionLoader` loads one a frame within 44 tiles of a region and lets go after 60. Entering the Academy loads all at once, behind the dark screen: about half a second longer than before.
- **Never preload** a building or scenery picture. They are paths in `BuildingData.picture` and `Scenery`.
- **`AcademyWorld`:** `_show_region` and `_hide_region` build and remove what stands in one. `_view(spot)` is null when she is far away.
- **Scenery** more than 8 tiles outside the screen is hidden (`_hide_what_is_far`).

**Checked:** 100 tests, balance, 638 pictures byte for byte, eight Academy views, a battle and an Expedition pixel for pixel, and the exported build at 1180 x 820 offline with a version 7 save. **Not checked:** a real iPad.

**For G2b:** the layout and its coordinates are in the plan, and all of it is agreed. Change the region file first. Bridges are still placed by hand in `academy_world.tscn`. `FOUNTAIN` in `academy_world.gd`, `home` in `badger_hollow.tres` and several tests hold places on the old map. Mark locked ground in `MapData` then, and give regions without letters a closed gate.
