"""Motiv des App-Symbols „Calendula“: die Ringelblume als Markenzeichen, in Koralle (Prüfung Zugang 2, 19.12.2026).
Weißer Grund, außen 14 schmale, ovale Blütenblätter in Koralle #F2655A (STILREGISTER-Familie von Calendula), dazwischen
14 kürzere Blätter in heller Koralle #FAB4AC, in der Mitte nur ein kleiner Punkt in dunkler Koralle #B8392F. Flach, kein
Verlauf. Vorher (Blindtest v10–v16): 14 breite Blätter in Ringelblumen-Orange um eine dicke tiefbraune Mitte; Zugang 2
fand das wie Sonnenblumen-Clipart, und Orange ist an Setfolio und Estimaro vergeben. Jetzt feiner (Blatt 16 % statt 27 %
des Radius breit), zweifarbig und ohne braune Mitte (Punkt 15 % statt 36 % des Durchmessers).
Dieselben Maße wie `CalendulaPetals`/`CalendulaMark` in Sources/Views/Leicht.swift und im Begrüßungsbild
(bild/begruessung.py): außen Blatt (Ellipse) von 34 % bis 100 % des Radius, Breite 16 %; innen von 20 % bis 58 %, Breite
13 %, um einen halben Blattabstand gedreht. Der Grund wird hier selbst gemalt (deckend), daher bleiben Verlauf und Schatten
aus scripts/make_icon.py unsichtbar. Aufruf (Repo-Wurzel):
python3 scripts/make_icon.py Apps/Zyklus/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#FFFFFF" Apps/Zyklus/icon_motif.py
Danach die Vorschau unter marke/ (calendula-icon.png, calendula-icon-60.png) aus icon.png neu schreiben.
"""
import math

from PIL import Image, ImageDraw

BG = (255, 255, 255, 255)
CORAL = (242, 101, 90, 255)  # Palette.coral (#F2655A), nur Fläche
CORAL_INNER = (250, 180, 172, 255)  # Palette.bloomInner (#FAB4AC)
CORE = (184, 57, 47, 255)  # Palette.bloomCore (#B8392F)

PETALS = 14
OUTER = (0.34, 1.0, 0.16)  # von, bis, Breite (Anteile des Radius)
INNER = (0.20, 0.58, 0.13)
CORE_RADIUS = 0.15  # Radius des Mittelpunkts im Verhältnis zum Blütenradius (= 15 % des Durchmessers)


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


def flower(d, cx, cy, radius, petal=CORAL, inner=CORAL_INNER, core=CORE):
    """Ringelblume mit Mittelpunkt (cx, cy) und Radius `radius` auf die Zeichenfläche `d`."""
    for i in range(PETALS):
        angle = 2 * math.pi * i / PETALS
        d.polygon(petal_polygon(cx, cy, angle, radius * OUTER[0], radius * OUTER[1], radius * OUTER[2]), fill=petal)
    for i in range(PETALS):
        angle = 2 * math.pi * (i + 0.5) / PETALS
        d.polygon(petal_polygon(cx, cy, angle, radius * INNER[0], radius * INNER[1], radius * INNER[2]), fill=inner)
    rc = radius * CORE_RADIUS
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
