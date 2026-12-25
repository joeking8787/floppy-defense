#!/usr/bin/env python3
"""Packs the paintings in art/ into the pictures the game loads, in project/assets/painted/.

Needs Pillow and NumPy. How to add a picture is in docs/painted-art.md. `python3 tools/make_painted_art.py bed` packs
only the pictures with "bed" in their name. The battle has its own script, tools/make_battle_art.py.
"""
import colorsys
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "art"
OUT = ROOT / "project/assets/painted"
FONT = ROOT / "project/assets/fonts/jost-medium.woff2"

# How many pixels a picture has for each unit of the world. Keep in step with Art.unit().
# Folders: academy/ has the big things, small/ the rest of the world, and ui/ what is also shown on panels.
BIG = 1
SMALL = 1.5
FINE = 2
TILE = 64
INK = (74, 52, 38, 255)
PAD = 2
# The ink line round everyone who is alive, so they stand out from the ground. In pixels of their picture.
PERSON_LINE = 6
WALKER_LINE = 7
# Heroes are painted smaller when they cast, so this comes out as thick as when they walk.
SPELL_LINE = 6
# Heroes whose spells are in the game.
CASTERS = ["floppy", "gregory"]
# A softer map behind them: how much colour is left, how far it goes towards PALE, and how much fine detail goes.
# Keep the colours in step with scenes/soft.gdshaderinc, for scenery that isn't one picture.
COLOR_LEFT = 0.8
PALE = (238, 236, 214)
PALER = 0.13
BLUR = 0.4

# In the order FloppyView numbers them: a row for each way she faces, then her poses.
FLOPPY = [
    "front-stand", "front-left", "front-right",
    "side-stand", "side-left", "side-right",
    "back-stand", "back-left", "back-right",
    "cheer", "sleepy",
]
# Everyone at the Academy: how tall they stand in the world. Floppy, Sydney and Mushy are the same height.
PEOPLE = {"olivia": 320, "mushy": 238, "gregory": 270, "sydney": 238, "fox": 200, "mouse": 194,
          "badger-mum": 226, "badger-dad": 234, "badger-child": 160}
CAKEYS = {"cakey-big": 208, "cakey-little": 131}
# Buildings she can rebuild: how wide they stand in the world. Cracked and built are frames of one picture.
REBUILT = {"library": 1290, "observatory": 560, "greenhouse": 860, "dorm": 570}
# The rest: the painting, and how wide it is.
BUILDINGS = {
    "hall": ("hall", 1600), "cafe": ("cafe", 640),
    "cottage": ("cottage-cracked", 590), "manor": ("manor-cracked", 800), "alchemy": ("alchemy-cracked", 620),
    "owl-post": ("owl-post-cracked", 290), "barn": ("barn-cracked", 550),
}
WIDE_THINGS = {"benches": 1150, "circle": 700, "fountain": 430}
# Things that stand about: the painting, and how wide it is in the world.
THINGS = {
    "tree-round": ("round-tree", 270), "tree-small": ("small-tree", 190), "tree-blossom": ("blossom", 250),
    "tree-pine": ("pine", 190), "bush": ("bush", 124), "bush-flower": ("flower-bush", 124),
    "boulder": ("boulders", 124), "glowcaps": ("mushrooms", 96), "lamp": ("lamp", 70),
    "banner-blue": ("banner-blue", 92),
    "banner-purple": ("banner-purple", 92), "banner-red": ("banner-red", 92), "order-board": ("notice-board", 270),
    "back-basket": ("basket", 80),
}
ITEMS = {
    "academy-star": "star-badge", "brick": "brick", "dino-pebble": "pebble", "glow-moss": "moss",
    "moss-muffin": "muffin", "parcel": "parcel", "star-sap": "sap", "star": "star",
    "stomp-stone": "stomp-stone", "thorn-timber": "thorn-timber",
}
# What stands about on an Expedition: how wide it is, in the same units as at the Academy.
WOODLAND = {"log": 230, "stump": 170, "rock": 150, "ferns": 130, "tall-grass": 120}
# Heroes who walk, with their frames in the order of FloppyView. The first and the cheer come from the Academy's poses.
WALKING = ["front-left", "front-right", "side-stand", "side-left", "side-right", "back-stand", "back-left", "back-right"]
ICONS = ["book", "gate", "gear", "tick"]
# What floats over a door: the picture inside the bubble.
BUBBLES = {
    "academy-star": "items/star-badge", "glow-moss": "items/moss", "moss-muffin": "items/muffin",
    "parcel": "items/parcel", "star-sap": "items/sap", "hammer": "icons/hammer", "heart": "icons/heart",
    "pot": "icons/pot", "gear": "icons/gear", "book": "icons/book", "flower": "things/flower-bush", "seed": "icons/seedling", "portal": "things/circle",
}
GROUNDS = ["grass", "path", "cobbles", "water", "cliff"]
GROUND_SIZE = 640
SEAM = 60


def load(name: str) -> Image.Image:
    return Image.open(ART / f"{name}.webp").convert("RGBA")


def resized(picture: Image.Image, width: float, height: float) -> Image.Image:
    """Shrunk with premultiplied colours, so the clear edge doesn't leave a pale rim."""
    return picture.convert("RGBa").resize((round(width), round(height)), Image.LANCZOS).convert("RGBA")


def wide(picture: Image.Image, width: float) -> Image.Image:
    return resized(picture, width, picture.height * width / picture.width)


def fitted(picture: Image.Image, size: float) -> Image.Image:
    shrink = size / max(picture.size)
    return resized(picture, picture.width * shrink, picture.height * shrink)


def over(canvas: Image.Image, picture: Image.Image, left: float, top: float) -> None:
    layer = Image.new("RGBA", canvas.size)
    layer.paste(picture, (round(left), round(top)))
    canvas.alpha_composite(layer)


def outlined(picture: Image.Image, line: float) -> Image.Image:
    """The picture with a dark line around it, and that much larger on every side."""
    room = round(line)
    made = Image.new("RGBA", (picture.width + 2 * room, picture.height + 2 * room))
    made.paste(picture, (room, room))
    # Faint glows and soft fur tips get no line of their own.
    solid = ((np.asarray(made.getchannel("A"), np.float32) / 255 - 0.4) / 0.4).clip(0, 1)
    wide_open = np.pad(solid, room)
    ink = np.zeros_like(solid)
    for y in range(-room, room + 1):
        for x in range(-room, room + 1):
            share = min(1.0, line + 0.5 - float(np.hypot(x, y)))
            if share > 0:
                there = wide_open[room + y:room + y + solid.shape[0], room + x:room + x + solid.shape[1]]
                np.maximum(ink, there * share, out=ink)
    under = np.empty((*solid.shape, 4), np.uint8)
    under[..., :3] = INK[:3]
    under[..., 3] = (ink * 255).round()
    behind = Image.fromarray(under, "RGBA")
    behind.alpha_composite(made)
    return behind


def soft(picture: Image.Image, blur: float) -> Image.Image:
    """A calmer ground, so whoever stands on it is seen first. `blur` is in pixels."""
    picture = ImageEnhance.Color(picture.convert("RGB")).enhance(COLOR_LEFT)
    picture = Image.blend(picture, picture.filter(ImageFilter.GaussianBlur(blur)), BLUR)
    return Image.blend(picture, Image.new("RGB", picture.size, PALE), PALER)


def middle(picture: Image.Image) -> float:
    """Where the body is from left to right. The dress is steadier than the feet, ears and hands."""
    solid = np.asarray(picture.getchannel("A")) > 128
    dress = solid[int(picture.height * 0.6):int(picture.height * 0.8)]
    return float(np.nonzero(dress)[1].mean())


def standing(pictures: list[Image.Image], centers: list[float] | None = None, pad=PAD) -> Image.Image:
    """Frames of one size side by side, all standing on the bottom edge with the body in the middle."""
    centers = centers or [middle(picture) for picture in pictures]
    half = max(max(at, picture.width - at) for picture, at in zip(pictures, centers)) + pad
    cell = (2 * round(half), max(picture.height for picture in pictures) + pad)
    made = Image.new("RGBA", (cell[0] * len(pictures), cell[1]))
    for i, (picture, at) in enumerate(zip(pictures, centers)):
        over(made, picture, i * cell[0] + cell[0] / 2 - at, cell[1] - picture.height)
    return made


def centered(pictures: list[Image.Image]) -> Image.Image:
    return standing(pictures, [picture.width / 2 for picture in pictures])


def floppy(columns=6, cell=(394, 398), shrink=0.6) -> Image.Image:
    made = Image.new("RGBA", (columns * cell[0], -(-len(FLOPPY) // columns) * cell[1]))
    for i, name in enumerate(FLOPPY):
        picture = load(f"floppy/{name}")
        center = middle(picture) * shrink
        picture = outlined(resized(picture, picture.width * shrink, picture.height * shrink), WALKER_LINE)
        left = round(cell[0] / 2 - center) - WALKER_LINE
        top = cell[1] - 4 - picture.height
        assert left >= 2 and top >= 2 and left + picture.width <= cell[0] - 2, f"{name} doesn't fit its cell"
        made.paste(picture, (i % columns * cell[0] + left, i // columns * cell[1] + top))
    return made


def hero(name: str, columns=6, cell=(414, 406), tall=383) -> Image.Image:
    """The same frames as Floppy. The walking sheet and the Academy's poses were painted at different sizes."""
    stand = load(f"academy/people/{name}-stand")
    wave = load(f"academy/people/{name}-wave")
    walks = [load(f"{name}/{pose}") for pose in [*WALKING, "dizzy"]]
    big, small = tall / stand.height, tall / walks[2].height
    poses = [(stand, big), *((walk, small) for walk in walks[:-1]), (wave, big), (walks[-1], small)]
    made = Image.new("RGBA", (columns * cell[0], 2 * cell[1]))
    for i, (picture, shrink) in enumerate(poses):
        picture = resized(picture, picture.width * shrink, picture.height * shrink)
        left = round(cell[0] / 2 - middle(picture)) - WALKER_LINE
        picture = outlined(picture, WALKER_LINE)
        top = cell[1] - 4 - picture.height
        assert left >= 1 and top >= 1 and left + picture.width <= cell[0] - 1, f"{name} {i} doesn't fit its cell"
        made.paste(picture, (i % columns * cell[0] + left, i // columns * cell[1] + top))
    return made


def spell(name: str, part: str, columns=3) -> Image.Image:
    """Nine frames of a hero casting, or of the magic. They line up as they are painted. The magic gets no line,
    which would swallow its thin ribbons and sparkles."""
    frames = [load(f"spells/{name}/{part}-{i}") for i in range(1, 10)]
    if part == "cast":
        frames = [outlined(frame, SPELL_LINE) for frame in frames]
    width, height = frames[0].size
    made = Image.new("RGBA", (columns * width, len(frames) // columns * height))
    for i, frame in enumerate(frames):
        made.paste(frame, (i % columns * width, i // columns * height))
    return made


def open_and_shut(shut: str, opened: str, width: float) -> Image.Image:
    """Two frames at one scale: shut, then open."""
    pictures = [load(shut), load(opened)]
    shrink = width / pictures[0].width
    return centered([resized(picture, picture.width * shrink, picture.height * shrink) for picture in pictures])


def face(name: str, share: float) -> Image.Image:
    """From the ears down to the shoulders, for a button."""
    picture = load(name)
    return square(picture.crop((0, 0, picture.width, round(picture.height * share))), 96 * FINE)


# Joining two pieces of a painting where they look most alike


def join(left: np.ndarray, right: np.ndarray, seam: int) -> np.ndarray:
    """Lays `right` over the last `seam` columns of `left` and cuts along the path where they differ least."""
    a, b = left[:, -seam:].astype(float), right[:, :seam].astype(float)
    cost = ((a - b) ** 2).sum(axis=2)
    total = cost.copy()
    for y in range(1, len(total)):
        before = np.pad(total[y - 1], 1, constant_values=np.inf)
        total[y] += np.minimum(np.minimum(before[:-2], before[1:-1]), before[2:])
    cut = np.empty(len(total), int)
    cut[-1] = total[-1].argmin()
    for y in range(len(total) - 2, -1, -1):
        low = max(0, cut[y + 1] - 1)
        cut[y] = low + total[y, low:cut[y + 1] + 2].argmin()
    # A soft edge, three pixels wide.
    share = np.clip((np.arange(seam)[None, :] - cut[:, None]) / 3 + 0.5, 0, 1)[..., None]
    mixed = (a * (1 - share) + b * share).round().astype(np.uint8)
    return np.concatenate([left[:, :-seam], mixed, right[:, seam:]], axis=1)


def squeezed(picture: Image.Image, size: int, seam: int, upright=False) -> Image.Image:
    """Shorter without shrinking anything: a piece in the middle is left out."""
    pixels = np.asarray(picture)
    if upright:
        pixels = pixels.transpose(1, 0, 2)
    half = (size + seam) // 2
    made = join(pixels[:, :half], pixels[:, half - size - seam:], seam)
    return Image.fromarray(np.ascontiguousarray(made.transpose(1, 0, 2) if upright else made))


def repeating(pixels: np.ndarray, size: int, seam: int) -> np.ndarray:
    """The first `size` columns, changed so the last one runs on into the first."""
    ahead, start = pixels[:, seam:size + seam], pixels[:, :seam]
    # What comes after the end is the start itself.
    joined = join(ahead, start, seam)
    return np.roll(joined, seam, axis=1)


def ground(name: str) -> Image.Image:
    picture = load(f"academy/ground/{name}").convert("RGBA")
    inset = round(picture.width * 0.045)
    picture = picture.crop((inset, inset, picture.width - inset, picture.height - inset))
    picture = picture.convert("RGB").resize((GROUND_SIZE + SEAM, GROUND_SIZE + SEAM), Image.LANCZOS)
    if name == "path":
        # Even out its light and dark patches, or they show as a pattern when it repeats.
        patches = picture.resize((9, 9), Image.BOX).resize(picture.size, Image.BICUBIC)
        whole = np.asarray(picture).astype(float)
        whole += 0.75 * (whole.mean(axis=(0, 1)) - np.asarray(patches))
        picture = Image.fromarray(whole.clip(0, 255).round().astype(np.uint8))
    pixels = repeating(np.asarray(picture), GROUND_SIZE, SEAM)
    pixels = repeating(pixels.transpose(1, 0, 2), GROUND_SIZE, SEAM).transpose(1, 0, 2)
    return Image.fromarray(np.ascontiguousarray(pixels))


def fence(name: str) -> Image.Image:
    """Eight frames a tile wide, adding up their neighbours: 1 left, 2 right, 4 below."""
    tile, seam = int(TILE * SMALL), 18
    pixels = np.asarray(wide(load(f"academy/things/{name}"), tile * 3))
    left, inner, right = pixels[:, :tile], pixels[:, tile:2 * tile], pixels[:, 2 * tile:]
    # The middle runs on into itself, and the right end follows on from it.
    middle_part = join(inner, pixels[:, tile - seam:tile], seam)[:, :tile]
    right_part = join(inner[:, :seam], right, seam)
    alone = join(left[:, :(tile + seam) // 2], right[:, (tile - seam) // 2:], seam)
    frames = [alone, right_part, left, middle_part] * 2
    return Image.fromarray(np.concatenate(frames, axis=1))


# One picture made of several


def rebuilt(name: str, width: float) -> Image.Image:
    """Cracked and built, both standing on the same line."""
    return centered([wide(load(f"academy/buildings/{name}-{state}"), width * BIG) for state in ("cracked", "mended")])


def glow_gear() -> Image.Image:
    """The grey gear in gold, with a star of light inside."""
    pixels = np.asarray(load("academy/icons/gear")).astype(float)
    light = pixels[..., :3].mean(axis=2, keepdims=True) / 255
    pixels[..., :3] = 255 * np.clip(light * np.array([1.45, 1.12, 0.5]), 0, 1)
    made = Image.fromarray(pixels.round().astype(np.uint8), "RGBA")
    star = fitted(load("academy/items/star"), max(made.size) * 0.5)
    over(made, star, (made.width - star.width) / 2, (made.height - star.height) / 2)
    return made


def mill() -> Image.Image:
    house = wide(load("academy/buildings/mill-cracked"), 400 * BIG)
    wheel = fitted(load("academy/buildings/mill-wheel"), 330 * BIG)
    made = Image.new("RGBA", (656 * BIG, house.height))
    over(made, house, 6, 0)
    over(made, wheel, 316, made.height - wheel.height)
    return made


def stall(hue: float | None) -> Image.Image:
    """The red stripes of the awning in another colour."""
    picture = wide(load("academy/buildings/stall-cracked"), 270 * SMALL)
    if hue is None:
        return picture
    pixels = np.asarray(picture).astype(float) / 255
    red, green, blue = pixels[..., 0], pixels[..., 1], pixels[..., 2]
    light, dark = pixels[..., :3].max(axis=2), pixels[..., :3].min(axis=2)
    strength = (light - dark) / np.maximum(light, 0.01)
    # Red is where green and blue are both low and alike. Wood is orange, so its green is higher.
    share = np.clip((strength - 0.25) / 0.2, 0, 1) * (red >= light) * np.clip(1.6 - (green - blue) / np.maximum(light - dark, 0.01) * 4, 0, 1)
    tint = np.array(colorsys.hsv_to_rgb(hue, 1, 1))
    other = light[..., None] * (1 - strength[..., None] * 0.85 * (1 - tint))
    pixels[..., :3] += (other - pixels[..., :3]) * share[..., None]
    return Image.fromarray((pixels * 255).round().astype(np.uint8), "RGBA")


def table() -> Image.Image:
    made = Image.new("RGBA", (285, 177))
    top = wide(load("academy/things/table"), 112 * SMALL)
    for name, at in (("stool-left", 0), ("stool-right", 136)):
        stool = wide(load(f"academy/things/{name}"), 54 * SMALL)
        over(made, stool, at * SMALL, made.height - stool.height - 12)
    over(made, top, (made.width - top.width) / 2, made.height - top.height)
    return made


def beds() -> Image.Image:
    return centered([wide(squeezed(load(f"academy/beds/bed-{name}"), 860, 60), 256 * SMALL) for name in ("empty", "sprouts", "half", "moss")])


def bridge(name: str, width: int, height: int) -> Image.Image:
    """A bridge going down the map, as long as its gap."""
    picture = wide(load(f"academy/bridges/bridge-{name}"), width)
    return squeezed(picture, height, 24, True) if height < picture.height else picture


def broken_bridge() -> Image.Image:
    """Shorter at both ends, but with all of its gap."""
    picture = wide(load("academy/bridges/bridge-broken"), 330)
    split = picture.height // 2
    ends = [squeezed(picture.crop(part), 235, 20, True) for part in ((0, 0, 330, split - 60), (0, split + 90, 330, picture.height))]
    gap = picture.crop((0, split - 60, 330, split + 90))
    made = Image.new("RGBA", (330, 235 * 2 + gap.height))
    for part, top in ((ends[0], 0), (gap, 235), (ends[1], 235 + gap.height)):
        made.paste(part, (0, top))
    return made


def bridge_across(near: bool) -> Image.Image:
    """Floppy walks between the far side with the deck and the near wall, so they are two pictures. The deck is
    stretched to be as deep as the path she walks on, and the near wall is placed that much lower."""
    picture = wide(load("academy/bridges/bridge-across"), 600 * BIG)
    pixels = np.asarray(picture).copy()
    # The near wall's top edge is an arch.
    x = np.linspace(-1, 1, picture.width)
    edge = picture.height * (0.525 + 0.07 * x ** 2)
    rows = np.arange(picture.height)[:, None]
    pixels[..., 3] = np.where((rows >= edge) == near, pixels[..., 3], 0)
    made = Image.fromarray(pixels)
    return made if near else resized(made, made.width, made.height * 1.45)


def words(text: str, size: int, color=INK) -> Image.Image:
    font = ImageFont.truetype(str(FONT), size)
    box = font.getbbox(text)
    made = Image.new("RGBA", (box[2] - box[0] + 4, box[3] - box[1] + 4))
    ImageDraw.Draw(made).text((2 - box[0], 2 - box[1]), text, font=font, fill=color)
    return made


def snooze(size: int, color=INK) -> Image.Image:
    made = Image.new("RGBA", (round(size * 1.35), size))
    for scale, x, y in ((0.75, 0, 0.42), (0.58, 0.5, 0.18), (0.42, 0.95, 0)):
        over(made, words("z", round(size * scale * 1.5), color), x * size, y * size)
    return made


def bubble(inside: Image.Image) -> Image.Image:
    made = wide(load("academy/ui/bubble"), 132 * FINE)
    inside = fitted(inside, 78 * FINE)
    over(made, inside, (made.width - inside.width) / 2, made.height * 0.43 - inside.height / 2)
    return made


def dots() -> Image.Image:
    made = Image.new("RGBA", (156, 60))
    draw = ImageDraw.Draw(made)
    for i in range(3):
        draw.ellipse((i * 56 + 4, 12, i * 56 + 40, 48), fill=INK)
    return made


def signs() -> Image.Image:
    frames = []
    for inside in (load("academy/icons/hammer"), snooze(200)):
        post = wide(load("academy/ui/signpost"), 124 * SMALL)
        inside = fitted(inside, 62 * SMALL)
        over(post, inside, (post.width - inside.width) / 2, post.height * 0.36 - inside.height / 2)
        frames.append(post)
    return centered(frames)


def square(picture: Image.Image, size: int) -> Image.Image:
    """In the middle of a square, so everything in a row lines up."""
    made = Image.new("RGBA", (size, size))
    picture = fitted(picture, size - 2)
    over(made, picture, (size - picture.width) / 2, (size - picture.height) / 2)
    return made


def swap() -> Image.Image:
    made = Image.new("RGBA", (560, 480))
    over(made, load("academy/icons/arrow-blue"), 0, 0)
    over(made, load("academy/icons/arrow-orange"), 270, 90)
    return made


def pointer() -> Image.Image:
    """The arrow that bounces over what to do next, drawn like the paintings: gold with a brown line."""
    size, more = (80 * FINE, 88 * FINE), 4
    made = Image.new("RGBA", (size[0] * more, size[1] * more))
    draw = ImageDraw.Draw(made)
    shape = np.array([(0.3, 0.05), (0.7, 0.05), (0.7, 0.5), (0.94, 0.5), (0.5, 0.95), (0.06, 0.5), (0.3, 0.5)])
    points = [tuple(point) for point in shape * made.size]
    draw.polygon(points, fill=(248, 200, 74, 255))
    draw.polygon([tuple(point) for point in np.array([(0.34, 0.08), (0.46, 0.08), (0.46, 0.78), (0.16, 0.53), (0.34, 0.53)]) * made.size], fill=(255, 228, 138, 255))
    draw.line(points + points[:2], fill=INK, width=22, joint="curve")
    return resized(made, *size)


def recipes() -> dict:
    """Every picture the game loads, and how to make it."""
    all_of_them = {
        "floppy": floppy,
        "gregory": lambda: hero("gregory"),
        "academy/hideout": lambda: open_and_shut("expedition/hideout-shut", "expedition/hideout-open", 640 * BIG),
        "small/crate": lambda: open_and_shut("expedition/crate-shut", "expedition/crate-open", 190 * SMALL),
        "ui/face-floppy": lambda: face("floppy/front-stand", 0.62),
        "ui/face-gregory": lambda: face("academy/people/gregory-stand", 0.52),
        "twinkle": lambda: outlined(load("twinkle"), WALKER_LINE),
        "title": lambda: wide(load("title"), 2048).convert("RGB"),
        "academy/scaffold": lambda: wide(load("academy/buildings/scaffolding"), 594 * BIG),
        "ui/item-glow-gear": lambda: square(glow_gear(), 64 * FINE),
        "ui/bubble-glow-gear": lambda: bubble(glow_gear()),
        "small/plot": lambda: wide(squeezed(load("academy/beds/bed-empty"), 520, 60), 150 * SMALL),
        "academy/mill": mill,
        "academy/bridge-down": lambda: bridge("upright", 330, 500),
        "academy/bridge-cracked": broken_bridge,
        "academy/bridge-across": lambda: bridge_across(False),
        "academy/bridge-across-near": lambda: bridge_across(True),
        "academy/waterfall": lambda: load("academy/ground/waterfall").crop((300, 0, 880, 1160)).resize((320, 640), Image.LANCZOS).convert("RGB"),
        "small/bed": beds,
        "small/bed-crystal": lambda: wide(squeezed(load("academy/beds/bed-crystals"), 860, 60), 264 * SMALL),
        "small/sap-tree": lambda: centered([wide(load(f"academy/things/{name}"), 336 * SMALL) for name in ("sap-tree", "sap-tree-ready")]),
        "small/table": table,
        "small/sign": signs,
        "ui/arrow": pointer,
        "ui/bubble-talk": lambda: bubble(dots()),
        "ui/bubble-sleep": lambda: bubble(snooze(200)),
        "ui/icon-swap": lambda: square(swap(), 96 * FINE),
        "small/stall-red": lambda: stall(None),
        "small/stall-teal": lambda: stall(0.48),
        "small/stall-purple": lambda: stall(0.75),
        "small/stall-gold": lambda: stall(0.12),
        "ui/panel": lambda: fitted(load("academy/ui/panel"), 440),
        "ui/button": lambda: wide(load("academy/ui/button"), 400),
        "ui/button-down": lambda: wide(load("academy/ui/button-pressed"), 400),
    }
    for name in CASTERS:
        for part in ("cast", "magic"):
            all_of_them[f"spells/{name}-{part}"] = lambda name=name, part=part: spell(name, part)
    for name, width in REBUILT.items():
        all_of_them[f"academy/{name}"] = lambda name=name, width=width: rebuilt(name, width)
    for name, (painting, width) in BUILDINGS.items():
        all_of_them[f"academy/{name}"] = lambda painting=painting, width=width: wide(load(f"academy/buildings/{painting}"), width * BIG)
    for name, (painting, width) in THINGS.items():
        all_of_them[f"small/{name}"] = lambda painting=painting, width=width: wide(load(f"academy/things/{painting}"), width * SMALL)
    for name, width in WIDE_THINGS.items():
        all_of_them[f"academy/{name}"] = lambda name=name, width=width: wide(load(f"academy/things/{name}"), width * BIG)
    for name, width in WOODLAND.items():
        all_of_them[f"small/{name}"] = lambda name=name, width=width: wide(load(f"expedition/things/{name}"), width * SMALL)
    for name, height in PEOPLE.items():
        def person(name=name, height=height):
            shrink = height * SMALL / load(f"academy/people/{name}-stand").height
            poses = [load(f"academy/people/{name}-{pose}") for pose in ("stand", "blink", "wave")]
            return standing([outlined(resized(pose, pose.width * shrink, pose.height * shrink), PERSON_LINE) for pose in poses])
        all_of_them[f"small/{name}"] = person
    for name, height in CAKEYS.items():
        def cakey(name=name, height=height):
            shrink = height * SMALL / load(f"academy/people/{name}-stand").height
            poses = [load(f"academy/people/{name}-{pose}") for pose in ("lift", "tap")]
            return standing([outlined(resized(pose, pose.width * shrink, pose.height * shrink), PERSON_LINE) for pose in poses])
        all_of_them[f"small/{name}"] = cakey
    for name, painting in ITEMS.items():
        all_of_them[f"ui/item-{name}"] = lambda painting=painting: square(load(f"academy/items/{painting}"), 64 * FINE)
    for name in ICONS:
        all_of_them[f"ui/icon-{name}"] = lambda name=name: square(load(f"academy/icons/{name}"), 96 * FINE)
    for name, painting in BUBBLES.items():
        all_of_them[f"ui/bubble-{name}"] = lambda painting=painting: bubble(load(f"academy/{painting}"))
    for name in ("fence", "wall", "hedge"):
        all_of_them[f"small/{name}"] = lambda name=name: fence(name)
    for name in GROUNDS:
        all_of_them[f"ground/{name}"] = lambda name=name: ground(name)
    return all_of_them


def pack(all_of_them: dict) -> None:
    """Makes the pictures with the word from the command line in their name, or all of them."""
    only = sys.argv[1] if len(sys.argv) > 1 else ""
    for name, make in all_of_them.items():
        if only not in name:
            continue
        path = OUT / f"{name}.webp"
        path.parent.mkdir(parents=True, exist_ok=True)
        picture = make()
        if picture.mode == "RGB":
            picture.save(path, quality=90, method=4)
        else:
            picture.save(path, lossless=True, method=3)
        settings = path.with_suffix(".webp.import")
        if not settings.exists():
            # Godot fills in the rest the first time it imports the picture.
            settings.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/painted/%s.webp"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.75\nmipmaps/generate=true\nprocess/fix_alpha_border=true\n' % name)


if __name__ == "__main__":
    pack(recipes())
