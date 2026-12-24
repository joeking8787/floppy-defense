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
# The tiles dinosaurs walk, and the tower stones beside them. Keep in step with Battle.PATH and Battle.STONES.
PATH = [(9.1, 1), (5, 1), (5, 4), (3, 4), (3, 1), (1, 1), (1, 3), (-1.1, 3)]

MEADOW = ["a6d865", "97cc5c", "7fb551"]
CATERPILLAR = ["dcf2b4", "b2d98c", "85b76c", "5b8f55"]
CATERPILLAR_EDGE = "3c6240"
STRAW = ["f6d58c", "d9a75c", "ae7a44", "7b5034"]
# Before it hatches nobody can tell what is inside
EGG_TONES = ["ffffff", "ffe3f4", "f5a9d8", "a8568f"]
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

    # The path the dinosaurs take, tile by tile, and worn earth in the Cozy Nook and at Sydney's camp
    earth = np.zeros((height, width), bool)

    def trail(x1, y1, x2, y2, r):
        nonlocal earth
        steps = int(math.hypot(x2 - x1, y2 - y1) / 3) + 1
        for i in range(steps + 1):
            t = i / steps
            wobble = math.sin(i * 1.3) * 0.8
            earth |= c.oval(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, r + wobble, r + wobble)

    corners = [(fx + (col + 0.5) * CELL, fy + (row + 0.5) * CELL) for col, row in PATH]
    for (x1, y1), (x2, y2) in zip(corners, corners[1:]):
        trail(x1, y1, x2, y2, 12.5)
    trail(LEFT + 38, TOP + 74, LEFT + 38, TOP + 226, 27)
    trail(fx + fw + 6, TOP + 236, LEFT + 366, TOP + 236, 9)
    trail(LEFT + 60, TOP + 240, fx + fw, TOP + 238, 7)
    inside = c.shape((fx - 3, fy - 1), (fx + fw + 3, fy - 1), (fx + fw + 3, fy + fh + 3), (fx - 3, fy + fh + 3))
    c.fill(grow(grow(earth)) & inside, MEADOW[2])
    c.fill(grow(earth), "8a6a3e")
    c.fill(earth, "d6ad74")
    c.fill(earth & np.roll(~earth, 2, 0), "a87a4e")
    # Flat stones on every tile of the path, so the tiles can be counted
    for (x1, y1), (x2, y2) in zip(corners, corners[1:]):
        for i in range(int(math.hypot(x2 - x1, y2 - y1) / 16) + 1):
            t = i * 16 / math.hypot(x2 - x1, y2 - y1)
            x, y = x1 + (x2 - x1) * t + rng.randint(-2, 2), y1 + (y2 - y1) * t + rng.randint(-2, 2)
            slab = c.oval(x, y, 5.6, 4.4)
            c.fill(np.roll(slab, 1, 0) & earth, "a87a4e")
            c.fill(slab & earth, "e6c594")
            c.fill(c.oval(x - 1, y - 1, 3, 2) & earth, "f3dcb2")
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


def spot():
    """Glows on a tower stone or a nest that can be tapped."""
    c = Canvas(40, 30)
    ring = c.oval(20, 15, 19, 14)
    edge = ring & ~c.oval(20, 15, 17, 12)
    ys, xs = np.nonzero(edge)
    for x, y in zip(xs, ys):
        c.dot(x, y, "fffbd0" if int(math.atan2(y - 15, x - 20) * 6 + 20) % 3 else "ffe27a")
    return c


def tower_stone(open_now):
    """A flat standing stone with a glowing star rune for a Lumari to stand on."""
    c = Canvas(34, 28)
    tones = ["f2f0ff", "cfcbe6", "9f9abf", "6f6a93"] if open_now else ["b9bca8", "959983", "6f7463", "4f5548"]
    c.part(c.oval(17, 18, 15.5, 8.6), [tones[2], tones[3]])
    c.part(c.oval(17, 12.5, 15.5, 8.6), tones, tones[3])
    if open_now:
        ring = c.oval(17, 12.5, 11.5, 6) & ~c.oval(17, 12.5, 10, 4.8)
        c.fill(ring, "8fe8ff")
        c.art(14, 9, ["  w  ", " www ", "wwwww", " www ", "w   w"], {"w": "8fe8ff"})
        for x in (6, 14, 22, 28):
            c.dots([(x, 21), (x, 22)], "8fe8ff")
    else:
        for x, y, r in ((7, 9, 4), (26, 15, 4.6), (12, 20, 4)):
            c.part(c.oval(x, y, r, r * 0.7), LEAVES[1:4])
        lock = c.shape((12, 11), (22, 11), (22, 18), (12, 18))
        c.part(c.oval(17, 10, 4, 5) & ~c.oval(17, 10, 2.4, 3.4), GOLD, INK)
        c.part(lock, GOLD, INK)
        c.dots([(17, 13), (17, 14), (16, 13)], INK)
    c.outline("3b3560" if open_now else FOREST_INK)
    return c


def lantern(glow):
    """The Glow Lantern. `glow` is 2 when bright, 1 when it is getting dim and 0 when it is out."""
    c = Canvas(40, 58)
    c.part(c.oval(20, 53, 15, 4.4), STONE, FOREST_INK)
    c.part(c.shape((14, 44), (26, 44), (29, 53), (11, 53)), BARK[:3], INK)
    glass = c.shape((9, 17), (31, 17), (28, 43), (12, 43))
    c.part(glass, [["8a86a6", "68648a", "4c4870"], ["fff0b0", "eebf62", "b98048"], ["ffffff", "fff3a0", "ffcf4a"]][glow], INK)
    if glow:
        flame = c.oval(20, 32, 5.4, 7.4) | c.shape((16, 28), (20, 17 + (2 - glow) * 5), (24, 28))
        c.part(flame, [["ffd98a", "f2a24a"], ["ffffff", "ffef9a", "ffb84a"]][glow - 1])
    for x1, x2 in ((9, 12), (31, 28), (20, 20)):
        c.line([(x1, 17), (x2, 43)], BARK[2])
    c.part(c.shape((5, 18), (20, 5), (35, 18)), ["ffb3c8", "f27f9f", "cf5a82"], INK)
    c.part(c.shape((8, 41), (32, 41), (32, 45), (8, 45)), GOLD, INK)
    c.part(c.oval(20, 4.5, 3.6, 3.4) & ~c.oval(20, 4.5, 1.6, 1.5), GOLD, INK)
    c.outline(INK)
    return c


def basket():
    c = Canvas(50, 30)
    bowl = c.oval(25, 14, 22, 14) & c.shape((0, 12), (50, 12), (50, 30), (0, 30))
    c.part(bowl, STRAW)
    for y in range(13, 29, 4):
        for x in range(2 + (y // 4 % 2) * 4, 50, 8):
            if bowl[min(29, y + 1), min(49, x + 3)]:
                c.line([(x, y), (x + 3, y)], STRAW[2])
                c.line([(x, y + 1), (x + 3, y + 1)], STRAW[0])
    c.part(c.oval(25, 12, 23, 4.6), STRAW, STRAW[3])
    c.fill(c.oval(25, 11.6, 19, 2.8), STRAW[3])
    c.outline(INK)
    return c


def basket_front():
    """The near side of the basket, drawn over the eggs in it."""
    c = basket()
    c.pixels[~(c.oval(25, 14, 26, 17) & ~c.oval(25, 9, 20, 6))] = 0
    c.pixels[:12] = 0
    return c


def book():
    c = Canvas(26, 24)
    c.part(c.shape((2, 4), (24, 4), (24, 22), (2, 22)), ["f27f9f", "cf5a82", "a04070"])
    for x1, x2 in ((4, 12), (14, 22)):
        c.part(c.shape((x1, 2), (x2, 3), (x2, 19), (x1, 19)), ["fff8e4", "f3dcb8"], "a04070")
        for y in (13, 15):
            c.line([(x1 + 1, y), (x2 - 2, y)], "d6b48f")
    c.art(5, 5, ["  y  ", " yyy ", "yyyyy", " yyy ", "y   y"], {"y": "f7b53b"})
    c.art(15, 5, ["  bb ", " bbbb", "bbbb ", " b b "], {"b": "5fb8b0"})
    c.outline(INK)
    return c


def skill_hop():
    c = Canvas(32, 32)
    for y, x in ((10, 1), (16, 0), (22, 2)):
        c.line([(x, y), (x + 6, y)], WHITE)
    c.part(c.oval(17, 21, 7, 8), ["f9c4b4", "e79c8e", "c67672"])
    for x in (13, 21):
        c.part(c.oval(x, 9, 3, 8, 8), ["f9c4b4", "e79c8e", "c67672"], "6e3440")
        c.part(c.oval(x, 9.5, 1.4, 5.6, 8), CREAM)
    c.part(c.oval(17, 19, 8.4, 7.4), ["f9c4b4", "e79c8e", "c67672"], "6e3440")
    c.art(13, 17, ["ee   ee", "ee   ee"], {"e": EYE})
    c.dots([(13, 17), (18, 17)], WHITE)
    c.art(16, 20, ["nn"], {"n": "6e3440"})
    for x in (12, 23):
        c.part(c.oval(x, 28, 4, 2.4), ["f9c4b4", "e79c8e"], "6e3440")
    c.outline(INK)
    return c


def skill_word():
    c = Canvas(32, 32)
    for i in range(12):
        a = i / 12 * math.tau
        inner, outer = 10, 15 if i % 2 == 0 else 13
        c.line([(round(15.5 + math.cos(a) * inner), round(15.5 + math.sin(a) * inner)), (round(15.5 + math.cos(a) * outer), round(15.5 + math.sin(a) * outer))], "ffe27a")
    c.part(c.oval(16, 16, 9, 9), [WHITE, "fff6b0", "ffd84f"])
    heart = c.oval(13.5, 14.5, 3, 2.8) | c.oval(18.5, 14.5, 3, 2.8) | c.shape((10.6, 15.6), (21.4, 15.6), (16, 21.5))
    c.part(heart, ["ffa8c8", "f0648f"], "b03a68")
    c.outline("a8662a")
    return c


def star_points(cx, cy, radius):
    points = []
    for i in range(10):
        r = radius if i % 2 == 0 else radius * 0.48
        a = math.radians(i * 36 - 90)
        points.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
    return points


def skill_twins():
    c = Canvas(34, 32)
    for x, y, r in ((22, 11.5, 10.5), (11.5, 20.5, 10.8)):
        c.part(c.shape(*star_points(x, y, r)), ["fff6b0", "ffdc52", "f7b02f"], "7d4322")
        c.art(int(x) - 3, int(y) - 1, ["e   e", "e   e"], {"e": EYE})
        c.art(int(x) - 1, int(y) + 2, ["m"], {"m": "8c3f2b"})
    c.outline("7d4322")
    return c


def gregory():
    """Only his shape: he is a surprise for later."""
    c = Canvas(44, 44)
    shape = c.oval(22, 21, 14, 12.5) | c.oval(10, 10, 5.5, 5.5) | c.oval(34, 10, 5.5, 5.5) | c.oval(22, 44, 20, 14)
    c.fill(shape, "4c4870")
    c.fill(c.oval(22, 25, 6.5, 4.6), "5d5985")
    c.fill(c.oval(22, 23, 2.6, 1.8), "3a3658")
    c.dots([(16, 18), (16, 19), (27, 18), (27, 19)], "8fe8ff")
    c.outline("2e2a48")
    return c


def dizzy_star():
    c = Canvas(11, 11)
    c.part(c.shape(*star_points(5.5, 6, 5)), ["fffbd0", "ffe27a", "f7b53b"])
    c.outline("8c4f22")
    return c


def wishing_star():
    """White, so the shimmer shader can colour its edge. It twinkles by stretching its points."""
    frames = []
    for long, short in ((15.5, 7), (14, 8.5), (12.5, 10), (14, 8.5)):
        c = Canvas(34, 34)
        points = []
        for i in range(16):
            r = (long, 5.4, short, 5.4)[i % 4]
            a = math.radians(i * 22.5 - 90)
            points.append((17 + math.cos(a) * r, 17 + math.sin(a) * r))
        c.part(c.shape(*points), [WHITE, "fff9d6", "ffe9a8"], bias=0.3)
        c.outline("8c6a42")
        frames.append(c)
    return strip(frames)


def snowflake():
    c = Canvas(7, 7)
    c.art(0, 0, ["   w   ", " w w w ", "  www  ", "wwwwwww", "  www  ", " w w w ", "   w   "], {"w": WHITE})
    return c


def prism_drop():
    c = Canvas(3, 6)
    c.art(0, 0, [" w ", " w ", "www", "www", "www", " w "], {"w": WHITE})
    return c


def flame():
    """A puff of dimming fire: violet at the edge, never close to real fire."""
    frames = []
    for i in range(4):
        c = Canvas(22, 22)
        r = (5, 8, 9.4, 7)[i]
        c.part(c.oval(11, 11, r, r * 0.92), ["ffd0f0", "d07af0", "8a4ac0"] if i < 3 else ["b9a4d0", "8472a8"])
        if i < 3:
            c.part(c.oval(10, 10, r * 0.45, r * 0.4), ["ffffff", "ffe0a0"])
        frames.append(c)
    return strip(frames)


def dust():
    """Specks that a dinosaur crumbles into."""
    frames = []
    for rows in (["www", "www", "www"], [" w ", "www", " w "], [" w ", "ww "], [" w "]):
        c = Canvas(3, 3)
        c.art(0, 0, rows, {"w": WHITE})
        frames.append(c)
    return strip(frames)


def sheets():
    made = {
        "grove": ground(),
        "nest": nest(),
        "nest-front": nest_front(),
        "tower-stone": strip([tower_stone(True), tower_stone(False)]),
        "lantern": strip([lantern(2), lantern(1), lantern(0)]),
        "basket": basket(),
        "basket-front": basket_front(),
        "stardust": stardust(),
        "book": book(),
        "sydney": strip([sydney(), sydney(), sydney(breath=1), sydney(blink=True)]),
        "house": house(),
        "arrow": arrow(),
        "sleepy": sleepy(),
        "spot-open": spot(),
        "skill-hop": skill_hop(),
        "skill-word": skill_word(),
        "skill-twins": skill_twins(),
        "gregory": gregory(),
        "dizzy-star": dizzy_star(),
        "flame": flame(),
        "dust": dust(),
        "wishing-star": wishing_star(),
        "snowflake": snowflake(),
        "prism-drop": prism_drop(),
        "egg": strip([egg(EGG_TONES, i / 4) for i in range(4)]),
    }
    for rarity, tones in EGGS.items():
        made[f"egg-{rarity}"] = strip([egg(tones, i / 4) for i in range(4)])
    return made
