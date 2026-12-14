"""App-Symbol Hausrunde (Grundstil „Leicht“, SOLL 22:55): die eigene Runde als feine, geschlossene Linie in Weiß auf frischem Blau,
Start/Ziel als Minzpunkt. Leicht, ohne Rahmen."""
import math

MINT = (18, 184, 134, 255)


def draw(d, S, W):
    cx, cy = 512, 520
    pts = []
    for i in range(0, 361, 3):
        a = math.radians(i)
        r = 230 + 46 * math.sin(3 * a + 0.6) + 26 * math.cos(5 * a)
        pts.append((cx + r * 1.15 * math.cos(a), cy + r * 0.92 * math.sin(a)))
    d.line(pts, fill=W, width=44, joint="curve")
    sx, sy = pts[0]
    d.ellipse((sx - 52, sy - 52, sx + 52, sy + 52), fill=MINT, outline=W, width=16)
