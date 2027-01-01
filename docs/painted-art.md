# Painted storybook art

The owner chose painted storybook art for the whole game on 2026-12-24, and every picture in it is now painted. Don't draw pixel art.

## The look

Soft watercolour with fine brown ink lines, warm light, gentle faces. Seen square on, like a storybook stage, never at an angle. No words, frames, outlines or shadows in the picture: the game adds those, and draws sparkles and glows itself. Names, looks and heights come from `docs/game-lore-sheet.md`.

The scenery and poses are made with an AI picture tool from the owner's own character designs, then cut out here. Say so wherever the game credits its art.

## From painting to game

1. The cut-out goes in `art/` as WebP, at the size it was painted, with a clear background.
2. Add it to `tools/make_painted_art.py`, or `tools/make_battle_art.py` for the battle, with the size it has in the world, and run that (it needs Pillow and NumPy; a word after it packs only the pictures with that word in their name). Change the painting or the script, not the packed picture.
3. The script writes import settings for a new picture: **mipmaps on**, so it doesn't shimmer when it is drawn small, and lossy compression.
4. Show it with `Art.sprite(texture, frames)`, or `Art.dress` for a sprite that is there already. `Art.unit` knows how much of the world one pixel covers from the folder: `academy/` (big things, 1 pixel for each unit), `small/` (1.5), `battle/` (1.2), `battle-big/` (1, the Dragon and the portal), `home/` (4/3, Floppy's room), `interiors/` (4/3, inside the other buildings) and `ui/` (2, for what also stands on panels). `Art.painting` is for a picture that belongs to no folder, sized by how tall it stands.
5. A building or a piece of scenery at the Academy is named by its path (`BuildingData.picture`, `Scenery.THINGS`), never preloaded. `RegionLoader` loads it when Floppy is near and lets it go when she leaves, so a preload anywhere would keep it in memory for good.

6. The pictures of Floppy's room are named by their paths too, in `data/home/`. `HomeWorld` loads them as it opens and they go with it.

Smooth filtering is the project's default.

A tile is 64 units at the Academy, where Floppy stands about 240 tall with her ears. The Academy is drawn at 0.38, which makes her 11% of the screen's height; the owner asked for 10 to 12%, more than in battle. Bubbles there are drawn larger than life (`MapWorld.LARGER`), so a finger can still hit them. A battle map shows more ground at once: a tile is 128 units, Floppy stands 148, dinosaurs and Lumari 124 to 160, and Ember the Dragon 328. The screen is 1640 units high, so that is 8 to 10% for characters and 20% for the Dragon.

There is no size limit, so pack pictures at the size they need to look good. A full-screen painting takes about 1.3 MB and a character's sheet about 0.5 MB.

## The Academy's ground

`scenes/ground.gdshader` paints it from the letters of the map: textures that repeat, with uneven edges where they meet. The script makes them repeat without a seam.

**Nothing she walks on has a hard ink line** (the owner's choice, 2026-12-26), **but calm never means flat** (2026-12-28): "Calm should not remove textures and realistic construction." The Academy uses its own grounds, `ground/wash-*`, made from the paintings in `art/academy/ground/`:

- **Grass, water and banks** are washes from `wash()`; `WASHES` says how much colour and light each keeps. The shader lays grass and water over themselves at three sizes, so no repeat shows.
- **Dirt and stone** keep the grit and stones of their painting, from `textured()` and `TEXTURED`: ink lifted to a warm brown, 8 to 20% less colour, 5% darker and a little cooler. The script draws the pebbles. They have one layer each, or every stone would show three times. Dirt changes over to another piece of itself in places. Paving is laid out anew on a square as wide as the plaza (`larger()`, and `PAVING` in the shader), with a shade of its own for each stone. A test fails if either goes flat or changes colour.
- **Paving ends in a kerb** of pale stones that follows its edge (`KERB` in the shader).

The shader only paints a ground where it can be seen. Its `ink` is 0 here and 1 on an Expedition, which keeps the painted grounds.

**Buildings and scenery** get softer ink as they are packed: `soft_ink()` turns thin dark lines into a warm brown close to the colour beside them. Add a new Academy thing to `SOFT_SCENERY`. The trees and bushes that also grow on an Expedition have a second, untouched copy there, `small/woods-*`.

**Bridges and waterfalls** stand where the map's letters say (`Scenery`). The bridge that goes across is cut into the far wall with the deck, and the near wall. Only the plain deck is stretched. `ACROSS_*` says where to cut. The deck runs on past its posts (`ACROSS_LANDING`) and the shader draws road under it, so no water shows at its ends. The decks are painted plain, and `slabs()` lays them with squarish stones that match the walls. `DECK`, `BREAK` and `PLANKS` say where the deck of an upright bridge is.

Fences, walls and hedges are cut into tile-wide pieces that join, and long pictures are shortened by leaving out a piece of the middle, never by squashing.

**Path edges** fray into the grass by themselves (`FRAY` and `FEATHER` in the shader), in small upright blades, and light glints on the water (`GLINT`). They stay clean against paving, and an Expedition's paths don't fray.

**Small details** are letters too: `details` in the region file, drawn by `DetailsView` from one picture (`DETAILS` in `make_painted_art.py`). They lie flat under everyone, block nobody, stay off the roads, and are left out under a building. `strewn` is the part of the region where blades and pebbles gather along the paths. Edges and corners are busy; roads stay calm and lawns stay open. The finds (`FINDS`: stumps, glowcaps, toadstools, the watering can and the basket) stay rare, but there is one on every screen (a test checks it). Lilies and reeds may only stand in water.

**The garden pieces** in `art/academy/garden/` are cut from a picture the owner made in Gemini (`docs/art/living-garden.jpg`, 2026-12-26), which is what the Academy's ground should feel like. They are only as sharp as that picture, so paint one again before using it any larger.

**Brush strokes** (`STROKES`) lie faintly all over the open lawn by themselves, so it isn't plain. **Grass at the foot** of beds, plots, lamps and boulders comes from `Tufts`, which hangs from the picture and sorts with it.

**The sway** is `scenes/sway.gdshader`, on `DetailsView` and `Tufts`. `LEANS` lists the letters that lean and how tall each is painted; everything else stays still. A new soft plant needs a line there. The shader reads how far and when from the colour a piece is drawn with, and knows how many rows the picture has, so change `ROWS` when it grows (a test checks it).

**Warm light** (`WarmLight`) is a picture of a glow in gold, added to what is under it. Around a lantern or a window it hangs from the picture and sorts with it; the pools under the lamps lie flat on the ground. Where a building's lights are is in its data file (`lights`, in pixels of one frame), and they shine only once it is built. Keep one small and on its window: over a pale wall it soon washes the paint out.

**Shadows** are made in code (`ContactShadow`): a soft oval in dark olive. Whoever walks carries one as a child. What stands still is drawn by `ShadowsView` on the ground under everyone, because a shadow hanging from a tree would fall over Floppy's feet when she stands behind it.

**A building stands in the ground.** Its shadow is no oval but a tight dark band along the painted foot of its walls (`edges` in `feet.tres`, measured by the same tool), and grass grows up against it (`Tufts.grow_along`) wherever there is lawn, except on its `doorstep`. The owner asked for this on 2026-12-26, because long ovals made buildings hover.

**Who stands in front** is decided by the painted foot. `Feet.stand` puts a picture's position there as the map is read, and shadows are as wide as the foot. After adding or repainting something that stands at the Academy, run `godot --headless --path project --script res://tools/measure_feet.gd`; a test fails if you forget. For a scene put together by hand, `tools/stand_on_feet.gd` does the same from the editor.

## Floppy's room

It is drawn at 2/3, so a square of the floor is 96 units in its world and 64 pixels on the screen, and Floppy stands 160 there. `ROOM`, `FURNITURE` and `ROOM_FILLS` in the script have the sizes. The wall and the floor are pictures of their own behind `shell`, which has a clear opening for them; the script also cuts a small `swatch-` from each for its card. **A new piece** is a painting in `art/home/`, a line in `FURNITURE` and a file in `data/home/furniture/`, which says whether it stands, lies or hangs, how many squares it takes and what it costs. **A new wallpaper or floor** is a painting, its name in `ROOM_FILLS` and a file in `data/home/papers/`. `data/home/room.tres` says what is there from the start. The code draws the line between wall and floor and the shadows. `ShellView` lays the edge of the garden again, mirrored, on screens that show more than the painting.

## Inside the other buildings

They are drawn at 0.6, with the Academy's tile of 64 units, so Floppy stands about 145 pixels tall. A square of her cottage is 1.5 of these tiles, so cottage pieces fit as they are. `INTERIOR_PIECES`, `INTERIOR_WALLS` and `INTERIOR_FLOORS` in the script have the sizes: a back wall is 4 tiles tall, and walls and floors repeat every whole number of tiles, so a painting's left and right edges have to join. **A new piece** is a painting in `art/interiors/`, a line in the script and a file in `data/interiors/pieces/`; a letter in the building's map says where it goes. Run `measure_feet.gd` after it. The code draws the tops of the side and front walls, the shadows and the black outside (`WallsView`, `InteriorFloorView`). All of it is named by its path and goes when she leaves, so preload none of it. A wall whose two edges differ in colour goes in `UNEVEN_WALLS`, and a person with a pink rim from a magenta background in `PINK_RIMS`. A person painted with empty canvas around them goes in `IN_CANVAS`, or they float above their shadow.

## A battle

- `art/battle/clover-path.webp` is a ground put together from painted grass, path and trees, so that its path follows the map's data exactly. If one changes, change the other.
- Dinosaurs have nine poses, in this order: stand, blink, roar, three steps, lean, bump, dizzy. They face the viewer's left. `EnemyData.POSES` counts them.
- Each Lumari has a picture for each tier (`tier_textures`) with three poses: stand, blink, glow.
- The Ward Pylon (`art/expedition/ward-pylon.webp`) stands in every battle and Expedition. `tools/make_battle_art.py` makes its dim and dark pictures from the painting. It replaced the lanterns, whose paintings are still in `art/battle/`.
- Glows, shadows, dust, sparkles and the shimmers' light are drawn by `tools/make_battle_art.py`, not painted. The portal's and the eggs' spirals turn in `scenes/swirl.gdshader`.

## The main menu

`art/title-day.webp` and `art/title-night.webp` are one drawing in two lights, and the game shows the one that fits the iPad's clock. The day was made from the night by asking Gemini's picture editor to relight it, naming what may not move and where it stands. If one changes, make the other from it in the same way, then lay their edges over each other to check that nothing moved. An edited picture also downloads at twice the size of a new one.

The left third is calm, for the title and the buttons. The lantern's glow and the fireflies are drawn by the game (`LANTERN` in `title_screen.gd`).

This is the richest look in the game: gouache, ink only on what is near, and layers of distance.

## Standing out from the ground

The owner chose this on 2026-12-24, because characters blended into the maps. The finished plan is `docs/archive/2026-12-25-stand-out.md`.

- **Everyone alive has a dark brown outline**, about 3 units wide in a battle. The packing scripts add it (`outlined`), so never paint one. Scenery, buildings, stones and Ward Pylons have none, only the soft brown lines they are painted with.
- **Battle maps are softened** as they are packed (`soft`): a little less colour, paler, less fine detail. Put every new map through it.
- **An Expedition's ground and scenery** get the same from `scenes/ground.gdshader` (`calm`) and `scenes/soft.gdshader`. What she uses keeps its full colour: Ward Pylons, crates, the hideout.
- **The Academy's scenery keeps its colours**, because exploring it is the point. Its ground is calm instead, and everyone has a soft olive shadow (below). Battles and Expeditions use `Art.SHADE`.

To check a new character or map, turn a screenshot grey and blur it a little. You should still find everyone.

## Panels and buttons

`PaintedBox` stretches the middle of a painted frame and keeps its corners. The theme uses it for every panel and button.

## Characters

A character is painted as a 3 x 3 sheet of poses and cut into single pictures. Everyone without a puppet walks with nine: front, side and back, each standing, left foot forward and right foot forward. The side faces right, and the game flips it for left.

In the packed sheet all frames are one size, stand on the same line, and are centred on the body rather than the hands or ears. Keep the poses at the size they were painted beside each other; never stretch one to match another.

Everyone else at the Academy has three poses in the game, stand, blink and wave, and `Person` plays them. New paintings have six, with talk, act-1 and act-2 as well (the skill `gemini-pictures` has the list); those three wait for their code. A dinosaur gets a second sheet of nine, its attack, guard and rocked poses, which waits for F8a. Movement comes from the code: small hops, a slight breath, a gentle sway. The Calm setting turns those off.

## Puppets

Floppy, Gregory and Sydney are puppets: separate painted pieces in `art/puppets/`, moved by the game, so they are smooth at any speed. Nobody needs a new picture for a new movement.

- Pieces are named `side-`, `front-` or `back-` and what they are. The side faces right.
- **An arm is one piece**, sleeve and paw together, painted straight. The game bends it along a curve. Never cut it at the elbow.
- **Shoulders:** hang the near arm in the middle of the armhole painted on the body, not by eye. In `PuppetRig` that is the `at` of the arm.
- The packed picture has the paint in its top half and the pieces' shapes in ink below. The game draws all the ink first, a little larger, and the paint over it, so a hero has one outline round everything.
- `PuppetRig` hangs the pieces together, and `HeroPose` has the movements.
- To add a hero: ask for separate parts of a paper puppet with round joints painted longer than they show, on a flat background, with the character's own picture as reference. A hero who is only ever drawn small gets fewer pixels in `PUPPET_DETAILS`. Then add the scales to `PUPPETS` in `make_painted_art.py` and a rig to `PuppetRig`.

## Expeditions

- The ground is painted from the letters of the map with the Academy's shader, twice as large and twice as fine.
- Painted and waiting for their code: `art/siege/`, `art/maps/`, the charms, treats and other materials in `art/academy/items/`, the traits in `art/academy/icons/`, two more skill buttons, and the hedgehog and owl families.

## Spells

`art/spells/` holds a spell for each hero: Floppy's Word of TRUTH, Gregory's Frost Stomp, Sydney's Prism Light and Mushy's peppermint spore bomb. All but Mushy's are in the game. His is painted and waiting for its code.

- `cast-1` to `cast-9` is the hero, facing right, and `magic-1` to `magic-9` is the spell, drawn apart so that it can land on a dinosaur. Both play in order. Frame 6 is the strongest moment of the magic, so hold it longest.
- Every frame is 420 x 380. Heroes stand on the line at 366 and are centred on the body, so the frames line up as they are: don't trim them. A hero stands about 300 tall in them.
- `make_painted_art.py` packs a hero named in `CASTERS` into two sheets of 3 x 3. The hero gets the outline. The magic doesn't, because it swallows thin ribbons and sparkles.
- A hero named in `NARROW_SPELLS` loses the empty edges of the frames, to save memory. When the magic's frames get lower, make `magic_height` smaller by the same share.
- `HeroData` says how long each frame shows, how big it is and where the magic appears. Frame 6 has to start just as the spell lands, and a test checks that.
- `friends/` has Twinkle, Grizzla and Mariposa gathering, bursting and swooping.

## Letters

Two fonts, chosen by the owner on 2026-12-24, both under the SIL Open Font License and in `project/assets/fonts/`. **Clara** Bold is for titles: the `Title` and `ForestTitle` styles in `data/theme.tres`. **Jost** Medium is for everything else, with its line height trimmed to fit the panels. Neither has hearts or stars, so draw those as pictures.
