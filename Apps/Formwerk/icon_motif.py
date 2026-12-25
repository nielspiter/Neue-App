"""App-Symbol für Formwerk: von Hand gezeichnete Körperseiten. Die Figur in der App zeichnet Sources/ExampleBody.swift.

Aufruf im Ordner Apps/Formwerk: python3 icon_motif.py
Kein Foto, kein echter Mensch. Zwei Linien: früher (dünn) und heute (kräftig).
"""
import math
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(HERE, "Resources", "Assets.xcassets")
ACCENT = (0x3D, 0x3D, 0xF5)


def curve(points, steps=16):
    n, out = len(points), []
    for i in range(n):
        a, b, c, d = points[i - 1], points[i], points[(i + 1) % n], points[(i + 2) % n]
        for s in range(steps):
            t = s / steps
            out.append(tuple((2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                              + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) / 2 for k in (0, 1)))
    return out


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


if __name__ == "__main__":
    icon()
