# Erzeugt das App-Symbol (Resources/Assets.xcassets/AppIcon.appiconset/icon.png): helle Bordkarte mit Abriss auf Kobaltblau.
# Aufruf: python3 icon_motif.py
from PIL import Image, ImageDraw
S = 1024
NAVY, PAPER, RED = (36, 89, 255), (255, 255, 255), (240, 72, 62)  # Grundstil „Höhenluft“
img = Image.new("RGB", (S, S), NAVY)
d = ImageDraw.Draw(img)
# Bordkarte (Papier) mit Abriss rechts
x0, y0, x1, y1 = 150, 300, 874, 724
d.rectangle([x0, y0, x1, y1], fill=PAPER)
cut = 690
for y in range(y0 + 20, y1 - 10, 34):
    d.rectangle([cut - 5, y, cut + 5, y + 16], fill=NAVY)
for cy in (y0, y1):
    d.ellipse([cut - 34, cy - 34, cut + 34, cy + 34], fill=NAVY)
# Klappziffer-Felder links (zwei Blöcke mit Mittelfuge)
for i in range(2):
    bx = 210 + i * 210
    d.rectangle([bx, 380, bx + 180, 640], fill=NAVY)
    d.rectangle([bx, 506, bx + 180, 514], fill=PAPER)
# Startbahn-Strich auf dem Abriss
d.rectangle([752, 380, 812, 640], fill=RED)
img.save("Resources/Assets.xcassets/AppIcon.appiconset/icon.png")
