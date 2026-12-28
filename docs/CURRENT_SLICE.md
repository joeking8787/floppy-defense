# Current slice: decorating Floppy's room

Status: agreed by the owner on 2026-12-28
Roadmap step: C1b, the second half of C1. C1a is built (PR 62). Size: one coding session, **after painting requests 1, 5, 6 and 7 of [the list](plans/2026-12-28-decorating.md) are in `art/home/`**. If they aren't, stop and say so.

## Goal
She taps Decorate, pulls furniture out of a tray into her room, moves it about, hangs windows and pictures, and changes the wallpaper and the floor. It is her room, and it stays as she left it.

## Fits the game
- **Pillar and loop:** "The Academy is my place": decorating inside is a main loop (28), and a new reason to earn Bricks with orders.
- **Locked decisions:** 7, nothing is earned inside. 9, nothing she owns is lost. 12, only Bricks pay. 17, saves survive. 26, the cottage is hers.

## Files
Paths are under `project/`, apart from the first two.
1. `docs/plans/2026-12-28-decorating.md`, read: every piece with its id, size, price and line, and [the sketch](plans/2026-12-28-decorating.jpg).
2. `tools/make_painted_art.py`, edit: `ROOM` (56) and `ROOM_FILLS` (60).
3. `data/home/`, `scripts/resources/furniture_data.gd`, `room_data.gd`, `catalog.gd` (156), edit: `cost`, and whether a piece stands, lies or hangs. A new small type for wallpapers and floors.
4. `scripts/home/room.gd`, edit: the rules. `scripts/home/cottage.gd`, new: what she owns and where it is. `scripts/autoload/game_state.gd` (69, 338, 367), `save_manager.gd` (5), `older_saves.gd` (67), edit.
5. `scripts/home_world.gd`, `scripts/views/furniture_view.gd`, `scripts/ui/academy_hud.gd`, edit. A decorating mode and a tray, new. `scripts/views/move_mode.gd`, read: the same feel, colours, glide and words. `scripts/ui/plot_panel.gd`, read: cards with a price or "Yours".
6. `tests/tests.gd`, edit: the room's tests (1595 to 1810), the version 12 save (2580).

## What to know
- **Screen, 1180 x 820:** Decorate is in the corner where Move is outside. It slides the room up by 100, which leaves a tray 126 high below the floor: three tabs (stands; hangs and lies; walls and floors), cards that scroll sideways, Undo and Done. Her Bricks show top left, the gear is hidden. Floppy waits on the doormat, so nothing can land on her. Coming in, she starts there too: `start` (7, 4.6) isn't kept free.
- **One grid:** squares of 64 px. The floor is y 0 to 5. The wall is y -4 to -1, for what hangs. Windows are hanging pieces, so `window` and `window_at` go: the round-top one starts at (4, -3), 2 by 2.
- **Taking a piece out:** pull its card up into the room, or tap it and it lands on the first free place. A sideways swipe scrolls. **Moving:** drag it. **Putting away:** drag it onto the tray. Green squares fit, amber don't, and let go on amber it glides back. Nothing changes until she lets go.
- **What fits:** wholly on the floor, or on the wall. Two of the same sort never overlap: standing, lying or hanging. Furniture may stand on a rug and in front of a picture. Rugs don't stop her walking. Nothing lies on the doormat. Only rugs may cover `kept_free`.
- **Never trapped:** from the doormat she can always reach every `kept_free` doorway and a side or the front of every standing piece. Otherwise: "Floppy needs to get past".
- **Paying:** the price is taken when a piece is first put down, never while it is held. After that it is hers. The card shows "Yours" and how many while some are in the tray, and the price for one more when none are. Too few Bricks: the card is pale and says "A few more Bricks first". A wallpaper or floor is paid once and changes with a tap.
- **Undo** goes back step by step to when she tapped Decorate, and gives back Bricks paid in that step.
- **Hers from the start:** bed, chest, round-top window, Cream Plaster and Warm Planks in place; Braided Rug and Moss Pot in the tray. The hint "Make it your own! Tap Decorate" shows while both gifts are still in the tray.
- **Outside decorating,** tapped standing and hanging pieces hop and show their line, as now. She walks to the floor below a hanging one. Tapping a rug only walks.
- **Picture memory:** the room uses 227 MB, the Academy 258. Load only the wallpaper and floor on show, and let the old one go. Their cards use small swatches from the packing script.

## Out of scope
Colours, families' sets, keepsakes, trophies and lamps that light (C3). More rooms (C2). Visitors and what friends say about it (C5). Turning a piece, and things on top of tables. Resting in the bed. The Quest Book. New sounds. The tray outside (G4).

## Saving
`save_version` 12 to 13. New: `"home": {"rooms": {"center": {"wall", "floor", "furniture": [{"id", "x", "y"}]}}, "tray": {id: count}, "papers": [ids she owns]}`. The migration adds the starting room and the two gifts. On loading, a piece that no longer fits goes to the tray, and an unknown id is left out. Saved after every change. The tests load a version 12 save with the cottage mended, one with it cracked, and a muddled 13.

## Done means
- [ ] She takes pieces out by pulling or tapping, moves them and puts them away. Green and amber show where they fit. Every button and card is at least 64 x 64.
- [ ] She hangs windows and pictures, lays rugs under furniture, and changes the wallpaper and floor with a tap.
- [ ] Each piece costs its Bricks once and is hers for good. She never pays for one that didn't fit, and Undo brings the Bricks back.
- [ ] No arrangement traps Floppy, blocks a later doorway or covers the doormat. She walks around, behind and in front of everything correctly.
- [ ] Everything is where she left it after going out, moving the cottage, and closing the game, also in the middle of decorating.
- [ ] A version 12 save opens with nothing lost, and her room as it was, with two gifts in the tray.
- [ ] Picture memory inside stays below the Academy's with the room full, and is no higher outside afterwards.
- [ ] It works offline. Project check and tests pass, with new tests for fitting, ways, paying, Undo and the saves. A new piece needs only a picture and a data file.
