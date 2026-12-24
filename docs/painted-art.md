# Painted storybook art

The owner chose painted storybook art for the whole game on 2026-12-24. It replaces the pixel art piece by piece, as pictures are painted. Until a picture is replaced, `docs/pixel-art.md` still describes it. Don't draw new pixel art.

Painted so far: Floppy, Twinkle, the title screen, all of Garland Academy, and the panels, buttons and icons everywhere. The battle's map, dinosaurs, Lumari, lantern and portal are still pixel art.

## The look

Soft watercolour with fine brown ink lines, warm light, gentle faces. Seen square on, like a storybook stage, never at an angle. No words, frames or shadows in the picture: the game draws shadows, sparkles and glows itself. Names, looks and heights come from `docs/game-lore-sheet.md`.

The scenery and poses are made with an AI picture tool from the owner's own character designs, then cut out here. Say so wherever the game credits its art.

## From painting to game

1. The cut-out goes in `art/` as WebP, at the size it was painted, with a clear background.
2. Add it to `tools/make_painted_art.py` with the size it has in the world, and run that (it needs Pillow and NumPy; a word after it packs only the pictures with that word in their name). Change the painting or the script, not the packed picture.
3. The script writes import settings for a new picture: **mipmaps on**, so it doesn't shimmer when it is drawn small, and lossy compression.
4. Show it with `Art.sprite(texture, frames)`, or `Art.dress` for a sprite that is there already. `Art.unit` knows how much of the world one pixel covers from the folder: `academy/` (big things, 1 pixel for each unit), `small/` (1.5) and `ui/` (2, for what also stands on panels). `Art.painting` is for a picture that belongs to no folder, sized by how tall it stands.

Smooth filtering is the project's default. Pixel art that is left asks for Nearest: `Art.sprite` does it by itself, and `grove_world.tscn` sets it on its root until the battle is painted.

A tile is 64 units, and Floppy stands about 240 tall with her ears.

Keep an eye on the size: the whole build must stay under 20 MB. A full-screen painting takes about 1.3 MB, a character's sheet about 0.5 MB.

## The Academy's ground

`scenes/ground.gdshader` paints it from the letters of the map: five textures that repeat, with uneven edges and an ink line where they meet. The script makes the textures repeat without a seam. Fences, walls and hedges are cut into tile-wide pieces that join, and long pictures are shortened by leaving out a piece of the middle, never by squashing.

## Panels and buttons

`PaintedBox` stretches the middle of a painted frame and keeps its corners. The theme uses it for every panel and button.

## Characters

A character is painted as a 3 x 3 sheet of poses and cut into single pictures. Walking takes nine: front, side and back, each standing, left foot forward and right foot forward. The side faces right, and the game flips it for left.

In the packed sheet all frames are one size, stand on the same line, and are centred on the body rather than the hands or ears. Keep the poses at the size they were painted beside each other; never stretch one to match another.

Everyone else at the Academy has three poses, stand, blink and wave, and `Person` plays them. Movement comes from the code: small hops, a slight breath, a gentle sway. The Calm setting turns those off.

## Letters

Patrick Hand (SIL Open Font License), in `project/assets/fonts/`, with its line height trimmed to fit the panels. It has no hearts or stars, so draw those as pictures.
