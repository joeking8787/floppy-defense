#!/usr/bin/env python3
"""Packs the battle's paintings in art/battle/, and draws its lights, sparkles and shadows, and the Home Screen icon.

Needs Pillow and NumPy. Works like tools/make_painted_art.py, and shares its helpers: `python3 tools/make_battle_art.py
raptor` packs only the pictures with "raptor" in their name. Heights are in the world, where the screen is 1640 tall.
"""
import math
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from make_painted_art import FINE, INK, ROOT, fitted, load, outlined, over, pack, resized, snooze, soft, square, standing, wide

# How many pixels a picture has for each unit of the world. Keep in step with Art.unit().
BATTLE = 1.2
BIG = 1
# Around each frame, so a shimmer's rim never reaches the next one.
ROOM = 5
MAP_HEIGHT = 1230
# The ink line round everyone, in the world, and how soft a map is, in pixels.
LINE = 3
MAP_BLUR = 2.6

# How tall each dinosaur stands, in the frame order of DinosaurView.
WALKER = ["stand", "blink", "roar", "walk-1", "walk-2", "walk-3", "lean-back", "bump", "dizzy"]
DINOSAURS = {"pip-raptor": 132, "stomposaur": 152, "shellback": 124, "thornback": 152}
FLYER = ["stand", "blink", "roar", "fly-up", "fly-level", "fly-down", "breathe-in", "breathe-out", "dizzy"]
EMBER = 328
# The three tiers of a Lumari, and its poses in the frame order of TowerView.
TIERS = [124, 140, 160]
LUMARI = {
    "star-lumari": ["stand", "blink", "magic"], "prism-lumari": ["hover", "blink", "magic"],
    "sunbeam-lumari": ["stand", "blink", "magic"], "frost-lumari": ["stand", "walk", "hold"],
}
FRIENDS = {
    "twinkle": ["rest", "blink", "magic"], "mariposa": ["rest", "blink", "magic"],
    "grizzla": ["rest", "blink", "magic"], "unicorn": ["stand", "blink", "rear"],
}
FRIEND = 130
# By how lucky they are. Nobody knows yet when it is pearl.
EGGS = {"egg": "pearl", "egg-common": "leaf", "egg-rare": "sky", "egg-epic": "violet", "egg-legendary": "gold"}
SKILLS = {"hop": "leap", "twins": "twin-stars", "word": "sun-heart", "stomp": "frost-stomp", "prism": "prism-flash"}
PYLON = 256


def side_by_side(folder: str, poses: list[str], height: float, line=LINE * BATTLE) -> Image.Image:
    """One scale for the whole sheet, set by the first pose, so nobody grows or shrinks as they move."""
    pictures = [load(f"battle/{folder}{pose}") for pose in poses]
    shrink = height / pictures[0].height
    shrunk = [resized(picture, picture.width * shrink, picture.height * shrink) for picture in pictures]
    if line:
        shrunk = [outlined(picture, line) for picture in shrunk]
    return standing(shrunk, [picture.width / 2 for picture in shrunk], ROOM)


def ember() -> Image.Image:
    made = [load(f"battle/ember/{pose}") for pose in FLYER]
    shrink = EMBER * BIG / made[0].height
    tall = max(picture.height for picture in made)
    frames = []
    for pose, picture in zip(FLYER, made):
        # In the air it hangs around its middle instead of standing on a line.
        cell = Image.new("RGBA", (picture.width, tall))
        over(cell, picture, 0, (tall - picture.height) / 2 if pose.startswith("fly") else tall - picture.height)
        frames.append(outlined(resized(cell, cell.width * shrink, cell.height * shrink), LINE * BIG))
    return standing(frames, [frame.width / 2 for frame in frames], ROOM)


def ward_pylon() -> Image.Image:
    """Bright, dim and dark. The painting is the bright one, and only its crystal loses its light."""
    painting = load("expedition/ward-pylon")
    bright = resized(painting, painting.width * PYLON * BATTLE / painting.height, PYLON * BATTLE)
    colors = np.asarray(bright).astype(float)
    # The crystal is the pale and blue part. The claws are dark, with thin blue edges.
    light = colors[..., 1:3].mean(axis=2)
    crystal = np.asarray(Image.fromarray((((light - 95) / 60).clip(0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1)))[..., None] / 255
    grey = colors[..., :3].mean(axis=2, keepdims=True)
    frames = [bright]
    for color_left, brightness in ((0.6, 0.78), (0.12, 0.46)):
        faded = colors.copy()
        paler = (grey + (colors[..., :3] - grey) * color_left) * brightness
        faded[..., :3] = colors[..., :3] * (1 - crystal) + paler * crystal
        frames.append(Image.fromarray(faded.round().clip(0, 255).astype(np.uint8), "RGBA"))
    return standing(frames, [frame.width / 2 for frame in frames], ROOM)


# Light and small magic, drawn here


def field(width: int, height: int) -> tuple[np.ndarray, np.ndarray]:
    """Where each pixel is, from -1 to 1 both ways."""
    y, x = np.mgrid[0:height, 0:width]
    return (x + 0.5) / width * 2 - 1, (y + 0.5) / height * 2 - 1


def white(alpha: np.ndarray) -> Image.Image:
    made = np.full((*alpha.shape, 4), 255, np.uint8)
    made[..., 3] = (alpha.clip(0, 1) * 255).round()
    return Image.fromarray(made, "RGBA")


def soft_spot(width: int, height: int, sharp=1.0) -> Image.Image:
    x, y = field(width, height)
    return white((1 - np.hypot(x, y)).clip(0, 1) ** (1 / sharp))


def shadow() -> Image.Image:
    x, y = field(115, 43)
    return white((1 - np.hypot(x, y)) * 2.6)


def soft_ring(size: int, inner: float, thin: float, height: int | None = None) -> Image.Image:
    x, y = field(size, height or size)
    far = np.hypot(x, y)
    return white(np.exp(-((far - inner) / thin) ** 2) + 0.25 * np.clip(far / inner, 0, 1) ** 4 * (far < inner))


def shape(size: int, points: list[tuple[float, float]], fill, line: float, light=None) -> Image.Image:
    """Filled, with an ink line like the paintings have. Points go from -1 to 1."""
    more = 4
    made = Image.new("RGBA", (size * more, size * more))
    draw = ImageDraw.Draw(made)
    placed = [((x * 0.88 + 1) / 2 * size * more, (y * 0.88 + 1) / 2 * size * more) for x, y in points]
    draw.polygon(placed, fill=fill)
    if light:
        middle = size * more / 2
        draw.polygon([(middle + (x - middle) * 0.55, middle + (y - middle) * 0.55) for x, y in placed], fill=light)
    if line:
        draw.line(placed + placed[:2], fill=INK, width=round(line * more), joint="curve")
    return resized(made, size, size)


def star_points(tips: int, waist: float, short=1.0) -> list[tuple[float, float]]:
    points = []
    for i in range(tips * 2):
        turn = math.pi * i / tips - math.pi / 2
        far = waist if i % 2 else (short if (i // 2) % 2 else 1.0)
        points.append((math.cos(turn) * far, math.sin(turn) * far))
    return points


def snowflake(size: int, color, line: float) -> Image.Image:
    more = 4
    made = Image.new("RGBA", (size * more, size * more))
    draw = ImageDraw.Draw(made)
    middle = size * more / 2
    for width, paint in ((line * 2.2, INK), (line, color)) if color != (255, 255, 255, 255) else ((line, color),):
        for i in range(6):
            turn = math.pi * i / 3 + math.pi / 6
            tip = (middle + math.cos(turn) * middle * 0.84, middle + math.sin(turn) * middle * 0.84)
            draw.line([(middle, middle), tip], fill=paint, width=round(width * more))
            for side in (-0.6, 0.6):
                start = (middle + math.cos(turn) * middle * 0.5, middle + math.sin(turn) * middle * 0.5)
                end = (start[0] + math.cos(turn + side) * middle * 0.3, start[1] + math.sin(turn + side) * middle * 0.3)
                draw.line([start, end], fill=paint, width=round(width * more))
    return resized(made, size, size)


def fading(picture: Image.Image, sizes: list[float]) -> Image.Image:
    """Frames of a speck that gets smaller, for particles."""
    made = Image.new("RGBA", (picture.width * len(sizes), picture.height))
    for i, share in enumerate(sizes):
        small = resized(picture, max(1, picture.width * share), max(1, picture.height * share))
        over(made, small, i * picture.width + (picture.width - small.width) / 2, (picture.height - small.height) / 2)
    return made


def puffs() -> Image.Image:
    """The painted cloud without its colour, so each speck of dust can have its own."""
    cloud = np.asarray(fitted(load("battle/puff"), 48).convert("RGBA")).astype(float)
    light = cloud[..., :3].mean(axis=2)
    light = 150 + (light - light.min()) / max(1, light.max() - light.min()) * 105
    cloud[..., :3] = light[..., None]
    return fading(square(Image.fromarray(cloud.round().astype(np.uint8), "RGBA"), 48), [1, 0.8, 0.55, 0.3])


def flames() -> Image.Image:
    """Dimming fire: a violet puff that grows and turns grey."""
    frames = []
    for size, inside, outside in ((0.5, (255, 236, 190), (214, 120, 240)), (0.8, (255, 220, 240), (190, 110, 235)), (1, (230, 200, 250), (150, 100, 200)), (0.9, (190, 180, 205), (130, 120, 155))):
        x, y = field(132, 132)
        far = np.hypot(x, y) / size
        share = far.clip(0, 1)[..., None]
        made = np.zeros((132, 132, 4))
        made[..., :3] = np.array(inside) * (1 - share) + np.array(outside) * share
        made[..., 3] = (((1 - far) * 2.2).clip(0, 1) * 235)
        frames.append(Image.fromarray(made.round().astype(np.uint8), "RGBA"))
    made = Image.new("RGBA", (132 * 4, 132))
    for i, frame in enumerate(frames):
        made.paste(frame, (i * 132, 0))
    return made


def drop() -> Image.Image:
    more = 4
    made = Image.new("RGBA", (16 * more, 32 * more))
    draw = ImageDraw.Draw(made)
    draw.polygon([(8 * more, more), (14 * more, 20 * more), (2 * more, 20 * more)], fill="white")
    draw.ellipse((2 * more, 15 * more, 14 * more, 29 * more), fill="white")
    return resized(made, 16, 32)


def recipes() -> dict:
    white_star = shape(30, star_points(4, 0.32), (255, 255, 255, 255), 0)
    all_of_them = {
        "maps/clover-path": lambda: soft(load("battle/clover-path").resize((2187, MAP_HEIGHT), Image.LANCZOS), MAP_BLUR),
        "battle-big/ember": ember,
        "battle-big/portal": lambda: resized(load("battle/portal"), 300 * 1223 / 1714, 300),
        "battle/stone": lambda: wide(load("battle/stone"), 148 * BATTLE),
        "battle/ward-pylon": ward_pylon,
        "battle/shadow": shadow,
        "battle/glow": lambda: soft_spot(154, 154, 0.6),
        "battle/aura": lambda: soft_ring(192, 0.8, 0.14, 86),
        "battle/spot": lambda: soft_ring(216, 0.86, 0.09, 120),
        "battle/word-ring": lambda: soft_ring(512, 0.86, 0.045),
        "battle/sleepy": lambda: snooze(53, (74, 68, 120, 255)),
        "battle/dizzy-star": lambda: fitted(load("academy/items/star"), 43),
        "battle/wishing-star": lambda: shape(152, star_points(8, 0.4, 0.62), (255, 246, 205, 255), 4, (255, 255, 250, 255)),
        "battle/speck": lambda: fading(white_star, [1, 0.7, 0.4]),
        "battle/dust": puffs,
        "battle/flame": flames,
        "battle/snowflake": lambda: snowflake(40, (255, 255, 255, 255), 2.6),
        "battle/drop": drop,
        "battle/sparkle-star": lambda: fitted(load("academy/items/star"), 48),
        "battle/sparkle-prism": lambda: shape(53, star_points(5, 0.5), (240, 170, 215, 255), 3, (190, 235, 250, 255)),
        "battle/sparkle-frost": lambda: snowflake(58, (190, 234, 255, 255), 4),
        "battle/sparkle-sun": lambda: shape(62, star_points(8, 0.55), (255, 214, 120, 255), 3, (255, 250, 220, 255)),
    }
    for name, height in DINOSAURS.items():
        all_of_them[f"battle/{name}"] = lambda name=name, height=height: side_by_side(f"{name}/", WALKER, height * BATTLE)
    for name, poses in LUMARI.items():
        for tier, height in enumerate(TIERS, 1):
            all_of_them[f"battle/{name}-{tier}"] = lambda name=name, poses=poses, tier=tier, height=height: side_by_side(f"{name}/tier{tier}-", poses, height * BATTLE)
    for name, poses in FRIENDS.items():
        all_of_them[f"battle/{name}"] = lambda name=name, poses=poses: side_by_side(f"friends/{name}-", poses, FRIEND * BATTLE)
    for name, painting in EGGS.items():
        all_of_them[f"battle/{name}"] = lambda painting=painting: resized(load(f"battle/eggs/{painting}"), 96 * BATTLE, 129 * BATTLE)
    for name, painting in SKILLS.items():
        all_of_them[f"ui/skill-{name}"] = lambda painting=painting: square(load(f"battle/skills/{painting}"), 96 * FINE)
    return all_of_them


def icon() -> Image.Image:
    """Floppy and Twinkle in the woods, for the Home Screen."""
    made = load("title").crop((60, 560, 900, 1400)).resize((512, 512), Image.LANCZOS)
    face = load("floppy/front-stand")
    face = wide(face.crop((0, 0, face.width, round(face.height * 0.72))), 350)
    over(made, face, 40, 512 - face.height + 20)
    over(made, wide(load("twinkle"), 170), 326, 40)
    return made.convert("RGB")


if __name__ == "__main__":
    pack(recipes())
    if len(sys.argv) == 1:
        for size in (512, 192, 180):
            icon().resize((size, size), Image.LANCZOS).quantize(128).save(ROOT / f"web_template/icons/icon-{size}.png", optimize=True)
