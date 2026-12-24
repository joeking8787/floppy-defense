# Painted storybook art

The owner chose painted storybook art for the whole game on 2026-12-24. It replaces the pixel art piece by piece, as pictures are painted. Until a picture is replaced, `docs/pixel-art.md` still describes it. Don't draw new pixel art.

Painted so far: Floppy, Twinkle and the title screen.

## The look

Soft watercolour with fine brown ink lines, warm light, gentle faces. Seen square on, like a storybook stage, never at an angle. No words, frames or shadows in the picture: the game draws shadows, sparkles and glows itself. Names, looks and heights come from `docs/game-lore-sheet.md`.

The scenery and poses are made with an AI picture tool from the owner's own character designs, then cut out here. Say so wherever the game credits its art.

## From painting to game

1. The cut-out goes in `art/` as WebP, at the size it was painted, with a clear background.
2. `python3 tools/make_painted_art.py` (needs Pillow and NumPy) shrinks it and packs it into `project/assets/painted/`. Change the painting or the script, not the packed picture.
3. A new picture's import settings need **mipmaps on** and lossy compression, or it shimmers when it is drawn small and the build grows quickly. Copy them from a painted picture that is there already.
4. Show it with `Art.painting(texture, height, columns, rows)`. It turns on smooth filtering for that picture and sizes it by how tall it stands in the world. The project's default filter stays Nearest while pixel art is left. When the last of it goes, make Linear with mipmaps the default and drop the setting from `Art.painting`.

Keep an eye on the size: the whole build must stay under 20 MB. A full-screen painting takes about 1.3 MB, a character's sheet about 0.5 MB.

## Characters

A character is painted as a 3 x 3 sheet of poses and cut into single pictures. Walking takes nine: front, side and back, each standing, left foot forward and right foot forward. The side faces right, and the game flips it for left.

In the packed sheet all frames are one size, stand on the same line, and are centred on the body rather than the hands or ears. Keep the poses at the size they were painted beside each other; never stretch one to match another.

Movement comes from the code: small hops, a slight breath, a gentle sway. The Calm setting turns those off.

## Letters

Patrick Hand (SIL Open Font License), in `project/assets/fonts/`, with its line height trimmed to fit the panels. It has no hearts or stars, so draw those as pictures.
