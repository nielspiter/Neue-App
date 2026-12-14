"""App-Symbol-Motiv für Murento (früher Wandklar): weißer Grund, dunkler Fleck, feiner himmelblauer Kreidekreis.
Flach, kein Verlauf: Das Motiv deckt die ganze Fläche weiß ab, so bleiben Verlauf und Schatten von make_icon.py unsichtbar.
Aufruf: python3 scripts/make_icon.py Apps/Wandklar/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#FFFFFF" Apps/Wandklar/icon_motif.py
Vorlage als Vektor: marke/symbole/murento-symbol.svg (gleiche Maße)."""

INK = (17, 19, 24, 255)      # #111318
SKY = (14, 165, 233, 255)    # #0EA5E9
WHITE = (255, 255, 255, 255)

# Handgezogener Kreis wie im SVG: M520 190 C760 185 860 330 850 520 C840 740 690 850 500 845 C300 840 170 700 180 500 C190 320 330 205 580 200
CURVES = [((520, 190), (760, 185), (860, 330), (850, 520)),
          ((850, 520), (840, 740), (690, 850), (500, 845)),
          ((500, 845), (300, 840), (170, 700), (180, 500)),
          ((180, 500), (190, 320), (330, 205), (580, 200))]


def bezier(p0, p1, p2, p3, steps=400):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        u = 1 - t
        pts.append((u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0],
                    u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1]))
    return pts


def draw(d, S, W):
    d.rectangle((0, 0, S, S), fill=WHITE)
    # Fleck: drei dunkle Punkte, leicht versetzt
    for cx, cy, r in [(470, 500, 120), (610, 600, 58), (380, 640, 36)]:
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=INK)
    # Feiner Kreidekreis
    width = 34
    pts = []
    for c in CURVES:
        pts += bezier(*c)
    # Dicht gesetzte runde Punkte statt Liniensegmente: glatte Linie mit runden Enden, ohne Lücken an den Knicken.
    for x, y in pts:
        d.ellipse((x - width / 2, y - width / 2, x + width / 2, y + width / 2), fill=SKY)
