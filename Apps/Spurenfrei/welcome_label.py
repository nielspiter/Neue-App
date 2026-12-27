#!/usr/bin/env python3
"""Zeichnet das Begrüßungsbild "welcome_label" für Spurenfrei im Stil "Beleg" (Lauf 5): ein weißer Prüfbeleg mit
Zackenkante auf kühlgrauem Grund, Kopf in Monoschrift, die Zutatenliste in Tinte. Treffer mit rosa Textmarker und
rotem Unterstrich, die Spur rot gestrichelt unterstrichen (wie bei schwerer Allergie im Prüfbericht). 3x-Auflösung."""
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

out = sys.argv[1]
W, H = 1080, 570
S = 3  # 3x

GROUND = (0xF4, 0xF6, 0xF8)
PAPER = (0xFF, 0xFF, 0xFF)
INK = (0x11, 0x14, 0x18)
MONO = (0x6B, 0x77, 0x85)
DOTS = (0xC3, 0xCA, 0xD2)
HIT_FILL = (0xFB, 0xD5, 0xD8)
HIT_LINE = (0xC4, 0x16, 0x1C)

INTER = "/usr/share/fonts/opentype/inter/"
reg = ImageFont.truetype(INTER + "Inter-Regular.otf", 13 * S)
bold = ImageFont.truetype(INTER + "Inter-Bold.otf", 13 * S)
mono = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", 10 * S)

img = Image.new("RGB", (W, H), GROUND)

# Papier mit Zackenkante unten (6 pt Schritt, 4 pt hoch) und feinem Schatten (1 pt, Blur 3, 6 %).
PX0, PX1, PY0, PY1 = 18 * S, W - 18 * S, 12 * S, H - 10 * S
TOOTH_W, TOOTH_H = 6 * S, 4 * S


def paper_polygon(dx=0, dy=0):
    pts = [(PX0 + dx, PY0 + dy), (PX1 + dx, PY0 + dy), (PX1 + dx, PY1 - TOOTH_H + dy)]
    x, down = PX1, True
    while x > PX0:
        x = max(PX0, x - TOOTH_W // 2)
        pts.append((x + dx, (PY1 if down else PY1 - TOOTH_H) + dy))
        down = not down
    pts.append((PX0 + dx, PY1 - TOOTH_H + dy))
    return pts


shadow = Image.new("L", (W, H), 0)
ImageDraw.Draw(shadow).polygon(paper_polygon(0, 1 * S), fill=int(255 * 0.06))
shadow = shadow.filter(ImageFilter.GaussianBlur(3 * S))
img.paste((0, 0, 0), (0, 0), shadow)
d = ImageDraw.Draw(img)
d.polygon(paper_polygon(), fill=PAPER)

LEFT, RIGHT = PX0 + 20 * S, PX1 - 20 * S


def dotted(y):
    x = LEFT
    while x < RIGHT:
        d.ellipse([x, y, x + 1.5 * S, y + 1.5 * S], fill=DOTS)
        x += 4 * S


# Kopf in Monoschrift.
y = PY0 + 14 * S
d.text((LEFT, y), "Spurenfrei · Prüfbeleg", font=mono, fill=MONO)
right = "Nr. 0001"
d.text((RIGHT - d.textlength(right, font=mono), y), right, font=mono, fill=MONO)
y += 22 * S
dotted(y)
y += 12 * S

# (Text, Markierung) – die Markierung umfasst nur das Wort, Satzzeichen stehen daneben (D12).
words = [
    ("Zutaten: ", "label"), ("Haferflocken ", None), ("(52 %), ", None), ("Dinkelflakes, ", None), ("Zucker, ", None),
    ("Haselnüsse", "hit"), (" (8 %), ", None), ("Fruchtmischung ", None), ("(Erdbeere, ", None),
    ("Kiwi", "hit"), (", Himbeere), ", None), ("Honig, ", None), ("Speisesalz.", None),
]
traces = [("Kann ", None), ("Spuren ", None), ("von ", None), ("Erdnüssen", "trace"), (" enthalten.", None)]

LINE_H = 21 * S
PAD_X = 3 * S


def layout(items, y):
    x = LEFT
    placed = []
    for i, (text, kind) in enumerate(items):
        font = bold if kind else reg
        w = d.textlength(text, font=font)
        pad = PAD_X if kind in ("hit", "trace") else 0
        # Ein Satzzeichen direkt nach der Markierung bleibt mit ihr auf derselben Zeile.
        follow = 0
        if i + 1 < len(items):
            nxt = items[i + 1][0]
            lead = nxt[: len(nxt) - len(nxt.lstrip(",.)"))]
            follow = d.textlength(lead, font=reg)
        if text[:1] in ",.)" and placed:
            follow = -10 ** 6  # nie vor einem Satzzeichen umbrechen
        if x + w + 2 * pad + max(follow, 0) > RIGHT and x > LEFT and follow > -1:
            x = LEFT
            y += LINE_H
        placed.append((x + pad, y, text, kind, font, w))
        x += w + 2 * pad
    return placed, y + LINE_H


def draw(placed):
    top, bottom = bold.getbbox("Hgä")[1], bold.getbbox("Hgä")[3]
    for x, y, text, kind, font, w in placed:
        y0, y1 = y + top - 2 * S, y + bottom + 2 * S
        if kind == "hit":
            d.rounded_rectangle([x - PAD_X, y0, x + w + PAD_X, y1], radius=3 * S, fill=HIT_FILL)
            d.rectangle([x - PAD_X, y1 - 2 * S, x + w + PAD_X, y1], fill=HIT_LINE)
        elif kind == "trace":
            dx = x - PAD_X
            while dx < x + w + PAD_X:
                d.rectangle([dx, y1 - 2 * S, min(dx + 4 * S, x + w + PAD_X), y1], fill=HIT_LINE)
                dx += 7 * S
        d.text((x, y), text, font=font, fill=INK)


first, y = layout(words, y)
second, y = layout(traces, y + 4 * S)
draw(first)
draw(second)
img.save(out, "PNG", optimize=True)
print(out, img.size, "Textende", y, "Papierende", PY1 - TOOTH_H)
