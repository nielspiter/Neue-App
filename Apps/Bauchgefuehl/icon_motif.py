"""App-Symbol-Motiv für Bauchgefühl: weißes Herz mit einer kleinen Ampel (grün, gelb, rot)."""
import math


def draw(d, S, W):
    # Herz als glatte Kurve
    points = []
    for i in range(360):
        t = math.radians(i)
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        points.append((512 + x * 19, 500 - y * 19))
    d.polygon(points, fill=W)
    # Ampel-Punkte
    for x, color in ((392, (46, 158, 106, 255)), (512, (229, 154, 28, 255)), (632, (214, 69, 93, 255))):
        d.ellipse((x - 46, 420, x + 46, 512), fill=color)
