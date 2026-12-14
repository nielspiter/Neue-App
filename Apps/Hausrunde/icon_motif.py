"""App-Symbol Hausrunde (Grundstil „Startnummer“): weiße Startnummer mit Tuschekante und vier Nadellöchern,
darauf die eigene Runde als geschlossene Linie, Startpunkt als Reflexgelb-Fahne. Hintergrund Startblock-Blau."""
import math

INK = (11, 12, 15, 255)
YELLOW = (228, 255, 46, 255)
BLUE = (36, 51, 232, 255)


def draw(d, S, W):
    # Startnummer (leicht gedreht wirkt verspielt; bewusst gerade wie geheftet)
    x0, y0, x1, y1 = 150, 230, 874, 800
    d.rectangle((x0, y0, x1, y1), fill=W, outline=INK, width=22)
    # Kopfstreifen
    d.rectangle((x0 + 11, y0 + 11, x1 - 11, y0 + 110), fill=BLUE)
    # Nadellöcher
    for cx, cy in ((x0 + 60, y0 + 160), (x1 - 60, y0 + 160), (x0 + 60, y1 - 55), (x1 - 60, y1 - 55)):
        d.ellipse((cx - 18, cy - 18, cx + 18, cy + 18), fill=(230, 232, 235, 255), outline=INK, width=6)
    # Die Runde: geschlossene, unregelmäßige Schleife
    cx, cy = 512, 520
    pts = []
    for i in range(0, 361, 4):
        a = math.radians(i)
        r = 175 + 38 * math.sin(3 * a + 0.6) + 22 * math.cos(5 * a)
        pts.append((cx + r * 1.32 * math.cos(a), cy + r * 0.78 * math.sin(a)))
    d.line(pts, fill=INK, width=34, joint="curve")
    # Start/Ziel-Fahne auf der Runde
    sx, sy = pts[0]
    d.ellipse((sx - 34, sy - 34, sx + 34, sy + 34), fill=YELLOW, outline=INK, width=10)
