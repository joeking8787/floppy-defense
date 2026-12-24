"""The buildings of Garland Academy, each facing us, in three stages: cracked by the Dragon, scaffolding, built.

Every building is a function that draws it whole. `ruin` cracks a finished picture and `scaffold` builds around
that, so a new building needs one drawing, not three.
"""

import math
import random

import numpy as np

from canvas import Canvas, grow, rgb, strip

INK = "3a2438"
WHITE = "ffffff"
STONE = ["f0e6cf", "dccfb4", "c2b196", "9c8a78", "6f6062"]
GREY = ["d6d1cc", "b9b2b0", "958e93", "6f6877", "4f4859"]
PLASTER = ["fdf0d2", "f1dcb4", "d9bd92"]
WOOD = ["c08a56", "9a6640", "74492f", "50332c"]
SLATE = ["8f9cc8", "7180b2", "576597", "404a78", "2d3158"]
PURPLE = ["a08cc4", "806ba8", "64518a", "4a3b6c", "332a50"]
RED = ["e2886a", "c9654e", "a54a42", "7c3639", "56282f"]
THATCH = ["c99a5e", "a97a48", "875c3a", "65432f", "472f28"]
BRICK = ["d88a6c", "b8644f", "8f4a42", "643438"]
GOLD = ["ffe98a", "f7c545", "cf8a2c"]
GLASS = ["d8fff4", "9fe3d8", "6cc0bd", "489a9f", "2c6a72"]
FRAME = "2c5a62"
LEAF = ["9ad25f", "68ac4c", "438446", "2b6243"]
BLUE_PANE = ["bfe6ff", "6fa8dc", "3f6aa8"]
WARM_PANE = ["fff3b0", "ffd260", "e89a3c"]
STAINED = ["ff9ccf", "b79bff", "7fd0ff", "8cf0c0", "ffd98a"]
DARK = "2a2036"


class Site(Canvas):
    """A canvas with builders' tools. `y` is always where a thing ends at the bottom."""

    def __init__(self, width, height, seed=1):
        super().__init__(width, height)
        self.rng = random.Random(seed)
        self.roofs = np.zeros((height, width), bool)
        self.walls = np.zeros((height, width), bool)
        self.panes = []

    def box(self, x1, y1, x2, y2):
        mask = np.zeros((self.height, self.width), bool)
        mask[max(0, round(y1)) : max(0, round(y2)), max(0, round(x1)) : max(0, round(x2))] = True
        return mask

    def edge(self, mask, color=INK):
        """A dark line just inside the rim of a shape."""
        inner = ~grow(~mask)
        self.fill(mask & ~inner, color)

    # Walls

    def stone(self, mask, tones=STONE, row=6, long=11):
        """Blocks of pale stone, darker towards the right."""
        ys, xs = np.nonzero(mask)
        if not len(xs):
            return
        left, right = xs.min(), xs.max() + 1
        self.fill(mask, tones[1])
        self.fill(mask & self.box(left, 0, left + (right - left) * 0.14, self.height), tones[0])
        self.fill(mask & self.box(right - (right - left) * 0.2, 0, right, self.height), tones[2])
        for y in range(ys.min() - ys.min() % row, ys.max() + 1, row):
            seam = self.box(0, y, self.width, y + 1) & mask
            broken = np.array([self.rng.random() < 0.82 for _ in range(self.width)])
            self.fill(seam & broken, tones[2])
            for x in range(left - left % long + (y // row % 2) * (long // 2), right, long):
                x += self.rng.randint(-1, 1)
                self.fill(self.box(x, y, x + 1, y + row) & mask, tones[2])
                if self.rng.random() < 0.22:
                    self.fill(self.box(x + 1, y + 1, x + long - 1, y + row) & mask, self.rng.choice([tones[0], tones[2]]))
        self.walls |= mask
        self.edge(mask, tones[4])

    def timber(self, x1, y1, x2, y2, posts=(), braces=(), foot=9):
        """Cream plaster with dark beams, on a stone foot."""
        wall = self.box(x1, y1, x2, y2)
        self.fill(wall, PLASTER[1])
        self.fill(self.box(x1, y1, x1 + (x2 - x1) * 0.2, y2), PLASTER[0])
        self.fill(self.box(x1, y1, x2, y1 + 4), PLASTER[2])
        for _ in range((x2 - x1) * (y2 - y1) // 160):
            x, y = self.rng.randrange(x1 + 2, max(x1 + 3, x2 - 5)), self.rng.randrange(y1 + 4, max(y1 + 5, y2 - 2))
            self.line([(x, y), (x + 2, y)], PLASTER[2])
        for (bx1, by1), (bx2, by2) in braces:
            self.beam(bx1, by1, bx2, by2)
        for x in (x1, x2 - 4, *posts):
            self.beam(x, y1, x, y2, 4)
        self.beam(x1, y1, x2, y1, 3)
        self.beam(x1, y2 - foot - 3, x2, y2 - foot - 3, 3)
        self.walls |= wall
        self.edge(wall, WOOD[3])
        if foot:
            self.stone(self.box(x1 - 1, y2 - foot, x2 + 1, y2), GREY, 5, 9)

    def beam(self, x1, y1, x2, y2, thick=3):
        if x1 == x2:
            mask = self.box(x1, y1, x1 + thick, y2)
        elif y1 == y2:
            mask = self.box(x1, y1, x2, y1 + thick)
        else:
            mask = self.shape((x1, y1), (x1 + thick, y1), (x2 + thick, y2), (x2, y2))
        self.fill(mask, WOOD[1])
        self.fill(mask & np.roll(~mask, 1, 1), WOOD[0])
        self.fill(mask & np.roll(~mask, -1, 1), WOOD[2])
        self.fill(mask & np.roll(~mask, -1, 0), WOOD[2])

    # Roofs

    def tiles(self, mask, tones, row=5, wide=6, slope=0.0):
        """Overlapping roof tiles. `slope` leans the rows' joints, for a roof seen from the side."""
        ys, xs = np.nonzero(mask)
        if not len(xs):
            return
        top, bottom, left, right = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        self.fill(mask, tones[1])
        for i, y in enumerate(range(top, bottom, row)):
            for x in range(left - wide * 2, right + wide * 2, wide):
                at = x + (i % 2) * wide // 2
                roll = self.rng.random()
                tone = tones[0] if roll < 0.2 else tones[2] if roll > 0.74 else tones[1]
                tile = self.box(at, y, at + wide, y + row) & mask
                self.fill(tile, tone)
                self.fill(tile & self.box(at, y, at + 1, y + row), tones[2])
            self.fill(self.box(0, y + row - 1, self.width, y + row) & mask, tones[3])
        # Light on the ridge, shade under the eaves
        self.fill(mask & ~np.roll(mask, 2, 0) & self.box(left, 0, right, bottom), tones[0])
        self.roofs |= mask
        self.edge(mask, tones[4])

    def gable(self, cx, y, half, high, tones, face="timber", over=4):
        """A pointed front: the wall in the triangle, framed by the edges of the roof."""
        wall = self.shape((cx, y - high), (cx + half, y), (cx - half, y))
        if face == "stone":
            self.stone(wall)
        else:
            self.fill(wall, PLASTER[1])
            self.fill(wall & self.box(0, 0, cx - half * 0.3, self.height), PLASTER[0])
            self.beam(cx - 2, y - high, cx - 2, y, 4)
            for side in (-1, 1):
                self.beam(cx + side * half * 0.5 - 1, y - high * 0.42, cx + side * half * 0.22 - 1, y)
            if high > 26:
                self.beam(round(cx - half * 0.5), round(y - high * 0.45), round(cx + half * 0.5), round(y - high * 0.45))
            self.walls |= wall
        thick = 7 if high > 26 else 5
        for side in (-1, 1):
            edge = self.shape((cx, y - high - thick), (cx + side * (half + over), y + over * high / half), (cx + side * (half + over - 2), y + over * high / half + 3), (cx - side * 1, y - high + 2))
            self.tiles(edge, tones, 4, 5)

    def slope(self, x1, x2, top, bottom, tones, lean=8):
        """The side of a roof that faces us, a little narrower at the ridge."""
        mask = self.shape((x1 + lean, top), (x2 - lean, top), (x2, bottom), (x1, bottom))
        self.tiles(mask, tones)
        self.fill(self.box(x1 + lean, top - 2, x2 - lean, top + 2), tones[2])
        self.fill(self.box(x1 + lean, top - 2, x2 - lean, top - 1), tones[0])
        self.edge(self.box(x1 + lean - 1, top - 3, x2 - lean + 1, top + 2), tones[4])
        self.fill(self.box(x1, bottom, x2, bottom + 2), tones[4])

    def spire(self, cx, y, half, high, tones=SLATE, flag=None):
        """A cone, with shading that runs round it."""
        cone = self.shape((cx, y - high), (cx + half, y), (cx - half, y)) | self.oval(cx, y, half, max(2, half * 0.22))
        self.tiles(cone, tones, 5, 5)
        dark = cone & self.shape((cx, y - high), (cx + half + 1, y + 6), (cx + half * 0.35, y + 6))
        lit = cone & self.shape((cx, y - high), (cx - half * 0.35, y + 6), (cx - half * 0.75, y + 6))
        for mask, by in ((dark, -26), (lit, 20)):
            shade = self.pixels[mask][:, :3].astype(int) + by
            self.pixels[mask, :3] = np.clip(shade, 0, 255).astype(np.uint8)
        self.edge(cone, tones[4])
        top = round(y - high)
        self.line([(cx, top - 7), (cx, top)], GOLD[2])
        self.dots([(cx, top - 8), (cx - 1, top - 7), (cx + 1, top - 7), (cx, top - 6)], GOLD[0])
        if flag:
            self.line([(cx, top - 20), (cx, top - 8)], WOOD[2])
            cloth = self.shape((cx + 1, top - 20), (cx + 17, top - 17), (cx + 12, top - 14), (cx + 17, top - 10), (cx + 1, top - 12))
            self.part(cloth, [flag[0], flag[1]], INK)
            self.edge(cloth, flag[2])

    def tower(self, cx, y, half, high, roof, tones=SLATE, flag=None, walls=STONE, windows=(), pane=STAINED, band=True):
        body = self.box(cx - half, y - high, cx + half, y) | self.oval(cx, y, half, half * 0.24)
        self.stone(body, walls)
        if band:
            for up in (high - 3, high * 0.5):
                ring = self.box(cx - half - 1, y - up, cx + half + 1, y - up + 4)
                self.fill(ring, walls[1])
                self.fill(self.box(cx - half - 1, y - up, cx + half + 1, y - up + 1), walls[0])
                self.edge(ring, walls[4])
        for x, up, w, h in windows:
            self.window(cx + x, y - up, w, h, pane)
        self.spire(cx, y - high, half + 5, roof, tones, flag)

    def chimney(self, x, y, wide=11, high=22, tones=BRICK):
        stack = self.box(x, y - high, x + wide, y)
        self.stone(stack, [*tones, INK], 4, 6)
        self.stone(self.box(x - 2, y - high - 4, x + wide + 2, y - high + 1), [*GREY[:4], INK], 6, 20)
        self.fill(self.box(x + 2, y - high - 4, x + wide - 2, y - high - 2), DARK)

    def dormer(self, cx, y, tones, half=9, pane=WARM_PANE):
        self.timber(cx - half + 2, y - 13, cx + half - 2, y, foot=0)
        self.window(cx, y - 1, 9, 11, pane)
        self.gable(cx, y - 13, half - 2, 9, tones, over=3)

    # Openings

    def window(self, cx, y, w, h, pane=BLUE_PANE, arch=True, frame=None):
        """An arched window. A list of five panes makes it stained glass."""
        x1 = round(cx - w / 2)
        hole = self.box(x1, y - h + (w // 2 if arch else 0), x1 + w, y)
        if arch:
            hole |= self.oval(x1 + w / 2, y - h + w / 2, w / 2, w / 2)
        stained = len(pane) > 3
        self.fill(grow(grow(hole)), frame or (STONE[3] if stained else WOOD[2]))
        self.fill(grow(hole), STONE[4] if stained else WOOD[3])
        if stained:
            ys, xs = np.nonzero(hole)
            for px, py in zip(xs, ys):
                self.dot(px, py, pane[((px - x1) // 3 + (py // 4) * 2 + int(cx)) % len(pane)])
            self.fill(hole & self.box(0, y - h * 0.3, self.width, y), "6a5fb8")
        else:
            self.fill(hole, pane[1])
            self.fill(hole & self.shape((x1, y - h), (x1 + w, y - h), (x1, y)), pane[0])
            self.fill(hole & self.box(0, y - 3, self.width, y), pane[2])
        if w > 5:
            self.fill(hole & self.box(x1 + w // 2, 0, x1 + w // 2 + 1, y), STONE[4] if stained else WOOD[3])
            self.fill(hole & self.box(x1, y - h // 2, x1 + w, y - h // 2 + 1), STONE[4] if stained else WOOD[3])
        self.fill(self.box(x1 - 2, y, x1 + w + 2, y + 2), STONE[0] if stained else WOOD[0])
        self.panes.append((x1, y - h, w, h))

    def door(self, cx, y, w=16, h=24, tones=WOOD, frame=STONE):
        x1 = round(cx - w / 2)
        hole = self.box(x1, y - h + w // 2, x1 + w, y) | self.oval(cx, y - h + w / 2, w / 2, w / 2)
        around = grow(grow(grow(hole))) & self.box(0, 0, self.width, y)
        self.fill(around, frame[2])
        self.edge(around, frame[4])
        self.fill(hole, tones[1])
        for x in range(x1 + 3, x1 + w, 4):
            self.fill(hole & self.box(x, 0, x + 1, y), tones[2])
        self.fill(hole & self.box(x1, 0, x1 + 1, y), tones[0])
        for up in (h * 0.28, h * 0.62):
            self.fill(hole & self.box(x1, y - up, x1 + w, y - up + 2), INK)
        self.dots([(x1 + w - 4, y - h // 2 + 1), (x1 + w - 4, y - h // 2 + 2)], GOLD[0])
        self.panes.append((x1, y - h, w, h))

    def steps(self, cx, y, wide, count, tones=GREY):
        for i in range(count):
            half = wide / 2 + (i + 1) * 2
            step = self.box(cx - half, y + i * 4, cx + half, y + i * 4 + 4)
            self.fill(step, tones[1])
            self.fill(self.box(cx - half, y + i * 4, cx + half, y + i * 4 + 2), tones[0])
            self.edge(step, tones[3])

    def awning(self, x1, y, x2, colors, high=12):
        cloth = self.shape((x1 + 2, y - high), (x2 - 2, y - high), (x2 + 3, y), (x1 - 3, y))
        self.fill(cloth, colors[0])
        width = 7
        for i, x in enumerate(range(x1 - 3, x2 + 4, width)):
            scallop = self.oval(x + width / 2, y, width / 2, 3.4)
            if x + width > x2 + 5:
                break
            stripe = colors[0] if i % 2 else colors[1]
            self.fill(self.shape((x + 1.2, y - high), (x + width + 1.2, y - high), (x + width, y), (x, y)) & cloth, stripe)
            self.fill(grow(scallop) & self.box(0, y, self.width, y + 5), INK)
            self.fill(scallop, stripe)
        self.fill(self.box(x1 - 3, y - 2, x2 + 3, y - 1) & cloth, colors[2])
        self.edge(cloth & self.box(0, 0, self.width, y - 1), INK)

    def bush(self, x, y, r):
        mask = self.oval(x, y - r * 0.7, r, r * 0.8) | self.oval(x - r * 0.7, y - r * 0.45, r * 0.6, r * 0.55) | self.oval(x + r * 0.7, y - r * 0.45, r * 0.6, r * 0.55)
        self.fill(grow(mask) & ~mask, "1f4a3a")
        self.shade(mask, LEAF)
        for _ in range(int(r * 2)):
            ys, xs = np.nonzero(mask)
            i = self.rng.randrange(len(xs))
            self.dots([(xs[i], ys[i]), (xs[i] + 1, ys[i])], self.rng.choice([LEAF[0], LEAF[2]]))

    def ivy(self, x1, y1, x2, y2, amount):
        for _ in range(amount):
            x, y = self.rng.randint(x1, x2), self.rng.randint(y1, y2)
            if 0 <= x < self.width - 2 and 0 <= y < self.height - 2 and self.pixels[y, x, 3]:
                self.art(x, y, self.rng.choice([["ab", "bb"], ["aab", " bb"], [" a", "ab"]]), {"a": LEAF[0], "b": LEAF[2]})

    def flowers(self, x1, x2, y):
        self.fill(self.box(x1, y, x2, y + 4), WOOD[1])
        self.edge(self.box(x1, y, x2, y + 4), WOOD[3])
        for x in range(x1, x2 - 1, 3):
            self.dots([(x, y - 1), (x + 1, y - 2), (x + 2, y - 1)], LEAF[1])
            self.dots([(x + 1, y - 3), (x, y - 2)], self.rng.choice(["ff7fae", "ffd24a", "c39bff", WHITE]))


# The buildings, by their number on the owner's map


def lower(site, by):
    """Moves a drawing down, to leave room for a flag."""
    for part in (site.pixels, site.roofs, site.walls):
        part[by:] = part[:-by].copy()
        part[:by] = 0
    site.panes = [(x, y + by, w, h) for x, y, w, h in site.panes]
    return site


def hall():
    """1. Garland Academy Hall, with its clock tower."""
    c = Site(424, 424, 3)
    # Far wing and towers
    for x in (118, 306):
        c.tower(x, 250, 17, 96, 62, windows=((0, 62, 7, 15), (0, 30, 7, 15)))
    c.slope(96, 328, 196, 246, SLATE)
    # Clock tower
    c.stone(c.box(178, 118, 246, 262))
    c.window(196, 186, 9, 20, ["ff9ccf", "c94a6a", "ff9ccf", "c94a6a", "ffd98a"])
    c.window(228, 186, 9, 20, ["ff9ccf", "c94a6a", "ff9ccf", "c94a6a", "ffd98a"])
    c.stone(c.box(172, 96, 252, 156))
    for x in range(173, 250, 8):
        c.fill(c.box(x, 156, x + 4, 161), STONE[3])
    for x in (176, 248):
        c.spire(x, 100, 8, 34)
    c.spire(212, 98, 42, 82, flag=("8fc4f5", "5a8fd0", "35507f"))
    for x in (194, 230):
        c.spire(x, 101, 6, 22)
    c.part(c.oval(212, 127, 21, 21), [GOLD[0], GOLD[1], GOLD[2]], INK)
    c.part(c.oval(212, 127, 17, 17), [WHITE, "fff6e0", "efe0bf"], GOLD[2])
    for i in range(12):
        a = i / 12 * math.tau
        c.dot(212 + math.cos(a) * 14, 127 + math.sin(a) * 14, INK)
    c.line([(212, 127), (212, 116)], INK)
    c.line([(212, 127), (220, 131)], INK)
    c.dots([(211, 127), (213, 127), (212, 126), (212, 128)], GOLD[2])
    # Wings
    for x1, x2 in ((38, 172), (252, 386)):
        c.stone(c.box(x1, 292, x2, 392))
        c.slope(x1 - 8, x2 + 8, 238, 294, SLATE)
        for i in range(4):
            x = x1 + 21 + i * 31
            c.window(x, 336, 11, 26, STAINED)
            c.window(x, 380, 11, 26, STAINED)
        for x in (x1 + 36, x1 + 98):
            c.dormer(x, 278, SLATE, pane=BLUE_PANE)
        c.fill(c.box(x1, 344, x2, 347), STONE[0])
        c.fill(c.box(x1, 347, x2, 348), STONE[3])
    # Corner towers
    for x, flag in ((28, ("c9a4f5", "9a6fd8", "5a3f8a")), (396, ("ffb08a", "e0704f", "8a3c34"))):
        c.tower(x, 396, 24, 146, 92, flag=flag, windows=((0, 104, 9, 24), (0, 62, 9, 24), (0, 20, 9, 24)))
    # The porch
    c.stone(c.box(160, 270, 264, 396))
    c.gable(212, 272, 52, 66, SLATE, "stone")
    c.window(212, 326, 34, 62, ["ff9ccf", "b79bff", "7fd0ff", "ffd98a", "8cf0c0"])
    c.part(c.oval(212, 281, 9, 9), ["ffe27a", "ff9ccf", "b05aa0"], STONE[4])
    c.window(212, 250, 7, 14, STAINED)
    for x in (160, 264):
        c.tower(x, 396, 8, 126, 40, band=False)
    rail = c.box(172, 330, 252, 342)
    c.stone(rail, row=12, long=6)
    c.door(212, 394, 30, 46)
    c.steps(212, 394, 40, 4)
    for x in (56, 84, 112, 140, 284, 312, 340, 368):
        c.bush(x, 398, 11)
    return lower(c, 12)


def observatory():
    """2. Star Observatory: a dome with a great brass telescope."""
    c = Site(150, 336, 5)
    c.stone(c.shape((36, 120), (114, 120), (122, 326), (28, 326)))
    # Steps that wind round the outside
    for start, end in (((26, 300), (124, 262)), ((124, 236), (28, 196)), ((28, 178), (120, 146))):
        for i in range(14):
            x, y = start[0] + (end[0] - start[0]) * i / 13, start[1] + (end[1] - start[1]) * i / 13
            step = c.box(x - 5, y, x + 5, y + 7)
            c.fill(step, STONE[0])
            c.fill(c.box(x - 5, y + 3, x + 5, y + 7), STONE[3])
            c.edge(step, STONE[4])
    for x, y in ((58, 246), (92, 206), (62, 166), (96, 290)):
        c.window(x, y, 10, 20, BLUE_PANE)
    # Balcony
    deck = c.box(22, 112, 128, 124)
    c.stone(deck, row=6, long=8)
    for x in range(24, 128, 8):
        c.line([(x, 100), (x, 112)], GOLD[2])
    c.fill(c.box(22, 99, 128, 101), GOLD[1])
    c.stone(c.box(36, 84, 114, 112))
    for x in (54, 75, 96):
        c.window(x, 110, 11, 20, BLUE_PANE)
    ring = c.box(30, 78, 120, 86)
    c.part(ring, GOLD, INK)
    dome = c.oval(75, 78, 41, 40) & c.box(0, 0, 150, 79)
    c.part(dome, ["f4fbff", "d3e0ea", "a9bccd", "7d90a8"], INK)
    for x in (48, 62, 88, 102):
        c.line([(75 + (x - 75) * 0.35, 41), (x + (x - 75) * 0.3, 77)], "7d90a8")
    for y in (52, 65):
        c.fill(c.box(30, y, 120, y + 1) & dome, "7d90a8")
    c.fill(c.shape((69, 38), (81, 38), (84, 78), (66, 78)) & dome, "3a4a78")
    c.edge(c.shape((68, 37), (82, 37), (85, 79), (65, 79)) & grow(dome), GOLD[2])
    tube = c.shape((74, 56), (122, 22), (132, 34), (82, 68))
    c.part(tube, GOLD, INK)
    c.part(c.shape((116, 18), (124, 14), (140, 34), (132, 40)), GOLD, INK)
    c.part(c.oval(131, 26, 5, 9, 35), ["dff6ff", "8fd0ff", "4f86c8"], INK)
    # The brass rings on the left
    c.line([(34, 78), (30, 46)], GOLD[2])
    for rx, ry, turn in ((20, 20, 0), (20, 7, 30), (20, 7, -50)):
        hoop = c.oval(26, 28, rx, ry, turn) & ~c.oval(26, 28, rx - 2.4, max(3, ry - 2.4), turn)
        c.fill(grow(hoop) & (c.pixels[..., 3] == 0), GOLD[2])
        c.fill(hoop, GOLD[1])
    c.part(c.oval(26, 28, 4, 4), GOLD, INK)
    c.door(75, 326, 20, 32)
    c.steps(75, 326, 24, 2)
    c.ivy(28, 180, 60, 320, 90)
    c.ivy(96, 240, 122, 322, 50)
    c.bush(28, 330, 10)
    c.bush(124, 331, 9)
    return c


def greenhouse():
    """3. Bio-Arcana Greenhouse."""
    c = Site(216, 172, 7)

    def pane(mask, spacing):
        c.fill(mask, GLASS[2])
        c.fill(mask & np.roll(mask, 9, 0) & c.box(0, 0, 216, 172), GLASS[1])
        ys, xs = np.nonzero(mask)
        for _ in range(len(xs) // 26):
            i = c.rng.randrange(len(xs))
            c.art(int(xs[i]), int(ys[i]), c.rng.choice([["ab", "ba"], ["a", "b"], [" a", "ab"]]), {"a": c.rng.choice(LEAF[:3] + ["ff9cc4", "c39bff"]), "b": LEAF[2]})
        for x in range(int(xs.min()) + spacing, int(xs.max()), spacing):
            c.fill(mask & c.box(x, 0, x + 1, 172), FRAME)
            c.fill(mask & c.box(x + 1, 0, x + 2, 172), GLASS[0])
        for y in range(int(ys.min()) + spacing, int(ys.max()), spacing):
            c.fill(mask & c.box(0, y, 216, y + 1), FRAME)
        c.walls[mask] = True
        c.edge(mask, FRAME)

    pane(c.shape((26, 38), (190, 38), (200, 52), (206, 92), (10, 92), (16, 52)), 13)
    pane(c.box(10, 92, 206, 158), 13)
    for x in (48, 108, 168):
        c.part(c.box(x - 8, 22, x + 8, 42), GLASS[1:4], FRAME)
        c.part(c.shape((x - 11, 23), (x, 13), (x + 11, 23)), ["6fb0b0", "3f7f86"], FRAME)
        c.edge(c.box(x - 8, 22, x + 8, 42), FRAME)
    for x in range(10, 206, 28):
        rib = c.box(x, 92, x + 3, 158)
        c.part(rib, ["8fd0cc", "4f959a"], FRAME)
    for x in range(12, 204, 28):
        arch = c.oval(x + 13, 106, 13, 9) & ~c.oval(x + 13, 107, 11, 7.5) & c.box(0, 95, 216, 106)
        c.fill(arch, FRAME)
    beam = c.box(8, 89, 208, 95)
    c.part(beam, ["8fd0cc", "4f959a"], FRAME)
    c.edge(beam, FRAME)
    c.stone(c.box(8, 150, 208, 162), GREY, 6, 10)
    # The glass porch
    pane(c.box(84, 82, 132, 160) | c.oval(108, 82, 24, 20), 12)
    c.edge(c.box(84, 82, 132, 160) | c.oval(108, 82, 24, 20), FRAME)
    for x in (82, 131):
        c.part(c.box(x, 82, x + 4, 160), ["8fd0cc", "4f959a"], FRAME)
    hood = c.oval(108, 82, 28, 24) & ~c.oval(108, 83, 23, 19) & c.box(0, 0, 216, 84)
    c.part(hood, ["b8ece2", "6cc0bd", "489a9f"], FRAME)
    c.edge(hood, FRAME)
    c.door(108, 162, 20, 34, ["8fd0cc", "4f959a", "35747c", FRAME], [GLASS[0], GLASS[1], "8fd0cc", "4f959a", FRAME])
    for x, flower in ((20, "ff9cc4"), (40, "c39bff"), (60, "ffd24a"), (156, "8cf0ff"), (178, "ff9cc4"), (198, "c39bff")):
        c.part(c.shape((x - 6, 156), (x + 6, 156), (x + 4, 167), (x - 4, 167)), BRICK[:3], INK)
        c.bush(x, 157, 7)
        c.dots([(x - 3, 150), (x + 2, 148), (x + 4, 152)], flower)
    return c


def mill():
    """7. Moonwheat Mill."""
    c = Site(164, 152, 9)
    c.stone(c.box(14, 84, 92, 146), GREY)
    c.timber(12, 54, 94, 92, posts=(38, 64), braces=(((14, 88), (36, 58)), ((90, 88), (68, 58))), foot=0)
    c.gable(53, 56, 44, 40, THATCH)
    c.window(30, 82, 12, 16)
    c.window(76, 82, 12, 16)
    c.door(40, 146, 18, 28)
    wheel = (118, 102)
    rim = c.oval(*wheel, 40, 40) & ~c.oval(*wheel, 33, 33)
    for i in range(8):
        a = i / 8 * math.pi
        x, y = math.cos(a) * 36, math.sin(a) * 36
        for d in (0, 1, 2):
            c.line([(wheel[0] - x + d, wheel[1] - y), (wheel[0] + x + d, wheel[1] + y)], WOOD[1 + (d == 2)])
    c.part(rim, WOOD[:3], INK)
    c.edge(rim, WOOD[3])
    for i in range(16):
        a = i / 16 * math.tau
        c.part(c.oval(wheel[0] + math.cos(a) * 39, wheel[1] + math.sin(a) * 39, 4.4, 3), WOOD[:3], INK)
    c.part(c.oval(*wheel, 6, 6), GREY[:3], INK)
    return c


def barn():
    """8. The barn of Lumari Meadow."""
    c = Site(150, 118, 11)
    c.fill(c.box(14, 58, 136, 112), WOOD[1])
    c.walls |= c.box(14, 58, 136, 112)
    for x in range(14, 136, 6):
        c.fill(c.box(x, 58, x + 1, 112), WOOD[2])
        c.fill(c.box(x + 1, 58, x + 2, 112), WOOD[0])
    c.edge(c.box(14, 58, 136, 112), WOOD[3])
    roof = c.shape((30, 14), (120, 14), (138, 34), (146, 64), (4, 64), (12, 34))
    c.tiles(roof, THATCH, 6, 9)
    c.fill(c.box(12, 34, 138, 36) & roof, THATCH[4])
    doorway = c.box(52, 74, 98, 112)
    c.fill(doorway, "4a332c")
    c.fill(c.box(56, 98, 94, 112), "e8c060")
    for _ in range(36):
        x, y = c.rng.randrange(56, 91), c.rng.randrange(97, 111)
        c.line([(x, y), (x + 3, y + c.rng.choice([-1, 0, 1]))], c.rng.choice(["fbe08a", "b98a3c"]))
    c.beam(48, 72, 48, 112, 5)
    c.beam(98, 72, 98, 112, 5)
    c.beam(46, 70, 105, 70, 5)
    c.edge(c.box(46, 70, 105, 75), WOOD[3])
    c.window(30, 92, 12, 14, WARM_PANE, False)
    c.window(120, 92, 12, 14, WARM_PANE, False)
    c.part(c.oval(75, 40, 8, 8), [PLASTER[0], PLASTER[1]], THATCH[4])
    c.art(72, 37, ["  y  ", " yyy ", "yyyyy", " yyy ", "y   y"], {"y": GOLD[1]})
    return c


def owl_post():
    """9. Owl Post."""
    c = Site(84, 162, 13)
    c.tower(42, 150, 23, 78, 62, PURPLE, windows=((0, 46, 12, 18),), pane=BLUE_PANE)
    c.fill(c.box(12, 76, 72, 80), WOOD[1])
    c.edge(c.box(12, 76, 72, 81), WOOD[3])
    for x in (18, 66):
        c.part(c.oval(x, 69, 5.4, 7), [WHITE, "efe3d0", "c9b59a"], INK)
        c.art(x - 3, 65, ["ee ee", "ee ee", "  y  "], {"e": INK, "y": GOLD[1]})
    c.door(42, 152, 18, 28)
    c.steps(42, 152, 20, 2)
    c.ivy(20, 100, 40, 148, 30)
    return c


def manor():
    """10. Senior Dorm."""
    c = Site(212, 176, 15)
    c.chimney(34, 66, 13, 38)
    c.chimney(164, 62, 13, 34)
    c.timber(14, 80, 198, 168, posts=(58, 104, 150), braces=(((16, 118), (34, 84)), ((194, 118), (176, 84))), foot=14)
    c.beam(14, 120, 198, 120, 4)
    c.slope(4, 208, 34, 86, PURPLE)
    c.gable(60, 88, 44, 52, PURPLE)
    for x in (134, 172):
        c.dormer(x, 74, PURPLE, 10, BLUE_PANE)
    for x in (36, 82, 128, 174):
        c.window(x, 112, 13, 19)
    for x in (36, 82, 174):
        c.window(x, 150, 13, 19)
    c.window(60, 66, 10, 14)
    c.door(128, 168, 20, 32)
    c.steps(128, 168, 24, 2)
    for x in (24, 60, 190):
        c.bush(x, 172, 9)
    return c


def library():
    """11. Sydney's Workshop and Library: a big timber hall."""
    c = Site(328, 262, 17)
    c.chimney(98, 62, 18, 44)
    c.chimney(266, 58, 14, 34)
    # Side wing
    c.timber(10, 152, 96, 246, posts=(50,), foot=14)
    c.slope(2, 104, 108, 156, SLATE)
    c.dormer(34, 146, SLATE, 10)
    c.awning(16, 196, 88, ("b85a4a", "a04a40", "7c3639"), 12)
    for x in (30, 72):
        c.window(x, 230, 16, 26, WARM_PANE)
    # The hall
    c.timber(88, 128, 312, 248, posts=(136, 180, 226, 268), braces=(((90, 170), (112, 132)), ((306, 170), (284, 132))), foot=16)
    c.beam(88, 182, 312, 182, 5)
    c.slope(74, 326, 52, 134, SLATE, 12)
    c.gable(134, 136, 56, 74, SLATE)
    c.window(134, 118, 22, 34, WARM_PANE)
    for x in (212, 262):
        c.dormer(x, 112, SLATE, 14)
    for x in (114, 156, 204, 248, 290):
        c.window(x, 176, 18, 28, WARM_PANE)
    for x in (114, 156, 290):
        c.window(x, 226, 20, 30, WARM_PANE)
    c.door(226, 248, 26, 42)
    # The wooden porch
    porch = c.box(180, 236, 312, 252)
    c.fill(porch, WOOD[1])
    for x in range(184, 312, 8):
        c.fill(c.box(x, 236, x + 1, 252), WOOD[2])
    c.fill(c.box(180, 236, 312, 238), WOOD[0])
    c.edge(porch, WOOD[3])
    for x in (*range(182, 208, 8), *range(246, 312, 8)):
        c.beam(x, 220, x, 238, 3)
    c.beam(180, 218, 208, 218)
    c.beam(244, 218, 312, 218)
    c.steps(226, 250, 28, 3, WOOD)
    # Stacks of books
    for x, y, count in ((92, 256, 5), (118, 258, 3), (66, 254, 3)):
        for i in range(count):
            book = c.box(x + (i % 2) * 2, y - i * 5 - 5, x + 17 + (i % 2) * 2, y - i * 5)
            cover = [["7aa8e0", "4a70b0"], ["e08a70", "a84a48"], ["f0d080", "b08a3c"], ["90c890", "4a8a5a"], ["b89ae0", "7a58a8"]][(i + x) % 5]
            c.fill(book, cover[0])
            c.fill(book & c.box(0, y - i * 5 - 2, 328, y - i * 5), cover[1])
            c.fill(c.box(x + 14 + (i % 2) * 2, y - i * 5 - 4, x + 16 + (i % 2) * 2, y - i * 5 - 1), WHITE)
            c.edge(book, INK)
    return c


def cottage(roof, seed, pane=WARM_PANE, awning=None, flower=True):
    c = Site(152, 150, seed)
    c.chimney(112, 46, 12, 32)
    c.timber(14, 74, 138, 142, posts=(76,), braces=(((134, 108), (118, 78)),), foot=11)
    c.slope(6, 146, 30, 80, roof)
    c.gable(46, 82, 34, 46, roof)
    c.dormer(106, 70, roof, 10, pane)
    c.window(46, 74, 12, 18, pane)
    c.window(32, 122, 14, 22, pane)
    c.window(60, 122, 14, 22, pane)
    c.door(94, 142, 18, 30)
    c.window(121, 120, 13, 20, pane)
    if awning:
        c.awning(82, 108, 134, awning)
    if flower:
        for x in (23, 51, 113):
            c.flowers(x, x + 18, 126)
    c.steps(94, 142, 20, 1)
    c.bush(20, 146, 8)
    return c


def dorm_red():
    """15. Student Dorm 1."""
    return cottage(RED, 19)


def dorm_blue():
    """16. Student Dorm 2."""
    return cottage(PURPLE, 21, BLUE_PANE)


def row_cottage():
    """12. A student cottage in the market street."""
    c = cottage(RED, 23, BLUE_PANE, ("c39be8", "fff0f8", "7a58a8"), False)
    return c


def alchemy():
    """13. Alchemy Shop, with its cauldrons."""
    c = Site(156, 156, 25)
    c.chimney(20, 48, 13, 34, GREY)
    c.timber(12, 78, 140, 144, posts=(56, 98), foot=11)
    c.slope(4, 148, 32, 84, SLATE)
    c.dormer(46, 72, SLATE, 11, BLUE_PANE)
    c.dormer(106, 72, SLATE, 11, BLUE_PANE)
    c.window(33, 124, 22, 26, ["8cf0c0", "b79bff", "8cf0c0", "7fd0ff", "ff9ccf"])
    c.window(120, 124, 20, 26, BLUE_PANE)
    c.awning(108, 104, 134, ("6fc09a", "eafff0", "3f7f62"), 9)
    c.door(77, 144, 18, 30, ["9a90c8", "6f66a0", "4f4878", INK])
    for x, liquid in ((18, "ff9ccf"), (48, "8cf0c0"), (118, "b79bff")):
        c.part(c.oval(x, 145, 10, 8), ["7a7a94", "55556e", "3a3a50"], INK)
        c.part(c.oval(x, 138, 9, 3), ["9a9ab4", "6a6a84"], INK)
        c.fill(c.oval(x, 138, 7, 1.8), liquid)
        c.dots([(x - 2, 134), (x + 2, 131), (x, 128)], liquid)
    return c


def cafe():
    """19. Mushy's Café."""
    c = Site(164, 158, 27)
    c.chimney(24, 50, 14, 36)
    c.timber(12, 80, 152, 148, posts=(), foot=11)
    c.slope(4, 160, 32, 86, RED)
    c.dormer(52, 74, RED, 12, WARM_PANE)
    c.dormer(116, 74, RED, 12, WARM_PANE)
    c.window(42, 130, 34, 24, WARM_PANE, False)
    c.window(126, 130, 28, 24, WARM_PANE, False)
    for x, cake in ((32, "ff9ccf"), (42, "fff0d0"), (52, "c98a5a")):
        c.part(c.oval(x, 126, 4, 3), [WHITE, cake], INK)
    c.door(85, 148, 20, 32, ["e88a6a", "c0584a", "8f3f40", INK])
    c.awning(16, 104, 148, ("e8604f", "fff4e4", "a83c3a"), 14)
    # A muffin on the sign
    c.part(c.oval(85, 84, 13, 10), [PLASTER[0], PLASTER[1]], WOOD[3])
    c.part(c.shape((79, 84), (91, 84), (89, 91), (81, 91)), ["f7c545", "cf8a2c"], INK)
    c.part(c.oval(85, 81, 8, 4.4), ["c3e86f", "7bbd4b"], INK)
    c.flowers(24, 60, 134)
    return c


def stall(colors, goods, seed):
    c = Site(76, 74, seed)
    for x in (8, 65):
        c.beam(x, 22, x, 66, 4)
    counter = c.box(6, 46, 70, 70)
    c.fill(counter, WOOD[1])
    for y in (52, 58, 64):
        c.fill(c.box(6, y, 70, y + 1), WOOD[2])
    c.edge(counter, WOOD[3])
    c.walls |= counter
    for i, x in enumerate(range(12, 66, 11)):
        c.part(c.box(x - 4, 42, x + 6, 48), WOOD[:2], WOOD[3])
        for dx, dy in ((-2, 41), (2, 41), (0, 39), (4, 40)):
            c.part(c.oval(x + dx + 0.5, dy + 0.5, 2.4, 2.2), goods[i % len(goods)], INK)
    c.awning(5, 28, 71, colors, 20)
    c.roofs |= c.box(0, 4, 76, 30)
    return c


def market():
    """14. The market: four stalls, like the owner's map."""
    fruit = [["ffb060", "e07030"], ["f07a70", "b83c48"], ["b8e070", "6a9a3c"]]
    cloth = [["c39be8", "7a58a8"], ["8fd0f0", "4a80b8"], ["ffe07a", "d09a3c"]]
    return {
        "stall-gold": stall(("f5b63a", "fff6d8", "b9782a"), fruit, 31),
        "stall-red": stall(("ee7a55", "fff0dc", "a8443a"), cloth, 32),
        "stall-purple": stall(("b98ae0", "fbf0ff", "7a58a8"), fruit, 33),
        "stall-teal": stall(("5ab0b8", "eefcff", "35747c"), cloth, 34),
    }


# Stages


def ruin(whole, seed=4, blows=3):
    """What the Dragon left: holes in the roof, cracks, boards on the windows, and a little Blight still glowing."""
    c = Site(whole.width, whole.height, seed)
    c.pixels = whole.pixels.copy()
    solid = c.pixels[..., 3] > 0
    tint = c.pixels[solid][:, :3].astype(float)
    grey = tint.mean(1, keepdims=True)
    c.pixels[solid, :3] = np.clip((tint * 0.52 + grey * 0.48) * 0.86 + np.array([4, 2, 12]), 0, 255).astype(np.uint8)
    size = min(whole.width, whole.height)
    ys, xs = np.nonzero(whole.roofs)
    for _ in range(blows if len(xs) else 0):
        i = c.rng.randrange(len(xs))
        r = size * c.rng.uniform(0.05, 0.085)
        points = []
        for k in range(11):
            a = k / 11 * math.tau
            far = r * c.rng.uniform(0.65, 1.3)
            points.append((xs[i] + math.cos(a) * far * 1.3, ys[i] + math.sin(a) * far))
        hole = c.shape(*points) & whole.roofs
        c.fill(grow(hole) & solid, INK)
        c.fill(hole, DARK)
        for k in range(-3, 4):
            x = int(xs[i] + k * 9)
            c.fill(c.box(x, 0, x + 2, c.height) & hole, WOOD[2])
    for x, y, w, h in whole.panes[:: 2]:
        c.fill(c.box(x, y, x + w, y + h) & solid, DARK)
        for k, up in enumerate((0.3, 0.72)):
            plank = c.shape((x - 3, y + h * up - 2 + k * 2), (x + w + 3, y + h * up - k * 2), (x + w + 3, y + h * up + 3 - k * 2), (x - 3, y + h * up + 1 + k * 2))
            c.fill(plank, WOOD[k])
            c.edge(plank, WOOD[3])
    ys, xs = np.nonzero(whole.walls)
    for n in range(4 + size // 40 if len(xs) else 0):
        i = c.rng.randrange(len(xs))
        x, y = int(xs[i]), int(ys[i])
        points = [(x, y)]
        for _ in range(4 + size // 60):
            x += c.rng.randint(-5, 5)
            y += c.rng.randint(3, 7)
            points.append((x, y))
        vein = Canvas(c.width, c.height)
        vein.line(points, "b266ff" if n % 3 == 0 else INK)
        if n % 3 == 0:
            vein.dot(*points[0], "dcb0ff")
        shown = (vein.pixels[..., 3] > 0) & solid
        c.pixels[shown] = vein.pixels[shown]
    for _ in range(2 + c.width // 60):
        x = c.rng.randrange(8, c.width - 8)
        for up in range(0, c.height // 3, 5):
            spread = max(2, 9 - up // 9)
            c.ivy(x - spread, max(0, c.height - 14 - up), x + spread, c.height - 8 - up, 3)
    base = np.nonzero(solid.any(1))[0].max()
    for _ in range(c.width // 14):
        x, r = c.rng.randrange(6, c.width - 6), c.rng.uniform(2, 5)
        lump = c.oval(x, min(base, c.height - 3) - r * 0.4, r * 1.3, r)
        c.fill(grow(lump) & ~lump, INK)
        c.shade(lump, c.rng.choice([GREY[1:4], STONE[1:4]]))
    return c


def scaffold(whole, broken):
    """Poles, planks and a striped sheet around it while Cakey and Cakey work."""
    c = Site(whole.width, whole.height, 8)
    c.pixels = broken.pixels.copy()
    # The lower half is mended already
    mended = c.box(0, c.height * 0.55, c.width, c.height)
    c.pixels[mended] = whole.pixels[mended]
    columns = np.nonzero((whole.pixels[..., 3] > 0).any(0))[0]
    left, right = max(3, columns.min() + 2), min(c.width - 6, columns.max() - 4)
    tops = [np.nonzero(whole.pixels[:, x, 3])[0] for x in range(c.width)]
    count = max(2, round((right - left) / 30))
    poles = [round(left + (right - left) * i / count) for i in range(count + 1)]
    heights = [max(3, int(min((tops[x].min() for x in range(max(0, p - 9), min(c.width, p + 9)) if len(tops[x])), default=c.height // 2)) + 5) for p in poles]
    for (x1, y1), (x2, y2) in zip(zip(poles, heights), zip(poles[1:], heights[1:])):
        for i, y in enumerate(range(c.height - 34, max(y1, y2), -30)):
            plank = c.box(x1, y, x2 + 4, y + 5)
            c.fill(plank, WOOD[0])
            c.fill(c.box(x1, y + 3, x2 + 4, y + 5), WOOD[2])
            c.edge(plank, WOOD[3])
            if (i + x1) % 3 == 0 and y - 30 > max(y1, y2):
                c.line([(x1 + 2, y), (x2 + 1, y - 26)], WOOD[1])
                c.line([(x1 + 3, y), (x2 + 2, y - 26)], WOOD[3])
    for x, y in zip(poles, heights):
        pole = c.box(x, y, x + 4, c.height - 2)
        c.fill(pole, WOOD[1])
        c.fill(c.box(x, y, x + 1, c.height - 2), WOOD[0])
        c.edge(pole, WOOD[3])
        c.fill(c.box(x + 1, y + 1, x + 2, c.height - 3), WOOD[0])
    sheet = c.box(poles[0] + 4, c.height - 92, poles[1], c.height - 65) if c.height > 100 else None
    if sheet is not None:
        for i, x in enumerate(range(poles[0] + 4, poles[1], 5)):
            c.fill(c.box(x, 0, x + 5, c.height) & sheet, ["ffd95e", "fff6dc"][i % 2])
        c.edge(sheet, INK)
    return c


def stages(whole, seed=4, blows=3):
    broken = ruin(whole, seed, blows)
    return strip([broken, scaffold(whole, broken), whole])


def sheets():
    made = {
        "hall": stages(hall(), 41, 5),
        "observatory": stages(observatory(), 42),
        "greenhouse": stages(greenhouse(), 43),
        "mill": stages(mill(), 47),
        "barn": stages(barn(), 48),
        "owl-post": stages(owl_post(), 49, 2),
        "manor": stages(manor(), 50, 4),
        "library": stages(library(), 51, 5),
        "cottage": stages(row_cottage(), 52),
        "alchemy": stages(alchemy(), 53),
        "dorm-red": stages(dorm_red(), 55),
        "dorm-blue": stages(dorm_blue(), 56),
        "cafe": stages(cafe(), 59),
    }
    for name, whole in market().items():
        made[name] = stages(whole, 60, 1)
    return {f"academy/{name}": picture for name, picture in made.items()}
