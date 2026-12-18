"""Motiv des App-Symbols „Calendula“ (Blindtest v10, 18./19.12.2026): die Ringelblume als Markenzeichen. Weißer Grund,
14 schmale, ovale Blütenblätter in Ringelblumen-Orange um eine tiefbraune Mitte. Flach, kein Verlauf. Dieselben
Maße wie `CalendulaPetals`/`CalendulaMark` in Sources/Views/Leicht.swift und im Begrüßungsbild (bild/begruessung.py):
Blatt (Ellipse) von 24 % bis 100 % des Radius, Breite 27 % des Radius, Mitte 36 % des Durchmessers. Vorher: Zykluslineal (Leiste mit
Strichen), ohne Bezug zum Namen. Der Grund wird hier selbst gemalt (deckend), daher bleiben Verlauf und Schatten aus
scripts/make_icon.py unsichtbar. Aufruf (Repo-Wurzel):
python3 scripts/make_icon.py Apps/Zyklus/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#FFFFFF" Apps/Zyklus/icon_motif.py
"""
import math

from PIL import Image, ImageDraw

BG = (255, 255, 255, 255)
MARIGOLD = (226, 121, 0, 255)  # Palette.marigold (#E27900, Blindtest v12: gelblicher als #E8731C), nur Fläche
CORE = (122, 54, 8, 255)  # Palette.bloomCore (#7A3608)

PETALS = 14
INNER = 0.24
WIDTH = 0.27
CORE_SHARE = 0.36  # Durchmesser der Mitte im Verhältnis zum Blütendurchmesser


def petal_polygon(cx, cy, angle, r0, r1, w, steps=48):
    """Umriss eines Blatts als Ellipse von Radius r0 bis r1, größte Breite w, in Richtung `angle` (0 = oben)."""
    ux, uy = math.sin(angle), -math.cos(angle)  # nach außen
    px, py = -uy, ux  # quer
    mid, a, b = (r0 + r1) / 2, (r1 - r0) / 2, w / 2
    pts = []
    for i in range(steps):
        t = 2 * math.pi * i / steps
        along, across = mid + a * math.cos(t), b * math.sin(t)
        pts.append((cx + along * ux + across * px, cy + along * uy + across * py))
    return pts


def flower(d, cx, cy, radius, petal=MARIGOLD, core=CORE):
    """Ringelblume mit Mittelpunkt (cx, cy) und Radius `radius` auf die Zeichenfläche `d`."""
    for i in range(PETALS):
        angle = 2 * math.pi * i / PETALS
        d.polygon(petal_polygon(cx, cy, angle, radius * INNER, radius, radius * WIDTH), fill=petal)
    rc = radius * CORE_SHARE
    d.ellipse((cx - rc, cy - rc, cx + rc, cy + rc), fill=core)


def draw(d, S, W):
    # Vierfach überabgetastet zeichnen und verkleinert einsetzen (weiche Kanten); ohne Zugriff auf das Bild direkt.
    target = getattr(d, "_image", None)
    radius = S * 0.39
    if target is None:
        d.rectangle((0, 0, S, S), fill=BG)
        flower(d, S / 2, S / 2, radius)
        return
    k = 4
    big = Image.new("RGBA", (S * k, S * k), BG)
    flower(ImageDraw.Draw(big), S * k / 2, S * k / 2, radius * k)
    target.paste(big.resize((S, S), Image.LANCZOS), (0, 0))
