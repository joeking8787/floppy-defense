"""What stands on a battle map, and what a battle shows. The grounds themselves are in project/assets/maps/."""

import math

import numpy as np

from canvas import Canvas, strip
from characters import BLUSH, CREAM, DRESS, DRESS_EDGE, EYE, GOLD, INK, SHIRT, WHITE
from world import BARK, FOREST_INK, STONE

CATERPILLAR = ["dcf2b4", "b2d98c", "85b76c", "5b8f55"]
CATERPILLAR_EDGE = "3c6240"
# Before it hatches nobody can tell what is inside
EGG_TONES = ["ffffff", "ffe3f4", "f5a9d8", "a8568f"]
EGGS = {
    "common": ["e8ffd0", "a9e58a", "6cc26a", "3f8f57"],
    "rare": ["e2f6ff", "9fd4f8", "62a6e6", "3c6fb8"],
    "epic": ["f4e6ff", "cfa8f5", "a273dc", "6d49ad"],
    "legendary": ["fffbd8", "ffe68a", "f7bd45", "c07f2a"],
}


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


def tower_stone():
    """A flat standing stone with a glowing star rune for a Lumari to stand on."""
    c = Canvas(34, 28)
    tones = ["f2f0ff", "cfcbe6", "9f9abf", "6f6a93"]
    c.part(c.oval(17, 18, 15.5, 8.6), [tones[2], tones[3]])
    c.part(c.oval(17, 12.5, 15.5, 8.6), tones, tones[3])
    ring = c.oval(17, 12.5, 11.5, 6) & ~c.oval(17, 12.5, 10, 4.8)
    c.fill(ring, "8fe8ff")
    c.art(14, 9, ["  w  ", " www ", "wwwww", " www ", "w   w"], {"w": "8fe8ff"})
    for x in (6, 14, 22, 28):
        c.dots([(x, 21), (x, 22)], "8fe8ff")
    c.outline("3b3560")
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
        "tower-stone": tower_stone(),
        "lantern": strip([lantern(2), lantern(1), lantern(0)]),
        "sleepy": sleepy(),
        "spot-open": spot(),
        "skill-hop": skill_hop(),
        "skill-word": skill_word(),
        "skill-twins": skill_twins(),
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
