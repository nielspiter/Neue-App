#!/usr/bin/env python3
"""Zeichnet das Begrüßungsbild "welcome_label" für Spurenfrei: ein angestrichenes Etikett wie im Prüfbericht
(Fließtext grau, Treffer auf rotem Balken mit weißer Schrift, Spuren auf gelbem Balken). 3x-Auflösung."""
import sys
from PIL import Image, ImageDraw, ImageFont

out = sys.argv[1]
W, H = 1080, 570
SCALE = 3
# Grund = Palette.surface (#F6F7F9), kühl wie die App, kein Warmstich (Design-Prüfung D13).
img = Image.new("RGB", (W, H), (0xF6, 0xF7, 0xF9))
d = ImageDraw.Draw(img)

reg = ImageFont.truetype("/usr/share/fonts/opentype/inter/Inter-Regular.otf", 15 * SCALE)
semi = ImageFont.truetype("/usr/share/fonts/opentype/inter/Inter-SemiBold.otf", 15 * SCALE)
small = ImageFont.truetype("/usr/share/fonts/opentype/inter/Inter-SemiBold.otf", 10 * SCALE)

REST = (0x6B, 0x70, 0x80)
INK = (0x15, 0x15, 0x1B)
RED = (0xC8, 0x1E, 0x2C)
YELLOW = (0xF2, 0xB7, 0x05)

# (Text, Status) – wie im Prüfbericht: der Balken umfasst nur das Wort, Satzzeichen und Leerzeichen stehen
# unmarkiert daneben (D12).
ingredients = [
    ("Haferflocken ", None), ("(52 %), ", None), ("Dinkelflakes, ", None), ("Zucker, ", None),
    ("Haselnüsse", "red"), (" (8 %), ", None), ("Fruchtmischung ", None), ("(Erdbeere, ", None),
    ("Kiwi", "red"), (", Himbeere), ", None), ("Honig, ", None), ("Speisesalz", None),
]
traces = [("Kann ", None), ("Spuren ", None), ("von ", None), ("Erdnüssen", "yellow"), (" enthalten.", None)]

MARGIN_X = 78
LINE_H = 25 * SCALE
PAD_Y = 3 * SCALE
PAD_X = 3 * SCALE
RADIUS = 3 * SCALE


def layout(words, y):
    x = MARGIN_X
    placed = []
    for text, status in words:
        font = semi if status else reg
        w = d.textlength(text, font=font)
        pad = PAD_X if status else 0
        if x + w + 2 * pad > W - MARGIN_X and x > MARGIN_X:
            x = MARGIN_X
            y += LINE_H
        placed.append((x + pad, y, text, status, font, w))
        x += w + 2 * pad
    return placed, y + LINE_H


def draw(placed):
    for x, y, text, status, font, w in placed:
        if status:
            fill = RED if status == "red" else YELLOW
            top, bottom = font.getbbox("Hgä")[1], font.getbbox("Hgä")[3]
            d.rounded_rectangle([x - PAD_X, y + top - PAD_Y, x + w + PAD_X, y + bottom + PAD_Y], radius=RADIUS, fill=fill)
            d.text((x, y), text, font=font, fill=(255, 255, 255) if status == "red" else INK)
        else:
            d.text((x, y), text, font=font, fill=REST)


label_y = 60
d.text((MARGIN_X, label_y), "Zutaten", font=small, fill=REST)
first, y = layout(ingredients, label_y + 22 * SCALE)
second, _ = layout(traces, y + 6 * SCALE)
draw(first)
draw(second)
img.save(out, "PNG", optimize=True)
print(out, img.size)
