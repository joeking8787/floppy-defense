#!/usr/bin/env python3
"""Draws every picture in the game: python3 tools/make_pixel_art.py (needs Pillow and NumPy)

The game shows each pixel 4 times its size. See docs/pixel-art.md for the style.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools/pixel_art"))

import academy  # noqa: E402
import buildings  # noqa: E402
import characters  # noqa: E402
import dinosaurs  # noqa: E402
import grove  # noqa: E402
import lumari  # noqa: E402
import tiles  # noqa: E402
import world  # noqa: E402
from canvas import Canvas  # noqa: E402

# Panels are stretched from the middle, which leaves no room to enlarge them in the game.
READY_SIZED = {"panel": 4, "button": 4, "button-down": 4}


def icon():
    """Floppy and Twinkle in a 64 pixel square."""
    c = Canvas(64, 64)
    forest = world.forest()
    c.pixels[...] = forest.pixels[130:194, 100:164]
    c.paste(characters.floppy(), 1, 7)
    c.paste(characters.twinkle(), 35, 1)
    return c


def main():
    sprites = ROOT / "project/assets/sprites"
    (sprites / "academy").mkdir(exist_ok=True)
    drawn = characters.sheets() | lumari.sheets() | dinosaurs.sheets() | world.sheets() | grove.sheets() | tiles.sheets() | buildings.sheets() | academy.sheets()
    for name, canvas in drawn.items():
        canvas.image(READY_SIZED.get(name, 1)).save(sprites / f"{name}.png")
    square = icon()
    icons = ROOT / "web_template/icons"
    square.image(8).convert("RGB").save(icons / "icon-512.png")
    square.image(3).convert("RGB").save(icons / "icon-192.png")
    square.image(3).crop((6, 6, 186, 186)).convert("RGB").save(icons / "icon-180.png")


main()
