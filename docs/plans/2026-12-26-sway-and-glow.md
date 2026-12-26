# Plants that sway and lamps that glow

The last part of the **Living ground** step in [the building world](../../ROADMAP.md#the-building-world). The first part, the small details on the ground, is built: [before and after](../screenshots/2026-12-26-living-garden.jpg).

**Status:** built on 2026-12-26, after the owner said to build it. [Before and after](../screenshots/2026-12-26-sway-and-glow.jpg). The owner still has to like the sway and the light, and walk it on the iPad.

**Two things came out differently.** Each window of the Hall has its own small light, because one over a pair lit the wall between them. The pools under the lamps lie flat on the ground under everyone, instead of hanging from the lamps, so they never cover Floppy's feet.

**Added at the owner's wish:** buildings seemed to hover, so their shadows follow the foot of their walls now, and grass grows against them. [Before and after](../screenshots/2026-12-26-building-shadows.jpg).

## Why

The Academy is full of small things now, but they stand as still as a photo. A little movement and warm light make it feel alive and lived in. The owner asked for both when the step began.

## Spine

1. **Pillar:** "The Academy is my place, and everything I do helps it." The grass moves around her, and a building she mends lights up.
2. **Loop step:** build. Mending a building turns its lights on.
3. **Takes from:** the Bricks from battles and rescues that pay for mending. Nothing new.
4. **Gives to:** no other mode. It is mood.
5. **Story:** none, and no Quest Book task. The light coming back fits chapter 1, the cracked Academy.
6. **Where she finds it:** the whole Academy map, as soon as it opens.
7. **Decisions:** it changes none of the locked ones.

## What the owner decided

- The sway is gentle, and stays still in the Calm setting.
- The glow sits at lamps and windows. It is made with glow pictures, not real lights.
- Everyone stays easy to spot, and the game runs as smoothly as before.

## What she can do

1. She opens the Academy. Grass, ferns, flowers and reeds lean softly, each at its own pace.
2. Every lamp has a warm light around its lantern and a faint pool of light on the ground below.
3. The windows of the Hall and the Café glow, and so do the Library, the Observatory and the dorms once she has mended them. Cracked buildings are dark.
4. She mends one of them, and its windows light up with it.
5. With Calm on, every plant stands still and the light is steady.

## Sway

| | |
| --- | --- |
| **Leans** | Tall and short grass, ferns, clover, flowers, reeds, the strewn blades, and the grass at the foot of things (`Tufts`) |
| **Stays still** | Stumps, stones, mushrooms, tools, fallen leaves, lily pads, stepping stones, flower bushes, brush strokes. Trees and big bushes too |
| **How far** | The tip moves about 4 units to each side, less than 2 points on the iPad. The root never moves |
| **How fast** | 3 to 5 seconds there and back. Neighbours are a little out of step, so a soft wave runs through the grass |

A small shader on `DetailsView` and `Tufts` does it, so the graphics chip works it out and nothing is drawn again. It has to know a plant's root from its tip and which pieces lean, although all of them share one picture. Try that first, on the web export too, because everything else in the sway rests on it.

## Warm glow

| | |
| --- | --- |
| **Lamps** | All 14 on the map: a soft light around the lantern, and a wide, faint oval on the ground |
| **Windows** | One soft light over each group of lit windows, not one for each pane |
| **Lit** | Hall (faint, through the stained glass), Café, and the Library, Observatory and both dorms once mended. Their little door lanterns glow too |
| **Dark** | Anything still cracked, everything that can't be mended yet, and the Greenhouse: its glass is painted clear, with no lamp inside |
| **Colour** | Pale gold, like the paint inside the lamps. Weak enough that the painted window frames stay clear |
| **Movement** | The strength drifts by about 5% over several seconds. It never flickers or blinks |

- **The picture:** `assets/painted/battle/glow.webp` is there already. Use it if it looks right in gold, and otherwise make one in the same script. Nothing needs painting.
- **In front or behind:** a glow hangs from its lamp or building and sorts with it, so the light never lies over Floppy when she stands in front.
- **Where the windows are** goes in the building's data file (`BuildingData`), so moving a building in G3 takes its light along.
- **The same all day.** The Academy is painted in daylight. See the question below.

## What is touched

| Part | Change |
| --- | --- |
| `project/scenes/` | New `sway.gdshader` |
| `project/scripts/views/` | `details_view.gd`, `tufts.gd` (sway), `scenery.gd` (lamps), `spot_view.gd` (windows), and one new script that draws the lights |
| `project/scripts/resources/building_data.gd` | Where the lights are and how large |
| `project/data/buildings/` | Those places for the six buildings that light up |
| `project/tests/tests.gd` | The tests below |
| Docs | `docs/painted-art.md` and `ROADMAP.md` |

**Saving:** nothing changes. Whether a window is lit follows from what she has mended, which is saved already.

**Never touched:** characters, battles and Expeditions.

## Done means

- [x] Plants lean gently and their roots stay put. Nothing hard moves.
- [x] With Calm on, two pictures taken a second apart show every plant and light the same.
- [x] Every lamp glows. The windows on the list glow only when their building isn't cracked, and light up when she mends it. A test checks this.
- [x] In a grey, blurred screenshot everyone is still easy to find, also beside a lamp.
- [x] No light lies over Floppy when she stands in front of it.
- [ ] It runs as smoothly as before. On a computer: the time for one picture and the number of drawing steps, before and after, in the garden, at the plaza and in front of the Hall. On the iPad: the owner walks from corner to corner. **Measured without a graphics chip:** about 50 to 57 ms a picture both before and after, and drawing steps from 60 to 67 in the garden, 40 to 52 at the plaza and 39 to 52 at the Hall. The iPad is still to do.
- [x] Battles and Expeditions look the same, pixel for pixel.
- [x] The exported build works at iPad size with the network off.

**If it gets slow:** first drop the light on the ground, then the slow drift. The sway and the lit windows stay.

## Order of work

1. The sway on the garden block. Show the owner a short clip.
2. The glow on one lamp and the Café. Show before and after.
3. When the owner likes both: the whole map, the checks, and the pull request.

## Question for the owner

**Should the glow be stronger in the evening, by the iPad's clock?** The title screen already changes with the clock. Suggested: no, the same all day for now. A brighter glow on a sunlit lawn would look odd without an evening look for the whole Academy, and that would be a step of its own.

## Not in this slice

- An evening or night look for the Academy.
- Swaying trees, falling leaves, fireflies, butterflies or smoke from chimneys.
- Grass that bends when Floppy walks through it.
- Growing vegetables, and new bridge cobbles.
