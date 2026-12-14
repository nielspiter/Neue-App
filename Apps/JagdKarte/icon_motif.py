"""App-Symbol-Motiv für Jagd-Karte: Hochsitz in einer gestrichelten Reviergrenze."""
import math


def draw(d, S, W):
    rust = (26, 37, 80, 255)  # Tintenblau (Grundstil Drückjagd-Signal)
    # Gestrichelte Reviergrenze als Kreis
    cx, cy, r = 512, 520, 330
    for i in range(24):
        a0 = i * 2 * math.pi / 24
        a1 = a0 + 2 * math.pi / 48
        d.arc((cx - r, cy - r, cx + r, cy + r), start=math.degrees(a0), end=math.degrees(a1), fill=W, width=26)
    # Hochsitz: Kanzel mit Dach, zwei Leiterholme, Sprossen
    d.polygon([(380, 330), (512, 250), (644, 330)], fill=W)            # Dach
    d.rounded_rectangle((400, 330, 624, 470), radius=14, fill=W)        # Kanzel
    d.rounded_rectangle((440, 370, 584, 420), radius=8, fill=rust)      # Sehschlitz
    d.polygon([(430, 470), (466, 470), (420, 760), (384, 760)], fill=W)  # linker Holm
    d.polygon([(558, 470), (594, 470), (640, 760), (604, 760)], fill=W)  # rechter Holm
    for y in (540, 610, 680):
        d.rounded_rectangle((420, y, 604, y + 18), radius=6, fill=W)
