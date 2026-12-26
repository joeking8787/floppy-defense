# Handoff: the calm look paintings

**Used on 2026-12-26.** The five cut-outs moved from `art/calm-look/` over the old ones in `art/academy/`. What came next is in `2026-12-26-calm-look-built.md`.

**Done:** the five props of `docs/plans/2026-12-26-calm-look.md` (pictures 6 to 10) are painted. The game doesn't use them yet, and nothing that was in `art/` changed.

- `art/calm-look/*.webp`: cut out and ready to use. `art/originals/calm-look/*.jpeg`: as painted, on magenta.
- The owner chose the greyer stone, so the cut-outs are recoloured: less yellow in the fountain, and the bridges 7% darker with a yellow blush taken out.
- The owner has not looked at the bridges and benches yet.

**Next, in the calm look code step** (its finish line is still to be agreed with the owner):

1. Copy the five over the same names in `art/academy/bridges/` and `art/academy/things/`, then run `tools/make_painted_art.py`.
2. `bridge_across()` cuts along an arch. The new near wall is level: its top is at 0.555 of the height and its two posts start at 0.50, so cut by column. The deck is shallower, so check the 1.45 stretch.
3. `broken_bridge()` keeps rows `split - 60` to `split + 90`. The new planks need about 228 to 480 (of 678 at 330 wide).
4. The new benches are lower: 1196 x 476, where the old ones are 1210 x 557. Check them against the Portal Circle.

**For the next Gemini batch:** words don't change the tilt or the perspective. A flat drawing made by a script, attached as a "guide" to paint over, did it first time.
