"""App-Symbol-Motiv für Spurenfrei: eine Beeren-Fläche, die nach unten zu Krümeln zerbricht (fest = enthält, Krümel = Spuren).
Mit glatten Kanten: python3 Apps/Spurenfrei/icon_motif.py <ziel.png>"""
import math
import random

BERRY = (153, 22, 141, 255)
EDGE, FALL, CELL = 400, 560, 112


def cut(poly, p, n):
    mx, my, dx, dy = (p[0] + n[0]) / 2, (p[1] + n[1]) / 2, n[0] - p[0], n[1] - p[1]
    side = lambda k: (k[0] - mx) * dx + (k[1] - my) * dy
    out = []
    for i, a in enumerate(poly):
        b = poly[(i + 1) % len(poly)]
        sa, sb = side(a), side(b)
        if sa <= 0:
            out.append(a)
        if sa * sb < 0:
            t = sa / (sa - sb)
            out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
    return out


def draw(d, S, W):
    f, S = S / 1024, 1024
    d.rectangle((0, 0, S * f, S * f), fill=W)
    d.rectangle((0, 0, S * f, (EDGE + 6) * f), fill=BERRY)
    dice = random.Random(8)
    rows, cols = FALL // CELL + 3, S // CELL + 4
    seeds = [[((i - 1 + dice.random() * 0.9) * CELL, (j - 0.6 + dice.random() * 0.9) * CELL) for i in range(cols)] for j in range(rows)]
    for j in range(rows):
        for i in range(cols):
            p = seeds[j][i]
            t = (p[1] - 30) / FALL
            u = min(1, max(0, t))
            if t > 0.3 and dice.random() > (1 - u) ** 0.8 * 1.35:
                continue
            r = 2 * CELL
            poly = [(p[0] - r, p[1] - r), (p[0] + r, p[1] - r), (p[0] + r, p[1] + r), (p[0] - r, p[1] + r)]
            for b in range(-2, 3):
                for a in range(-2, 3):
                    if (a or b) and 0 <= j + b < rows and 0 <= i + a < cols:
                        poly = cut(poly, p, seeds[j + b][i + a])
            k = 1.1 if u == 0 else max(0.25, (1 - 0.7 * u) * (1 - min(1, 4 * u) * 0.14))
            w = (dice.random() - 0.5) * max(0, u - 0.1) * 1.8
            c, s = math.cos(w) * k, math.sin(w) * k
            shard = [(p[0] + (x - p[0]) * c - (y - p[1]) * s, EDGE + p[1] + (x - p[0]) * s + (y - p[1]) * c) for x, y in poly]
            if len(shard) > 2:
                d.polygon([(x * f, y * f) for x, y in shard], fill=BERRY)


if __name__ == "__main__":
    import sys
    from PIL import Image, ImageDraw

    big = Image.new("RGB", (4096, 4096))
    draw(ImageDraw.Draw(big), 4096, (255, 255, 255, 255))
    big.resize((1024, 1024), Image.LANCZOS).save(sys.argv[1])
