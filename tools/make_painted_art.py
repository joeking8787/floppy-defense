#!/usr/bin/env python3
"""Packs the paintings in art/ into the pictures the game loads, in project/assets/painted/.

Needs Pillow and NumPy. How to add a picture is in docs/painted-art.md.
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "art"
OUT = ROOT / "project/assets/painted"

# In the order FloppyView numbers them: a row for each way she faces, then her poses.
FLOPPY = [
    "front-stand", "front-left", "front-right",
    "side-stand", "side-left", "side-right",
    "back-stand", "back-left", "back-right",
    "cheer", "sleepy",
]


def middle(picture: Image.Image) -> float:
    """Where the body is from left to right. The dress is steadier than the feet, ears and hands."""
    solid = np.asarray(picture.getchannel("A")) > 128
    dress = solid[int(picture.height * 0.6):int(picture.height * 0.8)]
    return float(np.nonzero(dress)[1].mean())


def sheet(folder: str, names: list[str], columns: int, cell: tuple[int, int], shrink: float) -> Image.Image:
    """Frames side by side, all shrunk alike, standing on the bottom of their cell with the body in the middle."""
    rows = -(-len(names) // columns)
    made = Image.new("RGBA", (columns * cell[0], rows * cell[1]))
    for i, name in enumerate(names):
        picture = Image.open(ART / folder / f"{name}.webp").convert("RGBA")
        center = middle(picture) * shrink
        # Premultiplied, so the clear edge doesn't leave a pale rim.
        picture = picture.convert("RGBa").resize((round(picture.width * shrink), round(picture.height * shrink)), Image.LANCZOS).convert("RGBA")
        left = round(cell[0] / 2 - center)
        top = cell[1] - 4 - picture.height
        assert left >= 2 and top >= 2 and left + picture.width <= cell[0] - 2, f"{name} doesn't fit its cell"
        made.paste(picture, (i % columns * cell[0] + left, i // columns * cell[1] + top))
    return made


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sheet("floppy", FLOPPY, 6, (380, 384), 0.6).save(OUT / "floppy.webp", lossless=True)
    Image.open(ART / "twinkle.webp").save(OUT / "twinkle.webp", lossless=True)
    title = Image.open(ART / "title.webp").convert("RGB")
    title.resize((2360, round(title.height * 2360 / title.width)), Image.LANCZOS).save(OUT / "title.webp", quality=88, method=6)


if __name__ == "__main__":
    main()
