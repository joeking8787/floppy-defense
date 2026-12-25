#!/usr/bin/env python3
"""Makes the game's soft bell sounds. Run it again after changing a note: python3 tools/make_sounds.py"""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 32000
FOLDER = Path(__file__).parent.parent / "project/assets/audio"

A3, C4, A4, C5, E5, G5, C6, E6, G6 = 220.0, 261.63, 440.0, 523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0


def bell(note, seconds, warmth):
    """One struck bell. Higher warmth fades the shimmer sooner, like a wooden bar."""
    for i in range(int(RATE * seconds)):
        t = i / RATE
        attack = min(1, t / 0.006)
        fade = math.exp(-5.5 * t / seconds) * min(1, (seconds - t) / 0.02)
        shimmer = 0.35 * math.exp(-warmth * t) * math.sin(2 * math.pi * note * 2.76 * t)
        yield attack * fade * (math.sin(2 * math.pi * note * t) + shimmer)


def rustle(seconds, softness, seed=1):
    """Sand pouring: noise with the hiss taken off. Higher softness is duller."""
    rng, level = random.Random(seed), 0.0
    for i in range(int(RATE * seconds)):
        t = i / RATE
        level += (rng.uniform(-1, 1) - level) / softness
        yield level * min(1, t / 0.01) * (1 - t / seconds) ** 1.6 * (0.7 + 0.3 * math.sin(t * 90))


def growl(low, high, seconds):
    """A round, friendly rumble that rises and falls."""
    phase = 0.0
    for i in range(int(RATE * seconds)):
        t = i / RATE / seconds
        phase += 2 * math.pi * (low + (high - low) * math.sin(math.pi * t)) / RATE
        wave_shape = sum(math.sin(phase * n) / n for n in range(1, 7))
        yield wave_shape * math.sin(math.pi * t) ** 0.7 * (0.75 + 0.25 * math.sin(i / RATE * 2 * math.pi * 23))


def whoosh(seconds, seed=7):
    """Air rushing past: noise that opens up and closes again."""
    rng, level, slow = random.Random(seed), 0.0, 0.0
    for i in range(int(RATE * seconds)):
        t = i / RATE / seconds
        level += (rng.uniform(-1, 1) - level) * (0.05 + 0.4 * math.sin(math.pi * t) ** 2)
        slow += (level - slow) * 0.04
        yield (level - slow) * math.sin(math.pi * t ** 0.7) ** 2


def thump(high, low, seconds):
    """A soft drum: a round note that drops as it fades."""
    phase = 0.0
    for i in range(int(RATE * seconds)):
        t = i / RATE
        phase += 2 * math.pi * (low + (high - low) * math.exp(-t * 28)) / RATE
        yield math.sin(phase) * min(1, t / 0.002) * math.exp(-5 * t / seconds) * min(1, (seconds - t) / 0.02)


def make(name, notes, loudness):
    """notes: (start in seconds, pitch, length, warmth)"""
    mix_down(name, [(start, bell(pitch, seconds, warmth)) for start, pitch, seconds, warmth in notes], loudness)


def mix_down(name, layers, loudness):
    layers = [(int(start * RATE), list(sound)) for start, sound in layers]
    mix = [0.0] * (max(start + len(sound) for start, sound in layers) + 1)
    for start, sound in layers:
        for i, value in enumerate(sound, start):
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
make("egg", [(0, G5, 0.3, 14), (0.09, C6, 0.3, 14), (0.18, G6, 0.8, 9)], 0.5)
make("horn", [(0, C4, 0.35, 40), (0, C5, 0.35, 40), (0.22, G5, 0.35, 40), (0.44, C6, 0.8, 30)], 0.55)
make("word", [(i * 0.05, note, 1.4, 6) for i, note in enumerate((C5, E5, G5, C6, E6, G6))], 0.6)
make("weather", [(i * 0.13, note, 1.6, 5) for i, note in enumerate((G6, E6, C6, G5, C6, E6))], 0.45)
make("shimmer", [(i * 0.07, note, 0.9, 7) for i, note in enumerate((G5, C6, E6, G6, 2093.0))], 0.5)
make("over", [(0, G5, 0.6, 30), (0.3, E5, 0.6, 30), (0.6, C5, 0.6, 30), (0.9, A4, 0.6, 30), (0.9, A3, 1.4, 30)], 0.5)
make("sent", [(0, G5, 0.4, 16), (0.1, C6, 0.4, 16), (0.2, E6, 0.4, 16), (0.32, G6, 0.9, 9), (0.42, 2093.0, 0.9, 9)], 0.5)
make("built", [(0, C4, 0.18, 60), (0.16, C4, 0.18, 60), (0.36, C5, 1.2, 8), (0.36, E5, 1.2, 8), (0.36, G5, 1.2, 8), (0.62, C6, 1.4, 6)], 0.6)
mix_down("crumble", [(0, rustle(0.7, 5)), (0.02, (v * 0.25 for v in bell(C5, 0.25, 40)))], 0.5)
mix_down("roar", [(0, growl(70, 150, 1.3)), (0, (v * 1.5 for v in rustle(1.3, 14, 3)))], 0.6)
mix_down("throw", [(0, whoosh(0.2)), (0.1, (v * 0.12 for v in bell(G6, 0.2, 20)))], 0.45)
mix_down("hit", [(0, thump(260, 95, 0.22)), (0, (v * 0.8 for v in rustle(0.16, 3, 5))), (0.01, (v * 0.22 for v in bell(E6, 0.3, 14)))], 0.6)
mix_down("boom", [(0, thump(170, 48, 0.9)), (0, (v * 1.1 for v in rustle(0.8, 9, 11))), (0.03, (v * 0.16 for v in bell(C6, 1.0, 8)))], 0.75)
