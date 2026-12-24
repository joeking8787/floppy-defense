"""What stands about Garland Academy: trees, walls, bridges, the fountain, garden beds, its people and their things."""

import math
import random

import numpy as np

from buildings import BRICK, GREY, INK, PLASTER, STONE, WHITE, WOOD, Site
from canvas import Canvas, grow, strip
from characters import BLUSH, CREAM, DRESS, DRESS_EDGE, EYE, GOLD, SHIRT, face
from grove import star_points
from tiles import WATER
from world import FOREST_INK, LEAVES, cap, leaf_clump, tree

MOSS = ["e8ffb0", "b4f06a", "76cf5a", "3f9a56"]
SAP = ["fff6c0", "ffd45a", "f0a030", "b06a24"]
SOIL = ["9a6a48", "7a5038", "5c3a2e", "43292a"]
PEBBLE = ["e8dcff", "b9a4e8", "8a74c4", "5a4890"]
PORTAL = ["ffffff", "d6c4ff", "a48cf5", "7a5ce0"]
CREAMY = ["fff6e2", "f3e0c0", "d8bd98"]


# Plants and stones


def round_tree(seed, size=30):
    c = Canvas(72, 84)
    tree(c, 36, 80, size, random.Random(seed))
    return c


def pine(seed):
    c = Canvas(46, 84)
    rng = random.Random(seed)
    c.part(c.shape((20, 68), (27, 68), (28, 81), (19, 81)), ["a97a48", "74492f"], FOREST_INK)
    for i, (y, half) in enumerate(((72, 21), (56, 17.5), (41, 13.5), (27, 9))):
        points = [(23.5, y - 26)]
        for k in range(7):
            x = 23.5 + half - k * half / 3
            points.append((x, y + (0 if k % 2 == 0 else -4)))
        mask = c.shape(*points)
        c.fill(grow(mask) & ~mask, "173a38")
        c.shade(mask, ["5fae74", "3d8a5c", "2b6b4e", "1f5042"])
        ys, xs = np.nonzero(mask)
        for _ in range(len(xs) // 12):
            j = rng.randrange(len(xs))
            c.art(int(xs[j]), int(ys[j]), ["a ", " a"] if xs[j] > 22 else [" a", "a "], {"a": rng.choice(["5fae74", "2b6b4e", "7cc488"])})
    c.outline("173a38")
    return c


def bush(seed, bloom=None):
    c = Site(32, 26, seed)
    c.bush(16, 24, 11)
    if bloom:
        for _ in range(7):
            x, y = c.rng.randint(7, 24), c.rng.randint(9, 20)
            c.art(x, y, [" p ", "pyp", " p "], {"p": bloom, "y": "fff0a0"})
    return c


def boulder():
    c = Canvas(30, 24)
    for x, y, r in ((11, 15, 8), (21, 17, 6)):
        c.part(c.oval(x, y, r * 1.1, r), GREY[:4], INK)
    c.part(c.oval(9, 10, 5, 2.4), ["9ad25f", "68ac4c"])
    c.outline(INK)
    return c


def glowcaps():
    c = Canvas(32, 26)
    cap(c, 11, 23, 9)
    cap(c, 23, 24, 6)
    c.outline(FOREST_INK)
    return c


def lamp():
    c = Canvas(18, 64)
    c.part(c.shape((5, 63), (13, 63), (11, 57), (7, 57)), ["7a7a94", "4a4a62"], INK)
    c.part(c.shape((8, 57), (10, 57), (10, 22), (8, 22)), ["7a7a94", "4a4a62"], INK)
    c.part(c.shape((3, 10), (15, 10), (12, 22), (6, 22)), ["fffbe0", "ffe27a", "f7b53b"], INK)
    c.line([(9, 10), (9, 21)], "8c6a2a")
    c.part(c.shape((1, 10), (9, 3), (17, 10)), ["7a7a94", "4a4a62"], INK)
    c.dots([(9, 2), (9, 1)], INK)
    c.outline(INK)
    return c


def joined(draw):
    """8 frames for something that runs on to its neighbours: 1 to the left, 2 to the right, 4 below, added up."""
    return strip([draw(bool(i & 1), bool(i & 2), bool(i & 4)) for i in range(8)])


def fence(left, right, below):
    c = Canvas(16, 26)
    for y in (9, 16):
        x1, x2 = 0 if left else 8, 16 if right else 8
        if x2 > x1:
            c.fill(c.shape((x1, y - 1), (x2, y - 1), (x2, y + 4), (x1, y + 4)), WOOD[3])
            c.fill(c.shape((x1, y), (x2, y), (x2, y + 3), (x1, y + 3)), WOOD[1])
            c.fill(c.shape((x1, y), (x2, y), (x2, y + 1), (x1, y + 1)), WOOD[0])
    if below:
        for x in (6, 9):
            c.fill(c.shape((x - 1, 14), (x + 2, 14), (x + 2, 26), (x - 1, 26)), WOOD[3])
            c.fill(c.shape((x, 14), (x + 1, 14), (x + 1, 26), (x, 26)), WOOD[0])
    c.fill(c.shape((4, 3), (12, 3), (12, 25), (4, 25)), WOOD[3])
    c.fill(c.shape((5, 4), (11, 4), (11, 24), (5, 24)), WOOD[1])
    c.fill(c.shape((5, 4), (7, 4), (7, 24), (5, 24)), WOOD[0])
    c.fill(c.shape((5, 4), (11, 4), (11, 6), (5, 6)), "d9a876")
    return c


def wall(left, right, below):
    c = Site(16, 26, 4 + left + 2 * right)
    x1, x2 = 0 if left else 1, 16 if right else 15
    front = c.box(x1, 11, x2, 25)
    c.fill(front, STONE[2])
    for i, y in enumerate((11, 16, 21)):
        c.fill(c.box(x1, y, x2, y + 1), STONE[3])
        for x in ((4, 12) if i % 2 else (0, 8)):
            c.fill(c.box(x, y, x + 1, y + 5) & front, STONE[3])
            c.fill(c.box(x + 1, y + 1, x + 3, y + 2) & front, STONE[1])
    top = c.box(x1, 3, x2, 11)
    c.fill(top, STONE[1])
    c.fill(c.box(x1, 3, x2, 5), STONE[0])
    c.fill(c.box(7, 3, 8, 11), STONE[2])
    for x, open_side in ((x1, not left), (x2 - 1, not right)):
        if open_side:
            c.fill(c.box(x, 3, x + 1, 25), STONE[4])
    c.fill(c.box(x1, 2, x2, 3), STONE[4])
    c.fill(c.box(x1, 24, x2, 25), STONE[4])
    return c


def hedge(left, right, below):
    c = Site(16, 26, 9 + left)
    x1, x2 = 0 if left else 1, 16 if right else 15
    body = c.box(x1, 4, x2, 25)
    c.fill(body, LEAVES[2])
    c.fill(c.box(x1, 4, x2, 12), LEAVES[1])
    for _ in range(34):
        x, y = c.rng.randrange(x1, x2 - 1), c.rng.randrange(4, 23)
        c.dots([(x, y), (x + 1, y)], LEAVES[0] if y < 11 else c.rng.choice([LEAVES[1], LEAVES[3]]))
    for x, open_side in ((x1, not left), (x2 - 1, not right)):
        if open_side:
            c.fill(c.box(x, 5, x + 1, 24), LEAVES[4])
    for x in range(x1, x2):
        c.dot(x, 3 + (x * 7 % 3 == 0), LEAVES[4])
    c.fill(c.box(x1, 24, x2, 25), LEAVES[4])
    return c


# Water


def waterfall(turn):
    c = Canvas(64, 128)
    ys, xs = np.mgrid[0:128, 0:64]
    lanes = np.sin(xs * 0.9 + np.sin(xs * 0.31) * 2) + np.sin(xs * 0.37 + 1)
    falling = np.sin((ys - turn * 32) * math.tau / 32 + np.sin(xs * 1.7) * 2.6)
    level = lanes * 0.7 + falling
    for low, color in ((-9, WATER[2]), (-0.5, WATER[1]), (0.75, WATER[0]), (1.6, WHITE)):
        c.fill((level > low) & (xs >= 1) & (xs < 63) & (ys < 118), color)
    c.fill((ys < 5) & (xs >= 1) & (xs < 63), WATER[1])
    c.fill((ys < 2) & (xs >= 1) & (xs < 63), WATER[0])
    rng = random.Random(5)
    for i in range(26):
        x = rng.uniform(2, 62)
        r = 3 + 2.4 * math.sin(turn * math.tau + i * 1.9) ** 2
        puff = c.oval(x, 116 + rng.uniform(-4, 6), r * 1.4, r)
        c.fill(puff, [WHITE, "e6fbfa", WATER[0]][i % 3])
    return c


def fountain(turn):
    c = Site(104, 100, 3)
    c.part(c.oval(52, 80, 50, 18), GREY[1:4], INK)
    c.part(c.oval(52, 74, 50, 18), GREY[:3], INK)
    c.fill(c.oval(52, 74, 43, 14), GREY[3])
    pool = c.oval(52, 75, 42, 13)
    c.fill(pool, WATER[2])
    c.fill(pool & c.oval(52, 77, 30, 8), WATER[1])
    for i in range(3):
        r = 10 + (turn + i / 3) % 1 * 30
        ring = c.oval(52, 75, r, r * 0.32) & ~c.oval(52, 75, r - 1.6, r * 0.32 - 1)
        c.fill(ring & pool, WATER[0])
    c.part(c.shape((46, 46), (58, 46), (60, 76), (44, 76)), GREY[:3], INK)
    c.part(c.oval(52, 48, 20, 6), GREY[:3], INK)
    c.fill(c.oval(52, 47, 16, 3.6), WATER[1])
    c.part(c.shape((49, 28), (55, 28), (56, 46), (48, 46)), GREY[:3], INK)
    c.part(c.oval(52, 28, 9, 3.4), GREY[:3], INK)
    for side in (-1, 1):
        for reach, top, end in ((9, 8, 46), (17, 12, 47), (33, 26, 74)):
            start = 28 if reach < 30 else 46
            for i in range(30):
                t = i / 29
                x = 52 + side * reach * t
                y = start + (end - start) * t - math.sin(t * math.pi) * (start - top) * 0.9
                bead = (i + int(turn * 8)) % 4
                c.fill(c.oval(x, y, 1.3, 1.6), WHITE if bead == 0 else WATER[0] if bead < 3 else WATER[1])
    c.fill(c.box(51, 6 + int(turn * 4) % 2, 54, 28), WATER[0])
    c.fill(c.box(52, 6, 53, 28), WHITE)
    return c


def deck(c, area, along):
    """Paving on a bridge, with a joint every few steps."""
    c.fill(area, GREY[1])
    ys, xs = np.nonzero(area)
    for y in range(ys.min(), ys.max() + 1, 7):
        c.fill(area & c.box(0, y, c.width, y + 1), GREY[2])
        for x in range(xs.min() + (y // 7 % 2) * 6, xs.max(), 12):
            c.fill(area & c.box(x, y, x + 1, y + 7), GREY[2])
            if c.rng.random() < 0.3:
                c.fill(area & c.box(x + 1, y + 1, x + 12, y + 7), c.rng.choice([GREY[0], "aaa3a4"]))


def parapet(c, x1, y1, x2, y2):
    side = c.box(x1, y1, x2, y2)
    c.fill(side, STONE[2])
    c.fill(c.box(x1, y1, x2, min(y2, y1 + 5)) if x2 - x1 > y2 - y1 else c.box(x1, y1, x1 + 4, y2), STONE[0])
    if x2 - x1 > y2 - y1:
        for x in range(x1, x2, 10):
            c.fill(c.box(x, y1, x + 1, y2), STONE[3])
    else:
        for y in range(y1, y2, 10):
            c.fill(c.box(x1, y, x2, y + 1), STONE[3])
    c.edge(side, STONE[4])


def bridge_down(tall, cracked=False):
    """A bridge that runs up and down the map, 5 tiles wide with its sides."""
    c = Site(80, tall, 6)
    deck(c, c.box(6, 0, 74, tall - 10), "y")
    if cracked:
        hole = c.shape((4, tall * 0.34), (22, tall * 0.42), (34, tall * 0.3), (50, tall * 0.44), (62, tall * 0.33), (76, tall * 0.4), (76, tall * 0.62), (58, tall * 0.7), (44, tall * 0.58), (28, tall * 0.68), (14, tall * 0.56), (4, tall * 0.64))
        c.fill(grow(grow(hole)), GREY[3])
        c.pixels[hole] = 0
        for x in (22, 48):
            c.beam(x, round(tall * 0.36), x + 6, round(tall * 0.66), 5)
    for x in (0, 72):
        parapet(c, x, 0, x + 8, tall - 8)
        if cracked:
            c.pixels[c.box(x, tall * 0.38, x + 8, tall * 0.6)] = 0
        for y in (0, tall - 24):
            c.stone(c.box(x - 1, y, x + 9, y + 20), row=6, long=6)
    return c


def bridge_across(wide):
    """One that runs from left to right. Its near side is a picture of its own, drawn over whoever crosses."""
    c = Site(wide, 64, 6)
    deck(c, c.box(0, 8, wide, 52), "x")
    parapet(c, 0, 0, wide, 10)
    near = Site(wide, 30, 6)
    parapet(near, 0, 0, wide, 12)
    side = near.box(0, 12, wide, 26)
    near.stone(side, row=5, long=9)
    for x in range(wide // 4, wide, wide // 2):
        arch = near.oval(x, 30, 18, 14)
        near.fill(grow(arch) & side, STONE[4])
        near.pixels[arch] = 0
    return c, near


# The Portal Circle


def circle_floor():
    """A sleeping portal set in the stage: a slow swirl, with stars, hearts and moons round it."""
    c = Canvas(176, 100)
    cx, cy, flat = 88, 50, 0.56
    for r, color in ((86, "8a80a8"), (82, "a59cc0"), (80, PORTAL[1]), (77, "a59cc0"), (58, PORTAL[1]), (55, "8f7fd0")):
        c.fill(c.oval(cx, cy, r, r * flat), color)
    ys, xs = np.nonzero(c.oval(cx, cy, 53, 53 * flat))
    for x, y in zip(xs, ys):
        u, v = (x + 0.5 - cx) / 53, (y + 0.5 - cy) / 53 / flat
        r = math.hypot(u, v)
        arm = math.sin(2 * (math.atan2(v, u) + r * 4.2))
        level = min(3, max(0, int(r * 3.6 - (0.9 if arm > 0.45 else 0) + (0.5 if arm < -0.6 else 0))))
        c.dot(x, y, "a5ecff" if arm > 0.88 and r > 0.2 else PORTAL[level])
    charms = [
        ["  w  ", " www ", "wwwww", " www ", "w   w"],
        [" w w ", "wwwww", "wwwww", " www ", "  w  "],
        [" www ", "ww   ", "ww   ", "ww   ", " www "],
    ]
    for i in range(12):
        a = i / 12 * math.tau
        x, y = round(cx + math.cos(a) * 67.5), round(cy + math.sin(a) * 67.5 * flat)
        c.fill(c.oval(x + 0.5, y + 0.5, 6.6, 4.8), PORTAL[3])
        c.art(x - 2, y - 2, charms[i % 3], {"w": WHITE})
    return c


def benches():
    """The seats behind the stage, three rows climbing away from us, with stairs on both sides."""
    c = Site(304, 92, 12)
    back = c.box(4, 8, 300, 40)
    c.stone(back, GREY, 6, 11)
    parapet(c, 0, 2, 304, 14)
    for row in range(3):
        y, inset = 30 + row * 18, 16 + row * 16
        step = c.box(inset, y, 304 - inset, y + 22)
        c.fill(step, GREY[1 + row % 2])
        c.fill(c.box(inset, y, 304 - inset, y + 3), GREY[0])
        c.edge(step, GREY[4])
        for x1, x2 in ((inset + 34, 146), (158, 270 - inset)):
            seat = c.box(x1, y + 3, x2, y + 11)
            c.fill(seat, WOOD[0])
            c.fill(c.box(x1, y + 8, x2, y + 11), WOOD[2])
            c.edge(seat, WOOD[3])
    for x in (22, 262):
        for i in range(9):
            c.fill(c.box(x, 22 + i * 7, x + 20, 26 + i * 7), GREY[0])
            c.fill(c.box(x, 26 + i * 7, x + 20, 29 + i * 7), GREY[3])
    return c


def banner(tones):
    c = Canvas(20, 52)
    c.part(c.shape((3, 2), (5, 2), (5, 51), (3, 51)), WOOD[:3], INK)
    c.line([(4, 5), (17, 5)], WOOD[2])
    c.part(c.shape((6, 6), (17, 6), (17, 31), (11.5, 26), (6, 31)), tones, INK)
    c.art(9, 12, ["  y  ", " yyy ", "yyyyy", " yyy ", "y   y"], {"y": GOLD[0]})
    c.outline(INK)
    return c


# Growing things


def bed(growth, bloom=MOSS):
    """0 bare earth, 1 sprouts, 2 half grown, 3 ready."""
    c = Site(68, 46, 5)
    frame = c.box(2, 8, 66, 44)
    c.fill(frame, BRICK[2])
    for x in range(2, 66, 8):
        c.fill(c.box(x, 8, x + 1, 44), BRICK[3])
        c.fill(c.box(x + 1, 38, x + 7, 40), BRICK[0])
        c.fill(c.box(x + 1, 9, x + 7, 10), BRICK[0])
    c.edge(frame, INK)
    soil = c.box(7, 13, 61, 37)
    c.fill(soil, SOIL[1])
    for y in (18, 25, 32):
        c.fill(c.box(7, y, 61, y + 2), SOIL[2])
        c.fill(c.box(7, y - 1, 61, y), SOIL[0])
    c.edge(soil, SOIL[3])
    for row, y in enumerate((21, 34)):
        for i in range(4):
            x = 14 + i * 13 + row * 2
            if growth == 1:
                c.art(x - 2, y - 5, ["a   a", "ba ab", " bab ", "  b  "], {"a": bloom[1], "b": bloom[3]})
            elif growth == 2:
                c.part(c.oval(x, y - 4, 4.6, 4), bloom[1:], INK)
            elif growth == 3:
                c.part(c.oval(x, y - 5, 6.6, 5.6), bloom, INK)
                c.dots([(x - 2, y - 8), (x + 2, y - 5), (x - 3, y - 4)], WHITE)
                c.dots([(x - 1, y - 11), (x + 3, y - 12)], bloom[0])
    return c


def crystal_bed():
    c = bed(0)
    for x, y, high in ((14, 33, 24), (24, 35, 15), (36, 34, 20), (47, 35, 13), (55, 34, 17)):
        c.part(c.shape((x, y - high), (x + 4, y - high * 0.7), (x + 4, y), (x - 4, y), (x - 4, y - high * 0.6)), ["f4e8ff", "c9a4f5", "9a6fd8"], INK)
        c.line([(x, y - high + 2), (x, y - 2)], "f4e8ff")
    return c


def sap_tree(growth):
    """The Star Sap tree. Its sap gathers in glowing drops: 0 none, 1 small, 2 bigger, 3 ready."""
    c = Canvas(84, 96)
    rng = random.Random(14)
    trunk = c.shape((35, 40), (49, 40), (50, 78), (60, 91), (24, 91), (34, 78))
    c.part(trunk, ["d8a878", "a8744c", "74492f"], INK)
    for x in (38, 43, 47):
        c.line([(x, 48), (x - 1, 84)], "74492f")
    gold = ["fff0a0", "f7cf5a", "dba03c", "a8702e", "6e4426"]
    for x, y, r in ((22, 40, 17), (62, 40, 17), (42, 24, 21), (42, 42, 17)):
        leaf_clump(c, x, y, r, rng, gold)
    for x, y in ((18, 48), (32, 34), (45, 47), (56, 29), (66, 47)):
        if growth:
            r = (0, 2, 3.2, 4.8)[growth]
            drop = c.oval(x, y, r, r) | c.shape((x, y - r * 2.1), (x + r * 0.8, y - r * 0.4), (x - r * 0.8, y - r * 0.4))
            c.part(drop, SAP[:3], SAP[3])
            if growth == 3:
                c.dots([(x - 2, y - 1), (x - 1, y - 2)], WHITE)
    c.outline(INK)
    return c


# Signs and furniture


def sign(kind):
    c = Canvas(34, 40)
    c.part(c.shape((15, 24), (19, 24), (19, 39), (15, 39)), WOOD[:3], INK)
    c.part(c.shape((2, 6), (32, 4), (32, 25), (2, 27)), WOOD[:2], WOOD[3])
    if kind == "rebuild":
        c.part(c.shape((9, 8), (21, 8), (23, 12), (21, 15), (9, 15)), GREY[:3], INK)
        c.part(c.shape((13, 15), (17, 15), (17, 24), (13, 24)), GOLD, INK)
    else:
        # Sleeping until later
        c.art(7, 12, ["zzzzz", "   z ", "  z  ", " z   ", "zzzzz"], {"z": CREAMY[0]})
        c.art(15, 9, ["zzzz", "  z ", " z  ", "zzzz"], {"z": CREAMY[0]})
        c.art(22, 7, ["zzz", " z ", "zzz"], {"z": CREAMY[0]})
    c.outline(INK)
    return c


def order_board():
    c = Site(68, 66, 5)
    for x in (8, 55):
        c.beam(x, 14, x, 64, 5)
        c.edge(c.box(x, 14, x + 5, 64), WOOD[3])
    board = c.box(3, 14, 65, 48)
    c.fill(board, "c99a62")
    c.edge(board, WOOD[3])
    c.edge(c.box(4, 15, 64, 47), WOOD[1])
    for x, y, color in ((9, 19, "b4f06a"), (28, 21, "ffd45a"), (47, 19, "ff9cc4")):
        paper = c.box(x, y, x + 13, y + 19)
        c.fill(paper, CREAMY[0])
        c.edge(paper, "c9a878")
        c.part(c.oval(x + 6.5, y + 8, 3.6, 3.2), [WHITE, color], INK)
        c.fill(c.box(x + 3, y + 14, x + 10, y + 15), "c9a878")
        c.dots([(x + 6, y)], "e8604f")
    roof = c.shape((-2, 16), (34, 2), (70, 16), (66, 18), (34, 7), (2, 18))
    c.tiles(roof, ["e2886a", "c9654e", "a54a42", "7c3639", "56282f"], 4, 5)
    return c


def table():
    c = Canvas(44, 34)
    for x in (6, 38):
        c.part(c.shape((x - 4, 12), (x + 4, 12), (x + 4, 28), (x - 4, 28)), WOOD[:3], INK)
    c.part(c.shape((20, 18), (24, 18), (26, 31), (18, 31)), WOOD[:3], INK)
    c.part(c.oval(22, 14, 15, 7), ["e0b078", "b8804c"], INK)
    c.part(c.oval(22, 12, 4, 3), [WHITE, "e3e4f2"], INK)
    c.outline(INK)
    return c


# Carried things and small pictures


def item(name):
    c = Canvas(16, 16)
    if name == "glow-moss":
        c.part(c.oval(8, 9.5, 6, 5), MOSS)
        c.part(c.oval(5, 7, 3, 3), MOSS, MOSS[3])
        c.part(c.oval(11, 7, 3, 3), MOSS, MOSS[3])
        c.dots([(5, 6), (8, 8), (11, 6), (10, 11), (6, 11)], WHITE)
        c.outline("2b6243")
    elif name == "star-sap":
        c.part(c.oval(8, 10, 4.8, 4.6) | c.shape((8, 1), (11.6, 8), (4.4, 8)), SAP[:3])
        c.dots([(6, 9), (6, 10), (7, 8)], WHITE)
        c.outline("8c4f22")
    elif name == "moss-muffin":
        c.part(c.shape((3, 8), (13, 8), (11.5, 14.5), (4.5, 14.5)), ["f7c98a", "d9985a", "a8683c"])
        for x in (6, 8, 10):
            c.line([(x, 10), (x, 13)], "a8683c")
        c.part(c.oval(8, 6.6, 6.2, 4.6), MOSS, "2b6243")
        c.dots([(5, 5), (9, 4), (11, 7), (7, 7)], WHITE)
        c.outline(INK)
    elif name == "dino-pebble":
        c.part(c.oval(8, 9, 6.4, 5.4), PEBBLE[:3])
        # A tiny footprint
        c.art(5, 6, ["f f f", " fff ", " fff ", "  f  "], {"f": PEBBLE[3]})
        c.outline("3a2f66")
    elif name == "brick":
        c.part(c.shape((2, 6), (5, 3), (14, 3), (14, 10), (11, 13), (2, 13)), BRICK[1:3])
        c.fill(c.shape((2, 6), (5, 3), (14, 3), (11, 6)), BRICK[0])
        c.fill(c.shape((11, 6), (14, 3), (14, 10), (11, 13)), BRICK[2])
        c.dots([(4, 8), (5, 8), (8, 11), (9, 11)], BRICK[0])
        c.outline(BRICK[3])
    elif name == "academy-star":
        c.part(c.shape(*star_points(8, 8.6, 7)), ["e0f4ff", "8fd0ff", "5a8fe0"])
        c.outline("2f3f86")
    elif name == "parcel":
        c.part(c.shape((2, 5), (14, 5), (14, 14), (2, 14)), ["e8bd86", "c99058", "9a6640"])
        c.fill(c.shape((7, 5), (9, 5), (9, 14), (7, 14)), "ff7fae")
        c.part(c.oval(5.5, 3.6, 2.4, 1.8) | c.oval(10.5, 3.6, 2.4, 1.8), ["ffb3d0", "ff7fae"], "a83c6a")
        c.outline(INK)
    return c


def bubble(name):
    """What she can do here, in a speech bubble."""
    c = Canvas(34, 36)
    c.part(c.oval(17, 14.5, 14.5, 12.5) | c.shape((13, 24), (21, 24), (17, 33)), [WHITE, "fff8e4"], bias=0.6)
    if name in ("glow-moss", "star-sap", "moss-muffin", "dino-pebble", "parcel", "academy-star"):
        c.paste(item(name), 9, 7)
    elif name == "pot":
        c.part(c.oval(17, 17, 8, 6), ["9a9ab4", "6a6a84", "45455c"], INK)
        c.part(c.oval(17, 12, 8, 2.4), MOSS[1:3], INK)
        for x in (13, 17, 21):
            c.dots([(x, 8), (x + 1, 7), (x, 6)], "b8b8cc")
    elif name == "hammer":
        c.part(c.shape((15, 12), (18, 12), (18, 24), (15, 24)), GOLD, INK)
        c.part(c.shape((9, 6), (22, 6), (25, 10), (22, 13), (9, 13)), GREY[:3], INK)
    elif name == "portal":
        c.part(c.oval(17, 14, 6.6, 9), ["d9b8ff", "a673ea", "7446c0"], INK)
        c.part(c.oval(17, 14, 2.8, 4.6), [WHITE, "a5ecff"])
    elif name == "talk":
        for x in (10, 16, 22):
            c.part(c.oval(x + 1, 14.5, 2.2, 2.2), ["7a5a68", "4a3040"])
    elif name == "seed":
        c.art(11, 8, ["    aaa    ", "bbb aaaa   ", "bbbba a    ", " bbbca     ", "    c      ", "    c      ", "    c      ", "  ssssss   ", " ssssssss  "], {"a": MOSS[1], "b": MOSS[2], "c": MOSS[3], "s": SOIL[1]})
    elif name == "sleep":
        c.art(12, 9, ["zzzzzz", "   zz ", "  zz  ", " zz   ", "zzzzzz"], {"z": "7a74b8"})
        c.art(20, 6, ["zzzz", "  z ", " z  ", "zzzz"], {"z": "7a74b8"})
    elif name == "heart":
        heart = c.oval(14, 12, 4, 3.6) | c.oval(20, 12, 4, 3.6) | c.shape((10.2, 13.4), (23.8, 13.4), (17, 21.5))
        c.part(heart, ["ffa8c8", "f0648f"], "b03a68")
    c.outline(INK)
    return c


def back_basket():
    """Worn on Floppy's back."""
    c = Canvas(30, 24)
    body = c.shape((3, 8), (27, 8), (24, 22), (6, 22))
    c.part(body, ["f6d58c", "d9a75c", "ae7a44"])
    for y in (11, 15, 19):
        for x in range(4 + (y // 4 % 2) * 3, 26, 6):
            if body[y, x]:
                c.line([(x, y), (min(26, x + 2), y)], "ae7a44")
    c.part(c.shape((1, 6), (29, 6), (29, 10), (1, 10)), ["f6d58c", "d9a75c"], "7b5034")
    c.outline(INK)
    return c


def small(name):
    """Pictures for buttons, 24 pixels square."""
    c = Canvas(24, 24)
    if name == "gear":
        for i in range(8):
            a = i / 8 * math.tau
            c.fill(c.oval(12 + math.cos(a) * 8.4, 12 + math.sin(a) * 8.4, 2.6, 2.6), GREY[2])
        c.part(c.oval(12, 12, 8, 8), GREY[:3])
        c.fill(c.oval(12, 12, 3.2, 3.2), PLASTER[0])
        c.fill(c.oval(12, 12, 4.2, 4.2) & ~c.oval(12, 12, 3.2, 3.2), INK)
    elif name == "swap":
        c.art(3, 4, ["          gg  ", "          ggg ", "gggggggggggggg", "gggggggggggggg", "          ggg ", "          gg  "], {"g": "5a9fd8"})
        c.art(4, 14, ["  gg          ", " ggg          ", "gggggggggggggg", "gggggggggggggg", " ggg          ", "  gg          "], {"g": "f0a040"})
    elif name == "tick":
        c.line([(5, 12), (10, 17), (19, 6)], "5fb84a")
        for d in (1, 2, 3):
            c.line([(5, 12 + d), (10, 17 + d), (19, 6 + d)], "5fb84a")
    elif name == "gate":
        for x in (3, 17):
            c.part(c.shape((x, 6), (x + 4, 6), (x + 4, 22), (x, 22)), STONE[:3], INK)
            c.part(c.shape((x - 2, 7), (x + 2, 1), (x + 6, 7)), ["8f9cc8", "576597"], INK)
        c.part(c.shape((7, 11), (17, 11), (17, 22), (7, 22)), WOOD[:3], INK)
        c.line([(12, 12), (12, 21)], WOOD[3])
        c.dots([(10, 17), (14, 17)], GOLD[0])
    c.outline(INK)
    return c


# People


def pinafore(c, x, top, bottom, half, b=0):
    """The Academy uniform, as Floppy and Sydney wear it."""
    c.part(c.shape((x - half * 0.55, top + b), (x + half * 0.55, top + b), (x + half * 0.75, (top + bottom) / 2), (x + half, bottom), (x - half, bottom), (x - half * 0.75, (top + bottom) / 2)), DRESS, DRESS_EDGE)
    middle = round((top + bottom) / 2)
    c.fill(c.shape((x - half * 0.72, middle), (x + half * 0.72, middle), (x + half * 0.72, middle + 1), (x - half * 0.72, middle + 1)), GOLD[1])
    c.fill(c.shape((x - half * 0.42, top - 1 + b), (x + half * 0.42, top - 1 + b), (x, top + 5 + b)), SHIRT[0])
    c.art(round(x + half * 0.3), round(top + 3 + b), ["gg", "gd"], {"g": GOLD[1], "d": GOLD[2]})


def arm(c, x1, y1, x2, y2, tones, edge):
    c.part(c.oval((x1 * 2 + x2) / 3, (y1 * 2 + y2) / 3, 3.2, 3), SHIRT, SHIRT[2])
    c.part(c.oval((x1 + x2 * 2) / 3, (y1 + y2 * 2) / 3, 2.6, 2.6), SHIRT, SHIRT[2])
    c.part(c.oval(x2, y2, 3, 2.9), tones, edge)


def mushy(blink=False, breath=0):
    """The mushroom chef, as tall as Floppy."""
    c = Canvas(52, 60)
    b, skin, edge = breath, CREAM, "8a6a58"
    for x in (20, 32):
        c.part(c.oval(x, 56, 5, 2.8), ["b87a4c", "8a5636"], "4a2f2a")
    pinafore(c, 26, 38, 54, 12.5, b)
    arm(c, 17, 40 + b, 9, 47 + b, skin, edge)
    arm(c, 35, 40 + b, 44, 32 + b, skin, edge)
    c.part(c.shape((17, 22), (35, 22), (37, 36 + b), (32, 39 + b), (20, 39 + b), (15, 36 + b)), skin, edge)
    # A peppermint bomb in his hand
    c.part(c.oval(45, 27 + b, 4.2, 4.2), [WHITE, "eafff2"], "3f7f62")
    c.art(42, 25 + b, ["g  gg", "gg  g", " g g ", "g gg ", "g   g"], {"g": "5cc48c"})
    top = c.oval(26, 19 + b, 23, 17.5) & c.shape((0, 0), (52, 0), (52, 22 + b), (0, 22 + b))
    c.part(top, ["f58a78", "dc5a50", "b03f44", "7c2c3a"], "5a2030")
    for x, y, r in ((14, 12, 3.4), (27, 6.5, 4), (39, 13, 3.2), (24, 16, 3), (8, 18.5, 2.2), (35, 19, 2)):
        c.fill(c.oval(x, y + b, r, r * 0.8) & top, "fff3d9")
    face(c, 19, 25 + b, 11, blink)
    c.art(23, 30 + b, ["mmmmm", " mtm "], {"m": "7c2c3a", "t": BLUSH})
    c.outline(INK)
    return c


LION = ["ffe2a6", "f2c078", "d0935a", "9a6440"]


def olivia(blink=False, breath=0):
    """Headmistress Olivia: a lioness in a star-hemmed cloak. Taller than the children."""
    c = Canvas(56, 80)
    b, edge = breath, "6e4030"
    # Tail with a tuft
    c.line([(42, 66), (49, 60), (50, 52)], LION[2])
    c.line([(42, 67), (50, 60), (51, 52)], LION[3])
    c.part(c.oval(50, 50, 3, 4), ["b87a4c", "8a5636"], edge)
    for x in (22, 32):
        c.part(c.oval(x, 76, 5, 2.6), LION, edge)
    cloak = ["9a8ae0", "6f5fc0", "50449a", "3a3274"]
    c.part(c.shape((20, 38 + b), (36, 38 + b), (42, 56), (46, 75), (10, 75), (14, 56)), cloak, "28224f")
    c.part(c.shape((24, 40 + b), (32, 40 + b), (35, 75), (21, 75)), ["fff6e2", "ecd9b8", "cdb48e"], "28224f")
    for x in (14, 19, 37, 42):
        c.art(x - 1, 70, [" y ", "yyy", " y "], {"y": GOLD[1]})
    for side in (-1, 1):
        c.part(c.oval(28 + side * 10, 48 + b, 4.4, 7), cloak[:3], "28224f")
        c.part(c.oval(28 + side * 7, 54 + b, 3, 2.8), LION, edge)
    c.part(c.oval(28, 41 + b, 3, 2.6), GOLD, "8c5a22")
    for x in (17, 39):
        c.part(c.oval(x, 14 + b, 5, 5), LION, edge)
        c.part(c.oval(x, 14.5 + b, 2.6, 2.8), ["ffc9b8", "e89a8e"])
    c.part(c.oval(28, 25 + b, 14, 12.6), LION, edge, 0.12)
    c.part(c.oval(28, 30 + b, 6, 4.4), [WHITE, "fff3d9"], None, 0.4)
    # A little gold circlet
    c.line([(18, 16 + b), (23, 14 + b), (33, 14 + b), (38, 16 + b)], GOLD[2])
    c.art(26, 11 + b, ["  g  ", " gbg ", "gbbbg", " gbg "], {"g": GOLD[1], "b": "8fd0ff"})
    face(c, 21, 22 + b, 12, blink)
    if not blink:
        c.dots([(20, 21 + b), (35, 21 + b)], EYE)
    c.art(26, 27 + b, ["nnnn", " nn "], {"n": "8a4a40"})
    c.art(25, 30 + b, ["m    m", " mmmm "], {"m": "8a4a40"})
    c.outline(INK)
    return c


BEAR = ["ffffff", "eaf2fa", "c4d4e6", "8fa4c0"]


def gregory(blink=False, breath=0):
    """The polar bear cub, the tallest of the four friends."""
    c = Canvas(60, 72)
    b, edge = breath, "56688a"
    for x in (22, 38):
        c.part(c.oval(x, 67, 7, 3.4), BEAR, edge)
    pinafore(c, 30, 42, 64, 17, b)
    arm(c, 18, 46 + b, 10, 55 + b, BEAR, edge)
    arm(c, 42, 46 + b, 50, 55 + b, BEAR, edge)
    for x in (15, 45):
        c.part(c.oval(x, 13 + b, 5.6, 5.6), BEAR, edge)
        c.part(c.oval(x, 13.6 + b, 2.8, 2.8), ["ffd3e2", "f7a8c4"])
    c.part(c.oval(30, 26 + b, 18, 15.4), BEAR, edge, 0.14)
    c.part(c.oval(30, 32 + b, 7.4, 5.4), [WHITE, "f6fbff"], BEAR[2], 0.4)
    face(c, 21, 23 + b, 16, blink)
    c.art(27, 28 + b, ["nnnnnn", " nnnn ", "  nn  "], {"n": "3a4a6e"})
    c.art(27, 32 + b, ["m    m", " mmmm "], {"m": "3a4a6e"})
    c.outline(INK)
    return c


def cakey(big, hammer=0):
    """The living rainbow cakes. Big Cakey is grand, Little Cakey is speedy. `hammer` 1 is up, 2 is down."""
    s = 1.0 if big else 0.72
    c = Canvas(44, 48)
    base = 46
    w, h = 13 * s, 20 * s
    x = 20
    for side in (-1, 1):
        c.part(c.oval(x + side * 5 * s, base - 1.5, 3.6 * s, 2), ["b87a4c", "8a5636"], INK)
    top = base - 2 - h
    body = c.shape((x - w, top), (x + w, top), (x + w * 0.94, base - 3), (x - w * 0.94, base - 3))
    c.fill(grow(body), INK)
    for i, color in enumerate(("ff9ccf", "ffd98a", "b4f0b8", "a6dcfa", "cdb5f7")):
        c.fill(body & c.shape((0, top + i * h / 5), (44, top + i * h / 5), (44, top + (i + 1) * h / 5 + 1), (0, top + (i + 1) * h / 5 + 1)), color)
    icing = c.oval(x, top, w + 1.4, 4.4 * s)
    for k in range(5):
        icing |= c.oval(x - w * 0.8 + k * w * 0.4, top + 3 * s, 2.6 * s, 3.4 * s)
    c.part(icing, [WHITE, "fff0f6", "ffd6e6"], INK)
    c.part(c.shape((x - 6 * s, top - 2), (x + 6 * s, top - 2), (x + 6 * s, top - 8 * s), (x - 6 * s, top - 8 * s)), [WHITE, "e3e4f2"], INK)
    c.part(c.oval(x - 4 * s, top - 10 * s, 5 * s, 4 * s) | c.oval(x + 4 * s, top - 10 * s, 5 * s, 4 * s) | c.oval(x, top - 12 * s, 5 * s, 4 * s), [WHITE, "e3e4f2"], INK)
    face(c, round(x - 5 * s), round(top + 7 * s), round(8 * s) + 1)
    c.art(x - 1, round(top + 11 * s) + 1, ["mmm", " t "], {"m": "8c3f5b", "t": BLUSH})
    if hammer:
        hx, hy = (x + w + 5, top - 2) if hammer == 1 else (x + w + 8, top + h * 0.62)
        c.line([(x + w - 1, top + h * 0.55), (hx, hy)], WOOD[3])
        c.line([(x + w - 1, top + h * 0.55 + 1), (hx, hy + 1)], WOOD[0])
        c.part(c.oval(hx, hy, 4.4, 3) if hammer == 1 else c.oval(hx, hy, 3, 4.4), GREY[:3], INK)
    c.outline(INK)
    return c


def student(kind, blink=False, breath=0):
    """Younger than Floppy, so a head shorter."""
    c = Canvas(42, 50)
    b = breath
    fur, edge = {
        "fox": (["ffc08a", "f0935a", "c9683c", "94452e"], "6a2f28"),
        "mouse": (["e6e2ee", "c3bcd2", "998fb0", "6f6688"], "463e5e"),
    }[kind]
    if kind == "fox":
        c.part(c.oval(34, 38, 5, 8, 30), fur, edge)
        c.part(c.oval(37.5, 32.5, 3, 4, 30), CREAM)
    else:
        c.line([(29, 44), (36, 43), (38, 37)], edge)
    for x in (16, 25):
        c.part(c.oval(x, 47, 4, 2.2), fur, edge)
    pinafore(c, 20.5, 32, 45, 9.5, b)
    arm(c, 14, 34 + b, 8, 40 + b, fur, edge)
    arm(c, 27, 34 + b, 33, 40 + b, fur, edge)
    for side in (-1, 1):
        x = 20.5 + side * 8.5
        if kind == "fox":
            c.part(c.shape((x - 4.5, 15 + b), (x + side * 2, 2 + b), (x + 4.5, 15 + b)), fur, edge)
            c.part(c.shape((x - 2, 14 + b), (x + side * 1.4, 6 + b), (x + 2.2, 14 + b)), CREAM)
        else:
            c.part(c.oval(x + side * 1.5, 10 + b, 6.4, 6.4), fur, edge)
            c.part(c.oval(x + side * 1.5, 10.6 + b, 3.8, 3.8), ["ffd3e2", "f7a8c4"])
    c.part(c.oval(20.5, 21 + b, 11.6, 10), fur, edge, 0.12)
    c.part(c.oval(20.5, 25.5 + b, 7, 4.6), CREAM, None, 0.4)
    face(c, 14, 19 + b, 11, blink)
    c.art(19, 23 + b, ["nnn", " n "], {"n": edge})
    c.art(18, 26 + b, ["m   m", " mmm "], {"m": edge})
    c.outline(INK)
    return c


def four(draw, *given):
    return strip([draw(*given), draw(*given), draw(*given, breath=1), draw(*given, blink=True)])


def sheets():
    across, near = bridge_across(148)
    made = {
        "tree-round": strip([round_tree(3), round_tree(8, 27), round_tree(21, 32)]),
        "tree-pine": strip([pine(2), pine(7)]),
        "bush": strip([bush(3), bush(4, "ff9cc4"), bush(6, "cdb9ff")]),
        "boulder": boulder(),
        "glowcaps": glowcaps(),
        "lamp": lamp(),
        "fence": joined(fence),
        "wall": joined(wall),
        "hedge": joined(hedge),
        "waterfall": strip([waterfall(i / 4) for i in range(4)]),
        "fountain": strip([fountain(i / 4) for i in range(4)]),
        "bridge-down": bridge_down(128),
        "bridge-cracked": bridge_down(112, True),
        "bridge-across": across,
        "bridge-across-near": near,
        "circle": circle_floor(),
        "benches": benches(),
        "banner": strip([banner(["b98ae0", "7a58a8"]), banner(["f58a78", "b03f44"]), banner(["8fc4f5", "4a70b0"])]),
        "bed": strip([bed(i) for i in range(4)]),
        "bed-crystal": crystal_bed(),
        "sap-tree": strip([sap_tree(i) for i in range(4)]),
        "sign": strip([sign("rebuild"), sign("later")]),
        "order-board": order_board(),
        "table": table(),
        "back-basket": back_basket(),
        "mushy": four(mushy),
        "olivia": four(olivia),
        "gregory-bear": four(gregory),
        "student-fox": four(student, "fox"),
        "student-mouse": four(student, "mouse"),
        "cakey-big": strip([cakey(True), cakey(True, 1), cakey(True, 2)]),
        "cakey-little": strip([cakey(False), cakey(False, 1), cakey(False, 2)]),
    }
    for name in ("glow-moss", "star-sap", "moss-muffin", "dino-pebble", "brick", "academy-star", "parcel"):
        made[f"item-{name}"] = item(name)
    for name in ("glow-moss", "star-sap", "moss-muffin", "parcel", "academy-star", "pot", "hammer", "portal", "talk", "seed", "sleep", "heart"):
        made[f"bubble-{name}"] = bubble(name)
    for name in ("gear", "swap", "tick", "gate"):
        made[f"small-{name}"] = small(name)
    return {f"academy/{name}": picture for name, picture in made.items()}
