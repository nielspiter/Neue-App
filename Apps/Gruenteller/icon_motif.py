"""App-Symbol-Motiv für Grünteller: Teller von oben mit großem Blatt, sechs Punkte als Ampel am Rand."""
import math


def draw(d, S, W):
    cx, cy = 512, 512
    # Tellerrand
    d.ellipse((182, 182, 842, 842), outline=W, width=46)
    # Blatt (zwei Kreisbögen als Linse, schräg)
    leaf = []
    for i in range(0, 181, 4):
        t = math.radians(i)
        leaf.append((cx - 175 + 350 * i / 180, cy + 175 - 350 * i / 180 - 150 * math.sin(t)))
    for i in range(180, -1, -4):
        t = math.radians(i)
        leaf.append((cx - 175 + 350 * i / 180 + 120 * math.sin(t) * 0.0, cy + 175 - 350 * i / 180 + 150 * math.sin(t)))
    d.polygon(leaf, fill=W)
    # Blattader in Akzentfarbe
    d.line((cx - 150, cy + 150, cx + 150, cy - 150), fill=(46, 125, 80, 255), width=18)
    # Sechs Punkte auf dem Rand
    for k in range(6):
        a = math.radians(-90 + 60 * k + 30)
        x, y = cx + 255 * math.cos(a), cy + 255 * math.sin(a)
        d.ellipse((x - 24, y - 24, x + 24, y + 24), fill=W)
