"""App-Symbol von Pfotencheck: der Hund aus der App als Körperlinie, Kopf groß im Bild, mit dem Punkt an einer Stelle.
Zeigt noch das frühere gezeichnete Motiv (siehe APP.md, Offene Punkte). Aufruf: python3 scripts/make_icon.py <icon.png> 1467C8 1467C8 Apps/Pfotencheck/icon_motif.py"""
import math

from PIL import Image, ImageDraw

UMRISS = [(17, 82), (24, 71), (42, 65), (55, 58), (63, 44), (80, 33), (100, 34), (115, 48), (132, 64), (156, 72), (200, 75), (260, 80),
          (320, 260), (150, 260), (136, 200), (117, 162), (105, 138), (93, 116), (81, 101), (65, 96), (44, 98), (27, 96), (19, 90)]
OHR = [(84, 42), (98, 41), (109, 54), (111, 76), (103, 89), (93, 83), (87, 66), (83, 52), (84, 42)]
MUND = [(28, 88), (38, 90), (48, 87)]


def kurve(punkte, zu):
    n = len(punkte)
    hole = (lambda i: punkte[i % n]) if zu else (lambda i: punkte[max(0, min(n - 1, i))])

    def richtung(i):
        a, b = hole(i - 1), hole(i + 1)
        laenge = math.dist(a, b) or 1
        return (b[0] - a[0]) / laenge, (b[1] - a[1]) / laenge

    out = []
    for i in range(n if zu else n - 1):
        p, q = hole(i), hole(i + 1)
        r = math.dist(p, q) * 0.36
        u, v = richtung(i), richtung(i + 1)
        a, b = (p[0] + u[0] * r, p[1] + u[1] * r), (q[0] - v[0] * r, q[1] - v[1] * r)
        for s in range(24):
            t = s / 24
            k = ((1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3)
            out.append(tuple(k[0] * p[j] + k[1] * a[j] + k[2] * b[j] + k[3] * q[j] for j in (0, 1)))
    return out + [hole(n if zu else n - 1)]


def draw(d, S, W):
    g = 3  # dreifach zeichnen, dann verkleinern: glatte Kanten
    bild = Image.new("RGBA", (S * g, S * g), (20, 103, 200, 255))
    m = ImageDraw.Draw(bild)
    skala, dx, dy = 6.9 * g, 0, -10 * g

    def lage(p):
        return p[0] * skala + dx, p[1] * skala + dy

    def strich(punkte, breite, farbe):
        r = breite * g / 2
        for a, b in zip(punkte, punkte[1:]):
            m.line([a, b], fill=farbe, width=round(2 * r))
        for x, y in punkte:
            m.ellipse((x - r, y - r, x + r, y + r), fill=farbe)

    tinte = (16, 35, 58, 255)
    umriss = [lage(p) for p in kurve(UMRISS, True)]
    m.polygon(umriss, fill=(255, 255, 255, 255))
    strich(umriss, 24, tinte)
    strich([lage(p) for p in kurve(OHR, False)], 19, tinte)
    strich([lage(p) for p in kurve(MUND, False)], 17, tinte)
    for (x, y), r, farbe in (((61, 64), 4.2, tinte), ((22, 81), 6, tinte), ((129, 116), 10, (240, 150, 20, 255))):
        x, y = lage((x, y))
        r *= skala
        m.ellipse((x - r, y - r, x + r, y + r), fill=farbe)
    d._image.paste(bild.resize((S, S), Image.LANCZOS), (0, 0))
