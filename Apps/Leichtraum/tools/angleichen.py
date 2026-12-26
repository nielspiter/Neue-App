"""Gleicht Helligkeit und Farbton der beiden Zimmerecken an (Vorher und Nachher), damit Wand und Boden am Teiler nicht springen.

Rechnet nur einen sehr weichen Farbverlauf aus den Stellen, die auf beiden Fotos gleich sind (Wand, Boden, Heizung), und teilt ihn
auf beide Fotos auf. Inhalt und Dinge bleiben unverändert. Nur einmal anwenden, immer auf die Fassungen vor dem Angleichen:
    python3 tools/angleichen.py <alter Ordner> Resources
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

BEFORE, AFTER = "demo-scan.jpg", "demo-ecke-nachher.jpg"
# Flächen in Prozent des Fotos, auf denen vorher und nachher dasselbe zu sehen ist.
SAME = [
    [(36, 2), (63, 2), (69, 20), (69, 45), (67.5, 61), (52, 60.5), (49.5, 58), (49, 45), (46, 34), (36, 32)],   # Wand
    [(1, 44), (13, 43), (14, 59), (1, 63)],                                                                      # Heizung
    [(23.5, 2), (33, 2), (33.5, 32), (23, 34)],                                                                  # Vorhang
    [(9, 70), (17, 68), (17, 76), (13, 79)],                                                                     # Boden links
    [(45, 70), (53, 67), (54, 78), (56, 88), (72, 97.5), (30, 99), (17, 88), (22, 80), (44, 86), (49, 78)],      # Boden Mitte
    [(82, 97), (93, 91), (94, 99), (83, 99)],                                                                    # Boden rechts
]
SOFT = 45


def blur(field, radius):
    image = Image.fromarray(field.astype(np.float32), mode="F")
    small = image.resize((image.width // 4, image.height // 4), Image.BOX)
    for _ in range(3):
        small = Image.fromarray(box(np.asarray(small), max(1, int(radius / 4))), mode="F")
    return np.asarray(small.resize(image.size, Image.BILINEAR))


def box(a, r):
    for axis in (0, 1):
        pad = [(r + 1, r) if i == axis else (0, 0) for i in (0, 1)]
        total = np.cumsum(np.pad(a.astype(np.float64), pad, mode="edge"), axis=axis)
        size = total.shape[axis]
        a = (np.take(total, range(2 * r + 1, size), axis=axis) - np.take(total, range(0, size - 2 * r - 1), axis=axis)) / (2 * r + 1)
    return a.astype(np.float32)


def linear(image):
    return (np.asarray(image, dtype=np.float32) / 255) ** 2.2


def stored(values):
    return Image.fromarray((np.clip(values, 0, 1) ** (1 / 2.2) * 255 + 0.5).astype(np.uint8))


def main(source, target):
    before = Image.open(Path(source) / BEFORE).convert("RGB")
    after = Image.open(Path(source) / AFTER).convert("RGB")
    width, height = before.size
    mask = Image.new("L", before.size, 0)
    draw = ImageDraw.Draw(mask)
    for area in SAME:
        draw.polygon([(x / 100 * width, y / 100 * height) for x, y in area], fill=255)
    a, b = linear(before), linear(after)
    weight = np.asarray(mask, dtype=np.float32) / 255
    gain = np.zeros_like(a)
    for c in range(3):
        # Erst weich mitteln, dann vergleichen: Die Maserung des Bodens zählt nicht.
        near = np.maximum(blur(weight, 14), 1e-4)
        ratio = np.log((blur(a[..., c] * weight, 14) / near + 1e-3) / (blur(b[..., c] * weight, 14) / near + 1e-3))
        fine, wide = blur(weight, SOFT), blur(weight, 260)
        close = blur(ratio * weight, SOFT) / np.maximum(fine, 1e-4)
        far = blur(ratio * weight, 260) / np.maximum(wide, 1e-4)
        trust = np.clip(fine / 0.25, 0, 1)
        gain[..., c] = blur(close * trust + far * (1 - trust), 30)
    # Das Vorher-Foto hat den Farbstich, darum trägt es den größeren Teil des Farbtons; die Helligkeit teilen sich beide.
    light = gain.mean(axis=2, keepdims=True)
    tint = gain - light
    stored(a * np.exp(-0.5 * light - 0.75 * tint)).save(Path(target) / BEFORE, quality=90, subsampling=0)
    stored(b * np.exp(0.5 * light + 0.25 * tint)).save(Path(target) / AFTER, quality=90, subsampling=0)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
