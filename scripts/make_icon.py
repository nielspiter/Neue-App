#!/usr/bin/env python3
"""Erzeugt ein einfaches App-Symbol (1024x1024) mit Farbverlauf und Motiv.
Aufruf: make_icon.py <ziel.png> <farbe1> <farbe2> <motiv>
Motive: plate-up (Teller mit Pfeil), pot (Kochtopf mit Blatt) oder der Pfad zu einer
eigenen Motiv-Datei der App (Apps/<Name>/icon_motif.py mit einer Funktion draw(d, S, W))."""
import sys
from PIL import Image, ImageDraw, ImageFilter

out, c1, c2, motif = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
S = 1024
def rgb(h): return tuple(int(h.lstrip("#")[i:i+2], 16) for i in (0, 2, 4))
a, b = rgb(c1), rgb(c2)

img = Image.new("RGB", (S, S))
px = img.load()
for y in range(S):
    for x in range(S):
        t = (x + y) / (2 * S)
        px[x, y] = tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(layer)
W = (255, 255, 255, 255)
if motif == "plate-up":
    d.ellipse((182, 222, 842, 882), outline=W, width=56)
    d.ellipse((322, 362, 702, 742), fill=(255, 255, 255, 70))
    # Pfeil nach oben
    d.polygon([(512, 300), (680, 500), (570, 500), (570, 700), (454, 700), (454, 500), (344, 500)], fill=W)
elif motif == "pot":
    d.rounded_rectangle((232, 470, 792, 820), radius=90, fill=W)
    d.rounded_rectangle((182, 430, 842, 500), radius=35, fill=W)
    d.rounded_rectangle((452, 360, 572, 430), radius=30, fill=W)
    # Dampf
    for x in (382, 487, 592):
        d.rounded_rectangle((x, 190, x + 50, 320), radius=25, fill=(255, 255, 255, 200))
elif motif.endswith(".py"):
    # Eigenes Motiv einer App: Datei mit einer Funktion draw(d, S, W), z. B. Apps/<Name>/icon_motif.py.
    # d = ImageDraw-Zeichenfläche (1024x1024), S = 1024, W = Weiß. So muss diese Datei nicht geändert werden.
    import importlib.util
    spec = importlib.util.spec_from_file_location("icon_motif", motif)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.draw(d, S, W)
else:
    sys.exit("unbekanntes Motiv")

shadow = layer.filter(ImageFilter.GaussianBlur(18))
shadow_alpha = shadow.split()[3].point(lambda v: v * 0.25)
img.paste((0, 0, 0), (0, 14), shadow_alpha)
img.paste(layer, (0, 0), layer)
img.save(out)
print("Symbol gespeichert:", out)
