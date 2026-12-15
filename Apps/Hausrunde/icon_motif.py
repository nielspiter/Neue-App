"""App-Symbol Hausrunde (Grundstil „Reflex“, Entwürfe v2 15.12.): die eigene Runde als feine weiße Linie auf Schwarz,
Start/Ziel als Reflexgelber „Bestzeit-Ich“-Punkt. Leicht, ohne Rahmen."""
import math

MINT = (200, 240, 49, 255)  # Reflexgelb #C8F031 = Bestzeit-Ich (Name bleibt für Abwärtsverträglichkeit)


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
