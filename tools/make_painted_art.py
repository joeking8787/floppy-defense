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
# Folders: academy/ has the big things, small/ the rest of the world, home/ Floppy's room, interiors/ the inside of the other buildings,
# and ui/ what is also shown on panels.
BIG = 1
SMALL = 1.5
FINE = 2
# Floppy's room is drawn at 2/3, so this is two pixels for each one of the 1180 x 820 screen.
HOME = 4 / 3
# Inside the other buildings a tile is the Academy's, drawn at 0.6. A square of the cottage is 1.5 of those tiles, so this makes
# their pieces exactly as sharp, and as large beside Floppy, as the ones in her cottage.
INDOORS = 4 / 3
TILE = 64
INK = (74, 52, 38, 255)
PAD = 2
# Fainter than this, out of 255, is only dust around a painting.
HAZE = 40
# The ink line round everyone who is alive, so they stand out from the ground. In pixels of their picture.
PERSON_LINE = 6
WALKER_LINE = 7
# Heroes are painted smaller when they cast, so this comes out as thick as when they walk.
SPELL_LINE = 6
# Heroes whose spells are in the game.
CASTERS = ["floppy", "gregory", "sydney"]
# These lose the empty sides of their frames, the same on the left as on the right, so three heroes fit in memory.
NARROW_SPELLS = ["sydney"]
# A softer map behind them: how much colour is left, how far it goes towards PALE, and how much fine detail goes.
# Keep the colours in step with scenes/soft.gdshaderinc, for scenery that isn't one picture.
COLOR_LEFT = 0.8
PALE = (238, 236, 214)
PALER = 0.13
BLUR = 0.4

# Everyone at the Academy: how tall they stand in the world. Floppy, Sydney and Mushy are the same height.
PEOPLE = {"olivia": 320, "mushy": 238, "gregory": 270, "sydney": 238, "fox": 200, "mouse": 194,
          "badger-mum": 226, "badger-dad": 234, "badger-child": 160, "prof-bio-arcana": 300, "prof-kinetic": 300}
# Who was cut from a magenta background and still has a pink rim. It is this many pixels of the painting deep.
PINK_RIMS = {"prof-bio-arcana": 9, "prof-kinetic": 4}
# Whose paintings have empty canvas around them, also under their feet. It is cut away first, or they would float.
IN_CANVAS = ["prof-kinetic"]
CAKEYS = {"cakey-big": 208, "cakey-little": 131}
# Buildings she can rebuild: how wide they stand in the world. Cracked and built are frames of one picture.
REBUILT = {"library": 1290, "observatory": 560, "greenhouse": 860, "dorm": 570, "cottage": 590}
# The wings of Floppy's Cottage: the piece of the painting that is used, cut straight where it meets the cottage, and how wide
# its foot is in the painting. Three tiles of ground are as wide as that foot.
WINGS = {"cottage-west-wing": ((60, 80, 804, 1114), 589), "cottage-east-wing": ((112, 80, 830, 1114), 612)}
WING_WIDTH = 3 * TILE
# The rest: the painting, and how wide it is.
BUILDINGS = {
    "hall": ("hall", 1600), "cafe": ("cafe", 640),
    "manor": ("manor-cracked", 800), "alchemy": ("alchemy-cracked", 620),
    "owl-post": ("owl-post-cracked", 290), "barn": ("barn-cracked", 550),
}
# Floppy's room: how wide each is, in its world, where a square is 96. The shell reaches 150 past the screen on every side.
ROOM = {
    "shell": 2070, "starter-bed": 288, "wardrobe-chest": 192, "window-round-top": 177, "doormat": 192,
}
# What she can decorate it with: the most it may be wide and high on the screen, where a square is 64. It keeps its shape.
FURNITURE = {
    "cozy-armchair": (124, 140), "wooden-chair": (62, 110), "tea-table": (126, 90), "nightstand": (62, 84),
    "writing-desk": (126, 110), "bookshelf": (124, 190), "book-pile": (60, 70), "star-lamp": (60, 170),
    "tall-mirror": (64, 170), "little-stove": (116, 180), "fern-pot": (64, 110), "moss-pot": (60, 70),
    "toy-box": (120, 84), "blanket-basket": (64, 70), "floor-cushion": (64, 44),
    "braided-rug": (190, 120), "star-rug": (126, 116), "long-runner": (254, 58),
    "leaf-garland": (254, 62), "teacup-shelf": (124, 62), "forest-picture": (124, 100), "wall-clock": (58, 62),
    "window-wide": (186, 126), "window-circle": (122, 122),
}
# The same for what came with its canvas around it. It is cut out first.
ROOM_SETS = {
    # The kitchen
    "kitchen-counter": (126, 116), "pantry-cupboard": (124, 196), "bread-oven": (124, 166), "checkered-cafe-table": (126, 90),
    "wooden-stool": (54, 72), "kitchen-rug": (190, 126), "soup-pot-shelf": (126, 64), "herb-drying-rack": (126, 64),
    # The living area
    "plush-sofa": (190, 110), "stone-fireplace": (126, 120), "hearth-log-basket": (62, 60), "coffee-table": (126, 60),
    "floor-lamp-shade": (62, 166), "quilt-rack": (124, 110), "window-bench": (126, 70), "large-floral-rug": (190, 126),
    # The dressing room
    "tall-wardrobe": (124, 184), "dress-form": (62, 150), "hat-rack": (64, 164), "vanity-table": (124, 150),
    "vanity-stool": (60, 56), "shoe-cubby": (126, 70), "oval-dressing-rug": (190, 126), "ribbon-shelf": (126, 64),
}
# These were cut out hard, with crumbs of the white paper left along the edge. It also shows through the gaps in some, and a
# pale rim lies around the rug.
WITH_CRUMBS = ["kitchen-counter", "pantry-cupboard", "bread-oven", "checkered-cafe-table", "wooden-stool", "kitchen-rug"]
WITH_GAPS = ["wooden-stool", "herb-drying-rack", "soup-pot-shelf"]
WITH_RIM = ["kitchen-rug"]
# These fill their place to the edge, behind the shell: how wide and how high.
WALL, FLOOR = (1344, 405), (1344, 576)
ROOM_FILLS = {
    **{f"wall-{name}": WALL for name in ("cream-plaster", "blue-stripes", "rose-blossom", "green-ferns", "lilac-dots", "evening-stars")},
    **{f"floor-{name}": FLOOR for name in ("warm-plank", "pale-plank", "honey-tiles", "soft-check")},
}
# These are square and repeat without a seam. One is as high as its place, so six floor tiles are six squares of the room.
REPEATED = {
    **{f"wall-{name}": WALL for name in ("kitchen-sage", "living-buttercream", "dressing-peach")},
    **{f"floor-{name}": FLOOR for name in ("terracotta-tile", "slate-stone", "blush-weave")},
}
# The piece of each that its card shows, from the middle of its bottom edge, and how wide the card's picture is in pixels.
SWATCH = (420, 200)
SWATCH_WIDTH = 200
# What stands or hangs inside the other buildings: the most it may be wide and high on the cottage's screen, where a square is 64.
INTERIOR_PIECES = {
    "cafe/cafe-counter": (254, 150), "cafe/pastry-case": (124, 130), "cafe/menu-board": (124, 120), "cafe/mushroom-lamp": (60, 90),
    "cafe/flour-sacks": (124, 90), "cafe/mushy-hamper": (124, 100), "cafe/cafe-oven-big": (128, 196), "shared/door-back-timber": (128, 200),
    "greenhouse/growing-table": (190, 110), "greenhouse/potting-bench": (124, 120), "greenhouse/seed-drawers": (124, 130),
    "greenhouse/hanging-basket": (60, 90), "greenhouse/watering-can": (60, 60), "greenhouse/mushroom-terrarium": (124, 110),
    "greenhouse/root-chart": (124, 120), "shared/teacher-desk": (190, 120), "shared/student-desk": (124, 100),
    "shared/chalkboard": (186, 120), "shared/door-back-glass": (128, 170),
    "hall/quest-lectern": (84, 120), "hall/banner-lioness": (84, 122), "hall/banner-bear": (84, 122), "hall/banner-raven": (84, 122),
    "hall/banner-stag": (84, 122), "hall/chandelier": (124, 124), "hall/rope-barrier": (150, 76), "hall/long-table": (254, 70),
    "hall/high-table": (276, 118), "hall/window-arched": (100, 150), "hall/floating-candles": (110, 76), "hall/great-hearth": (170, 176),
    "hall/practice-mat": (254, 90), "hall/balance-beam": (170, 50), "hall/breathing-chimes": (84, 132),
    "shared/door-back-stone": (128, 170), "shared/stairs-up-stone": (170, 170), "shared/stairs-down-stone": (170, 120),
}
# Their back walls, four tiles tall and this many wide before they repeat, so they can be cut into tiles that join.
INTERIOR_WALLS = {"cafe/wall-cafe-dining": 7, "greenhouse/wall-glass-hall": 8, "greenhouse/wall-bio-arcana": 8,
                  "shared/wall-glass-hall-sunroof": 8, "hall/wall-hall-stone": 8, "hall/wall-great-hall": 8, "hall/wall-training": 8}
# The colours at the left and right edge of these are a little apart, so they are brought together over the whole width.
UNEVEN_WALLS = ["greenhouse/wall-glass-hall", "greenhouse/wall-bio-arcana", "hall/wall-great-hall"]
INTERIOR_WALL_TALL = 4
# Their floors: the piece of the painting that repeats, and how many tiles it covers each way. The planks start under a joint, or
# there would be two joints where one repeat meets the next.
INTERIOR_FLOORS = {"cafe/floor-cafe-dining": ((0, 3, 2048, 2048), 10), "cafe/floor-terracotta-top": ((0, 0, 2048, 2048), 8),
                   "greenhouse/floor-flagstone": ((0, 0, 2048, 2048), 6),
                   "hall/floor-hall-flagstone": ((0, 0, 2048, 2048), 4), "hall/floor-training-boards": ((0, 0, 2048, 2048), 8)}
# Floors painted as bright as the walls around them: the colour they have on average instead, and how far every pixel moves towards
# it, so the lines between the stones are quiet.
CALM_FLOORS = {"hall/floor-hall-flagstone": ((198, 166, 126), 0.4)}
# These were painted brighter than the light in their room: how much of the warm parchment colour lies over them.
CANDLELIT = {"hall/banner-lioness": 0.12, "hall/banner-bear": 0.12, "hall/banner-raven": 0.08, "hall/banner-stag": 0.08}
PARCHMENT = (222, 184, 124)
# Doors that stand back in their frame: the opening in the stone, as shares of the picture (left, top, right), how high the arch is,
# and how dark the frame's shade on the wood is.
SET_BACK = {"shared/door-back-stone": ((0.194, 0.118, 0.807), 0.23, 0.62)}
SET_BACK_SHADE = (44, 26, 14)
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
    "moon-berry": "moon-berry", "star-sap-tea": "star-sap-tea", "moon-berry-tart": "moon-berry-tart",
}
# What stands about on an Expedition: how wide it is, in the same units as at the Academy.
WOODLAND = {"log": 230, "stump": 170, "rock": 150, "ferns": 130, "tall-grass": 120}
# Small things on the calm ground, in the order of DetailsView.LETTERS and then what it strews: what each is cut from, and how wide it is.
DETAILS = [
    ("expedition/things/tall-grass", 112), ("expedition/things/tall-grass", 70), ("expedition/things/ferns", 116),
    ("expedition/things/stump", 156), ("academy/things/boulders", 92), ("pebbles", 74),
    ("academy/things/mushrooms", 62), ("academy/things/flower-bush", 76),
    ("academy/garden/clover", 132), ("academy/garden/clover-few", 112), ("academy/garden/flowers", 128),
    ("academy/garden/flowers-white", 112), ("academy/garden/flowers-few", 90), ("academy/garden/daisies", 90),
    ("academy/garden/toadstools", 88), ("academy/garden/leaves", 170), ("academy/garden/watering-can", 84),
    ("academy/garden/basket", 82), ("academy/garden/pot", 40),
    ("academy/garden/step-1", 84), ("academy/garden/step-2", 72), ("academy/garden/step-3", 90), ("academy/garden/step-4", 66),
    ("academy/garden/lily", 58), ("academy/garden/lily-pads", 72), ("academy/garden/lily-bud", 84),
    ("academy/garden/reeds", 66), ("academy/garden/water-stone", 48),
    ("blades", 40), ("expedition/things/rock", 17),
    ("academy/garden/strokes-dark", 64), ("academy/garden/strokes-pale", 72), ("academy/garden/strokes-flecks", 150),
]
# How many of them lie side by side. Keep in step with DetailsView.COLUMNS.
DETAIL_COLUMNS = 8
# The dry woodland grass and ferns turn this green beside the calm lawn, by this much.
LAWN = np.array([0.93, 1.12, 0.5])
GREENER = 0.7
# A few stones together: how wide each is, and how far right and up it lies.
PEBBLES = [("expedition/things/rock", 34, 0, 5), ("academy/things/boulders", 26, 46, 9), ("expedition/things/rock", 20, 31, 0)]
# Heroes who are puppets: every piece of them, and how big one pixel of it is. The units are the puppet's own, where Floppy
# stands 610 tall. Where the pieces go and how they turn is in project/scripts/views/puppet_rig.gd.
PUPPETS = {
    "floppy": {
        "side-head": 0.72, "side-head-blink": 0.79, "side-head-shout": 0.79, "side-ear-near": 0.72, "side-ear-far": 0.74,
        "side-body": 0.76, "side-skirt": 0.735, "side-tail": 0.46, "side-leg": 0.56, "side-arm": 0.585, "side-arm-open": 0.53,
        "front-head": 0.72, "front-head-blink": 0.77, "front-head-laugh": 0.77, "front-ear-left": 0.74, "front-ear-right": 0.74,
        "front-body": 0.72, "front-skirt": 0.73, "front-leg-left": 0.53, "front-leg-right": 0.53, "front-arm": 0.56,
        "back-head": 0.72, "back-ear-left": 0.75, "back-ear-right": 0.75, "back-body": 0.72, "back-skirt": 0.73,
        "back-leg": 0.53, "back-arm": 0.66, "back-tail": 0.62,
    },
    "gregory": {
        "side-head": 1.07, "side-head-blink": 1.07, "side-head-shout": 1.07, "side-body": 1.05, "side-leg": 0.74,
        "side-arm": 0.77, "side-arm-open": 0.75,
        "front-head": 1.04, "front-head-blink": 1.04, "front-head-laugh": 1.04, "front-body": 1.0, "front-leg-left": 0.85,
        "front-leg-right": 0.85, "front-arm": 0.8,
        "back-head": 0.83, "back-body": 0.84, "back-leg": 0.6, "back-arm": 0.6,
    },
    # Her front was painted small, and her blinking and laughing heads large.
    "sydney": {
        "side-head": 1.07, "side-head-blink": 0.297, "side-head-shout": 1.07, "side-body": 0.8, "side-skirt": 0.86,
        "side-wing": 0.86, "side-tail": 0.72, "side-arm": 0.62, "side-arm-open": 0.62, "side-leg": 0.66,
        "front-head": 1.9, "front-head-blink": 0.306, "front-head-laugh": 0.306, "front-body": 1.86, "front-arm": 1.18,
        "front-leg-left": 1.2, "front-leg-right": 1.2,
        "back-head": 1.33, "back-body": 1.34, "back-leg": 0.86, "back-arm": 0.88,
    },
}
# How many pixels a puppet has for each of its units, and the ink round it. Keep in step with PuppetSheet.
PUPPET_DETAIL = 0.7
PUPPET_LINE = 8
# Sydney is only a puppet in battles, where everyone is drawn small, so she needs fewer pixels and less memory.
PUPPET_DETAILS = {"sydney": 0.52}
ICONS = ["book", "gate", "gear", "tick"]
# What floats over a door: the picture inside the bubble.
BUBBLES = {
    "academy-star": "items/star-badge", "glow-moss": "items/moss", "moss-muffin": "items/muffin",
    "parcel": "items/parcel", "star-sap": "items/sap", "star-sap-tea": "items/star-sap-tea",
    "moon-berry-tart": "items/moon-berry-tart", "hammer": "icons/hammer", "heart": "icons/heart", "gate": "icons/gate",
    "pot": "icons/pot", "gear": "icons/gear", "book": "icons/book", "flower": "things/flower-bush", "seed": "icons/seedling", "portal": "things/circle",
}
GROUNDS = ["grass", "path", "cobbles", "water", "cliff"]
GROUND_SIZE = 640
SEAM = 60
# The Academy's grass, water and banks, in calm washes with no ink. What is painted from what, how far each colour goes
# on, across and down, and how much of it is left: saturation, brightness, and how strong its light and dark pools are.
WASHES = {
    "grass": ("grass", (26, 26), 0.92, 1.0, 0.9), "water": ("water", (70, 12), 0.95, 1.0, 0.9),
    "bank": ("cliff", (16, 24), 0.8, 1.4, 0.4),
}
# Its dirt and stone keep the grain of the painting. How much colour and brightness is left, how much of the detail, how
# much of what is darker than its surroundings, which is mostly ink, and how many pixels wide it is.
TEXTURED = {"path": ("path", 0.80, 0.955, 0.85, 0.2, 640), "stone": ("cobbles", 0.92, 0.95, 0.62, 0.3, 1920)}
# Stone and dirt are a little cooler too, red to blue.
COOLER = np.array([0.995, 1.0, 1.012])
# Ink on the ground turns into this warm brown.
JOINT = np.array([124, 104, 86])
# How much the paving stones differ from each other in light.
STONE_TONES = 0.09
# Pebbles on the dirt, on each 640 pixels: loose clusters, how many are in one, and single ones. Then their half widths.
CLUSTERS, CLUSTER, SINGLES = 15, (4, 8), 50
BIG_PEBBLES, SMALL_PEBBLES = (8.0, 14.0), (3.0, 6.2)
PEBBLE_COLORS = np.array([(206, 196, 180), (198, 194, 186), (188, 188, 186), (208, 201, 189), (168, 160, 150)])
# The slabs of a bridge's deck: how deep a row is, how wide a slab may be, and how strong the joints are.
SLAB_ROW = 46
SLAB_WIDTHS = (56, 82)
SLAB_JOINT = 0.36
# The deck of an upright bridge between its walls, in pixels: left, top, right. Then its two lower posts, which stick
# out over the deck, as the rows they cover.
DECK = (52, 48, 278)
POST_INSIDE = (58, 272)
POSTS_DOWN, POSTS_BROKEN = (398, 452), (546, 572)
# The broken bridge: the line where its upper deck breaks off, and the two planks, as left, top, right, bottom.
BREAK = ((48, 238), (64, 243), (85, 244), (107, 234), (145, 231), (180, 228), (222, 246), (246, 240), (270, 230), (280, 233))
PLANKS = ((105, 201, 148, 453), (183, 201, 225, 453))
# The bridge that goes across, in shares of its picture: where its deck starts, the near wall and its posts, and how wide
# a post is. Then how deep its deck is in the world.
ACROSS_DECK_TOP = 0.262
ACROSS_WALL_TOP = 0.555
ACROSS_POST_TOP = 0.5
ACROSS_POST = 0.082
ACROSS_DECK = 230
# How far the deck goes on past the posts at each end, onto the road. Keep in step with Scenery.BRIDGE_LANDING.
ACROSS_LANDING = 20
# Everything that stands at the Academy and isn't alive gets softer ink: warm brown, mixed with the colour beside it.
SOFT_BROWN = np.array([150, 112, 84])
SOFT_INK = 0.62
SOFT_SCENERY = [
    "academy/library", "academy/observatory", "academy/greenhouse", "academy/dorm", "academy/hall", "academy/cafe",
    "academy/cottage", "academy/cottage-west-wing", "academy/cottage-east-wing", "academy/manor", "academy/alchemy", "academy/owl-post", "academy/barn", "academy/mill",
    "academy/scaffold", "academy/benches", "academy/circle", "academy/fountain", "academy/bridge-down",
    "academy/bridge-cracked", "academy/brambles", "academy/bridge-across", "academy/bridge-across-near",
    "small/tree-round", "small/tree-small", "small/tree-blossom", "small/tree-pine", "small/bush", "small/bush-flower",
    "small/boulder", "small/glowcaps", "small/lamp", "small/banner-blue", "small/banner-purple", "small/banner-red",
    "small/order-board", "small/plot", "small/bed", "small/bed-flowers", "small/wheelbarrow", "small/bed-crystal", "small/sap-tree", "small/table", "small/sign",
    "small/stall-red", "small/stall-teal", "small/stall-purple", "small/stall-gold", "small/fence", "small/wall", "small/hedge",
]
# These also grow in the woods of an Expedition, which keeps them as they were painted.
WOODS_TOO = ["tree-round", "tree-small", "tree-blossom", "tree-pine", "bush", "bush-flower", "glowcaps"]
# What the Portal Circle offers.
CARDS = ["card-foray", "card-rescue", "card-battle"]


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


def soft_ink(picture: Image.Image, reach=9) -> Image.Image:
    """Thin dark lines become a warm brown close to the colour beside them. Broad shadows stay as they are."""
    pixels = np.asarray(picture).astype(float)
    solid = pixels[..., 3:] > 0
    # What the picture would be without its thin dark lines: grown lighter, then shrunk back.
    grown = Image.fromarray(np.where(solid, pixels[..., :3], 0).astype(np.uint8)).filter(ImageFilter.MaxFilter(reach))
    grown = np.where(solid, np.asarray(grown), 255).astype(np.uint8)
    beside = np.asarray(Image.fromarray(grown).filter(ImageFilter.MinFilter(reach))).astype(float)
    darker = (beside - pixels[..., :3]).max(axis=2, keepdims=True)
    share = np.clip((darker - 12) / 50, 0, 1) * SOFT_INK
    brown = np.minimum(beside, 0.5 * beside + 0.5 * SOFT_BROWN)
    pixels[..., :3] += (np.maximum(brown, pixels[..., :3]) - pixels[..., :3]) * share
    return Image.fromarray(pixels.round().astype(np.uint8), "RGBA")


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


def beside(pictures: list[Image.Image]) -> Image.Image:
    """Frames of one width side by side with their bottoms level and no room around them."""
    made = Image.new("RGBA", (sum(picture.width for picture in pictures), max(picture.height for picture in pictures)))
    for i, picture in enumerate(pictures):
        made.paste(picture, (i * picture.width, made.height - picture.height))
    return made


def alive(name: str, height: float) -> Image.Image:
    """One picture of a hero, `height` pixels tall without the line round it."""
    picture = load(name)
    return outlined(resized(picture, picture.width * height / picture.height, height), WALKER_LINE)


def spell(name: str, part: str, columns=3) -> Image.Image:
    """Nine frames of a hero casting, or of the magic. They line up as they are painted. The magic gets no line,
    which would swallow its thin ribbons and sparkles."""
    frames = [load(f"spells/{name}/{part}-{i}") for i in range(1, 10)]
    if part == "cast":
        frames = [outlined(frame, SPELL_LINE) for frame in frames]
    if name in NARROW_SPELLS:
        middle_x = frames[0].width / 2
        boxes = [frame.getchannel("A").point(lambda alpha: 255 * (alpha > 8)).getbbox() for frame in frames]
        half = min(middle_x, max(max(middle_x - box[0], box[2] - middle_x) for box in boxes) + 2 * PAD)
        # The magic floats, so it can lose as much above as below. The hero has to keep the ground under their feet.
        middle_y = frames[0].height / 2
        tall = middle_y if part == "cast" else max(max(middle_y - box[1], box[3] - middle_y) for box in boxes) + 2 * PAD
        frames = [frame.crop((round(middle_x - half), round(middle_y - tall), round(middle_x + half), round(middle_y + tall))) for frame in frames]
    width, height = frames[0].size
    made = Image.new("RGBA", (columns * width, len(frames) // columns * height))
    for i, frame in enumerate(frames):
        made.paste(frame, (i % columns * width, i // columns * height))
    return made


def puppet(name: str, width=1024) -> Image.Image:
    """Every piece of a hero in one picture. The lower half has each piece again as flat ink, a little larger: drawn behind
    all of them, it makes one line round the whole hero and none between the pieces. Also writes where each piece is."""
    detail = PUPPET_DETAILS.get(name, PUPPET_DETAIL)
    line = round(PUPPET_LINE * detail / PUPPET_DETAIL)
    room = line + 2
    pieces = {}
    for piece, size in PUPPETS[name].items():
        picture = load(f"puppets/{name}/{piece}")
        pieces[piece] = resized(picture, picture.width * size * detail, picture.height * size * detail)
    cells, x, y, row = {}, 0, 0, 0
    for piece, picture in sorted(pieces.items(), key=lambda item: -item[1].height):
        if x + picture.width + 2 * room > width:
            x, y, row = 0, y + row, 0
        cells[piece] = (x + room, y + room)
        x += picture.width + 2 * room
        row = max(row, picture.height + 2 * room)
    half = y + row
    made = Image.new("RGBA", (width, 2 * half))
    for piece, (left, top) in cells.items():
        picture = pieces[piece]
        made.paste(picture, (left, top))
        ink = outlined(picture, line)
        flat = Image.new("RGBA", ink.size, INK)
        flat.putalpha(ink.getchannel("A"))
        made.paste(flat, (left - line, top - line + half))
    places = ",\n".join(f'&"{piece}": Rect2({x}, {y}, {pieces[piece].width}, {pieces[piece].height})' for piece, (x, y) in cells.items())
    sheet = ROOT / f"project/data/puppets/{name}.tres"
    sheet.parent.mkdir(parents=True, exist_ok=True)
    sheet.write_text(
        '[gd_resource type="Resource" script_class="PuppetSheet" format=3]\n\n'
        '[ext_resource type="Script" path="res://scripts/resources/puppet_sheet.gd" id="script"]\n'
        f'[ext_resource type="Texture2D" path="res://assets/painted/puppets/{name}.webp" id="picture"]\n\n'
        '[resource]\nscript = ExtResource("script")\npicture = ExtResource("picture")\n'
        + (f"detail = {detail}\n" if detail != PUPPET_DETAIL else "")
        + f"cells = Dictionary[StringName, Rect2]({{\n{places}\n}})\n"
    )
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


def join(left: np.ndarray, right: np.ndarray, seam: int, by_ink=0.0) -> np.ndarray:
    """Lays `right` over the last `seam` columns of `left` and cuts along the path where they differ least. `by_ink` is
    how much rather it follows the dark lines, so it goes round the stones and not through them."""
    a, b = left[:, -seam:].astype(float), right[:, :seam].astype(float)
    cost = ((a - b) ** 2).sum(axis=2)
    if by_ink:
        cost += by_ink * sum(np.clip(side.mean(axis=2) - 60, 0, None) ** 2 for side in (a, b))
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


def repeating(pixels: np.ndarray, size: int, seam: int, by_ink=0.0) -> np.ndarray:
    """The first `size` columns, changed so the last one runs on into the first."""
    ahead, start = pixels[:, seam:size + seam], pixels[:, :seam]
    # What comes after the end is the start itself.
    joined = join(ahead, start, seam, by_ink)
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


def spread(field: np.ndarray, across: float, down: float) -> np.ndarray:
    """Blurred, running on over the edges, so what repeats still repeats."""
    y, x = np.fft.fftfreq(field.shape[0]), np.fft.fftfreq(field.shape[1])
    soft = np.exp(-2 * np.pi ** 2 * ((down * y[:, None]) ** 2 + (across * x[None, :]) ** 2))
    return np.fft.ifft2(np.fft.fft2(field, axes=(0, 1)) * (soft[..., None] if field.ndim == 3 else soft), axes=(0, 1)).real


def pools(random: np.random.Generator, across: float, down: float, shape=(GROUND_SIZE, GROUND_SIZE)) -> np.ndarray:
    """Soft clouds of light and dark, about -1 to 1."""
    cloud = spread(random.standard_normal(shape), across, down)
    return cloud / (2.5 * cloud.std())


def larger(pixels: np.ndarray, size: int, random: np.random.Generator) -> np.ndarray:
    """A repeating ground on a larger square: other pieces of it side by side, some of them mirrored, cut along what
    they share. So the same stones come back in other places and not in rows."""
    seam, whole, by_ink = 260, pixels.shape[0], 2.0
    rows = []
    for _ in range(size // whole):
        row = None
        for column in range(size // whole):
            piece = np.roll(pixels, tuple(random.integers(0, whole, 2)), axis=(0, 1))
            piece = np.pad(piece[:, ::-1] if column % 2 else piece, ((0, seam), (0, seam), (0, 0)), "wrap")
            row = piece if row is None else join(row, piece, seam, by_ink)
        rows.append(repeating(row, size, seam, by_ink).transpose(1, 0, 2))
    made = rows[0]
    for row in rows[1:]:
        made = join(made, row, seam, by_ink)
    return repeating(made, size, seam, by_ink).transpose(1, 0, 2)


def numbered(solid: np.ndarray) -> np.ndarray:
    """A number for each patch that hangs together, also over the edges. 0 is what isn't solid."""
    names = np.where(solid, np.arange(1, solid.size + 1).reshape(solid.shape), 0)
    while True:
        before = names
        for axis in (0, 1):
            for step in (1, -1):
                names = np.where(solid, np.maximum(names, np.roll(names, step, axis)), 0)
        if (names == before).all():
            return np.unique(names, return_inverse=True)[1].reshape(solid.shape)


def stone_tones(light: np.ndarray, random: np.random.Generator) -> np.ndarray:
    """A shade for each painted stone, so two that were painted alike no longer are. About -1 to 1."""
    small = light.reshape(light.shape[0] // 2, 2, light.shape[1] // 2, 2).mean(axis=(1, 3))
    names = numbered(small > spread(small, 14, 14) - 6)
    tones = random.uniform(-1, 1, names.max() + 1)
    tones[0] = 0
    return spread(tones[names].repeat(2, axis=0).repeat(2, axis=1), 1.5, 1.5)


def scatter_pebbles(made: np.ndarray, random: np.random.Generator) -> None:
    """Pebbles with a lit top left and a soft shadow, in loose clusters with a few on their own."""
    size = made.shape[0]
    places = []
    for middle in random.uniform(0, size, (CLUSTERS, 2)):
        for i in range(random.integers(CLUSTER[0], CLUSTER[1] + 1)):
            # The big ones lie in the middle, and the small ones have rolled away.
            half = random.uniform(*(BIG_PEBBLES if i < 2 else SMALL_PEBBLES))
            places.append((middle + random.normal(0, 13 if i < 2 else 30, 2), half))
    places += [(random.uniform(0, size, 2), random.uniform(*SMALL_PEBBLES)) for _ in range(SINGLES)]
    taken = []
    for at, half in places:
        apart = [np.hypot(*np.minimum(np.abs(at - other) % size, size - np.abs(at - other) % size)) - reach for other, reach in taken]
        if apart and min(apart) < half + 4:
            continue
        taken.append((at, half))
        reach = int(half * 2) + 4
        rows, columns = (np.arange(-reach, reach + 1) + int(value) for value in at)
        y, x = np.meshgrid(rows - at[0], columns - at[1], indexing="ij")
        turn, flat, bump = random.uniform(-0.6, 0.6), random.uniform(0.62, 0.85), random.uniform(0, 6.3, 2)

        def far(y: np.ndarray, x: np.ndarray) -> np.ndarray:
            """0 in the middle of the pebble and 1 at its edge, which is a little uneven."""
            along, across = x * np.cos(turn) + y * np.sin(turn), (y * np.cos(turn) - x * np.sin(turn)) / flat
            angle = np.arctan2(across, along)
            return np.hypot(along, across) / (half * (1 + 0.07 * np.sin(2 * angle + bump[0]) + 0.05 * np.sin(3 * angle + bump[1])))

        there = np.ix_(rows % size, columns % size)
        shadow = np.clip(1.5 - far(y - half * 0.32, x - half * 0.22) * 1.1, 0, 1)
        made[there] *= 1 - 0.3 * shadow[..., None] * np.array([0.85, 1.0, 1.1])
        edge = far(y, x)
        # Light falls from the top left. The rim is a soft brown, like the paintings.
        light = 1 + 0.17 * np.clip(-(x * 0.55 + y * 0.84) / half, -1, 1) - 0.13 * np.clip((edge - 0.72) / 0.28, 0, 1)
        color = PEBBLE_COLORS[random.integers(len(PEBBLE_COLORS))] * random.uniform(0.96, 1.06) * light[..., None]
        share = np.clip((1 - edge) * half + 0.5, 0, 1)[..., None]
        made[there] += (color - made[there]) * share


def textured(name: str) -> Image.Image:
    """Dirt or stone with the grit and stones of its painting. Its ink is lifted to a warm brown, and it is as light
    and as colourful on the whole as a calm wash."""
    painting, color_left, light_left, detail, dark, size = TEXTURED[name]
    random = np.random.default_rng(len(name) * 7 + ord(name[0]))
    pixels = np.asarray(ground(painting))
    average = pixels.astype(float).mean(axis=(0, 1))
    if size > GROUND_SIZE:
        pixels = larger(pixels, size, random)
    made = pixels.astype(float)
    light = made.mean(axis=2)
    around = spread(light, 14, 14)
    ink = np.clip((around - light - 14) / 40, 0, 1)[..., None]
    # The ink is lifted towards what lies around it, and takes on the warm brown.
    made += ink * (1 - dark) * (0.5 * around[..., None] + 0.5 * JOINT - made)
    made = average + (made - made.mean(axis=(0, 1))) * detail
    shape = made.shape[:2]
    made *= 1 + 0.02 * pools(random, 45, 45, shape)[..., None]
    if name == "stone":
        made *= 1 + STONE_TONES * stone_tones(light, random)[..., None]
    else:
        # Grit: fine grains, more of them in some places than in others.
        grains = pools(random, 0.9, 0.9, shape)
        made *= 1 - 0.16 * (np.clip(np.abs(grains) - 0.62, 0, 0.5) * np.sign(grains) * (0.7 + 0.5 * pools(random, 40, 40, shape)))[..., None]
    grey = made.mean(axis=2, keepdims=True)
    made = (grey + (made - grey) * color_left) * light_left * COOLER
    if name == "path":
        scatter_pebbles(made, random)
    # Pebbles and shades don't change what color the ground is on the whole.
    made *= average.mean() * light_left / made.mean()
    return Image.fromarray(made.clip(0, 255).round().astype(np.uint8))


def wash(name: str) -> Image.Image:
    """A ground as a watercolour wash: the colours of the painting without its ink, strokes and pebbles."""
    painting, (across, down), color_left, light_left, depth = WASHES[name]
    random = np.random.default_rng(len(name) * 7 + ord(name[0]))
    pixels = np.asarray(ground(painting)).astype(float)
    average = pixels.mean(axis=(0, 1))
    light = pixels.mean(axis=2)
    # Dark lines don't count, so they leave no smudge behind.
    counts = np.clip((light - spread(light, 12, 12)) / 30 + 0.6, 0.02, 1)
    made = spread(pixels * counts[..., None], across, down) / spread(counts, across, down)[..., None]
    made = average + (made - made.mean(axis=(0, 1))) * depth
    shade = 0.022 * pools(random, across * 1.6, down * 1.6) + 0.012 * pools(random, across / 3, down / 3)
    # The grain of the paper.
    shade += 0.006 * pools(random, 0.8, 0.8)
    made *= 1 + shade[..., None]
    grey = made.mean(axis=2, keepdims=True)
    made = (grey + (made - grey) * color_left) * light_left
    return Image.fromarray(made.clip(0, 255).round().astype(np.uint8))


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


def slabs(pixels: np.ndarray, where: np.ndarray, seed: int) -> np.ndarray:
    """A plain deck laid with worn, squarish slabs, in the same light as before. `where` is 0 to 1 for each pixel."""
    random = np.random.default_rng(seed)
    shape = where.shape
    y, x = np.indices(shape).astype(float)
    y += 1.6 * pools(random, 14, 14, shape)
    x += 1.6 * pools(random, 14, 14, shape)
    inside = np.nonzero(where > 0.5)
    top, left, right = inside[0].min(), inside[1].min(), inside[1].max() + 1
    rows = max(1, round((inside[0].max() + 1 - top) / SLAB_ROW))
    deep = (inside[0].max() + 1 - top) / rows
    shade, joint = np.ones(shape), np.ones(shape)
    for row in range(rows):
        widths = random.uniform(*SLAB_WIDTHS, 40)
        # Every other row starts with about half a slab, so the joints don't meet.
        widths[0] *= 0.55 if row % 2 else 1.0
        widths = widths[:max(1, np.searchsorted(widths.cumsum(), right - left - SLAB_WIDTHS[0] * 0.3) + 1)]
        ends = left + np.concatenate([[0], widths.cumsum()]) * (right - left) / widths.sum()
        for start, end in zip(ends[:-1], ends[1:]):
            half = np.array([deep, end - start]) / 2
            from_middle = y - top - (row + 0.5) * deep, x - (start + end) / 2
            corner = random.uniform(5, 10)
            out = [np.abs(at) - side + corner for at, side in zip(from_middle, half)]
            # How far inside the slab, whose corners are worn round.
            depth = corner - np.hypot(*(np.maximum(value, 0) for value in out)) - np.minimum(np.maximum(*out), 0)
            here = depth > 0
            lit = -(from_middle[0] / half[0] * 0.8 + from_middle[1] / half[1] * 0.5)
            rim = np.clip(1 - (depth - 2) / 5, 0, 1)
            shade[here] = (1 + random.uniform(-0.065, 0.065) + 0.07 * rim * np.sign(lit) * np.minimum(np.abs(lit), 1))[here]
            joint = np.minimum(joint, np.where(here, 1 - np.clip((depth - 0.4) / 1.7, 0, 1), 1))
    shade += 0.035 * pools(random, 9, 7, shape) + 0.012 * pools(random, 1, 1, shape)
    light = (shade * (1 - SLAB_JOINT * joint))[..., None] * (1 + joint[..., None] * np.array([0.07, -0.01, -0.09]))
    light /= light[inside].mean()
    made = pixels.astype(float)
    made[..., :3] *= 1 + (light - 1) * where[..., None]
    return made.clip(0, 255).round().astype(np.uint8)


def upright_deck(picture: Image.Image, posts: tuple[int, int], broken=False) -> Image.Image:
    """The deck of a bridge going down the map, without its walls, posts and planks."""
    y, x = np.indices((picture.height, picture.width))
    left, top, right = DECK
    where = (x >= left) & (x < right) & (y >= top)
    where &= ~((y >= posts[0]) & (y < posts[1]) & ((x < POST_INSIDE[0]) | (x >= POST_INSIDE[1])))
    pixels = np.asarray(picture)
    if broken:
        for plank in PLANKS:
            where &= ~((x >= plank[0]) & (x < plank[2]) & (y >= plank[1]) & (y < plank[3]))
        edge = np.interp(np.arange(picture.width), *zip(*BREAK))
        # The two halves are laid each by itself, on either side of the gap.
        gap = picture.height // 2
        for i, half in enumerate(((y < edge[None, :] - 1), y > gap)):
            pixels = slabs(pixels, (where & half & (pixels[..., 3] > 0)).astype(float), 5 + i)
        return Image.fromarray(pixels)
    return Image.fromarray(slabs(pixels, (where & (pixels[..., 3] > 0)).astype(float), 3))


def bridge(name: str, width: int, height: int) -> Image.Image:
    """A bridge going down the map, as long as its gap."""
    picture = wide(load(f"academy/bridges/bridge-{name}"), width)
    return upright_deck(squeezed(picture, height, 24, True) if height < picture.height else picture, POSTS_DOWN)


def broken_bridge() -> Image.Image:
    """Shorter at both ends, but with all of its gap and both planks."""
    picture = wide(load("academy/bridges/bridge-broken"), 330)
    top, bottom = 218, 490
    parts = [squeezed(picture.crop((0, 0, 330, top)), 190, 20, True), picture.crop((0, top, 330, bottom)),
             squeezed(picture.crop((0, bottom, 330, picture.height)), 158, 20, True)]
    made = Image.new("RGBA", (330, sum(part.height for part in parts)))
    at = 0
    for part in parts:
        made.paste(part, (0, at))
        at += part.height
    return upright_deck(made, POSTS_BROKEN, True)


def brambles() -> Image.Image:
    """Right across a road five tiles deep, the furthest first."""
    made = Image.new("RGBA", (400, 430))
    for name, width, left, bottom in ((1, 330, 40, 200), (2, 270, 0, 300), (3, 190, 205, 290), (1, 350, 45, 370), (3, 200, 0, 428), (3, 180, 200, 424)):
        part = wide(load(f"expedition/things/brambles-{name}"), width * BIG)
        over(made, part, left, bottom - part.height)
    return made


def bridge_across(near: bool) -> Image.Image:
    """Floppy walks between the far side with the deck and the near wall, so they are two pictures. The deck is
    stretched to be as deep as the path she walks on, and the near wall is placed that much lower."""
    picture = wide(load("academy/bridges/bridge-across"), 600 * BIG)
    if near:
        pixels = np.asarray(picture).copy()
        # The near wall is level, with a higher post at each end.
        post = np.abs(np.linspace(-1, 1, picture.width)) > 1 - 2 * ACROSS_POST
        edge = picture.height * np.where(post, ACROSS_POST_TOP, ACROSS_WALL_TOP)
        pixels[..., 3] = np.where(np.arange(picture.height)[:, None] >= edge, pixels[..., 3], 0)
        return Image.fromarray(pixels)
    # Only the plain deck is stretched. The far wall keeps its shape.
    wall, end = round(picture.height * ACROSS_DECK_TOP), round(picture.height * ACROSS_POST_TOP) - 2
    deck = resized(picture.crop((0, wall, picture.width, end)), picture.width, ACROSS_DECK)
    # The painted deck stops short of its posts. It runs on past them, or the river shows at both ends.
    solid = np.nonzero((np.asarray(deck)[..., 3] > 250).all(axis=0))[0]
    first, last = solid[0] + 2, solid[-1] - 1
    missing = (first + ACROSS_LANDING, picture.width - last + ACROSS_LANDING)
    deck = Image.fromarray(np.pad(np.asarray(deck)[:, first:last], ((0, 0), missing, (0, 0)), "reflect"))
    made = Image.new("RGBA", (deck.width, wall + deck.height))
    made.paste(picture.crop((0, 0, picture.width, wall)), (ACROSS_LANDING, 0))
    made.paste(deck, (0, wall))
    pixels = np.asarray(made)
    where = (np.arange(made.height)[:, None] >= wall + 1) & (pixels[..., 3] > 0)
    pixels = slabs(pixels, where.astype(float), 4)
    # The last row of slabs lies behind the near wall, so past its posts it would hang down beside them.
    side = np.abs(np.arange(made.width) - (made.width - 1) / 2) > made.width / 2 - ACROSS_LANDING - 6
    pixels[wall + round(ACROSS_DECK * 0.8):, side] = 0
    return Image.fromarray(pixels)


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


def within(picture: Image.Image, width: float, height: float) -> Image.Image:
    """As large as fits in this room."""
    shrink = min(width / picture.width, height / picture.height)
    return resized(picture, picture.width * shrink, picture.height * shrink)


def cut_out(picture: Image.Image) -> Image.Image:
    """Without the empty canvas around it, or the faint haze that some paintings have there."""
    pixels = np.array(picture)
    pixels[pixels[..., 3] <= HAZE] = 0
    picture = Image.fromarray(pixels, "RGBA")
    return picture.crop(picture.getbbox())


def without_pink(picture: Image.Image, deep: int) -> Image.Image:
    """Turns what a magenta background left along the edge into the brown of the fur beside it."""
    pixels = np.array(picture)
    solid = pixels[..., 3] > HAZE
    rim = solid & spreading(~np.pad(solid, 1), np.ones((solid.shape[0] + 2, solid.shape[1] + 2), bool), deep)[1:-1, 1:-1]
    red, green, blue = (pixels[..., i].astype(float) for i in range(3))
    pink = rim & (blue > green * 0.85) & (red > green * 1.1)
    pixels[..., 0] = np.where(pink, np.minimum(red, green * 1.25), red)
    pixels[..., 2] = np.where(pink, green * 0.75, blue)
    return Image.fromarray(pixels, "RGBA")


def wall_indoors(name: str) -> Image.Image:
    picture = load(f"interiors/{name}")
    if name not in UNEVEN_WALLS:
        return picture
    pixels = np.asarray(picture.convert("RGB")).astype(float)
    # How far apart the two edges are at each height, without the small things painted there.
    apart = pixels[:, -24:].mean(axis=1) - pixels[:, :24].mean(axis=1)
    near = np.pad(apart, ((60, 60), (0, 0)), mode="edge")
    apart = np.stack([near[i:i + 121].mean(axis=0) for i in range(len(apart))])
    ramp = np.linspace(0.5, -0.5, pixels.shape[1])[None, :, None]
    return Image.fromarray((pixels + apart[:, None] * ramp).clip(0, 255).round().astype(np.uint8), "RGB").convert("RGBA")


def piece_indoors(name: str, width: float, height: float) -> Image.Image:
    picture = within(cut_out(load(f"interiors/{name}")), width, height)
    if name in CANDLELIT:
        picture = tinted(picture, PARCHMENT, CANDLELIT[name])
    if name in SET_BACK:
        picture = set_back(picture, *SET_BACK[name])
    return picture


def floor_indoors(name: str, part: tuple[int, int, int, int], size: float) -> Image.Image:
    picture = resized(load(f"interiors/{name}").crop(part), size, size).convert("RGB")
    if name not in CALM_FLOORS:
        return picture
    color, calm = CALM_FLOORS[name]
    pixels = np.asarray(picture).astype(float)
    mean = pixels.mean(axis=(0, 1))
    pixels = (pixels + (mean - pixels) * calm) * np.array(color) / mean
    return Image.fromarray(pixels.clip(0, 255).round().astype(np.uint8), "RGB")


def tinted(picture: Image.Image, color: tuple[int, int, int], share: float) -> Image.Image:
    pixels = np.array(picture).astype(float)
    pixels[..., :3] += (np.array(color) - pixels[..., :3]) * share
    return Image.fromarray(pixels.round().astype(np.uint8), "RGBA")


def set_back(picture: Image.Image, opening: tuple[float, float, float], arch: float, dark: float) -> Image.Image:
    """The shade that a stone frame throws on the door in it, from above and from the left."""
    wide, tall = picture.size
    left, top, right = opening[0] * wide, opening[1] * tall, opening[2] * wide
    hole = Image.new("L", picture.size, 0)
    draw = ImageDraw.Draw(hole)
    draw.ellipse((left, top, right, top + arch * 2 * tall), fill=255)
    draw.rectangle((left, top + arch * tall, right, tall), fill=255)
    lit = Image.new("L", picture.size, 0)
    lit.paste(hole, (round(wide * 0.02), round(tall * 0.03)))
    # Nothing shades it from below.
    ImageDraw.Draw(lit).rectangle((left + wide * 0.03, tall * 0.9, right - wide * 0.02, tall), fill=255)
    lit = lit.filter(ImageFilter.GaussianBlur(wide * 0.03))
    shade = np.asarray(hole) / 255 * (1 - np.asarray(lit) / 255) * dark
    pixels = np.array(picture).astype(float)
    pixels[..., :3] += (np.array(SET_BACK_SHADE) - pixels[..., :3]) * shade[..., None]
    return Image.fromarray(pixels.round().astype(np.uint8), "RGBA")


def spreading(start: np.ndarray, into: np.ndarray, steps: int) -> np.ndarray:
    """What can be reached from `start` over `into`, one pixel a step."""
    for _ in range(steps):
        there = np.pad(start, 1)
        there = there[:-2, 1:-1] | there[2:, 1:-1] | there[1:-1, :-2] | there[1:-1, 2:]
        grown = start | there & into
        if (grown == start).all():
            break
        start = grown
    return start


def without_paper(picture: Image.Image, name: str) -> Image.Image:
    """Clears what is left of the white paper: in the gaps, the pale rim, and the crumbs along the edge."""
    pixels = np.array(picture)
    colors = pixels[..., :3].astype(int)
    darkest = colors.min(axis=2)
    paper = pixels[..., 3] == 0
    if name in WITH_GAPS:
        # White all around, so a bright line on a pot or a jug stays.
        white = darkest >= 250
        inside = ~spreading(~white, np.ones_like(white), 1)
        paper |= spreading(inside, darkest >= 236, 4)
    if name in WITH_RIM:
        paper = spreading(paper, (colors.max(axis=2) - darkest < 22) & (darkest > 150), 40)
    if name in WITH_CRUMBS:
        paper = spreading(paper, darkest >= 215, 3)
        # One more pixel all around, and nothing that hangs on by a thread.
        paper = spreading(paper, np.ones_like(paper), 3)
        paper = ~spreading(~paper, np.ones_like(paper), 2)
    pixels[paper] = 0
    return Image.fromarray(pixels, "RGBA")


def piece(name: str, width: float, height: float) -> Image.Image:
    return within(cut_out(without_paper(load(f"home/{name}"), name)), width, height)


def wing(name: str) -> Image.Image:
    """One wing of the cottage, with its straight side flush with the edge of the picture and its foot on the bottom."""
    part, foot = WINGS[name]
    picture = cut_out(load(f"academy/{name}").crop(part))
    return wide(picture, picture.width * WING_WIDTH * BIG / foot)


def filled(name: str, width: float, height: float) -> Image.Image:
    """A wallpaper or a floor in the size of its place: the whole painting, or as often as it fits side by side."""
    if name in ROOM_FILLS:
        return resized(load(f"home/{name}"), width, height)
    once = resized(load(f"home/{name}"), height, height)
    made = Image.new("RGBA", (round(width), round(height)))
    for left in range(0, made.width, once.width):
        made.paste(once, (left, 0))
    return made


def swatch(name: str) -> Image.Image:
    """A little piece of a wallpaper or a floor for its card, so the card needn't load all of it."""
    width, height = (ROOM_FILLS | REPEATED)[name]
    left = (width - SWATCH[0]) / 2
    part = filled(name, width, height).crop((round(left), height - SWATCH[1], round(left) + SWATCH[0], height))
    return wide(part, SWATCH_WIDTH).convert("RGB")


def cakey_indoors(name: str, height: float) -> Image.Image:
    """Standing, blinking, and standing again where others wave. The hammers stay outside."""
    shrink = height * INDOORS / load(f"academy/people/{name}-stand").height
    poses = [load(f"academy/people/{name}-{pose}") for pose in ("stand", "blink", "stand")]
    return standing([outlined(resized(pose, pose.width * shrink, pose.height * shrink), PERSON_LINE) for pose in poses])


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


def pebbles() -> Image.Image:
    made = Image.new("RGBA", (round(74 * SMALL), round(34 * SMALL)))
    for name, width, right, up in PEBBLES:
        stone = wide(load(name), width * SMALL)
        over(made, stone, right * SMALL, made.height - stone.height - up * SMALL)
    return made


def fresh(picture: Image.Image) -> Image.Image:
    """Dry leaves in the green of the lawn. Pink seed heads and brown roots stay as they are."""
    pixels = np.asarray(picture).astype(float)
    light = pixels[..., :3].mean(axis=2, keepdims=True)
    leaf = np.clip((pixels[..., 1:2] - pixels[..., 0:1] + 22) / 16, 0, 1) * GREENER
    pixels[..., :3] += (np.clip(light * LAWN * 1.12, 0, 255) - pixels[..., :3]) * leaf
    return Image.fromarray(pixels.round().astype(np.uint8), "RGBA")


def blades() -> Image.Image:
    """Tall grass without the pale earth it is painted on."""
    grass = load("expedition/things/tall-grass")
    return wide(grass.crop((60, 0, grass.width - 60, round(grass.height * 0.86))), 40 * SMALL)


def details() -> Image.Image:
    """Every small thing side by side in one picture, so the game draws all of them at once."""
    made = []
    for name, width in DETAILS:
        picture = {"pebbles": pebbles, "blades": blades}.get(name, lambda: wide(load(name), width * SMALL))()
        picture = soft_ink(picture, 5)
        made.append(fresh(picture) if name.endswith(("grass", "ferns", "blades")) else picture)
    # In rows, because a picture may not be wider than 4096 on an older iPad.
    row = centered(made)
    cell = row.width // len(made)
    rows = -(-len(made) // DETAIL_COLUMNS)
    grid = Image.new("RGBA", (cell * DETAIL_COLUMNS, row.height * rows))
    for i in range(rows):
        grid.paste(row.crop((cell * DETAIL_COLUMNS * i, 0, cell * DETAIL_COLUMNS * (i + 1), row.height)), (0, row.height * i))
    return grid


def blue_flowers() -> Image.Image:
    """A bed full of blue flowers: the empty bed, with the flowers standing in its soil."""
    bed = wide(squeezed(load("academy/beds/bed-empty"), 860, 60), 256 * SMALL)
    flowers = wide(load("academy/garden/blue-flowers"), 168 * SMALL)
    rise = round(flowers.height - bed.height * 0.44)
    made = Image.new("RGBA", (bed.width, bed.height + rise))
    over(made, bed, 0, rise)
    over(made, flowers, (bed.width - flowers.width) / 2, 0)
    return made


def recipes() -> dict:
    """Every picture the game loads, and how to make it."""
    all_of_them = {
        "floppy": lambda: alive("floppy/front-stand", 384),
        "puppets/floppy-dizzy": lambda: alive("floppy/sleepy", 317),
        "puppets/gregory-dizzy": lambda: alive("gregory/dizzy", 331),
        "puppets/sydney-dizzy": lambda: alive("sydney/dizzy", 317),
        "academy/hideout": lambda: open_and_shut("expedition/hideout-shut", "expedition/hideout-open", 640 * BIG),
        "small/crate": lambda: open_and_shut("expedition/crate-shut", "expedition/crate-open", 190 * SMALL),
        "small/blight-portal": lambda: open_and_shut("expedition/blight-portal-shut", "expedition/blight-portal-open", 240 * SMALL),
        "ui/face-floppy": lambda: face("floppy/front-stand", 0.62),
        "ui/face-gregory": lambda: face("academy/people/gregory-stand", 0.52),
        # Without the wide shoulders, so her head is as large as the others'.
        "ui/face-sydney": lambda: square(load("sydney/sydney-portrait").crop((90, 0, 678, 590)), 96 * FINE),
        "twinkle": lambda: outlined(load("twinkle"), WALKER_LINE),
        "title-day": lambda: wide(load("title-day"), 2360).convert("RGB"),
        "title-night": lambda: wide(load("title-night"), 2360).convert("RGB"),
        "academy/scaffold": lambda: wide(load("academy/buildings/scaffolding"), 594 * BIG),
        "ui/item-glow-gear": lambda: square(glow_gear(), 64 * FINE),
        "ui/bubble-glow-gear": lambda: bubble(glow_gear()),
        "small/plot": lambda: wide(squeezed(load("academy/beds/bed-empty"), 520, 60), 150 * SMALL),
        "academy/mill": mill,
        "academy/bridge-down": lambda: bridge("upright", 330, 500),
        "academy/bridge-cracked": broken_bridge,
        "academy/brambles": brambles,
        "academy/bridge-across": lambda: bridge_across(False),
        "academy/bridge-across-near": lambda: bridge_across(True),
        "academy/waterfall": lambda: load("academy/ground/waterfall").crop((300, 0, 880, 1160)).resize((320, 640), Image.LANCZOS).convert("RGB"),
        "small/bed": beds,
        "small/bed-flowers": blue_flowers,
        "small/wheelbarrow": lambda: wide(load("academy/garden/wheelbarrow"), 150 * SMALL),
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
    for name in CARDS:
        # The whole painting, edges and all, twice as large as on its card.
        all_of_them[f"ui/{name}"] = lambda name=name: wide(load(f"ui/{name}"), 276 * FINE).convert("RGB")
    for name in PUPPETS:
        all_of_them[f"puppets/{name}"] = lambda name=name: puppet(name)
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
            poses = [load(f"academy/people/{name}-{pose}") for pose in ("stand", "blink", "wave")]
            if name in IN_CANVAS:
                poses = [cut_out(pose) for pose in poses]
            shrink = height * SMALL / poses[0].height
            if name in PINK_RIMS:
                poses = [without_pink(pose, PINK_RIMS[name]) for pose in poses]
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
    for name, width in ROOM.items():
        all_of_them[f"home/{name}"] = lambda name=name, width=width: wide(load(f"home/{name}"), width * HOME)
    for name, size in FURNITURE.items():
        all_of_them[f"home/{name}"] = lambda name=name, size=size: within(load(f"home/{name}"), size[0] * 1.5 * HOME, size[1] * 1.5 * HOME)
    for name, size in ROOM_SETS.items():
        all_of_them[f"home/{name}"] = lambda name=name, size=size: piece(name, size[0] * 1.5 * HOME, size[1] * 1.5 * HOME)
    for name in WINGS:
        all_of_them[f"academy/{name}"] = lambda name=name: wing(name)
    for name, size in (ROOM_FILLS | REPEATED).items():
        all_of_them[f"home/swatch-{name}"] = lambda name=name: swatch(name)
        all_of_them[f"home/{name}"] = lambda name=name, size=size: filled(name, size[0] * HOME, size[1] * HOME).convert("RGB")
    for name, size in INTERIOR_PIECES.items():
        all_of_them[f"interiors/{name}"] = lambda name=name, size=size: piece_indoors(name, size[0] * 1.5 * INDOORS, size[1] * 1.5 * INDOORS)
    for name, tiles in INTERIOR_WALLS.items():
        all_of_them[f"interiors/{name}"] = lambda name=name, tiles=tiles: resized(wall_indoors(name), tiles * TILE * INDOORS, INTERIOR_WALL_TALL * TILE * INDOORS).convert("RGB")
    for name, (part, tiles) in INTERIOR_FLOORS.items():
        all_of_them[f"interiors/{name}"] = lambda name=name, part=part, tiles=tiles: floor_indoors(name, part, tiles * TILE * INDOORS)
    for name, height in CAKEYS.items():
        all_of_them[f"interiors/shared/{name}"] = lambda name=name, height=height: cakey_indoors(name, height)
    all_of_them["small/details"] = details
    for name in GROUNDS:
        all_of_them[f"ground/{name}"] = lambda name=name: ground(name)
    for name in WASHES:
        all_of_them[f"ground/wash-{name}"] = lambda name=name: wash(name)
    for name in TEXTURED:
        all_of_them[f"ground/wash-{name}"] = lambda name=name: textured(name)
    for name in WOODS_TOO:
        all_of_them[f"small/woods-{name}"] = all_of_them[f"small/{name}"]
    for name in SOFT_SCENERY:
        all_of_them[name] = lambda make=all_of_them[name]: soft_ink(make())
    # Cracked and mended, side by side.
    all_of_them["academy/west-bridge"] = lambda: beside([all_of_them[f"academy/bridge-{state}"]() for state in ("cracked", "down")])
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
