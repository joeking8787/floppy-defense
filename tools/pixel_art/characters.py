"""Floppy and the Familiars. Each function draws one animation frame."""

import math

from canvas import Canvas, strip

INK = "3a2438"
EYE = "2b1b2e"
WHITE = "ffffff"
BLUSH = "f58fa0"

FUR = ["f9c4b4", "e79c8e", "c67672", "9c5559"]
FUR_EDGE = "6e3440"
CREAM = ["fff3d9", "f3dcb8", "d6b48f"]
DRESS = ["c4e6f5", "93c3e6", "6795c8", "4a6da3"]
DRESS_EDGE = "35487c"
GOLD = ["ffe98a", "f7c545", "cf8a2c"]
SHIRT = ["ffffff", "e3e4f2", "b4b4d2"]

STAR = ["fff6b0", "ffdc52", "f7b02f", "d57f22"]
ICE = ["f1fcff", "bfe6fb", "8dc3ee", "6595d2"]
CRYSTAL = ["ffffff", "a5ecff", "58b5ea"]

# Dragon-Blight cracks whatever it touches.
CRACK = "b266ff"
CRACK_LIGHT = "dcb0ff"
BLIGHT_INK = "241a35"


def face(c, x, y, gap, blink=False):
    """Two eyes `gap` apart with their top left pixel at x, y."""
    for ex in (x, x + gap):
        if blink:
            c.line([(ex, y + 2), (ex + 1, y + 2)], EYE)
        else:
            c.art(ex, y, ["ee", "ee", "ee"], {"e": EYE})
            c.dot(ex, y, WHITE)
    c.dots([(x - 2, y + 3), (x - 1, y + 3), (x + gap + 2, y + 3), (x + gap + 3, y + 3)], BLUSH)


def cracks(c, *lines):
    """Violet veins, drawn only where there is something to crack."""
    solid = c.pixels[..., 3] > 0
    for line in lines:
        vein = Canvas(c.width, c.height)
        vein.line(line, CRACK)
        vein.dot(*line[0], CRACK_LIGHT)
        shown = (vein.pixels[..., 3] > 0) & solid
        c.pixels[shown] = vein.pixels[shown]


def floppy(blink=False, breath=0, cheer=False):
    c = Canvas(48, 60)
    b = breath
    # Tail, legs and feet
    c.part(c.oval(12.5, 46, 3.5, 3.5), CREAM)
    for x in (18, 28):
        c.part(c.shape((x - 2.5, 48), (x + 2.5, 48), (x + 2.5, 55), (x - 2.5, 55)), FUR[1:])
        c.part(c.oval(x + 1, 55.5, 4.6, 2.6), FUR, FUR_EDGE)
    # Ears, behind the head: one up, one flopped out to the side
    up, flop = c.oval(29, 11 + b, 4.6, 10.4, 12), c.oval(9, 15 + b, 4.4, 9.6, -58)
    c.part(up, FUR)
    c.part(c.oval(29.4, 11 + b, 2.5, 7.6, 12), CREAM)
    c.part(flop, FUR)
    c.part(c.oval(9, 15 + b, 2.3, 7, -58), CREAM)
    quilt = c.oval(29.4, 11 + b, 2.5, 7.6, 12) | c.oval(9, 15 + b, 2.3, 7, -58)
    for y in range(c.height):
        for x in range(c.width):
            if quilt[y, x] and ((x + y) % 4 == 0 or (x - y) % 4 == 0) and (x + y) % 2 == 0:
                c.dot(x, y, CREAM[2])
    # Dress
    c.part(c.shape((17, 36 + b), (29, 36 + b), (31, 43), (35, 51), (11, 51), (15, 43)), DRESS)
    c.fill(c.shape((15, 42), (31, 42), (31, 43), (15, 43)), GOLD[1])
    for x, end in ((17, 14), (21, 20), (26, 27), (30, 32)):
        c.line([(x, 44), (end, 49)], DRESS[2])
    c.line([(11, 50), (34, 50)], DRESS[3])
    # Collar, tie and the little gold crest
    c.fill(c.shape((18, 35 + b), (28, 35 + b), (23, 41 + b)), SHIRT[0])
    c.line([(18, 36 + b), (22, 40 + b)], GOLD[1])
    c.line([(27, 36 + b), (23, 40 + b)], GOLD[1])
    c.line([(22, 36 + b), (22, 38 + b)], DRESS_EDGE)
    c.line([(23, 36 + b), (23, 38 + b)], DRESS[3])
    c.art(27, 38 + b, ["gg", "gd"], {"g": GOLD[1], "d": GOLD[2]})
    # Arms: open wide to welcome everyone home
    far, near = ((40, 30), (6, 31)) if cheer else ((41, 36), (6, 42))
    for shoulder, hand in (((29, 38 + b), far), ((17, 38 + b), near)):
        (x1, y1), (x2, y2) = shoulder, hand
        middle = ((x1 * 0.42 + x2 * 0.58), (y1 * 0.42 + y2 * 0.58))
        for i in range(5):
            t = i / 4
            sleeve = c.oval(x1 + (middle[0] - x1) * t, y1 + (middle[1] - y1) * t, 2.7, 2.7)
            c.part(sleeve, SHIRT, SHIRT[2] if i == 0 else None)
        c.part(c.oval(x2, y2, 3.1, 3), FUR, FUR_EDGE)
    # Head
    head = c.oval(23, 27 + b, 11.6, 10)
    c.part(head, FUR, FUR_EDGE, 0.12)
    c.part(c.oval(25.5, 31 + b, 5, 3.6), CREAM[:1] + FUR[:1], None, 0.3)
    c.dots([(20, 17 + b), (22, 16 + b), (24, 16 + b), (21, 18 + b)], FUR[0])
    face(c, 18, 25 + b, 10, blink)
    c.art(24, 28 + b, ["nnn", " n "], {"n": FUR_EDGE})
    if cheer:
        c.art(23, 31 + b, ["mmmmm", " mtm "], {"m": FUR_EDGE, "t": BLUSH})
    else:
        c.art(23, 31 + b, ["m   m", " mmm "], {"m": FUR_EDGE})
    c.outline(INK)
    return c


def twinkle(blink=False, squash=0):
    c = Canvas(28, 28)
    points = []
    for i in range(10):
        radius = 13.6 if i % 2 == 0 else 6.6
        a = math.radians(i * 36 - 90)
        points.append((14 + math.cos(a) * radius * (1 + squash * 0.05), 14.6 + squash * 0.7 + math.sin(a) * radius * (1 - squash * 0.06)))
    c.part(c.shape(*points), STAR)
    s = round(squash)
    c.dots([(13, 5 + s), (13, 6 + s), (12, 7 + s)], WHITE)
    face(c, 10, 12 + s, 7, blink)
    c.art(12, 16 + s, ["mmmmm", " mtm "], {"m": "8c3f2b", "t": "ef7a78"})
    c.outline("7d4322")
    return c


def mariposa(fold=0.0, blink=False):
    """`fold` goes from 0, wings spread, to 1, wings together."""
    c = Canvas(30, 30)
    rainbow = ["ffc3dd", "ffd9a0", "fff3a8", "b4f0b8", "a6dcfa", "cdb5f7"]
    edge = "8a5fb0"
    w = 1 - fold * 0.45

    def wing(points, colors):
        mask = c.shape(*points)
        c.fill(mask, edge)
        inner = mask.copy()
        inner[1:] &= mask[:-1]
        inner[:-1] &= mask[1:]
        inner[:, 1:] &= mask[:, :-1]
        inner[:, :-1] &= mask[:, 1:]
        for y in range(c.height):
            for x in range(c.width):
                if inner[y, x]:
                    far = math.hypot(x - 11, y - 18)
                    c.dot(x, y, colors[int(far / 2.9) % len(colors)])
        return inner

    # Far wing, then the two near ones
    wing([(10, 18), (10 - 8 * w, 9), (10 - 9 * w, 3), (10 - 5 * w, 4), (12, 13)], rainbow[3:] + rainbow[:3])
    wing([(12, 19), (12 + 9 * w, 17), (12 + 14 * w, 21), (12 + 11 * w, 26), (12 + 5 * w, 25)], rainbow[1:] + rainbow[:1])
    upper = wing([(11, 18), (11 + 5 * w, 7), (11 + 13 * w, 1), (11 + 17 * w, 3), (11 + 15 * w, 14), (11 + 9 * w, 19)], rainbow)
    veins = Canvas(c.width, c.height)
    veins.line([(12, 17), (11 + 14 * w, 4)], WHITE)
    veins.line([(12, 17), (11 + 13 * w, 12)], WHITE)
    c.pixels[upper & (veins.pixels[..., 3] > 0)] = veins.pixels[upper & (veins.pixels[..., 3] > 0)]
    # Body and head
    c.part(c.oval(13, 23, 2.4, 4, -30), ["ffe39a", "e6b25a", "b87a40"], edge)
    c.part(c.oval(8.5, 19, 5, 4.7), ["fff6bd", "ffe27a", "efb94d"], "9a5a3c")
    if blink:
        c.dots([(6, 19), (10, 19)], EYE)
    else:
        c.art(6, 18, ["e   e", "e   e"], {"e": EYE})
    c.art(7, 21, ["m m", " m "], {"m": "8c3f2b"})
    c.dots([(5, 20), (11, 20)], BLUSH)
    c.outline("55356f")
    c.line([(6, 13), (4, 11), (3, 11)], INK)
    c.line([(9, 13), (9, 11), (8, 10)], INK)
    c.dots([(1, 10), (2, 10), (1, 11), (2, 11), (7, 9), (8, 9), (7, 8), (8, 8)], "ff6fa8")
    return c


def fluffy(c, cx, cy, radius, bumps, tones, squash=0.0):
    points = []
    for i in range(bumps * 2):
        r = radius if i % 2 == 0 else radius - 1.7
        a = math.pi * i / bumps
        points.append((cx + math.cos(a) * r * (1 + squash * 0.04), cy + math.sin(a) * r * (1 - squash * 0.05)))
    c.part(c.shape(*points), tones)


def grizzla(blink=False, squash=0):
    c = Canvas(30, 32)
    s = squash
    for x in (5.5, 24.5):
        c.part(c.oval(x, 10.5 + s, 3.7, 3.7), ICE)
        c.part(c.oval(x, 11 + s, 1.8, 1.8), ["ffd3e2", "f7a8c4"])
    fluffy(c, 15, 19.5 + s * 0.5, 13, 13, ICE, s)
    for x, top, half in ((9.5, 3, 2.6), (20.5, 3, 2.6), (15, 0, 3.2)):
        spike = c.shape((x, top + s), (x + half, 10 + s), (x - half, 10 + s))
        c.part(spike, CRYSTAL, ICE[3])
        c.line([(int(x), int(top) + 3 + s), (int(x), 9 + s)], CRYSTAL[1])
    for x in (10, 20):
        c.part(c.oval(x, 30, 3.2, 1.9), ICE[:3], ICE[3])
    for x, y in ((5, 18), (24, 17), (6, 24), (23, 25)):
        c.art(x, y + s, ["w ", "bw", " b"], {"w": WHITE, "b": CRYSTAL[1]})
    c.part(c.oval(15, 21.7 + s, 4.6, 3.4), [WHITE, "e8f6ff", ICE[1]])
    face(c, 9, 16 + s, 10, blink)
    c.art(14, 19 + s, ["nnn", " n "], {"n": "3f5f96"})
    c.art(13, 22 + s, ["m   m", " mmm "], {"m": "3f5f96"})
    c.outline("33457f")
    return c


def unicorn(blink=False, breath=0):
    c = Canvas(34, 34)
    coat = ["ffffff", "f4effb", "d4cbe8", "ab9fcd"]
    edge = "8478ae"
    mane = ["ffa8c8", "ffcf8a", "fff09a", "a9e8b0", "9fd0f8", "c9aaf2"]
    hoof = "b98ae0"
    b = breath
    # Tail
    for i, color in enumerate(mane):
        c.fill(c.oval(5.5 - abs(i - 3) * 0.3, 17 + i * 2, 2.8, 1.7), color)
    # Legs and body
    for x in (10, 14, 19, 23):
        far = x in (14, 23)
        c.part(c.shape((x - 1.5, 24), (x + 1.5, 24), (x + 1.5, 31), (x - 1.5, 31)), coat[1:] if not far else coat[2:], edge)
        c.fill(c.shape((x - 1.5, 30), (x + 1.5, 30), (x + 1.5, 32), (x - 1.5, 32)), hoof)
    c.part(c.oval(16, 21 + b * 0.5, 9.8, 6.3), coat, edge)
    # Neck, ear, head
    c.part(c.shape((18, 21 + b), (20, 10 + b), (27, 12 + b), (25, 22 + b)), coat)
    c.part(c.shape((20, 9 + b), (21, 4 + b), (24, 8 + b)), ["ffffff", "ffd3e2"], edge)
    c.part(c.oval(25, 12 + b, 6, 5.1), coat, edge)
    c.part(c.oval(29.3, 14.2 + b, 3.1, 2.7), ["ffe3ec", "ffc9da", "eca3bf"], None)
    c.dots([(30, 13 + b)], edge)
    # Horn
    c.part(c.shape((24, 8 + b), (28.2, 0 + b), (28, 8 + b)), GOLD, "a8662a")
    c.dots([(26, 5 + b), (27, 5 + b), (25, 7 + b), (26, 7 + b)], GOLD[2])
    # Rainbow mane
    for i, color in enumerate(mane):
        x, y = [(23, 7), (20.5, 8.5), (19, 11), (18, 14), (17.3, 17), (17.5, 20)][i]
        c.fill(c.oval(x, y + b, 2.6, 2.1), color)
        c.dot(x - 1, y - 1 + b, WHITE)
    # A sleepy, wise smile
    if blink:
        c.line([(25, 12 + b), (27, 12 + b)], EYE)
    else:
        c.art(25, 10 + b, ["ee", "ee", "ee"], {"e": EYE})
        c.dot(25, 10 + b, WHITE)
    c.dots([(24, 14 + b), (25, 14 + b)], BLUSH)
    c.line([(28, 16 + b), (30, 16 + b)], "a86f90")
    c.outline("51437d")
    return c


def sheets():
    """Every character as a strip of frames: rest, halfway, moved, blink. Floppy also has a cheer."""

    def four(draw, still, move):
        return strip([draw(**still), draw(**still), draw(**move), draw(**still, blink=True)])

    return {
        "floppy": strip([floppy(), floppy(), floppy(breath=1), floppy(blink=True), floppy(cheer=True)]),
        "twinkle": four(twinkle, {}, {"squash": 1}),
        "mariposa": strip([mariposa(), mariposa(0.5), mariposa(1), mariposa(0, blink=True)]),
        "grizzla": four(grizzla, {}, {"squash": 1}),
        "unicorn": four(unicorn, {}, {"breath": 1}),
    }
