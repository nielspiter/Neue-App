"""Motiv des App-Symbols „Calendula“: die Linie, die sich teilt (25.12.2026, vorher eine Ringelblume). Weißer Grund, eine
breite Linie in Koralle kommt von oben und teilt sich in drei Arme verschiedener Breite, die aus dem Bild laufen:
die Tage, an denen die nächste Periode beginnen könnte. Dasselbe Bild wie auf „Heute“ (Sources/Views/BranchView.swift),
ohne den Heute-Punkt: Mit Punkt und runden Enden sah es aus wie ein Tier mit Auge. Flach, eine Farbe. Der Grund wird hier
selbst gemalt (deckend). Aufruf (Repo-Wurzel):
python3 scripts/make_icon.py Apps/Zyklus/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#FFFFFF" Apps/Zyklus/icon_motif.py
Danach die Vorschau unter marke/ (calendula-icon.png, calendula-icon-60.png) aus icon.png neu schreiben.
"""
from PIL import Image, ImageDraw

BG = (255, 255, 255, 255)
CORAL = (242, 101, 90, 255)  # Palette.coral (#F2655A)

# Alle Maße in Hundertsteln der Kantenlänge.
FORK = 40
TRUNK = (20, 56)  # linke und rechte Kante der Linie
ARMS = [  # Mitte oben, Breite, Mitte unten, Ende; die Arme laufen aus dem Bild
    (25, 10, 25, 108),
    (38, 16, 61, 108),
    (51, 10, 110, 100),
]


def curve(x0, y0, x1, y1, steps=160):
    """Weicher Bogen von (x0, y0) nach (x1, y1): oben senkrecht, dann stetig zur Seite, ohne Gegenschwung."""
    h = y1 - y0
    p = [(x0, y0), (x0, y0 + h * 0.38), (x0 + (x1 - x0) * 0.34, y0 + h * 0.62), (x1, y1)]
    for i in range(steps + 1):
        t = i / steps
        a, b, c, e = (1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3
        yield (a * p[0][0] + b * p[1][0] + c * p[2][0] + e * p[3][0],
               a * p[0][1] + b * p[1][1] + c * p[2][1] + e * p[3][1])


def branch(d, S):
    u = S / 100
    disc = lambda x, y, r, c: d.ellipse(((x - r) * u, (y - r) * u, (x + r) * u, (y + r) * u), fill=c)
    d.rectangle((TRUNK[0] * u, 0, TRUNK[1] * u, FORK * u), fill=CORAL)
    for x0, w, x1, y1 in ARMS:
        for x, y in curve(x0, FORK, x1, y1):
            disc(x, y, w / 2, CORAL)


def draw(d, S, W):
    # Vierfach überabgetastet zeichnen und verkleinert einsetzen (weiche Kanten); ohne Zugriff auf das Bild direkt.
    target = getattr(d, "_image", None)
    if target is None:
        d.rectangle((0, 0, S, S), fill=BG)
        branch(d, S)
        return
    k = 4
    big = Image.new("RGBA", (S * k, S * k), BG)
    branch(ImageDraw.Draw(big), S * k)
    target.paste(big.resize((S, S), Image.LANCZOS), (0, 0))
