"""App-Symbol-Motiv für Haarbild: Kopf von oben mit drei Zonen-Bögen und Wirbel-Spirale."""
import math


def draw(d, S, W):
    # Kopfumriss (von oben gesehen)
    d.ellipse((262, 182, 762, 842), outline=W, width=34)
    # Drei Bögen: Ansatz, Oberkopf, Wirbel (abnehmend deckend)
    for i, (top, alpha) in enumerate([(282, 255), (420, 200), (560, 150)]):
        d.arc((330, top, 694, top + 260), start=200, end=340, fill=(255, 255, 255, alpha), width=30)
    # Wirbel-Spirale hinten
    cx, cy = 512, 700
    points = []
    for step in range(0, 260):
        t = step / 40.0
        r = 6 + t * 13
        points.append((cx + r * math.cos(t), cy + r * math.sin(t)))
    d.line(points, fill=W, width=18, joint="curve")
