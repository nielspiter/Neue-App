#!/usr/bin/env python3
"""Zeichnet das Begrüßungsbild: die Blüte von „Heute“ (ein Blatt je Zyklustag), hell und dunkel, als PNG ins
Asset-Paket. Aufruf: python3 Apps/Zyklus/bild/begruessung.py

Maße und Farben wie `CycleFlower` in Sources/Views/Leicht.swift und `Palette` in Sources/Recipe.swift, dieselben Tage
wie das Beispiel auf „Heute“: 29 Tage, Periode Tag 1 bis 5, fruchtbar Tag 11 bis 17, heute Tag 24."""
import json, math, os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "Resources", "Assets.xcassets", "Begruessung.imageset")
os.makedirs(OUT, exist_ok=True)
W, H, S = 1080, 480, 3  # Endgröße, Überabtastung
DAYS, PERIOD, FERTILE, TODAY = 29, range(1, 6), range(11, 18), 24
# Maße in Punkten bei 296 pt voller Größe (CycleFlower).
CLEAR = (0, 0, 0, 0)  # durchsichtig: Das Bild passt auf jeden Grund
SIZE, OUTER, INNER, LONG_OUTER, LONG_INNER = 296, 126, 82, 146, 58


def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def petal(d, cx, cy, angle, inner, outer, width, color):
    """Blatt mit runden Enden; der Winkel läuft ab oben im Uhrzeigersinn."""
    if width <= 0: return
    ux, uy = math.sin(angle), -math.cos(angle)
    r = width / 2
    a, b = inner + r, outer - r
    p0, p1 = (cx + ux * a, cy + uy * a), (cx + ux * b, cy + uy * b)
    nx, ny = -uy * r, ux * r
    d.polygon([(p0[0] + nx, p0[1] + ny), (p1[0] + nx, p1[1] + ny), (p1[0] - nx, p1[1] - ny), (p0[0] - nx, p0[1] - ny)], fill=color)
    for x, y in (p0, p1): d.ellipse((x - r, y - r, x + r, y + r), fill=color)


def draw(plain, line, today, period, fertile):
    im = Image.new("RGBA", (W * S, H * S), CLEAR)
    d = ImageDraw.Draw(im)
    k = H * S * 0.98 / SIZE
    cx, cy = W * S / 2, H * S / 2
    width = min(8, 2 * math.pi * INNER / DAYS * 0.66)
    for day in range(1, DAYS + 1):
        angle = 2 * math.pi * (day - 1) / DAYS
        tone = period if day in PERIOD else fertile if day in FERTILE else None
        if day == TODAY:
            petal(d, cx, cy, angle, LONG_INNER * k, LONG_OUTER * k, width * 1.2 * k, rgb(today))
        elif day < TODAY:
            petal(d, cx, cy, angle, INNER * k, OUTER * k, width * k, rgb(tone or plain))
        else:
            petal(d, cx, cy, angle, INNER * k, OUTER * k, width * k, rgb(tone or line))
            e = 1.3 * k
            petal(d, cx, cy, angle, INNER * k + e, OUTER * k - e, width * k - 2 * e, CLEAR)
    # Vormultipliziert verkleinern, sonst bekämen die Ränder einen dunklen Saum.
    return im.convert("RGBa").resize((W, H), Image.LANCZOS).convert("RGBA")


draw("DDE1E8", "9AA3B0", "111114", "F2655A", "3B8FE8").save(os.path.join(OUT, "begruessung.png"), optimize=True)
draw("454853", "6A6E7A", "F4F4F6", "F2655A", "5AA8F5").save(os.path.join(OUT, "begruessung-dunkel.png"), optimize=True)
json.dump({"images": [
    {"filename": "begruessung.png", "idiom": "universal"},
    {"filename": "begruessung-dunkel.png", "idiom": "universal", "appearances": [{"appearance": "luminosity", "value": "dark"}]}],
    "info": {"author": "xcode", "version": 1}}, open(os.path.join(OUT, "Contents.json"), "w"), indent=1)
print("ok")
