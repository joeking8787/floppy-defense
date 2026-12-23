"""A tiny pixel art kit: hard-edged shapes shaded with a few hand-picked tones, lit from the top left."""

import math

import numpy as np
from PIL import Image


def rgb(color):
    return tuple(int(color[i : i + 2], 16) for i in (0, 2, 4))


class Canvas:
    def __init__(self, width, height):
        self.width, self.height = width, height
        self.pixels = np.zeros((height, width, 4), np.uint8)

    # Masks: which pixels a shape covers. A pixel counts when at least half of it is inside.

    def _cover(self, box, inside):
        """Tests 16 points in each pixel, only within the box (left, top, right, bottom) the shape can reach."""
        mask = np.zeros((self.height, self.width), bool)
        x1, y1 = max(0, math.floor(box[0])), max(0, math.floor(box[1]))
        x2, y2 = min(self.width, math.ceil(box[2])), min(self.height, math.ceil(box[3]))
        if x1 < x2 and y1 < y2:
            ys, xs = np.mgrid[y1 * 4 : y2 * 4, x1 * 4 : x2 * 4]
            covered = inside((xs + 0.5) / 4, (ys + 0.5) / 4)
            mask[y1:y2, x1:x2] = covered.reshape(y2 - y1, 4, x2 - x1, 4).mean((1, 3)) >= 0.5
        return mask

    def oval(self, cx, cy, rx, ry, turn=0):
        def inside(x, y):
            u, v = self._turned(x - cx, y - cy, turn)
            return (u / rx) ** 2 + (v / ry) ** 2 <= 1

        reach = max(rx, ry)
        return self._cover((cx - reach, cy - reach, cx + reach, cy + reach), inside)

    def shape(self, *points):
        def inside(x, y):
            result = np.zeros(x.shape, bool)
            for (x1, y1), (x2, y2) in zip(points, points[1:] + points[:1]):
                if y1 != y2:
                    result ^= ((y1 > y) != (y2 > y)) & (x < (x2 - x1) * (y - y1) / (y2 - y1) + x1)
            return result

        xs, ys = zip(*points)
        return self._cover((min(xs), min(ys), max(xs), max(ys)), inside)

    @staticmethod
    def _turned(x, y, degrees):
        a = np.radians(degrees)
        return x * np.cos(a) + y * np.sin(a), y * np.cos(a) - x * np.sin(a)

    # Painting

    def fill(self, mask, color):
        self.pixels[mask] = (*rgb(color), 255)

    def shade(self, mask, tones, bias=0.0):
        """Rounds a shape off with tones running from light to dark."""
        if not mask.any():
            return
        ys, xs = np.nonzero(mask)
        cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
        rx, ry = max(1, (np.ptp(xs) + 1) / 2), max(1, (np.ptp(ys) + 1) / 2)
        # Distance from a highlight up and to the left, so the bands curve around the shape.
        far = np.hypot((xs - cx) / rx + 0.42, (ys - cy) / ry + 0.55) - bias
        steps = {1: [], 2: [0.95], 3: [0.5, 1.12], 4: [0.42, 0.98, 1.4]}[len(tones)]
        level = sum(((far > step).astype(int) for step in steps), np.zeros(len(xs), int))
        self.pixels[ys, xs] = [(*rgb(tones[i]), 255) for i in level]

    def part(self, mask, tones, edge=None, bias=0.0):
        """A shaded shape with its own dark edge, so it stands out from what is behind it."""
        if edge:
            self.fill(grow(mask) & ~mask & (self.pixels[..., 3] > 0), edge)
        self.shade(mask, tones, bias)

    def dot(self, x, y, color):
        if 0 <= x < self.width and 0 <= y < self.height:
            self.pixels[int(y), int(x)] = (*rgb(color), 255)

    def dots(self, points, color):
        for x, y in points:
            self.dot(x, y, color)

    def line(self, points, color):
        for (x1, y1), (x2, y2) in zip(points, points[1:]):
            count = max(abs(x2 - x1), abs(y2 - y1), 1)
            for i in range(int(count) + 1):
                self.dot(round(x1 + (x2 - x1) * i / count), round(y1 + (y2 - y1) * i / count), color)

    def art(self, x, y, rows, colors):
        """Pixels typed out by hand: each letter is a colour, a space or a dot is left alone."""
        for dy, row in enumerate(rows):
            for dx, letter in enumerate(row):
                if letter in colors:
                    self.dot(x + dx, y + dy, colors[letter])

    def outline(self, color):
        solid = self.pixels[..., 3] > 0
        self.fill(grow(solid) & ~solid, color)

    def paste(self, other, x, y):
        x1, y1 = max(0, x), max(0, y)
        x2, y2 = min(self.width, x + other.width), min(self.height, y + other.height)
        if x1 < x2 and y1 < y2:
            source = other.pixels[y1 - y : y2 - y, x1 - x : x2 - x]
            solid = source[..., 3] > 0
            self.pixels[y1:y2, x1:x2][solid] = source[solid]

    def image(self, zoom=1):
        picture = Image.fromarray(self.pixels, "RGBA")
        return picture.resize((self.width * zoom, self.height * zoom), Image.NEAREST)


def grow(mask):
    padded = np.pad(mask, 1)
    return (padded[:-2, 1:-1] | padded[2:, 1:-1] | padded[1:-1, :-2] | padded[1:-1, 2:]) | mask


def strip(frames):
    """Animation frames side by side in one picture."""
    whole = Canvas(sum(frame.width for frame in frames), frames[0].height)
    x = 0
    for frame in frames:
        whole.paste(frame, x, 0)
        x += frame.width
    return whole
