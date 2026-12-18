#!/usr/bin/env python3
"""Zeichnet das Begrüßungsbild (Zyklus-Bogen, Markenzeichen der Startseite) hell und dunkel als PNG ins Asset-Paket.
Aufruf: python3 Apps/Zyklus/bild/begruessung.py"""
import math, os, json
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "Resources", "Assets.xcassets", "Begruessung.imageset")
os.makedirs(OUT, exist_ok=True)
W, H, S = 1080, 480, 3  # Endgröße, Überabtastung

def hexrgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def draw(bg, track, today):
    w, h = W * S, H * S
    im = Image.new("RGB", (w, h), hexrgb(bg))
    d = ImageDraw.Draw(im)
    cx, cy, r, lw = w / 2, h * 0.93, h * 0.78, int(h * 0.075)
    box = (cx - r, cy - r, cx + r, cy + r)
    # Halbkreis 180°..360° = Tag 1..29
    def ang(day): return 180 + 180 * (day - 1) / 28
    d.arc(box, 180, 360, fill=hexrgb(track), width=lw)
    d.arc(box, ang(1), ang(5), fill=hexrgb("F2655A"), width=lw)       # Periode
    d.arc(box, ang(10), ang(16), fill=hexrgb("3B8FE8"), width=lw)     # fruchtbar
    # Nächste Periode: hohles Stück mit Korallen-Rand wie auf „Heute“ (Blindtest v6: keine trübe Fläche im Dunkeln)
    d.arc(box, ang(27), 360, fill=hexrgb("F2655A"), width=lw)
    inner = 2 * S * 2
    d.arc((cx - r + inner, cy - r + inner, cx + r - inner, cy + r - inner), ang(27) + 0.6, 360 - 0.6, fill=hexrgb(bg), width=lw - 2 * inner)
    def dot(day, rad, col, ring=None):
        a = math.radians(ang(day)); x = cx + (r - lw / 2) * math.cos(a); y = cy + (r - lw / 2) * math.sin(a)
        if ring: d.ellipse((x - rad - ring[1], y - rad - ring[1], x + rad + ring[1], y + rad + ring[1]), fill=hexrgb(ring[0]))
        d.ellipse((x - rad, y - rad, x + rad, y + rad), fill=hexrgb(col))
    dot(14, lw * 0.42, "1D5FAF" if bg == "FFFFFF" else "CFE6FD", (bg, lw * 0.12))  # Eisprung (Blau statt Orange, Blindtest v6)
    dot(21, lw * 0.55, today, (bg, lw * 0.18))                        # heute
    return im.resize((W, H), Image.LANCZOS)

draw("FFFFFF", "E6E7EB", "111114").save(os.path.join(OUT, "begruessung.png"))
draw("1C1C1E", "2C2D34", "F4F4F6").save(os.path.join(OUT, "begruessung-dunkel.png"))
json.dump({"images": [
    {"filename": "begruessung.png", "idiom": "universal"},
    {"filename": "begruessung-dunkel.png", "idiom": "universal", "appearances": [{"appearance": "luminosity", "value": "dark"}]}],
    "info": {"author": "xcode", "version": 1}}, open(os.path.join(OUT, "Contents.json"), "w"), indent=1)
print("ok")
