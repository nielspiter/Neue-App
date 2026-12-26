"""Zieht zwei Freisteller sauber nach, der Umriss bleibt der vorhandene:
- Strickpullover: Farben wieder wie im Foto (nicht aufgehellt), Kante knapp nach innen, kein heller Saum.
- Schraubenzieher: Der Schaft ist so breit wie im Foto, der Grat an der Seite ist weg.
Immer auf die Fassungen vor dem Nachziehen anwenden:
    python3 tools/freisteller.py <Ordner mit alten Freistellern> Resources
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent.parent / "Resources"


def item(plan, cutout):
    return next(i for i in json.loads((HERE / plan).read_text())["items"] if i.get("cutout") == cutout)


def crop(photo, thing, size):
    image = Image.open(HERE / photo).convert("RGB")
    w, h = image.size
    left, top = thing["left"] / 100 * w, thing["top"] / 100 * h
    area = (left, top, left + thing["width"] / 100 * w, top + thing["height"] / 100 * h)
    return image.resize(size, Image.LANCZOS, box=area)


def spread(rgb, alpha):
    """Farbe vom Inneren bis über die Kante ziehen, damit dort nichts vom Hintergrund steht."""
    known = alpha >= 250
    color = np.where(known[..., None], rgb, 0).astype(np.float32)
    count = known.astype(np.float32)
    for _ in range(12):
        near, total = np.zeros_like(color), np.zeros_like(count)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            near += np.roll(color, (dy, dx), (0, 1)); total += np.roll(count, (dy, dx), (0, 1))
        fresh = (count == 0) & (total > 0)
        color[fresh] = near[fresh] / total[fresh][:, None]
        count[fresh] = 1
    return np.where(count[..., None] > 0, color, rgb)


def save(rgb, alpha, path):
    out = np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8)
    out[alpha == 0] = 0
    Image.fromarray(out, "RGBA").save(path, optimize=True)


def sweater(source, target):
    old = Image.open(source / "ding-strick.png").convert("RGBA")
    photo = np.asarray(crop("demo-scan.jpg", item("DemoPlan.json", "ding-strick"), old.size))
    solid = old.getchannel("A").point(lambda a: 255 if a > 127 else 0)
    # Erst glätten (kleine Zacken weg), dann zwei Bildpunkte nach innen, dann weich.
    smooth = solid.filter(ImageFilter.GaussianBlur(2)).point(lambda a: 255 if a > 127 else 0)
    alpha = np.asarray(smooth.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(0.9)))
    save(spread(photo, np.asarray(smooth.filter(ImageFilter.MinFilter(9)))), alpha, target / "ding-strick.png")


# Schaft in Bildpunkten des Freistellers, unten zur Klinge hin schmaler.
SHAFT = [(155.0, 190.5), (50.0, 320.3), (51.5, 338.0), (60.0, 340.0), (66.0, 332.0), (170.5, 205.0)]
# Hier lag der alte, ausgefranste Schaft.
OLD_SHAFT = [(140, 194), (44, 306), (76, 332), (166, 212)]


def screwdriver(source, target):
    old = Image.open(source / "ding-schraubenzieher.png").convert("RGBA")
    photo = np.asarray(crop("demo-schublade-vorher.jpg", item("DemoDrawer.json", "ding-schraubenzieher"), old.size), dtype=np.float32)

    def area(points):
        big = Image.new("L", (old.width * 8, old.height * 8), 0)
        ImageDraw.Draw(big).polygon([(x * 8, y * 8) for x, y in points], fill=255)
        return np.asarray(big.resize(old.size, Image.BOX).filter(ImageFilter.GaussianBlur(0.6)))

    rgb, alpha = np.asarray(old)[..., :3].astype(np.float32), np.asarray(old.getchannel("A"))
    shaft, gone = area(SHAFT), area(OLD_SHAFT)
    # Der Griff (gelb) und die Klinge bleiben, wie sie sind.
    yellow = (rgb[..., 0] - rgb[..., 2] > 45) & (alpha > 0)
    kept = np.where((gone > 127) & ~yellow, 0, alpha)
    share = (shaft / 255 * ~yellow)[..., None]
    save(rgb * (1 - share) + photo * share, np.maximum(kept, shaft * ~yellow), target / "ding-schraubenzieher.png")


if __name__ == "__main__":
    sweater(Path(sys.argv[1]), Path(sys.argv[2]))
    screwdriver(Path(sys.argv[1]), Path(sys.argv[2]))
