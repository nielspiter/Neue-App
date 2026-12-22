"""App-Symbol und Willkommensbild für Formwerk: dieselbe von Hand gezeichnete Körperlinie wie in Sources/ExampleBody.swift.

Aufruf im Ordner Apps/Formwerk: python3 icon_motif.py
Kein Foto, kein echter Mensch. Zwei Linien: früher (dünn) und heute (kräftig).
"""
import json
import math
import os
import re

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(HERE, "Resources", "Assets.xcassets")
ACCENT = (0x3D, 0x3D, 0xF5)


def anchors(shoulders=0.0, waist=0.0, arms=0.0):
    source = open(os.path.join(HERE, "Sources", "ExampleBody.swift"), encoding="utf-8").read()
    flat = []
    for name in ("rightSide", "leftSide"):
        block = re.search(name + r": \[Double\] = \[(.*?)\]", source, re.S).group(1)
        flat += [float(n) for n in block.replace("\n", " ").split(",") if n.strip()]
    points = []
    for x, y in zip(flat[::2], flat[1::2]):
        side, far = (1 if x > 0 else -1), abs(x)
        if 0.1 < y < 0.56:
            if y < 0.24:
                x += side * shoulders * min(1, (far - 0.05) / 0.06) if far > 0.05 else 0
            elif far >= 0.107:
                x += side * (shoulders + arms * (y - 0.24) / 0.3)
            else:
                x += side * (shoulders * max(0, 1 - (y - 0.24) / 0.08) + waist * math.exp(-((y - 0.385) / 0.065) ** 2))
        points.append((x, y))
    return points


def curve(points, steps=16):
    n, out = len(points), []
    for i in range(n):
        a, b, c, d = points[i - 1], points[i], points[(i + 1) % n], points[(i + 2) % n]
        for s in range(steps):
            t = s / steps
            out.append(tuple((2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                              + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) / 2 for k in (0, 1)))
    return out


def stroke(draw, points, width, colour):
    closed = points + points[:1]
    draw.line(closed, fill=colour, width=int(width), joint="curve")
    r = width / 2
    for x, y in closed:
        draw.ellipse((x - r, y - r, x + r, y + r), fill=colour)


def place(points, height, cx, top):
    return [(cx + x * height, top + y * height) for x, y in points]


def side(points, steps=24):
    """Offene weiche Kurve durch die Punkte (Enden werden gerade verlängert)."""
    first = tuple(2 * points[0][k] - points[1][k] for k in (0, 1))
    last = tuple(2 * points[-1][k] - points[-2][k] for k in (0, 1))
    whole = [first] + points + [last]
    return curve(whole, steps)[steps:-2 * steps]


def open_stroke(draw, points, width, colour):
    # Dicht gesetzte Kreise statt Linienstücken: keine Haarrisse an den Stößen.
    r = width / 2
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        n = max(1, int(math.hypot(x1 - x0, y1 - y0) / 6))
        for i in range(n + 1):
            x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
            draw.ellipse((x - r, y - r, x + r, y + r), fill=colour)


def icon():
    """Kopf und Rumpf bis zur Hüfte in zwei kräftigen Linien, die frühere Taille dünn daneben (auch in 60 Punkt lesbar)."""
    f, size = 4, 1024 * 4
    image = Image.new("RGB", (size, size), ACCENT)
    draw = ImageDraw.Draw(image)
    now = [(70, 392), (150, 408), (234, 432), (272, 494), (252, 578), (208, 664), (188, 742), (206, 822), (240, 896)]
    before = [(292, 586), (276, 660), (270, 730), (278, 800), (294, 862)]
    draw.ellipse(((512 - 104) * f, 118 * f, (512 + 104) * f, 326 * f), fill=(255, 255, 255))
    for direction in (-1, 1):
        spot = lambda points: [((512 + direction * x) * f, y * f) for x, y in points]
        open_stroke(draw, side(spot(before)), 22 * f, (0xB4, 0xB4, 0xFC))
        open_stroke(draw, side(spot(now)), 56 * f, (255, 255, 255))
    image.resize((1024, 1024), Image.LANCZOS).save(os.path.join(ASSETS, "AppIcon.appiconset", "icon.png"))


def welcome():
    f = 3
    w, h = 1080 * f, 560 * f
    folder = os.path.join(ASSETS, "WelcomeLines.imageset")
    os.makedirs(folder, exist_ok=True)
    looks = {"light": [(0xA8, 0xB0, 0xBF), (0x8A, 0x93, 0xA6), ACCENT], "dark": [(0x5C, 0x64, 0x76), (0x7D, 0x86, 0x99), (0x8C, 0x8C, 0xFF)]}
    for name, colours in looks.items():
        image = Image.new("RGBA", (w, h), colours[2] + (0,))
        draw = ImageDraw.Draw(image)
        lines = [(dict(waist=0.03, shoulders=-0.016, arms=0.05), 5), (dict(waist=0.016, shoulders=-0.008, arms=0.025), 5), (dict(shoulders=0.004), 9)]
        for (variation, width), colour in zip(lines, colours):
            stroke(draw, place(curve(anchors(**variation)), h * 1.62, w / 2, h * 0.05), width * f, colour + (255,))
        image.resize((1080, 560), Image.LANCZOS).save(os.path.join(folder, f"{name}.png"))
    images = [{"filename": "light.png", "idiom": "universal"},
              {"appearances": [{"appearance": "luminosity", "value": "dark"}], "filename": "dark.png", "idiom": "universal"}]
    json.dump({"images": images, "info": {"author": "xcode", "version": 1}}, open(os.path.join(folder, "Contents.json"), "w"), indent=1)


if __name__ == "__main__":
    icon()
    welcome()
