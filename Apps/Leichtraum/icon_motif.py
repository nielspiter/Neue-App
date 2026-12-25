"""App-Symbol-Motiv für Leichtraum: offene Kiste, aus der eine Feder nach oben schwebt."""
import math


def _feather(cx, cy, length, width, angle):
    """Punkte einer schmalen, leicht gebogenen Feder (gedrehte, asymmetrische Ellipse)."""
    pts = []
    a = math.radians(angle)
    for i in range(0, 361, 6):
        t = math.radians(i)
        x = length / 2 * math.cos(t)
        y = width / 2 * math.sin(t) * (1.0 if math.sin(t) > 0 else 0.7)
        y += 18 * (x / (length / 2)) ** 2  # leichte Biegung
        pts.append((cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)))
    return pts


def draw(d, S, W):
    # Kiste mit aufgeklappten Laschen
    d.rounded_rectangle((250, 560, 774, 840), radius=44, fill=W)
    d.polygon([(250, 565), (330, 470), (500, 470), (470, 565)], fill=(255, 255, 255, 170))
    d.polygon([(554, 565), (524, 470), (694, 470), (774, 565)], fill=(255, 255, 255, 170))
    cut = (154, 79, 122, 255)
    d.rounded_rectangle((440, 640, 584, 680), radius=20, fill=cut)
    # Feder schwebt schräg nach oben
    d.polygon(_feather(560, 300, 380, 120, -55), fill=W)
    a = math.radians(-55)
    x0, y0 = 560 - 230 * math.cos(a), 300 - 230 * math.sin(a)
    x1, y1 = 560 + 170 * math.cos(a), 300 + 170 * math.sin(a)
    d.line([(x0, y0), (x1, y1)], fill=cut, width=10)
