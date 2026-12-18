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

def draw(bg, track, today, period, fertile, ovul):
    """Farben wie `Palette` in Sources/Recipe.swift (hell bzw. dunkel)."""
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
    seg(180, ang(5) - 1.2, period)                                  # Periode, Tag 1–5 (Ringelblumen-Orange)
    seg(ang(10) + 1.2, ang(16) - 1.2, fertile)                      # fruchtbar
    # Rechtes Ende: rund und hohl mit orangem Rand = hier beginnt die nächste Periode (wie in der App).
    disc(360, lw / 2 + 2 * S, period); disc(360, lw / 2 - 1.5 * S, bg)
    # Eisprung als Raute wie in der App, im Kalender und in der Legende (Blindtest v9: vorher ein Punkt).
    def diamond(day, rad, col):
        x, y = point(ang(day))
        d.polygon([(x, y - rad), (x + rad, y), (x, y + rad), (x - rad, y)], fill=hexrgb(col))
    diamond(15.5, lw * 0.62 + lw * 0.16, bg)
    diamond(15.5, lw * 0.62, ovul)
    # Heute als Strich quer über den Bogen wie in der App (Blindtest v9: vorher ein Punkt, dunkel weiß wie der Eisprung).
    a = ang(21)
    def tick(width, col, extra):
        x0, y0 = point(a, rm - lw / 2 - extra); x1, y1 = point(a, rm + lw / 2 + extra)
        d.line((x0, y0, x1, y1), fill=hexrgb(col), width=int(width))
        for x, y in ((x0, y0), (x1, y1)):
            d.ellipse((x - width / 2, y - width / 2, x + width / 2, y + width / 2), fill=hexrgb(col))
    tick(lw * 0.42, bg, lw * 0.32)
    tick(lw * 0.20, today, lw * 0.32)
    return im.resize((W, H), Image.LANCZOS)

draw("FFFFFF", "E6E7EB", "111114", "E8731C", "3B8FE8", "1D5FAF").save(os.path.join(OUT, "begruessung.png"))
draw("1C1C1E", "2C2D34", "F4F4F6", "F07F2A", "5AA8F5", "8CC4FA").save(os.path.join(OUT, "begruessung-dunkel.png"))
json.dump({"images": [
    {"filename": "begruessung.png", "idiom": "universal"},
    {"filename": "begruessung-dunkel.png", "idiom": "universal", "appearances": [{"appearance": "luminosity", "value": "dark"}]}],
    "info": {"author": "xcode", "version": 1}}, open(os.path.join(OUT, "Contents.json"), "w"), indent=1)
print("ok")
