#!/usr/bin/env python3
"""Zeichnet das App-Symbol: ein Kleiderbügel aus einem einzigen roten Faden auf Weiß.
Aufruf im App-Ordner: python3 tools/icon.py (braucht Pillow)."""
from pathlib import Path
from PIL import Image, ImageDraw

SIZE, SCALE = 1024, 3
RED = (0xD9, 0x2B, 0x2B)
WIDTH = 50
# Ein Zug aus kubischen Bögen: Haken, linke Schulter, Steg, rechte Schulter.
START = (440, 296)
CURVES = [
    ((440, 206), (584, 206), (584, 300)),
    ((584, 372), (512, 366), (512, 440)),
    ((470, 468), (300, 566), (226, 612)),
    ((170, 648), (186, 706), (250, 706)),
    ((420, 706), (604, 706), (774, 706)),
    ((838, 706), (854, 648), (798, 612)),
    ((724, 566), (600, 494), (512, 440)),
]


def points(start, curves, steps=400):
    p0 = start
    for a, b, c in curves:
        for i in range(steps + 1):
            t = i / steps
            u = 1 - t
            yield tuple(u**3 * p0[k] + 3 * u * u * t * a[k] + 3 * u * t * t * b[k] + t**3 * c[k] for k in (0, 1))
        p0 = c


image = Image.new("RGB", (SIZE * SCALE, SIZE * SCALE), (255, 255, 255))
draw = ImageDraw.Draw(image)


def stroke(path, width):
    r = width * SCALE / 2
    for x, y in path:
        draw.ellipse((x * SCALE - r, y * SCALE - r, x * SCALE + r, y * SCALE + r), fill=RED)


stroke(points(START, CURVES), WIDTH)
target = Path(__file__).resolve().parent.parent / "Resources/Assets.xcassets/AppIcon.appiconset/icon.png"
image.resize((SIZE, SIZE), Image.LANCZOS).save(target)
print("Symbol gespeichert:", target.name)
