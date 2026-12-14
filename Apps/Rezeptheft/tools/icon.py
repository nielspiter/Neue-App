"""App-Symbol Rezeptheft: aufgeschlagenes Heft auf Tomatenrot mit Basilikumblatt (eigenes Motiv)."""
from PIL import Image, ImageDraw
import sys
S = 1024
img = Image.new("RGB", (S, S), (194, 85, 58))
d = ImageDraw.Draw(img)
# sanfter Verlauf nach unten
for y in range(S):
    t = y / S
    d.line([(0, y), (S, y)], fill=(int(206 - 34 * t), int(96 - 26 * t), int(66 - 18 * t)))
paper = (251, 247, 240)
line = (214, 200, 180)
# zwei Seiten des Hefts
d.rounded_rectangle([170, 300, 506, 760], radius=40, fill=paper)
d.rounded_rectangle([518, 300, 854, 760], radius=40, fill=paper)
d.rectangle([490, 300, 534, 760], fill=(236, 228, 214))
for i in range(5):
    y = 400 + i * 70
    d.rounded_rectangle([230, y, 446, y + 16], radius=8, fill=line)
    d.rounded_rectangle([578, y, 794 - (60 if i == 4 else 0), y + 16], radius=8, fill=line)
# Basilikumblatt oben rechts
green = (63, 107, 74)
import math
# Blatt als Linse (zwei Bögen), schräg nach oben rechts, Stiel unten links
cx, cy, L, W, a = 735, 235, 250, 120, math.radians(-30)
pts = []
for i in range(61):
    t = -1 + 2 * i / 60
    pts.append((t * L / 2, (1 - t * t) * W / 2))
pts += [(x, -y) for x, y in reversed(pts)]
rot = [(cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)) for x, y in pts]
d.polygon(rot, fill=green)
x0, y0 = cx - L / 2 * math.cos(a), cy - L / 2 * math.sin(a)
x1, y1 = cx + L / 2 * math.cos(a), cy + L / 2 * math.sin(a)
d.line([(x0 - 30, y0 + 25), (x0, y0)], fill=green, width=14)
d.line([(x0, y0), (x1 - 20, y1 + 10)], fill=(120, 165, 128), width=8)
img.save(sys.argv[1])
