#!/usr/bin/env python3
"""Automatische Prüfung DESIGN_STANDARD §4: Hintergrund Weiß/kühles Grau, Akzent nicht aus verbotener Großflächen-Familie,
keine Serifen-Titel. Liest stile.json und prüft Pixel der PNGs (Ecke oben links = Hintergrund)."""
import json, os, colorsys
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__))
st = json.load(open(f"{H}/stile.json")); ok = True
SERIF = ("serif", "Bodoni", "Playfair", "Crimson", "Garamond", "Lora", "Merriweather", "Times")
def hx(h): h = h.lstrip("#"); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
for sid, s in st.items():
    for k in ("grund", "karte"):
        r, g, b = hx(s[k])
        hell = min(r, g, b) >= 0xF0; kuehl = b >= r  # kein warmes Off-White
        print(f"{sid:14} {k:6} {s[k]}  hell={hell} kühl/neutral={kuehl}"); ok &= hell and kuehl
    r, g, b = [x / 255 for x in hx(s["akzent"])]; hh, l, sat = colorsys.rgb_to_hls(r, g, b)
    braun = 15/360 < hh < 50/360 and l < .45  # Braun/Ocker
    print(f"{sid:14} akzent {s['akzent']} braun/ocker={braun}"); ok &= not braun
    serif = any(x.lower() in (s["schrift"] + s["zahl"]).lower() for x in SERIF); print(f"{sid:14} schrift {s['schrift']} serif={serif}"); ok &= not serif
    for f in sorted(os.listdir(f"{H}/png")):
        if f.startswith(sid):
            px = Image.open(f"{H}/png/{f}").convert("RGB").getpixel((4, 120))
            if min(px) < 0xEE: print("  Hintergrund zu dunkel:", f, px); ok = False
print("ERGEBNIS:", "bestanden" if ok else "NICHT bestanden")
