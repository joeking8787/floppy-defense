"""The forest, the paths, the portal, effects and panels."""

import math
import random

import numpy as np

from canvas import Canvas, grow, rgb, strip

GRASS = ["7fb85a", "6aa64f", "578f49", "467a44"]
MOSS = ["c3e86f", "9ed457", "7bbd4b", "5b9c46"]
SOIL = ["a9764a", "85573d", "633f35"]
STONE = ["e4dfe6", "bdb6c6", "938ba4", "6b6382"]
BARK = ["b07a50", "8a5a42", "66403a", "482d33"]
LEAVES = ["8fce5c", "5fa84c", "3d8248", "295f45", "1d4640"]
WALL = ["f0dcc0", "d5b99d", "ac8d85", "7f6772"]
ROOF = ["8fb0dc", "6a86c0", "4f629d", "3b4778"]
GLOWCAP = ["c8fff2", "7de8df", "44b8c4", "2f8299"]
PORTAL = ["fbf6ff", "d9b8ff", "a673ea", "7446c0", "4f2d93", "351d6b"]
INK = "3a2438"
WHITE = "ffffff"
FOREST_INK = "1b3436"


def moss(kind="plain"):
    """One space on a path: a mossy slab 32 pixels wide, two farm tiles across."""
    c = Canvas(34, 36)
    tones = ["f2ffa0", "d6f77a", "b4e65c", "7fbf4c"] if kind == "glow" else MOSS
    corner = lambda y0, y1: c.shape((4, y0), (30, y0), (32, y0 + 2), (33, y0 + 4), (33, y1 - 4), (32, y1 - 2), (30, y1), (4, y1), (2, y1 - 2), (1, y1 - 4), (1, y0 + 4), (2, y0 + 2))
    c.fill(corner(3, 35), SOIL[1])
    c.fill(corner(3, 35) & ~corner(3, 34), SOIL[2])
    for x in (5, 11, 19, 26):
        c.line([(x, 32), (x + 2, 32)], SOIL[0])
    top = corner(1, 31)
    c.fill(top, tones[1])
    # Light catches the top edge, and grass hangs over the front
    c.fill(top & ~np.roll(top, 1, 0), tones[0])
    c.fill(top & ~np.roll(top, -1, 0), tones[2])
    rng = random.Random(5)
    for x in range(3, 31):
        drop = rng.choice([0, 0, 1, 2])
        c.line([(x, 30), (x, 30 + drop)], tones[2] if drop < 2 else tones[3])
    for _ in range(13):
        x, y = rng.randint(4, 27), rng.randint(4, 26)
        c.art(x, y, rng.choice([["a a", " a "], [" a", "a "], ["aa"]]), {"a": tones[2]})
    for _ in range(7):
        c.dot(rng.randint(4, 29), rng.randint(4, 27), tones[0])
    if kind == "flowers":
        for x, y, petal in ((6, 6, "ff9cc4"), (24, 23, WHITE), (26, 7, "ffe27a")):
            c.art(x, y, [" p ", "pyp", " p "], {"p": petal, "y": "f7b02f" if petal != "ffe27a" else "ffffff"})
    c.outline("3f6b3c" if kind != "glow" else "fff7b0")
    return c


def portal_frame(turn):
    c = Canvas(66, 86)
    cx, cy, rx, ry = 33, 42, 21, 31
    hole = c.oval(cx, cy, rx + 2, ry + 2)
    ys, xs = np.nonzero(hole)
    for x, y in zip(xs, ys):
        u, v = (x + 0.5 - cx) / (rx + 2), (y + 0.5 - cy) / (ry + 2)
        r = math.hypot(u, v)
        arm = math.sin(2 * (math.atan2(v, u) + r * 4.2) + turn * math.tau)
        level = r * 4.6 + 0.4 - (0.95 if arm > 0.45 else 0) + (0.6 if arm < -0.6 else 0)
        if arm > 0.86 and 0.25 < r < 0.94:
            c.dot(x, y, "a5ecff")
        else:
            c.dot(x, y, PORTAL[min(5, max(0, int(level)))])
    stones = 16
    for i in range(stones):
        a = i / stones * math.tau + 0.2
        x, y = cx + math.cos(a) * (rx + 5), cy + math.sin(a) * (ry + 5.5)
        size = [5.2, 4.6, 5.5, 4.8][i % 4]
        stone = c.oval(x, y, size, size * 0.92)
        c.fill(grow(stone) & ~stone, INK)
        c.shade(stone, STONE)
        if i % 3 != 1:
            c.shade(stone & c.oval(x - 0.6, y - size * 0.62, size * 0.9, size * 0.55), ["b6e36a", "7dbb4c"])
    for x, y, s in ((8, 77, 1), (15, 81, 0.7), (57, 78, 0.9)):
        cap(c, x, y, s * 6, INK)
    c.outline(INK)
    return c


def portal():
    return strip([portal_frame(i / 6) for i in range(6)])


def cap(c, x, y, size, ink=FOREST_INK, tones=GLOWCAP):
    """A glowing mushroom standing at x, y."""
    stem = c.shape((x - size * 0.22, y - size), (x + size * 0.22, y - size), (x + size * 0.32, y), (x - size * 0.32, y))
    c.fill(grow(stem) & ~stem, ink)
    c.shade(stem, ["f6fff4", "cfeee2", "8fc2c0"])
    top = c.oval(x, y - size, size, size * 0.72) & c.shape((x - 40, 0), (x + 40, 0), (x + 40, y - size * 0.72), (x - 40, y - size * 0.72))
    c.fill(grow(top) & ~top, ink)
    c.shade(top, tones)
    if size > 8:
        for dx, dy, r in ((-0.45, -1.2, 0.13), (0.1, -1.42, 0.16), (0.5, -1.12, 0.12)):
            c.fill(c.oval(x + dx * size, y + dy * size, r * size, r * size * 0.8), "f2fffb")


def leaf_clump(c, x, y, r, rng, tones):
    mask = c.oval(x, y, r, r * 0.86)
    for i in range(9):
        a = i / 9 * math.tau + rng.random()
        mask |= c.oval(x + math.cos(a) * r * 0.86, y + math.sin(a) * r * 0.74, r * 0.32, r * 0.3)
    c.fill(grow(mask) & ~mask, tones[-1])
    c.shade(mask, tones[:-1], 0.05)
    ys, xs = np.nonzero(mask)
    for _ in range(int(len(xs) / 16)):
        i = rng.randrange(len(xs))
        px, py = int(xs[i]), int(ys[i])
        lit = (px - x) + 1.3 * (py - y) < 0
        c.art(px, py, rng.choice([["a ", " a"], ["aa"], [" a", "a "]]), {"a": tones[0] if lit else tones[2]})


def tree(c, x, base, size, rng, tones=LEAVES):
    w = size * 0.2
    trunk = c.shape((x - w, base - size), (x + w, base - size), (x + w * 1.1, base - 4), (x + w * 1.9, base), (x - w * 1.9, base), (x - w * 1.1, base - 4))
    c.fill(grow(trunk) & ~trunk, BARK[3])
    c.shade(trunk, BARK[:3])
    for i in range(3):
        c.line([(x - w * 0.5 + i * w * 0.5, base - size * 0.6), (x - w * 0.5 + i * w * 0.5, base - 5 - i * 3)], BARK[2])
    for dx, dy, r in ((-0.45, -1.0, 0.45), (0.45, -1.0, 0.45), (0, -1.38, 0.52), (0, -0.95, 0.42)):
        leaf_clump(c, x + dx * size, base + dy * size, r * size, rng, tones)


def tower(c, x, base, width, height, rng):
    body = c.shape((x, base - height), (x + width, base - height), (x + width, base), (x, base))
    c.fill(grow(body) & ~body, "4b3b55")
    c.fill(body, WALL[1])
    c.fill(c.shape((x, base - height), (x + width * 0.3, base - height), (x + width * 0.3, base), (x, base)), WALL[0])
    c.fill(c.shape((x + width * 0.72, base - height), (x + width, base - height), (x + width, base), (x + width * 0.72, base)), WALL[2])
    for row in range(int(height // 4)):
        for bx in range(int(width // 6) + 1):
            if rng.random() < 0.6:
                c.line([(x + bx * 6 + row % 2 * 3, base - row * 4 - 2), (min(x + width - 1, x + bx * 6 + row % 2 * 3 + 2), base - row * 4 - 2)], WALL[2])
    roof = c.shape((x - 2, base - height), (x + width / 2, base - height - width * 1.25), (x + width + 2, base - height))
    c.fill(grow(roof) & ~roof, "2f2f55")
    c.shade(roof, ROOF)
    middle = int(x + width / 2)
    c.art(middle - 1, int(base - height + 5), [" kk ", "kyyk", "kyyk", "kyyk", "kkkk"], {"k": "4b3b55", "y": "ffe27a"})
    c.line([(middle, base - height - width * 1.25 - 6), (middle, base - height - width * 1.25)], "4b3b55")
    c.art(middle + 1, int(base - height - width * 1.25 - 6), ["ppp", "pp ", "p  "], {"p": "f58fb8"})


def forest():
    """The clearing. The screen shows the middle 295 x 205 pixels; wider screens see more of the edges."""
    width, height, left, top = 375, 241, 40, 18
    c = Canvas(width, height)
    rng = random.Random(11)
    # Soft patches of lighter and darker grass, from a few overlapping waves
    ys, xs = np.mgrid[0:height, 0:width]
    waves = sum(np.sin(xs * math.cos(a) * f + ys * math.sin(a) * f * 1.6 + p) for a, f, p in ((0.4, 0.05, 1), (1.9, 0.07, 4), (2.8, 0.045, 2), (1.2, 0.11, 0.5)))
    grain = np.random.default_rng(3).random((height, width)) * 0.7
    level = np.digitize(-(waves + grain), [-0.9, 1.5, 3.1])
    c.pixels[...] = np.array([(*rgb(tone), 255) for tone in GRASS], np.uint8)[level]
    # A worn trail from Floppy's corner to the portal, under the moss
    trail = np.zeros((height, width), bool)
    for x in range(0, width, 5):
        y = top + 172 + math.sin(x / 34) * 5
        trail |= c.oval(x, y, 9 + math.sin(x / 9) * 2, 7 + math.sin(x / 7))
    c.fill(grow(trail), GRASS[3])
    c.fill(trail, "c79a63")
    c.fill(trail & np.roll(~trail, 1, 0), "a87a4e")
    ty, tx = np.nonzero(trail)
    for _ in range(170):
        i = rng.randrange(len(tx))
        c.art(int(tx[i]), int(ty[i]), rng.choice([["aa"], ["a"], ["aaa"]]), {"a": rng.choice(["dcb47c", "b3864f", "b3864f"])})
    # Tufts, clover and flowers
    for _ in range(620):
        x, y = rng.randrange(width), rng.randrange(top + 18, height)
        if trail[y, x]:
            continue
        stamp = rng.choice([["a a", "aba"], [" a ", "aba"], ["a", "b"], ["a  a", " ab "]])
        c.art(x, y, stamp, {"a": rng.choice(["94cc62", "4f8a48"]), "b": "467a44"})
    for _ in range(46):
        x, y = rng.randrange(width), rng.randrange(top + 30, height - 4)
        if not trail[y, x]:
            petal = rng.choice(["fff6fb", "ff9cc4", "ffe27a", "b9a4f5"])
            c.art(x, y, [" p ", "pyp", " p ", " g "], {"p": petal, "y": "f7b02f", "g": "3f7a43"})
    # Garland Academy over the treetops, then the trees
    c.fill(c.shape((0, 0), (width, 0), (width, top + 20), (0, top + 20)), LEAVES[4])
    for x, w, h in ((left + 128, 9, 11), (left + 159, 9, 11), (left + 142, 12, 12)):
        tower(c, x, top + 26, w, h, rng)
    for x in range(-6, width + 12, 17):
        if not left + 118 < x < left + 178:
            leaf_clump(c, x, top + 1 + rng.randint(-3, 2), 14, rng, LEAVES[1:] + ["16363a"])
    for x in range(2, width + 12, 21):
        if not left + 114 < x < left + 182:
            leaf_clump(c, x, top + 11 + rng.randint(-2, 3), 12, rng, LEAVES)
    ground = Canvas(width, height)
    for x in range(-4, width + 10, 9):
        leaf_clump(ground, x, top + 25 + rng.randint(-1, 1), 5 if not left + 120 < x < left + 176 else 3.6, rng, LEAVES)
    c.paste(ground, 0, 0)
    # Framing trees and glowing mushrooms, clear of the paths and the tray
    tree(c, left - 14, top + 96, 40, rng)
    tree(c, left + 312, top + 92, 40, rng)
    tree(c, left - 10, top + 226, 38, rng)
    tree(c, left + 304, top + 222, 42, rng)
    for x, y, size in ((14, 150, 13), (4, 163, 8), (50, 160, 6), (12, 200, 11), (27, 205, 7), (268, 196, 10), (282, 201, 6), (255, 203, 5), (5, 84, 7), (14, 88, 5)):
        cap(c, left + x, top + y, size)
    for x, y, s in ((46, 194, 5), (238, 190, 4), (70, 200, 3)):
        stone = c.oval(left + x, top + y, s * 1.3, s)
        c.fill(grow(stone) & ~stone, FOREST_INK)
        c.shade(stone, STONE)
    return c


def soft_disc(size, color, squash=1.0):
    """Light that fades through checkerboards, since pixels here are never see-through."""
    c = Canvas(size, max(4, round(size * squash)))
    for y in range(c.height):
        for x in range(size):
            r = math.hypot((x + 0.5) / size * 2 - 1, (y + 0.5) / c.height * 2 - 1)
            if r < 0.55 or (r < 0.78 and (x + y) % 2 == 0) or (r < 1 and x % 2 == 0 and y % 2 == 0 and (x + y) % 4 == 0):
                c.dot(x, y, color)
    return c


def ring():
    """Moss-glow: a wreath of little leaves and light."""
    c = Canvas(50, 50)
    for i in range(18):
        a = i / 18 * math.tau
        x, y = 25 + math.cos(a) * 19, 25 + math.sin(a) * 19
        c.shade(c.oval(x, y, 3.6, 2, math.degrees(a) + 60), ["eaff9a", "a8f07a", "5cc05a"])
        if i % 3 == 0:
            c.art(round(x) - 1, round(y) - 1, [" w ", "wyw", " w "], {"w": WHITE, "y": "ffe27a"})
    c.outline("2f8a55")
    return c


def star_shrinking():
    frames = []
    for rows in (["  a  ", " aaa ", "aaaaa", " aaa ", "  a  "], ["     ", "  a  ", " aaa ", "  a  ", "     "], ["     ", "     ", "  a  ", "     ", "     "]):
        c = Canvas(5, 5)
        c.art(0, 0, rows, {"a": WHITE})
        frames.append(c)
    return strip(frames)


def smoke():
    frames = []
    for radius in (3.6, 4.6, 3.4, 1.8):
        c = Canvas(12, 12)
        c.fill(c.oval(6, 6, radius, radius * 0.9) | c.oval(6 + radius * 0.5, 6.8, radius * 0.6, radius * 0.6), "c9bfd8")
        c.fill(c.oval(5.4, 5.2, radius * 0.6, radius * 0.5), WHITE)
        frames.append(c)
    return strip(frames)


def sparkle(core, edge, ink):
    c = Canvas(13, 13)
    c.art(1, 1, ["     e     ", "     e     ", "    ece    ", "    ece    ", "  eecwcee  ", "eeccwwwccee", "  eecwcee  ", "    ece    ", "    ece    ", "     e     ", "     e     "], {"e": edge, "c": core, "w": WHITE})
    c.outline(ink)
    return c


def prism():
    c = Canvas(13, 13)
    c.fill(c.shape((6.5, 1), (12, 6.5), (6.5, 12), (1, 6.5)), "9fd0f8")
    for i, color in enumerate(("ff9fc6", "ffd98a", "b4f0b8")):
        c.line([(3 + i, 6 + i), (6 + i, 3 + i)], color)
    c.line([(6, 9), (9, 6)], "cdb5f7")
    c.dots([(4, 5), (5, 4)], WHITE)
    c.outline("6a4a9a")
    return c


def flake():
    c = Canvas(13, 13)
    for points in ([(6, 1), (6, 11)], [(1, 6), (11, 6)], [(3, 3), (9, 9)], [(9, 3), (3, 9)]):
        c.line(points, "bfeaff")
    c.dots([(5, 2), (7, 2), (5, 10), (7, 10), (2, 5), (2, 7), (10, 5), (10, 7)], "8fd0f8")
    c.dots([(6, 6), (5, 6), (7, 6), (6, 5), (6, 7)], WHITE)
    c.outline("3f6fb0")
    return c


def panel(face, light, dark, rim, ink):
    """Stretches from the middle: the outer 6 pixels keep their shape."""
    c = Canvas(18, 18)
    cut = lambda inset: c.shape((inset + 2, inset), (18 - inset - 2, inset), (18 - inset, inset + 2), (18 - inset, 16 - inset), (16 - inset, 18 - inset), (inset + 2, 18 - inset), (inset, 16 - inset), (inset, inset + 2))
    c.fill(cut(0), ink)
    c.fill(cut(1), rim[1])
    c.fill(cut(1) & ~np.roll(cut(1), 1, 0), rim[0])
    c.fill(cut(1) & ~np.roll(cut(1), -1, 0), rim[2])
    c.fill(cut(3), dark)
    c.fill(cut(4), face)
    c.fill(cut(4) & ~np.roll(cut(4), 1, 0), light)
    return c


def sheets():
    wood = ["d99a5b", "b87444", "874d38"]
    return {
        "background": forest(),
        "moss": moss(),
        "moss-flowers": moss("flowers"),
        "moss-glowing": moss("glow"),
        "portal": portal(),
        "cleanse-ring": ring(),
        "star": star_shrinking(),
        "smoke": smoke(),
        "glow": soft_disc(32, WHITE),
        "shadow": soft_disc(24, WHITE, 0.36),
        "aura": soft_disc(30, WHITE, 0.45),
        "portal-glow": soft_disc(88, "e2ccff", 1.24),
        "twinkle-sparkle": sparkle("ffe95e", "f7b02f", "a85f22"),
        "unicorn-sparkle": sparkle("ffd3ee", "c9aaf2", "6f4fa8"),
        "mariposa-sparkle": prism(),
        "grizzla-sparkle": flake(),
        "panel": panel("fbeccb", "fff8e4", "dcb98a", wood, INK),
        "button": panel("ffd95e", "fff2a8", "e8a83a", ["ffc65a", "e59a3c", "b56a30"], INK),
        "button-down": panel("f3bf45", "f3bf45", "cf8a2c", ["b56a30", "d08a38", "e59a3c"], INK),
    }
