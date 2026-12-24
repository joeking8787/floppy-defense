# Pixel art style

**The game is moving to painted storybook art: see `docs/painted-art.md`.** This page describes the pixel pictures that haven't been replaced yet. Don't add new ones.

Every picture in the Godot game is pixel art. The storybook paintings and [the lore sheet](game-lore-sheet.md) still decide who the characters are, what they wear and how tall they are; this page decides how they are drawn. Descriptions of pencil or paper elsewhere no longer apply to the game.

## The grid

- One art pixel is **4 units** in a battle, which is drawn at half size so a whole map fits: 2 logical pixels on screen. Counters and cards draw it at 4. The title screen shows its two big characters at 6.
- The world tile is **16x16**. A space in a battle is 32 pixels, two tiles across, or 64 logical pixels on screen.
- Familiars are 28 to 38 pixels wide. Floppy is 48x60; Sydney matches her height, Mushy will too, and Gregory will be taller. The Dragon is the biggest thing on screen.
- Draw at the final size. Never shrink a painting to make a sprite, and don't mix pixel sizes in the same scene. The one exception: a Lumari on a tower stone is drawn a little bigger with each tier, so growing up shows.

- The Academy uses the same art as a battle, drawn at full size. Its map is 96 x 54 tiles of 16 pixels, and buildings face the camera.

## The look

- Light comes from the top left. Shapes get 3 or 4 flat tones, with no gradients or blur. Soft light is a checkerboard.
- Outlines are a dark version of the thing itself (brown around Twinkle, violet around Mariposa), never black.
- Eyes are 2x3 with a white glint, set wide and low, with pink cheeks.
- The Dragon-Blight shows as violet cracks and a small frown. A beaten dinosaur comes apart one art pixel at a time (`crumble.gdshader`) and blows away as dust.
- A rarity is a colour behind the Lumari: green, blue, violet, gold.
- A shimmer is `shimmer.gdshader`: it recolours the outline the Lumari already has (gold, icy or rainbow) and tints the rest, so no kind needs new pictures. Glow Weather lays coloured bands over the battle with `sky.gdshader`.
- Characters are our own. Cozy farm games are the mood, not a source of sprites.

## Frames

A character is one strip: rest, halfway, moved, blink. `PixelSprite` plays it. Extra frames are poses, like Floppy's cheer.

Move things by whole art pixels when they bob (`Art.snap`), and don't rotate them.

Strips for the Academy (`sprites/academy/`): a building is cracked, scaffold, built. A garden bed or tree is empty, sprout, half grown, ripe. Fences, walls and hedges have 8 frames, adding up their neighbours: 1 left, 2 right, 4 below. To swap a building's picture, keep the frame size and the bottom edge where they are, or change `foot` in its data file.

The ground is a set of sheets with soft edges (`tools/pixel_art/tiles.py`). A column is which of a tile's four corners belong to that ground, and a row only varies the texture. `ground_view.gd` lays them, so change the two together.

## Changing or adding a picture

The pictures in `project/assets/sprites/` are drawn by `python3 tools/make_pixel_art.py` (needs Pillow and NumPy). The drawings and colours are in `tools/pixel_art/`: `characters.py`, `dinosaurs.py`, `lumari.py` (the ones on tower stones), `grove.py`, `world.py`, and for the Academy `tiles.py`, `buildings.py` and `academy.py`. The same script makes the app icons.

A battle map's ground is one picture in `project/assets/maps/`, 1458 x 820, and no script draws it. The screen shows the middle 1180 to 1458 of it. The path in the map's data file must follow the painted one.

To paint one by hand instead, save a PNG of the same size over the old one and take its line out of `sheets()`, so the script doesn't replace it.
