"""App-Symbol-Motiv für Ketoblick: halbe Avocado im Kamera-Sucher (Ecken)."""


def draw(d, S, W):
    soft = (255, 255, 255, 110)
    # Sucher-Ecken
    t, L = 34, 150
    for (x, y, dx, dy) in [(150, 150, 1, 1), (874, 150, -1, 1), (150, 874, 1, -1), (874, 874, -1, -1)]:
        d.rounded_rectangle((min(x, x + dx * L), min(y, y + dy * t), max(x, x + dx * L), max(y, y + dy * t)), radius=17, fill=soft)
        d.rounded_rectangle((min(x, x + dx * t), min(y, y + dy * L), max(x, x + dx * t), max(y, y + dy * L)), radius=17, fill=soft)
    # Avocado als Birnenform: oben schmal, unten breit
    import math

    def pear(cx, cy, rx, ry):
        pts = []
        for i in range(180):
            a = 2 * math.pi * i / 180
            y = cy - ry * math.cos(a)
            k = 0.55 + 0.45 * (y - (cy - ry)) / (2 * ry)
            pts.append((cx + rx * math.sin(a) * k, y))
        return pts

    d.polygon(pear(512, 530, 230, 310), fill=W)
    d.polygon(pear(512, 548, 182, 262), fill=(255, 255, 255, 190))
    # Kern
    d.ellipse((430, 560, 594, 724), fill=(138, 75, 42, 255))
    d.ellipse((462, 586, 514, 638), fill=(224, 163, 58, 255))
