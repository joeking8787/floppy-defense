#!/usr/bin/env python3
"""Makes the game's soft bell sounds. Run it again after changing a note: python3 tools/make_sounds.py"""

import math
import struct
import wave
from pathlib import Path

RATE = 32000
FOLDER = Path(__file__).parent.parent / "project/assets/audio"

A4, C5, E5, G5, C6, E6, G6 = 440.0, 523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0


def bell(note, seconds, warmth):
    """One struck bell. Higher warmth fades the shimmer sooner, like a wooden bar."""
    for i in range(int(RATE * seconds)):
        t = i / RATE
        attack = min(1, t / 0.006)
        fade = math.exp(-5.5 * t / seconds) * min(1, (seconds - t) / 0.02)
        shimmer = 0.35 * math.exp(-warmth * t) * math.sin(2 * math.pi * note * 2.76 * t)
        yield attack * fade * (math.sin(2 * math.pi * note * t) + shimmer)


def make(name, notes, loudness):
    """notes: (start in seconds, pitch, length, warmth)"""
    length = max(start + seconds for start, _, seconds, _ in notes)
    mix = [0.0] * (int(RATE * length) + 1)
    for start, pitch, seconds, warmth in notes:
        for i, value in enumerate(bell(pitch, seconds, warmth), int(start * RATE)):
            mix[i] += value
    peak = max(map(abs, mix))
    FOLDER.mkdir(parents=True, exist_ok=True)
    with wave.open(str(FOLDER / f"{name}.wav"), "wb") as out:
        out.setparams((1, 2, RATE, 0, "NONE", ""))
        out.writeframes(b"".join(struct.pack("<h", int(v / peak * loudness * 32767)) for v in mix))


make("place", [(0, C5, 0.35, 40)], 0.55)
make("sparkle", [(0, E6, 0.3, 14)], 0.3)
make("cleanse", [(0, C5, 0.8, 10), (0.11, E5, 0.8, 10), (0.22, G5, 0.8, 10), (0.33, C6, 1.1, 8)], 0.6)
make("welcome", [(0, G5, 0.5, 12), (0.12, E6, 0.9, 9)], 0.5)
make("scoop", [(0, C6, 0.25, 16), (0.06, E6, 0.25, 16), (0.12, G6, 0.5, 12)], 0.4)
make("dim", [(0, E5, 0.5, 30), (0.18, C5, 0.5, 30), (0.36, A4, 0.9, 30)], 0.45)
