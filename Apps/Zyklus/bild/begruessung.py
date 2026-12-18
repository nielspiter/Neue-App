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
    cx, cy, r, lw = w / 2, h * 0.90, h * 0.76, int(h * 0.075)
    rm = r - lw / 2  # Mitte des Strichs (PIL zeichnet die Breite nach innen)
    box = (cx - r, cy - r, cx + r, cy + r)
    # Halbkreis 180°..360° = genau ein Zyklus (Tag 1..29) wie der Bogen auf „Heute“; heute bei Tag/Länge.
    def ang(day): return 180 + 180 * day / 29
    def point(a, rad=rm):
        a = math.radians(a); return cx + rad * math.cos(a), cy + rad * math.sin(a)
    def disc(a, rad, col):
        x, y = point(a); d.ellipse((x - rad, y - rad, x + rad, y + rad), fill=hexrgb(col))
    def seg(a0, a1, col):
        # Bogenstück mit runden Enden (Blindtest v7: vorher eckiges Ende rechts).
        d.arc(box, a0, a1, fill=hexrgb(col), width=lw)
        disc(a0, lw / 2, col); disc(a1, lw / 2, col)
    seg(180, 360, track)
    seg(180, ang(5) - 1.2, "F2655A")                                # Periode, Tag 1–5
    seg(ang(10) + 1.2, ang(16) - 1.2, "3B8FE8")                     # fruchtbar
    # Rechtes Ende: rund und hohl mit Korallen-Rand = hier beginnt die nächste Periode (wie in der App).
    disc(360, lw / 2 + 2 * S, "F2655A"); disc(360, lw / 2 - 1.5 * S, bg)
    def dot(day, rad, col, ring=None):
        a = ang(day)
        if ring: disc(a, rad + ring[1], ring[0])
        disc(a, rad, col)
    dot(15.5, lw * 0.42, "1D5FAF" if bg == "FFFFFF" else "CFE6FD", (bg, lw * 0.12))  # Eisprung
    dot(21, lw * 0.55, today, (bg, lw * 0.18))                        # heute
    return im.resize((W, H), Image.LANCZOS)

draw("FFFFFF", "E6E7EB", "111114").save(os.path.join(OUT, "begruessung.png"))
draw("1C1C1E", "2C2D34", "F4F4F6").save(os.path.join(OUT, "begruessung-dunkel.png"))
json.dump({"images": [
    {"filename": "begruessung.png", "idiom": "universal"},
    {"filename": "begruessung-dunkel.png", "idiom": "universal", "appearances": [{"appearance": "luminosity", "value": "dark"}]}],
    "info": {"author": "xcode", "version": 1}}, open(os.path.join(OUT, "Contents.json"), "w"), indent=1)
print("ok")
