"""The unnamed Lumari that stand on tower stones: smaller and plainer than Twinkle and the other named ones."""

import math

from canvas import Canvas, strip
from characters import CRYSTAL, ICE, WHITE, face, fluffy

SIZE = 24


def smile(c, x, y, color):
    c.art(x, y, ["m m", " m "], {"m": color})


def star(blink=False, squash=0):
    """A round little star, without Twinkle's long points."""
    c = Canvas(SIZE, SIZE)
    points = []
    for i in range(10):
        radius = 11 if i % 2 == 0 else 7
        a = math.radians(i * 36 - 90)
        points.append((12 + math.cos(a) * radius, 12.8 + squash * 0.6 + math.sin(a) * radius * (1 - squash * 0.07)))
    c.part(c.shape(*points), ["fffbdc", "fff0a0", "ffd766", "eeb04a"])
    face(c, 8, 11 + squash, 7, blink)
    smile(c, 11, 15 + squash, "8c3f2b")
    c.outline("8a5a2c")
    return c


def prism(blink=False, squash=0):
    """A fluffy moth with one band of colour on each wing."""
    c = Canvas(30, SIZE)
    edge = "7a5aa0"
    lift = squash * 2
    for side in (-1, 1):
        for y, rx, ry, tones in ((9 + lift, 4.6, 8 - lift, ["fbeaff", "e0c4f7", "c3a0e8"]), (17, 4.6, 4, ["e4fbf2", "b5e9d6", "8fcdbb"])):
            c.part(c.oval(15 + side * (8 if y < 15 else 6), y, rx, ry, side * 38), tones, edge)
        c.part(c.oval(15 + side * 9.6, 7 + lift, 1.8, 3.4 - lift / 2, side * 38), ["ffd9e8", "ff9cc4"])
    for side in (-1, 1):
        c.line([(15 + side * 2, 7), (15 + side * 3, 2)], edge)
        c.dot(15 + side * 3, 2, "ff9cc4")
    c.part(c.oval(15, 13.5, 5, 6.6), ["ffffff", "fdf0fb", "e3cfee"], edge)
    face(c, 12, 10, 5, blink)
    smile(c, 14, 14, edge)
    c.outline("55356f")
    return c


def frost(blink=False, squash=0):
    """A snowball with one crystal on top."""
    c = Canvas(SIZE, SIZE)
    s = squash
    c.part(c.shape((12, 0 + s), (15, 8 + s), (9, 8 + s)), CRYSTAL, ICE[3])
    for x in (8, 16):
        c.part(c.oval(x, 21.4, 2.8, 1.5), ICE[1:], ICE[3])
    fluffy(c, 12, 13.6 + s * 0.5, 9, 11, ICE, s)
    face(c, 8, 11 + s, 7, blink)
    smile(c, 11, 15 + s, "3f5f96")
    c.outline("33457f")
    return c


def sunbeam(blink=False, squash=0):
    """A sleepy sun with stubby rays that stretch when it moves."""
    c = Canvas(SIZE, SIZE)
    for i in range(8):
        a = math.radians(i * 45 + squash * 10)
        c.part(c.oval(12 + math.cos(a) * 8.4, 12 + math.sin(a) * 8.4, 2.2, 2.2), ["ffe9a0", "ffb84a"], "c8662e")
    c.part(c.oval(12, 12, 7.6, 7.4), ["fff6cf", "ffd98a", "ffb36b", "f08a52"], "c8662e")
    face(c, 8, 10, 7, blink)
    smile(c, 11, 14, "a04a2c")
    c.dots([(10, 6), (11, 6)], WHITE)
    c.outline("8a3f28")
    return c


def sheets():
    return {
        f"{name}-lumari": strip([draw(), draw(), draw(squash=1), draw(blink=True)])
        for name, draw in (("star", star), ("prism", prism), ("frost", frost), ("sunbeam", sunbeam))
    }
