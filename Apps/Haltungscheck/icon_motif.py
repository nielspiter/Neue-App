"""App-Symbol-Motiv für Setfolio: die geladene Stange, das Markenzeichen der App. Dunkel liegt das Gewicht vom letzten Mal,
orange die Scheibe, die dazugekommen ist; die Stange biegt sich unter der Last.
Erzeugen: python3 scripts/make_icon.py Apps/Haltungscheck/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#EAF0F7" Apps/Haltungscheck/icon_motif.py"""
import math

INK = (25, 33, 45, 255)
ORANGE = (194, 65, 12, 255)


def draw(d, S, W):
    mid, base, depth, half = S / 2, 580, 120, 452

    def spot(x):
        u = (x - mid) / half
        return x, base - depth * (1 - u * u)

    def block(x, w, h, color):
        # Scheibe, senkrecht zur gebogenen Stange, mit runden Ecken
        cx, cy = spot(x)
        a = math.atan(2 * depth * ((x - mid) / half) / half)
        c, s = math.cos(a), math.sin(a)
        r = min(20, w / 2)
        points = []
        for sx, sy, start in ((1, -1, -90), (1, 1, 0), (-1, 1, 90), (-1, -1, 180)):
            for step in range(13):
                t = math.radians(start + 90 * step / 12)
                px, py = sx * (w / 2 - r) + r * math.cos(t), sy * (h / 2 - r) + r * math.sin(t)
                points.append((cx + px * c - py * s, cy + px * s + py * c))
        d.polygon(points, fill=color)

    steps = 160
    for i in range(steps + 1):
        x, y = spot(mid - half + 2 * half * i / steps)
        d.ellipse((x - 17, y - 17, x + 17, y + 17), fill=INK)
    for side in (-1, 1):
        block(mid + side * 226, 24, 96, INK)
        block(mid + side * 290, 78, 430, INK)
        block(mid + side * 378, 66, 310, ORANGE)
