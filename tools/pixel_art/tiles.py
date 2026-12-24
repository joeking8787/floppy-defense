"""The Academy's ground, as tiles. Each kind of ground is a sheet of 16 x 16 tiles laid on top of the one before.

A tile sits across four squares of the map. Which of the four hold this ground picks the column (1 top left, 2 top
right, 4 bottom left, 8 bottom right, added up), so edges come out round. Which row depends on where the tile is:
a picture repeats only every 8 x 8 tiles, so the ground doesn't look like wallpaper.
Keep in step with project/scripts/views/ground_view.gd.
"""

import math

import numpy as np

from canvas import Canvas, rgb

TILE = 16
SPAN = 8  # tiles before a picture repeats
SIZE = TILE * SPAN

GRASS = ["8cc65f", "7ab656", "69a54e", "569146", "457a42"]
HIGH = ["97cf66", "85c05c", "73b053", "5f9b49", "457a42"]
DIRT = ["ecc88c", "dcb377", "cda066", "a87a4e", "7d5a3a"]
PAVING = ["d8d2c6", "c5beb4", "b0a8a2", "8d8588", "645d6b"]
ROCK = ["c9a273", "ad8660", "8f6b50", "6d4f43", "4a3638"]
WATER = ["b9f0ee", "6fc6d6", "4aa7c4", "3a8db2", "2f749c"]
FLOWERS = ["fff6fb", "ff9cc4", "ffe27a", "cdb9ff"]


def waves(seed, count=14, most=7):
    """Soft bumps between about -1 and 1 that join up at the edges."""
    rng = np.random.default_rng(seed)
    ys, xs = np.mgrid[0:SIZE, 0:SIZE] * (math.tau / SIZE)
    total = np.zeros((SIZE, SIZE))
    for _ in range(count):
        a, b = rng.integers(-most, most + 1, 2)
        total += np.sin(xs * a + ys * b + rng.random() * math.tau) / math.sqrt(count / 2)
    return total


def cobbles(seed, count, wide, tall):
    """Splits the square into stones. Gives each pixel its stone, how far it is from a gap, and its place on the stone."""
    rng = np.random.default_rng(seed)
    side = math.ceil(math.sqrt(count * tall / wide))
    down = math.ceil(count / side)
    points = [((i + 0.5 + (j % 2) * 0.5 + rng.uniform(-0.3, 0.3)) * SIZE / side, (j + 0.5 + rng.uniform(-0.26, 0.26)) * SIZE / down) for j in range(down) for i in range(side)]
    ys, xs = np.mgrid[0:SIZE, 0:SIZE] + 0.5
    far, dxs, dys = [], [], []
    for px, py in points:
        dx = (xs - px + SIZE / 2) % SIZE - SIZE / 2
        dy = (ys - py + SIZE / 2) % SIZE - SIZE / 2
        far.append(np.hypot(dx / wide, dy / tall))
        dxs.append(dx)
        dys.append(dy)
    far = np.array(far)
    order = np.argsort(far, 0)
    near = np.take_along_axis(far, order[:2], 0)
    stone = order[0]
    dx = np.take_along_axis(np.array(dxs), order[:1], 0)[0]
    dy = np.take_along_axis(np.array(dys), order[:1], 0)[0]
    return stone, near[1] - near[0], dx, dy


def paint(level, tones):
    return np.array([rgb(tone) for tone in tones], np.uint8)[np.clip(level, 0, len(tones) - 1).astype(int)]


def stamp(picture, x, y, rows, colors):
    for dy, row in enumerate(rows):
        for dx, letter in enumerate(row):
            if letter in colors:
                picture[(y + dy) % SIZE, (x + dx) % SIZE] = rgb(colors[letter])


def grass(tones, seed):
    rng = np.random.default_rng(seed)
    grain = rng.random((SIZE, SIZE)) * 0.5
    picture = paint(np.digitize(waves(seed) + grain, [-0.9, 1.35]), [tones[2], tones[1], tones[0]])
    for _ in range(230):
        x, y = rng.integers(0, SIZE, 2)
        stamp(picture, x, y, [["a a", "aba"], [" a ", "aba"], ["a", "b"], ["a  a", " ab "]][rng.integers(4)], {"a": tones[0], "b": tones[3]})
    for _ in range(5):
        x, y = rng.integers(0, SIZE, 2)
        petal = FLOWERS[rng.integers(4)]
        stamp(picture, x, y, [" p ", "pyp", " p "], {"p": petal, "y": "f7b02f"})
    return picture


def dirt():
    rng = np.random.default_rng(5)
    picture = paint(np.digitize(waves(5) + rng.random((SIZE, SIZE)) * 0.6, [-0.8, 1.5]), [DIRT[2], DIRT[1], DIRT[0]])
    for _ in range(180):
        x, y = rng.integers(0, SIZE, 2)
        stamp(picture, x, y, [["aa"], ["aaa"], ["a"], [" aa", "bbb"]][rng.integers(4)], {"a": [DIRT[0], DIRT[3]][rng.integers(2)], "b": DIRT[3]})
    return picture


def paving():
    stone, gap, dx, dy = cobbles(12, 144, 1.25, 0.95)
    rng = np.random.default_rng(12)
    tone = rng.choice([0, 1, 1, 2], stone.max() + 1)[stone] + ((dx + 1.4 * dy) > 5)
    tone[(dx + 1.4 * dy) < -7] -= 1
    picture = paint(np.maximum(tone, 0), PAVING[:4])
    picture[gap < 1.1] = rgb(PAVING[3])
    picture[(gap < 1.1) & (rng.random((SIZE, SIZE)) < 0.18)] = rgb("7d9463")
    return picture


def rock():
    stone, gap, dx, dy = cobbles(31, 104, 0.85, 1.5)
    rng = np.random.default_rng(31)
    tone = 1 + rng.choice([0, 0, 1], stone.max() + 1)[stone] + ((dx * 1.2 + dy * 0.6) > 3) - ((dx * 1.2 + dy * 0.6) < -5)
    picture = paint(tone, ROCK[:4])
    picture[gap < 1.6] = rgb(ROCK[3])
    picture[gap < 0.7] = rgb(ROCK[4])
    return picture


def water(turn):
    """Slow ripples. `turn` goes round once from 0 to 1."""
    drift = math.tau * turn
    ys, xs = np.mgrid[0:SIZE, 0:SIZE] * (math.tau / SIZE)
    level = sum(np.sin(a * xs + b * ys + turns * drift + a) for a, b, turns in ((1, 5, 1), (2, -7, -1), (3, 4, 1), (-2, 9, 1), (4, 11, -1)))
    picture = paint(np.digitize(level, [-1.9, 1.7]), [WATER[3], WATER[2], "55b2cb"])
    rng = np.random.default_rng(77)
    for i in range(64):
        x, y = rng.integers(0, SIZE, 2)
        long = 3 + int(2.4 * (1 + math.sin(drift + i * 1.7)))
        stamp(picture, x - long // 2, y, ["a" * long], {"a": WATER[1]})
        if long > 5:
            stamp(picture, x - 1, y + 1, ["aa"], {"a": WATER[0]})
    return picture


def sheet(picture, edge, rough):
    """The 16 x 16 tiles for one kind of ground. `edge` paints the rim of a tile from how far inside the ground is."""
    c = Canvas(TILE * 16, TILE * SPAN * SPAN)
    bumps = waves(99, 18, 18) * rough
    at = (np.arange(TILE) + 0.5) / TILE
    u, v = np.meshgrid(at, at)
    for corners in range(1, 16):
        tl, tr, bl, br = ((corners >> bit) & 1 for bit in range(4))
        inside = tl * (1 - u) * (1 - v) + tr * u * (1 - v) + bl * (1 - u) * v + br * u * v
        falls = (bl - tl) * (1 - u) + (br - tr) * u  # below 0 where the ground ends towards the bottom
        for place in range(SPAN * SPAN):
            px, py = place % SPAN * TILE, place // SPAN * TILE
            part = np.zeros((TILE, TILE, 4), np.uint8)
            part[..., :3] = picture[py : py + TILE, px : px + TILE]
            part[..., 3] = 255
            edge(part, inside + bumps[py : py + TILE, px : px + TILE], falls)
            c.pixels[place * TILE : (place + 1) * TILE, corners * TILE : (corners + 1) * TILE] = part
    return c


def paint_where(part, where, color):
    part[where] = (*rgb(color), 255)


def bank(part, inside, falls):
    """Land above water: a band of earth on the side that faces us, and a little foam."""
    out = inside < 0.5
    paint_where(part, (inside >= 0.5) & (inside < 0.57), GRASS[3])
    part[out] = 0
    facing = out & (falls < -0.25)
    paint_where(part, facing & (inside > 0.02), WATER[0])
    paint_where(part, facing & (inside > 0.09), ROCK[4])
    paint_where(part, facing & (inside > 0.16), ROCK[3])
    paint_where(part, facing & (inside > 0.27), ROCK[2])
    paint_where(part, facing & (inside > 0.37), ROCK[1])
    paint_where(part, facing & (inside > 0.45), GRASS[4])
    other = out & (falls >= -0.25)
    paint_where(part, other & (inside > 0.33), WATER[1])
    paint_where(part, other & (inside > 0.42), ROCK[3])


def worn(tones):
    def edge(part, inside, falls):
        paint_where(part, inside < 0.6, tones[3] if tones is DIRT else tones[2])
        part[inside < 0.5] = 0
        paint_where(part, (inside >= 0.45) & (inside < 0.5), GRASS[4])

    return edge


def cliff_edge(part, inside, falls):
    part[inside < 0.5] = 0
    paint_where(part, (inside >= 0.44) & (inside < 0.54), ROCK[4])
    paint_where(part, (inside >= 0.34) & (inside < 0.44) & (falls < -0.25), GRASS[4])


def overhang(part, inside, falls):
    paint_where(part, inside < 0.62, HIGH[3])
    part[inside < 0.5] = 0
    paint_where(part, (inside >= 0.42) & (inside < 0.5), HIGH[4])
    paint_where(part, (inside >= 0.22) & (inside < 0.42) & (falls < -0.25), ROCK[4])


def water_sheet():
    """No edges to draw: 4 frames beside each other, 16 places down."""
    c = Canvas(TILE * 4, TILE * SPAN * SPAN)
    for frame in range(4):
        picture = water(frame / 4)
        for place in range(SPAN * SPAN):
            px, py = place % SPAN * TILE, place // SPAN * TILE
            c.pixels[place * TILE : (place + 1) * TILE, frame * TILE : (frame + 1) * TILE, :3] = picture[py : py + TILE, px : px + TILE]
    c.pixels[..., 3] = 255
    return c


def sheets():
    return {
        "academy/ground-water": water_sheet(),
        "academy/ground-grass": sheet(grass(GRASS, 3), bank, 0.07),
        "academy/ground-dirt": sheet(dirt(), worn(DIRT), 0.09),
        "academy/ground-paving": sheet(paving(), worn(PAVING), 0.03),
        "academy/ground-rock": sheet(rock(), cliff_edge, 0.08),
        "academy/ground-high": sheet(grass(HIGH, 9), overhang, 0.09),
    }
