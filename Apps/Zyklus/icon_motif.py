"""Motiv des App-Symbols: Zyklus als Ring aus Tagespunkten (Signatur der Startseite), Periode hell, ein Tag hervorgehoben."""
import math


def draw(d, S, W):
    n, r = 28, 300
    cx = cy = S / 2
    for i in range(n):
        a = -math.pi / 2 + 2 * math.pi * i / n
        x, y = cx + r * math.cos(a), cy + r * math.sin(a)
        if i < 5:
            rad, col = 34, W
        elif 10 <= i <= 15:
            rad, col = 26, (190, 230, 222, 255)
        else:
            rad, col = 20, (255, 255, 255, 120)
        d.ellipse((x - rad, y - rad, x + rad, y + rad), fill=col)
    # heute
    a = -math.pi / 2 + 2 * math.pi * 21 / n
    x, y = cx + r * math.cos(a), cy + r * math.sin(a)
    d.ellipse((x - 52, y - 52, x + 52, y + 52), outline=W, width=16)
    d.ellipse((cx - 110, cy - 110, cx + 110, cy + 110), fill=(255, 255, 255, 60))
