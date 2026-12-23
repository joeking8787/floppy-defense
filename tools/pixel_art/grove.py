"""Floppy's Grove: the ground seen from above, and everything that stands on it."""

import math
import random

import numpy as np

from canvas import Canvas, grow, rgb, strip
from characters import BLUSH, CREAM, DRESS, DRESS_EDGE, EYE, GOLD, INK, SHIRT, WHITE
from world import BARK, FOREST_INK, GRASS, LEAVES, STONE, cap, leaf_clump, tree

# The design area starts this far into the ground picture, so wider screens see more of the edges.
LEFT, TOP = 103, 23
CELL = 32
FIELD = (72, 38)  # Its top left corner, in the design area
COLS, ROWS = 8, 6
ENTRY_ROW, EXIT_ROW = 1, 3

MEADOW = ["a6d865", "97cc5c", "7fb551"]
CATERPILLAR = ["dcf2b4", "b2d98c", "85b76c", "5b8f55"]
CATERPILLAR_EDGE = "3c6240"
STRAW = ["f6d58c", "d9a75c", "ae7a44", "7b5034"]
EGGS = {
    "common": ["e8ffd0", "a9e58a", "6cc26a", "3f8f57"],
    "rare": ["e2f6ff", "9fd4f8", "62a6e6", "3c6fb8"],
    "epic": ["f4e6ff", "cfa8f5", "a273dc", "6d49ad"],
    "legendary": ["fffbd8", "ffe68a", "f7bd45", "c07f2a"],
}


def ground():
    width, height = 600, 320
    c = Canvas(width, height)
    rng = random.Random(21)
    ys, xs = np.mgrid[0:height, 0:width]
    waves = sum(np.sin(xs * math.cos(a) * f + ys * math.sin(a) * f * 1.4 + p) for a, f, p in ((0.5, 0.05, 1), (1.8, 0.06, 4), (2.6, 0.04, 2)))
    grain = np.random.default_rng(8).random((height, width)) * 0.7
    level = np.digitize(-(waves + grain), [-1.4, 1.6, 3.2])
    c.pixels[...] = np.array([(*rgb(tone), 255) for tone in GRASS], np.uint8)[level]

    # The field: a sunny meadow in soft squares, so she can see where things fit
    fx, fy = LEFT + FIELD[0], TOP + FIELD[1]
    fw, fh = COLS * CELL, ROWS * CELL
    rim = c.shape((fx - 3, fy - 1), (fx + fw + 3, fy - 1), (fx + fw + 3, fy + fh + 3), (fx - 3, fy + fh + 3))
    c.fill(grow(rim), GRASS[3])
    c.fill(rim, MEADOW[2])
    for row in range(ROWS):
        for col in range(COLS):
            x, y = fx + col * CELL, fy + row * CELL
            c.pixels[y : y + CELL, x : x + CELL] = (*rgb(MEADOW[(row + col) % 2]), 255)
    for _ in range(330):
        x, y = rng.randrange(fx + 2, fx + fw - 4), rng.randrange(fy + 2, fy + fh - 3)
        c.art(x, y, rng.choice([["a a", " a "], [" a", "a "], ["aa"]]), {"a": MEADOW[2]})
    for _ in range(26):
        x, y = rng.randrange(fx + 4, fx + fw - 6), rng.randrange(fy + 4, fy + fh - 6)
        petal = rng.choice(["fff6fb", "ff9cc4", "ffe27a", "cdb9ff"])
        c.art(x, y, [" p ", "pyp", " p "], {"p": petal, "y": "f7b02f" if petal != "ffe27a" else WHITE})

    # Worn earth where the portal and the Cozy Nook open onto the field, and around the House
    earth = np.zeros((height, width), bool)
    for x1, y1, x2, y2, r in (
        (fx + fw, fy + ENTRY_ROW * CELL + 16, LEFT + 366, TOP + 100, 12),
        (LEFT + 52, fy + EXIT_ROW * CELL + 16, fx, fy + EXIT_ROW * CELL + 16, 12),
        (LEFT + 36, TOP + 60, LEFT + 36, TOP + 214, 26),
        (fx + fw - 6, TOP + 236, LEFT + 366, TOP + 236, 9),
        (LEFT + 40, TOP + 236, fx + fw, TOP + 236, 7),
    ):
        steps = int(math.hypot(x2 - x1, y2 - y1) / 3) + 1
        for i in range(steps + 1):
            t = i / steps
            wobble = math.sin(i * 1.3) * 1.5
            earth |= c.oval(x1 + (x2 - x1) * t + wobble, y1 + (y2 - y1) * t, r + wobble, r * 0.86)
    earth &= ~c.shape((fx, fy), (fx + fw, fy), (fx + fw, fy + fh), (fx, fy + fh))
    c.fill(grow(earth) & ~rim, GRASS[3])
    c.fill(earth, "cfa46c")
    c.fill(earth & np.roll(~earth, 1, 0), "a87a4e")
    ey, ex = np.nonzero(earth)
    for _ in range(260):
        i = rng.randrange(len(ex))
        if ex[i] < width - 4 and earth[ey[i], ex[i] + 2]:
            c.art(int(ex[i]), int(ey[i]), rng.choice([["aa"], ["a"], ["aaa"]]), {"a": rng.choice(["dfba84", "bd8f58"])})

    # Tufts and flowers outside the field
    for _ in range(1100):
        x, y = rng.randrange(width - 4), rng.randrange(height - 3)
        if earth[y, x] or rim[y, x]:
            continue
        c.art(x, y, rng.choice([["a a", "aba"], [" a ", "aba"], ["a", "b"]]), {"a": rng.choice(["94cc62", "4f8a48"]), "b": "467a44"})

    # Trees all round, further off the sides than the design area
    for x in range(-6, width + 12, 18):
        leaf_clump(c, x, 4 + rng.randint(-3, 2), 15, rng, LEAVES[1:] + ["16363a"])
    for x in range(2, width + 12, 20):
        leaf_clump(c, x, 20 + rng.randint(-2, 2), 12, rng, LEAVES)
    for x in range(-4, width + 10, 9):
        leaf_clump(c, x, 32 + rng.randint(-1, 1), 5, rng, LEAVES)
    for x, base, size in ((40, 120, 44), (78, 180, 40), (22, 206, 46), (70, 268, 42), (18, 300, 44), (560, 130, 44), (530, 196, 42), (580, 224, 46), (536, 284, 44), (590, 316, 44)):
        tree(c, x, base, size, rng)
    for x in range(-4, width + 12, 19):
        leaf_clump(c, x, height + 4 + rng.randint(-2, 2), 13, rng, LEAVES)
    for x, y, size in ((8, 246, 8), (17, 252, 5), (300, 262, 6), (310, 266, 4), (388, 252, 7), (68, 262, 5), (6, 52, 5), (336, 244, 4)):
        cap(c, LEFT + x, TOP + y, size)
    for x, y, s in ((22, 264, 4), (318, 256, 4), (352, 262, 5)):
        stone = c.oval(LEFT + x, TOP + y, s * 1.3, s)
        c.fill(grow(stone) & ~stone, FOREST_INK)
        c.shade(stone, STONE)
    return c


def hedge():
    c = Canvas(34, 38)
    rng = random.Random(4)
    body = c.shape((3, 12), (31, 12), (31, 35), (3, 35))
    c.fill(body, LEAVES[2])
    for x, y, r in ((8, 27, 7), (25, 27, 7), (16.5, 28, 8), (8, 12, 7.5), (25, 12, 7.5), (16.5, 11, 8.5)):
        leaf_clump(c, x, y, r, rng, LEAVES)
    for x, y, petal in ((7, 12, "ff9cc4"), (22, 8, WHITE), (26, 20, "ff9cc4"), (13, 23, "ffe27a")):
        c.art(x, y, [" p ", "pyp", " p "], {"p": petal, "y": "f7b02f" if petal != "ffe27a" else WHITE})
    c.outline(FOREST_INK)
    return c


def straw_ring(c, y, tones):
    rng = random.Random(9)
    ring = c.oval(19, y, 17.5, 7.5)
    c.part(ring, tones, STRAW[3])
    ys, xs = np.nonzero(ring)
    for _ in range(46):
        i = rng.randrange(len(xs))
        slope = rng.choice([-1, 0, 1])
        c.line([(int(xs[i]), int(ys[i])), (min(35, int(xs[i]) + 3), min(int(y + 6), int(ys[i]) + slope))], rng.choice(tones[:3]))
    return ring


def nest():
    """The whole nest, with a mossy cushion for the friend to sit on."""
    c = Canvas(38, 22)
    straw_ring(c, 13, STRAW)
    c.fill(c.oval(19, 10.5, 13, 4.8), STRAW[3])
    c.part(c.oval(19, 11, 12, 4), ["c3e86f", "9ed457", "7bbd4b"])
    c.outline(INK)
    return c


def nest_front():
    """The near rim of the nest, drawn over the friend."""
    c = nest()
    keep = c.oval(19, 13, 19, 9) & ~c.oval(19, 9.5, 14, 5.4)
    keep[:12] = False
    c.pixels[~keep] = 0
    return c


def heap():
    """Stardust piling up: a pinch, a pile and a mountain."""
    frames = []
    for count, spread in ((3, 5), (8, 9), (17, 13)):
        c = Canvas(30, 18)
        rng = random.Random(count)
        for i in range(count):
            row = 0 if i < count * 0.5 else 1 if i < count * 0.85 else 2
            x = 15 + rng.uniform(-1, 1) * spread * (1 - row * 0.33)
            y = 14 - row * 3.6 - rng.random()
            c.part(c.oval(x, y, 2.7, 2.6), ["fffbd0", "ffe27a", "f7b53b"], "b06a22")
        c.outline("8c4f22")
        c.dots([(13, 11), (18, 13)], WHITE)
        frames.append(c)
    return strip(frames)


def stardust():
    c = Canvas(13, 13)
    points = []
    for i in range(10):
        r = 6.2 if i % 2 == 0 else 3.1
        a = math.radians(i * 36 - 90)
        points.append((6.5 + math.cos(a) * r, 6.9 + math.sin(a) * r))
    c.part(c.shape(*points), ["fffbd0", "ffe27a", "f7b53b"])
    c.outline("8c4f22")
    return c


def egg(tones, turn):
    """A portal-egg has no shell: it is a small glowing doorway."""
    c = Canvas(26, 32)
    cx, cy = 13, 17
    shape = c.oval(cx, cy + 1, 10.6, 11.6) | c.oval(cx, cy - 3, 8.2, 11)
    ys, xs = np.nonzero(shape)
    for x, y in zip(xs, ys):
        u, v = (x + 0.5 - cx) / 11, (y + 0.5 - cy) / 13
        r = math.hypot(u, v)
        arm = math.sin(3 * math.atan2(v, u) + r * 5 - turn * math.tau)
        shade = 0 if r < 0.2 or (arm > 0.72 and r < 0.86) else 1 if r < 0.5 or arm > 0.2 else 2
        c.dot(x, y, tones[shade])
    c.outline(tones[3])
    for x, y in (((2, 5), (23, 10)), ((3, 26), (22, 4)))[int(turn * 4) % 2]:
        c.art(x - 1, y - 1, [" w ", "www", " w "], {"w": WHITE})
    return c


def bubble():
    """Clear in the middle, so the friend inside shows through."""
    frames = []
    for grown in (0, 1):
        c = Canvas(50, 50)
        rim = c.oval(25, 25, 22 + grown, 22 + grown) & ~c.oval(25, 25, 20 + grown, 20 + grown)
        c.fill(rim, "b4f0e8")
        ys, xs = np.nonzero(rim)
        for x, y in zip(xs, ys):
            a = math.atan2(y - 25, x - 25)
            c.dot(x, y, WHITE if -2.9 < a < -1.6 else "ffd3ee" if 0 < a < 1.2 else "fff3b0" if 1.2 <= a < 2.2 else "b4f0e8")
        c.art(11, 11, ["  ww", " ww ", "ww  ", "w   "], {"w": WHITE})
        c.dots([(37, 36), (38, 35), (36, 37)], WHITE)
        frames.append(c)
    return strip(frames)


def lantern(lit):
    c = Canvas(20, 40)
    c.part(c.shape((9, 14), (12, 14), (12, 38), (9, 38)), BARK[:3])
    c.part(c.oval(10.5, 37.5, 5, 2), LEAVES[1:4])
    c.part(c.shape((4, 5), (10.5, 0), (17, 5)), BARK[:3], INK)
    glass = c.shape((5, 5), (16, 5), (15, 16), (6, 16))
    c.part(glass, ["fffbd0", "ffe27a", "f7b53b"] if lit else ["8a86a6", "68648a", "4c4870"], INK)
    c.line([(5, 16), (15, 16)], BARK[2])
    c.outline(INK)
    return c


def sign():
    c = Canvas(34, 34)
    c.part(c.shape((15, 14), (19, 14), (19, 32), (15, 32)), BARK[1:])
    board = c.shape((2, 4), (32, 4), (32, 19), (2, 19))
    c.part(board, ["e3b377", "c98d53", "a0683f"], INK)
    c.line([(3, 9), (30, 9)], "b57a48")
    c.line([(3, 14), (30, 14)], "b57a48")
    # A pencil, because this is where names are changed
    c.art(10, 6, ["         pp ", "        yppp", "       yyyp ", "      yyyo  ", "     yyyo   ", "    yyyo    ", "   wyyo     ", "   kwo      ", "  kk        "], {"y": "ffe27a", "o": "e59a3c", "p": "ff9cc4", "w": "fff3d9", "k": INK})
    leaf = c.oval(17, 32, 7, 2.4)
    c.part(leaf, LEAVES[1:4])
    c.outline(INK)
    return c


def sydney(blink=False, breath=0):
    """Sits up behind the counter: the same height as Floppy."""
    c = Canvas(56, 60)
    b = breath
    skin, edge = CATERPILLAR, CATERPILLAR_EDGE
    for x, y, r in ((7, 49, 6.4), (13.5, 46.5, 7.6), (21, 45, 8.6)):
        c.part(c.oval(x, y, r * 0.86, r * 1.1), skin, edge)
    for x in (27, 39):
        c.part(c.oval(x, 55.5, 4.6, 3), skin, edge)
    c.part(c.shape((26, 34 + b), (40, 34 + b), (43, 43), (46, 53), (21, 53), (24, 43)), DRESS, DRESS_EDGE)
    c.fill(c.shape((23, 43), (44, 43), (44, 44), (23, 44)), GOLD[1])
    for x, end in ((27, 25), (33, 33), (39, 41)):
        c.line([(x, 45), (end, 51)], DRESS[2])
    c.fill(c.shape((28, 33 + b), (38, 33 + b), (33, 39 + b)), SHIRT[0])
    c.line([(33, 34 + b), (33, 38 + b)], DRESS_EDGE)
    c.art(38, 37 + b, ["gg", "gd"], {"g": GOLD[1], "d": GOLD[2]})
    for x1, y1, x2, y2 in ((26, 37, 21, 41), (40, 37, 48, 34)):
        c.part(c.oval((x1 * 2 + x2) / 3, (y1 * 2 + y2) / 3 + b, 3.4, 3), SHIRT, SHIRT[2])
        c.part(c.oval(x2, y2 + b, 3, 2.8), skin, edge)
    for points in ([(27, 14), (24, 8), (22, 5)], [(38, 13), (40, 7), (43, 5)]):
        c.line([(x, y + b) for x, y in points], edge)
        c.line([(x + 1, y + b) for x, y in points], skin[2])
        c.part(c.oval(points[-1][0], points[-1][1] - 1 + b, 2, 2), skin, edge)
    c.part(c.oval(33, 23 + b, 12.6, 11.6), skin, edge, 0.12)
    for x in (27, 38):
        if blink:
            c.line([(x, 23 + b), (x + 1, 23 + b)], EYE)
        else:
            c.art(x, 21 + b, ["ee", "ee", "ee"], {"e": EYE})
            c.dot(x, 21 + b, WHITE)
    # One round eyeglass
    glass = c.oval(39, 22.5 + b, 4.6, 4.6)
    c.fill(glass & ~c.oval(39, 22.5 + b, 3.5, 3.5), GOLD[2])
    c.dots([(41, 20 + b)], WHITE)
    c.dots([(24, 26 + b), (25, 26 + b), (24, 27 + b), (25, 27 + b)], BLUSH)
    c.art(30, 27 + b, ["mmmmmm", " mttm ", "  mm  "], {"m": edge, "t": BLUSH})
    c.outline(INK)
    return c


def house():
    """The Familiar House: a toadstool cottage with eggs glowing in the window."""
    c = Canvas(66, 74)
    wall = c.shape((14, 34), (52, 34), (55, 70), (11, 70))
    c.part(wall, ["fff3d9", "f3dcb8", "d6b48f"])
    for y in (45, 58):
        c.line([(12, y), (53, y)], CREAM[2])
    c.part(c.shape((38, 70), (38, 53), (41, 49), (46, 49), (49, 53), (49, 70)), BARK[:3], INK)
    c.dots([(46, 61), (46, 62)], GOLD[0])
    window = c.shape((17, 48), (33, 48), (33, 61), (17, 61))
    c.part(window, ["6a5a9a", "4a3f7a", "3a3168"], INK)
    for x, rarity in ((20, "common"), (25, "rare"), (30, "epic")):
        c.part(c.oval(x, 57, 2.2, 3), EGGS[rarity][:3])
        c.dot(x - 1, 55, WHITE)
    c.part(c.shape((14, 61), (36, 61), (36, 64), (14, 64)), BARK[:3], INK)
    roof = (c.oval(33, 30, 31, 27) & c.shape((0, 0), (66, 0), (66, 33), (0, 33))) | c.oval(33, 33, 31, 5)
    c.part(roof, ["ffb3c8", "f27f9f", "cf5a82", "a04070"], INK)
    for x, y, r in ((17, 20, 4.6), (34, 11, 5.2), (49, 22, 4.4), (31, 27, 3.4), (8, 31, 2.6), (59, 31, 2.4)):
        c.part(c.oval(x, y, r, r * 0.86), [WHITE, "fff1e6", "f0cfcf"])
    c.outline(INK)
    return c


def arrow():
    c = Canvas(20, 22)
    c.part(c.shape((6, 1), (14, 1), (14, 10), (19, 10), (10, 21), (1, 10), (6, 10)), ["fffbd0", "ffe27a", "f7b53b"])
    c.outline("8c4f22")
    return c


def sleepy():
    c = Canvas(17, 15)
    c.art(1, 7, ["zzzz", "  z ", " z  ", "zzzz"], {"z": WHITE})
    c.art(8, 1, ["zzzzz", "   z ", "  z  ", " z   ", "zzzzz"], {"z": WHITE})
    c.outline("4c4870")
    return c


def trail_star():
    """A light on the ground, showing the way corrupted Familiars will come."""
    c = Canvas(7, 7)
    c.art(0, 0, ["   v   ", "  vwv  ", " vwwwv ", "vwwwwwv", " vwwwv ", "  vwv  ", "   v   "], {"v": "a07ae0", "w": "f0e2ff"})
    return c


def spot(edge, fill):
    """Marks a square of the field while she is choosing where something goes."""
    c = Canvas(32, 32)
    for i in range(3, 29):
        if i < 10 or i > 21:
            c.dots([(i, 2), (i, 29), (2, i), (29, i)], edge)
    for y in range(4, 28):
        for x in range(4, 28):
            if (x + y) % 4 == 0 and (x - y) % 4 == 0:
                c.dot(x, y, fill)
    return c


def new_nest():
    """An empty place in the Cozy Nook where one more nest would fit."""
    c = Canvas(38, 22)
    ring = c.oval(19, 12, 17, 8)
    edge = ring & ~c.oval(19, 12, 15.6, 6.8)
    ys, xs = np.nonzero(edge)
    for x, y in zip(xs, ys):
        if (x // 3 + y // 3) % 2 == 0:
            c.dot(x, y, "fff3c4")
    c.part(c.shape((17, 6), (21, 6), (21, 10), (25, 10), (25, 14), (21, 14), (21, 18), (17, 18), (17, 14), (13, 14), (13, 10), (17, 10)), ["fffbd0", "ffe27a", "f7b53b"], "8c4f22")
    return c


def sheets():
    made = {
        "grove": ground(),
        "hedge": hedge(),
        "nest": nest(),
        "nest-front": nest_front(),
        "nest-new": new_nest(),
        "heap": heap(),
        "stardust": stardust(),
        "bubble": bubble(),
        "lantern": strip([lantern(True), lantern(False)]),
        "sign": sign(),
        "sydney": strip([sydney(), sydney(), sydney(breath=1), sydney(blink=True)]),
        "house": house(),
        "arrow": arrow(),
        "sleepy": sleepy(),
        "trail-star": trail_star(),
        "spot-open": spot("fffbd0", "fff3a8"),
        "spot-chosen": spot(WHITE, WHITE),
        "spot-closed": spot("8a6bb0", "8a6bb0"),
    }
    for rarity, tones in EGGS.items():
        made[f"egg-{rarity}"] = strip([egg(tones, i / 4) for i in range(4)])
    return made
