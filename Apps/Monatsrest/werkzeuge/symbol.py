# App-Symbol (1024 px) im Stil „Überweisungsträger“. Aufruf: python3 werkzeuge/symbol.py <icon.png> <RedditMono-Bold.ttf>
from PIL import Image, ImageDraw, ImageFont
import sys
S = 1024
out, mono = sys.argv[1], sys.argv[2]
OR = (224, 82, 31); INK = (22, 21, 20); HAIR = (243, 194, 172); TINT = (255, 243, 236)
img = Image.new("RGB", (S, S), (255, 255, 255))
d = ImageDraw.Draw(img)
# Formular-Kopf: dicke Linie oben
d.rectangle([0, 0, S, 120], fill=OR)
# Ziffern-Kästchen „46,5“
font = ImageFont.truetype(mono, 300)
boxes = ["4", "6"]
x = 132; y = 220; w = 170; h = 260
for ch in boxes:
    if ch == ",":
        d.text((x + 6, y + h - 40), ",", font=font, fill=INK, anchor="ls")
        x += 70
        continue
    d.rectangle([x, y, x + w, y + h], fill=(255, 255, 255), outline=OR, width=14)
    d.text((x + w / 2, y + h / 2 + 8), ch, font=font, fill=INK, anchor="mm")
    x += w + 24
# Tagesstreifen
base = 880; top = 600
heights = [0.35, 0.8, 0.5, 1.0, 0.3, 0.6, 0.45]
bw = 76; gap = 30; x = 132
for i, hgt in enumerate(heights):
    d.rectangle([x, top, x + bw, base], fill=TINT)
    color = INK if hgt >= 1.0 else OR
    d.rectangle([x, base - (base - top) * hgt, x + bw, base], fill=color)
    x += bw + gap
# Planlinie gestrichelt
y = top + (base - top) * 0.45
xx = 110
while xx < S - 110:
    d.line([xx, y, xx + 26, y], fill=INK, width=8)
    xx += 44
d.line([110, base + 6, S - 110, base + 6], fill=OR, width=10)
img.save(out)
