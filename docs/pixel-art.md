# Pixel art style

Every picture in the Godot game is pixel art. The storybook paintings and [the lore sheet](game-lore-sheet.md) still decide who the characters are, what they wear and how tall they are; this page decides how they are drawn. Descriptions of pencil or paper elsewhere no longer apply to the game.

## The grid

- One art pixel is **4 logical pixels** on screen, everywhere in play. The title screen shows its two big characters at 6.
- The world tile is **16x16**. A space on a path is a 32 pixel slab, two tiles across, so farm and exploration maps can share the grid.
- Familiars are 28 to 38 pixels wide. Floppy is 48x60; Sydney and Mushy will match her height, and Gregory will be taller.
- Draw at the final size. Never shrink a painting to make a sprite, and don't mix pixel sizes in the same scene.

## The look

- Light comes from the top left. Shapes get 3 or 4 flat tones, with no gradients or blur. Soft light is a checkerboard.
- Outlines are a dark version of the thing itself (brown around Twinkle, violet around Mariposa), never black.
- Eyes are 2x3 with a white glint, set wide and low, with pink cheeks.
- The Dragon-Blight swaps a Familiar's colours for the `DIM` tones, adds violet cracks and a small frown. The drawing underneath stays the same, so the healed picture lines up exactly.
- Characters are our own. Cozy farm games are the mood, not a source of sprites.

## Frames

A character is one strip: rest, halfway, moved, blink. `PixelSprite` plays it. Extra frames are poses, like Floppy's cheer.

Move things by whole art pixels when they bob (`Art.snap`), and don't rotate them.

## Changing or adding a picture

The pictures in `project/assets/sprites/` are drawn by `python3 tools/make_pixel_art.py` (needs Pillow and NumPy). The drawings and colours are in `tools/pixel_art/`: `characters.py` and `world.py`. The same script makes the app icons.

To paint one by hand instead, save a PNG of the same size over the old one and take its line out of `sheets()`, so the script doesn't replace it.

The letters are Jersey 10 (SIL Open Font License).
