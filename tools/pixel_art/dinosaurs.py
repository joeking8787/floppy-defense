"""The dinosaurs and the young Dragon, all walking to the left. Dragon-Blight makes them grumpy and cracks them violet."""

import math

from canvas import Canvas, strip
from characters import BLIGHT_INK, CRACK_LIGHT, EYE, WHITE, cracks

TEAL = ["9fe0d2", "5fb8b0", "3f8b93", "2f6276"]
TEAL_BELLY = ["f3f0cf", "d9d3a6", "b3a880"]
OCHRE = ["ffd08a", "ea9f58", "bd7043", "874a3b"]
OCHRE_BELLY = ["fff0cc", "eed3a0", "c9a878"]
OLIVE = ["cfe08a", "9cba5c", "6d8d49", "4a6640"]
PLATE = ["e8c9a0", "c2946b", "94674f", "6b4542"]
ROSE = ["f2a7b8", "cf7590", "a05074", "713a5e"]
ROSE_BELLY = ["ffe3dc", "ecbfc0", "c4949f"]
RED = ["ff9a7a", "e85f52", "b83e4a", "7e2a42"]
RED_BELLY = ["ffe2a8", "f7bd6a", "d08a48"]
WINGS = ["c95a86", "93407a", "652c62"]
HORN = ["fffbe6", "ecdcb8", "bda588"]
CLAW = "fff3d9"


def eye(c, x, y, blink, size=3):
    """One big eye under a cross little brow."""
    if blink:
        c.line([(x, y + size - 1), (x + 2, y + size - 1)], EYE)
    else:
        c.art(x, y, ["eee"] * size, {"e": EYE})
        c.dots([(x, y), (x, y + 1)], WHITE)
        c.dot(x + 2, y + size - 1, CRACK_LIGHT)
    c.line([(x - 1, y - 1), (x + 3, y - 3)], BLIGHT_INK)
    c.line([(x - 1, y), (x + 3, y - 2)], BLIGHT_INK)


def leg(c, x, y, w, h, tones, ink, lift=0):
    c.part(c.shape((x - w / 2, y - h), (x + w / 2, y - h), (x + w / 2, y - 1 - lift), (x - w / 2, y - 1 - lift)), tones, ink)
    c.part(c.oval(x - 1, y - 1.5 - lift, w * 0.72, 2.1), tones, ink)
    c.dots([(int(x - w * 0.72), int(y - 1.5 - lift)), (int(x - w * 0.2), int(y - 1 - lift))], CLAW)


def pip_raptor(step=0, blink=False):
    c = Canvas(34, 30)
    ink = "1f3f50"
    hop = 1 if step == 1 else 0
    # Tail with a tuft, held out behind
    c.part(c.shape((19, 15 - hop), (31, 9 - hop + step), (33, 11 - hop + step), (21, 22 - hop)), TEAL)
    for x, y in ((29, 8), (31, 7), (32, 9)):
        c.part(c.oval(x, y - hop + step, 1.6, 2.4), ["ffb45e", "e8743f"], None)
    lift = [(2, 0), (0, 0), (0, 2)][step]
    leg(c, 22 - step, 29, 4, 9, TEAL[1:], ink, lift[0])
    c.part(c.oval(18, 18 - hop, 7.4, 6), TEAL, ink)
    c.part(c.oval(14.5, 20 - hop, 4.2, 4), TEAL_BELLY)
    leg(c, 16 + step, 29, 4, 8, TEAL, ink, lift[1])
    # Tiny arm
    c.line([(12, 18 - hop), (9, 20 - hop), (9, 21 - hop)], ink)
    c.line([(12, 17 - hop), (9, 19 - hop)], TEAL[1])
    # Head: too big for it
    c.part(c.oval(12.5, 9 - hop + 1, 7.8, 7), TEAL, ink)
    c.part(c.oval(6.5, 12 - hop + 1, 5.2, 3.8), TEAL, None, 0.2)
    for x, y in ((16, 2), (18, 3), (20, 5)):
        c.part(c.oval(x, y - hop + 1, 1.7, 2.8, 30), ["ffd27a", "f08a45", "c2553a"], None)
    c.line([(3, 14 - hop + 1), (9, 14 - hop + 1), (11, 13 - hop + 1)], ink)
    c.dots([(5, 15 - hop + 1), (8, 15 - hop + 1)], WHITE)
    c.dot(3, 11 - hop + 1, ink)
    eye(c, 10, 8 - hop + 1, blink)
    cracks(c, [(20, 14), (18, 17), (21, 19), (19, 22)], [(16, 6), (17, 9), (15, 11)], [(27, 12), (25, 14), (27, 15)])
    c.outline(ink)
    return c


def stomposaur(step=0, blink=False):
    c = Canvas(48, 42)
    ink = "5a2c30"
    dip = 1 if step == 1 else 0
    c.part(c.shape((32, 17 + dip), (44, 26 + step), (46, 29 + step), (43, 30 + step), (31, 32 + dip)), OCHRE)
    lift = [(3, 0), (0, 0), (0, 3)][step]
    leg(c, 32, 40, 8, 13, OCHRE[1:], ink, lift[1])
    c.part(c.oval(26, 23 + dip, 13, 11), OCHRE, ink)
    c.part(c.oval(19.5, 27 + dip, 7.6, 7), OCHRE_BELLY)
    for y in (24, 27, 30):
        c.line([(14, y + dip), (24, y + dip + 1)], OCHRE_BELLY[2])
    leg(c, 23, 41, 8.4, 11, OCHRE, ink, lift[0])
    for x, y, r in ((23, 11, 2.6), (30, 12, 3), (36, 16, 2.6)):
        c.part(c.oval(x, y + dip, r, r), ["f7e08a", "d98b48", "a5503c"], ink)
    # A dome like a helmet, for stomping about with
    c.part(c.oval(14, 13 + dip, 11, 9.6), OCHRE, ink)
    c.part(c.oval(16, 7.5 + dip, 8, 6), ["ffe9b8", "eec27c", "c08a52"], ink)
    c.part(c.oval(7, 17 + dip, 6.4, 4.8), OCHRE, None, 0.2)
    c.line([(2, 19 + dip), (10, 20 + dip), (14, 18 + dip)], ink)
    c.dots([(4, 20 + dip), (8, 21 + dip)], WHITE)
    c.dots([(3, 15 + dip), (5, 14 + dip)], ink)
    eye(c, 11, 13 + dip, blink)
    for s in (0, 1):
        c.line([(14, 26 + dip + s), (10, 28 + dip + s)], OCHRE[2] if s else OCHRE[1])
    cracks(c, [(30, 17), (27, 20), (31, 23), (28, 27), (31, 30)], [(19, 5), (17, 8), (20, 10)], [(38, 24), (36, 27), (39, 29)], [(22, 33), (24, 36)])
    c.outline(ink)
    return c


def shellback(step=0, blink=False):
    c = Canvas(54, 40)
    ink = "33402f"
    dip = 1 if step == 1 else 0
    c.part(c.shape((42, 27), (50, 30 + step), (52, 33 + step), (42, 34)), OLIVE)
    c.part(c.oval(50, 32 + step, 3.4, 3.2), PLATE, ink)
    lift = [(2, 0), (0, 0), (0, 2)][step]
    leg(c, 20, 38, 7, 9, OLIVE[1:], ink, lift[0])
    leg(c, 41, 38, 7, 9, OLIVE[1:], ink, lift[1])
    c.part(c.oval(29, 29 + dip * 0.5, 16, 6.5), OLIVE, ink)
    leg(c, 15, 39, 7, 9, OLIVE, ink, lift[1])
    leg(c, 36, 39, 7, 9, OLIVE, ink, lift[0])
    # The shell: a dome of plates
    dome = c.oval(29, 22 + dip, 18, 16.5) & c.shape((0, 0), (54, 0), (54, 27 + dip), (0, 27 + dip))
    c.part(dome, PLATE, ink)
    for x, y in ((29, 11), (19, 17), (39, 17), (29, 21), (13, 24), (45, 24)):
        plate = c.oval(x, y + dip, 5.2, 4.4) & dome
        c.part(plate, ["ffe0b0", "d9a878", "a97a5c"], PLATE[3])
    c.part(c.oval(29, 27.5 + dip, 18.6, 2.6), PLATE[:3], ink)
    for x in (14, 22, 30, 38):
        c.part(c.oval(x + 3, 27 + dip, 1.6, 1.8), HORN)
    c.part(c.oval(9, 23 + dip, 8.2, 7), OLIVE, ink)
    c.part(c.oval(5, 26 + dip, 4.6, 3.6), OLIVE, None, 0.2)
    c.part(c.shape((1.5, 25 + dip), (5, 25 + dip), (2.6, 29 + dip)), HORN, ink)
    c.line([(3, 28 + dip), (9, 28 + dip), (11, 27 + dip)], ink)
    eye(c, 7, 21 + dip, blink)
    cracks(c, [(33, 8), (31, 13), (35, 16), (32, 20), (36, 24)], [(17, 12), (20, 15), (18, 20), (21, 23)], [(12, 18), (14, 21)], [(43, 20), (41, 23)])
    c.outline(ink)
    return c


def thornback(step=0, blink=False):
    c = Canvas(76, 58)
    ink = "3f2040"
    dip = 1 if step == 1 else 0
    c.part(c.shape((52, 24 + dip), (66, 34 + step), (74, 32 + step), (72, 38 + step), (62, 43 + step), (50, 42 + dip)), ROSE)
    for x, y in ((62, 31), (69, 30)):
        c.part(c.shape((x - 2.5, y + 3 + step), (x + 1.5, y - 6 + step), (x + 3, y + 4 + step)), HORN, ink)
    lift = [(3, 0), (0, 0), (0, 3)][step]
    leg(c, 33, 55, 10, 14, ROSE[1:], ink, lift[0])
    leg(c, 54, 55, 10, 14, ROSE[1:], ink, lift[1])
    for x, top in ((29, 6), (37, 1), (46, 2), (54, 9), (60, 17)):
        c.part(c.shape((x - 5, top + 15 + dip), (x + 1.5, top + dip), (x + 5, top + 16 + dip)), ["ffe9c0", "e3b07c", "a8695c"], ink)
    c.part(c.oval(41, 32 + dip, 20, 15.5), ROSE, ink)
    c.part(c.oval(33, 39 + dip, 12, 8), ROSE_BELLY)
    for y in (36, 40, 44):
        c.line([(23, y + dip), (41, y + dip + 1)], ROSE_BELLY[2])
    leg(c, 25, 57, 10.6, 13, ROSE, ink, lift[1])
    leg(c, 47, 57, 10.6, 13, ROSE, ink, lift[0])
    c.part(c.oval(18, 25 + dip, 14, 12), ROSE, ink)
    c.part(c.oval(9, 30 + dip, 8.4, 6.6), ROSE, None, 0.2)
    c.part(c.shape((7, 23 + dip), (3.5, 14 + dip), (12, 21 + dip)), HORN, ink)
    c.part(c.shape((22, 16 + dip), (24, 5 + dip), (29, 17 + dip)), HORN, ink)
    c.part(c.shape((14, 15 + dip), (14, 5 + dip), (20, 14 + dip)), HORN, ink)
    c.line([(2, 32 + dip), (12, 34 + dip), (18, 31 + dip)], ink)
    c.line([(2, 33 + dip), (12, 35 + dip), (18, 32 + dip)], ROSE[3])
    c.dots([(5, 34 + dip), (5, 35 + dip), (10, 36 + dip), (10, 35 + dip), (15, 34 + dip)], WHITE)
    c.dots([(3, 27 + dip), (6, 26 + dip)], ink)
    eye(c, 14, 23 + dip, blink, 4)
    cracks(c, [(45, 18), (42, 23), (47, 27), (43, 33), (48, 38)], [(25, 17), (22, 21), (26, 25), (23, 30)], [(33, 22), (35, 27), (32, 31)], [(56, 30), (54, 34), (58, 38)], [(28, 40), (31, 44), (28, 47)], [(66, 34), (68, 37)])
    c.outline(ink)
    return c


def ember(flap=0, blink=False):
    """A young Red Dragon, round and flying. `flap` runs 0, 1, 2 as the wings come down."""
    c = Canvas(104, 80)
    ink = "44152e"
    b = [2, 0, -2][flap]
    tip = [4, 20, 56][flap]

    def wing(x, y, reach, tones):
        fingers = [(x + reach * 0.34, tip - 3 + (y - 34)), (x + reach * 0.78, tip + (y - 34)), (x + reach, tip + 12 + (y - 34))]
        points = [(x, y), fingers[0], fingers[1], fingers[2], (x + reach * 0.72, y + 5 + flap * 3), (x + reach * 0.45, y + 4 + flap * 3), (x + reach * 0.2, y + 8)]
        c.part(c.shape(*points), tones, ink)
        for end in fingers:
            c.line([(x + 2, y), end], tones[2])
            c.line([(x + 2, y - 1), (end[0], end[1] - 1)], RED[1])

    wing(44, 36 + b, 40, WINGS[1:] + ["471d4a"])
    # Tail, curling away with a flame on the end
    last = None
    for i in range(18):
        t = i / 17
        x, y = 62 + 30 * t, 48 + b + math.sin(t * 4 + flap * 0.4) * 7 + t * 6
        c.part(c.oval(x, y, 7 - 4.6 * t, 7 - 4.6 * t), RED, ink if i == 0 else None)
        last = (x, y)
    x, y = last
    c.part(c.oval(x + 3, y - 3, 5, 6.4, -20), ["fff3a8", "ffc04a", "f0803a"], ink)
    for x in (42, 56):
        c.part(c.oval(x, 65 + b, 5.4, 6.4), RED[1:], ink)
        c.dots([(x - 4, 69 + b), (x - 1, 70 + b), (x + 2, 70 + b)], CLAW)
    c.part(c.oval(50, 49 + b, 18, 16), RED, ink)
    c.part(c.oval(44, 54 + b, 12, 10.5), RED_BELLY)
    for y in (49, 53, 57, 61):
        c.line([(33, y + b), (54, y + b + 1)], RED_BELLY[2])
    for x, y in ((52, 31), (59, 34), (65, 39)):
        c.part(c.shape((x - 4, y + 5 + b), (x + 3, y - 4 + b), (x + 4, y + 7 + b)), ["ffd27a", "ef9148", "b85a3a"], ink)
    # Head
    for x1, x2 in ((34, 41), (24, 27)):
        c.part(c.shape((x1 - 4, 19 + b), (x2 + 3, 2 + b), (x1 + 4, 21 + b)), HORN, ink)
    c.part(c.oval(27, 28 + b, 17, 14), RED, ink)
    c.part(c.oval(14, 34 + b, 10, 7.6), RED, None, 0.2)
    c.part(c.oval(43, 25 + b, 4.4, 7, 40), WINGS, ink)
    c.line([(5, 37 + b), (16, 39 + b), (25, 36 + b)], ink)
    c.line([(5, 38 + b), (16, 40 + b), (25, 37 + b)], RED[3])
    c.dots([(8, 39 + b), (8, 40 + b), (13, 41 + b), (13, 40 + b), (20, 40 + b), (20, 39 + b)], WHITE)
    c.dots([(7, 31 + b), (8, 31 + b), (11, 29 + b)], ink)
    eye(c, 23, 25 + b, blink, 5)
    c.line([(26, 25 + b), (26, 29 + b)], EYE if not blink else RED[1])
    wing(54, 40 + b, 42, WINGS)
    cracks(c, [(38, 18), (35, 23), (39, 27), (36, 33)], [(46, 38), (43, 43), (48, 47), (44, 53), (48, 58)], [(60, 44), (57, 50), (62, 54)], [(74, 50), (77, 54)], [(17, 30), (19, 34)], [(66, 34 + flap * 4), (72, 30 + flap * 6)])
    c.outline(ink)
    return c


def sheets():
    return {name: strip([draw(0), draw(1), draw(2), draw(0, True)]) for name, draw in (
        ("pip-raptor", pip_raptor), ("stomposaur", stomposaur), ("shellback", shellback), ("thornback", thornback), ("ember", ember))}
