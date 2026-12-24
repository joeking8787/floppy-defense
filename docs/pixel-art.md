# Pixel art style

Every picture in the Godot game is pixel art. The storybook paintings and [the lore sheet](game-lore-sheet.md) still decide who the characters are, what they wear and how tall they are; this page decides how they are drawn. Descriptions of pencil or paper elsewhere no longer apply to the game.

## The grid

- One art pixel is **4 units** in the grove, which is drawn at three quarters size to fit the whole base: 3 logical pixels on screen. Counters and cards draw it at 4. The title screen shows its two big characters at 6.
- The world tile is **16x16**. A space in the grove is 32 pixels, two tiles across, so farm and exploration maps can share the grid.
- Familiars are 28 to 38 pixels wide. Floppy is 48x60; Sydney matches her height, Mushy will too, and Gregory will be taller. The Dragon is the biggest thing on screen.
- Draw at the final size. Never shrink a painting to make a sprite, and don't mix pixel sizes in the same scene. The one exception: a Lumari from level 3 is drawn a third bigger, so growing up shows.

## The look

- Light comes from the top left. Shapes get 3 or 4 flat tones, with no gradients or blur. Soft light is a checkerboard.
- Outlines are a dark version of the thing itself (brown around Twinkle, violet around Mariposa), never black.
- Eyes are 2x3 with a white glint, set wide and low, with pink cheeks.
- The Dragon-Blight shows as violet cracks and a small frown. A beaten dinosaur comes apart one art pixel at a time (`crumble.gdshader`) and blows away as dust.
- A rarity is a colour behind the Lumari: green, blue, violet, gold.
- A shimmer is `shimmer.gdshader`: it recolours the outline the Lumari already has (gold, icy or rainbow) and tints the rest, so no kind needs new pictures. Glow Weather lays coloured bands over the grove with `sky.gdshader`.
- Characters are our own. Cozy farm games are the mood, not a source of sprites.

## Frames

A character is one strip: rest, halfway, moved, blink. `PixelSprite` plays it. Extra frames are poses, like Floppy's cheer.

Move things by whole art pixels when they bob (`Art.snap`), and don't rotate them.

## Changing or adding a picture

The pictures in `project/assets/sprites/` are drawn by `python3 tools/make_pixel_art.py` (needs Pillow and NumPy). The drawings and colours are in `tools/pixel_art/`: `characters.py`, `dinosaurs.py`, `grove.py` and `world.py`. The same script makes the app icons.

To paint one by hand instead, save a PNG of the same size over the old one and take its line out of `sheets()`, so the script doesn't replace it.

The letters are Jersey 10 (SIL Open Font License).
