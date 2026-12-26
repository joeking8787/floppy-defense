# Handoff: the calm look (G1) is built

**Done:** everything in `docs/plans/2026-12-26-calm-look.md`. G2 is not started.

- **Ground:** `wash()` in `tools/make_painted_art.py` makes the Academy's five washes. `GroundView` picks them, and the shader's `ink` is 0 there and 1 on an Expedition.
- **Scenery:** `soft_ink()` runs on everything in `SOFT_SCENERY`. A new Academy thing has to be added to that list.
- **Expeditions** use `small/woods-*` for the seven plants they share with the Academy. Don't point them back.
- **Shadows:** `Art.academy_shadow()`, and `FloppyView.shade`. Keepers and builders have one now; they had none.
- **Top bar:** `AcademyHud.BAR_HEIGHT` and `HintBar.slim()`. The gear's touch area is still 92 tall, through `PaintedBox.clear_below`.
- **Also fixed:** a basket with every kind of item ran under the gear.

**Checked:** 96 tests, balance, checksums of 618 character, battle and UI files, battle and Expedition screenshots identical pixel for pixel, and the exported build at 1180 x 820 with the network off. **Not checked:** a real iPad.

**For G2:** the washes repeat every 640 units (stone 410), with a slow change of light over them. Look for a pattern once more ground shows at a time.
