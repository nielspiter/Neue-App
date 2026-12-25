"""Motiv des App-Symbols „Calendula“: die volle Blüte der App in Weiß auf Koralle (25.12.2026, BAU.md). Zwölf Blätter mit den
Maßen aus Sources/Views/Bloom.swift (`BloomShape.petal`), flach. Der Grund wird hier selbst gemalt (deckend).
Das Symbol davor (die Linie, die sich teilt) liegt mit seinem Motiv in docs/altes-symbol/; zurück geht es, indem man beide
Dateien wieder an ihren Platz legt. Aufruf (Repo-Wurzel):
python3 scripts/make_icon.py Apps/Zyklus/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#F2655A" "#F2655A" Apps/Zyklus/icon_motif.py
Danach die Vorschau unter marke/ (calendula-icon.png, calendula-icon-60.png) aus icon.png neu schreiben.
"""
import math
from PIL import Image, ImageDraw

CORAL = (242, 101, 90, 255)  # Palette.coral (#F2655A)
WHITE = (255, 255, 255, 255)
COUNT = 12
RADIUS = 0.345  # Anteil der Kantenlänge


def bloom(d, S):
    r, c = RADIUS * S, S / 2
    half = 2 * math.pi * r * 0.86 / COUNT * 0.84 / 2
    narrow, inner, end = half * 0.42, r * 0.38, r - half
    outline = [(end + half * math.cos(a), half * math.sin(a)) for a in (math.radians(x) for x in range(-90, 91, 3))]
    outline += [(inner + narrow * math.cos(a), narrow * math.sin(a)) for a in (math.radians(x) for x in range(90, 271, 3))]
    for i in range(COUNT):
        t = 2 * math.pi * i / COUNT - math.pi / 2
        d.polygon([(c + x * math.cos(t) - y * math.sin(t), c + x * math.sin(t) + y * math.cos(t)) for x, y in outline], fill=WHITE)
    m = r * 0.17
    d.ellipse((c - m, c - m, c + m, c + m), fill=WHITE)


def draw(d, S, W):
    # Vierfach überabgetastet zeichnen und verkleinert einsetzen (weiche Kanten); ohne Zugriff auf das Bild direkt.
    target = getattr(d, "_image", None)
    if target is None:
        d.rectangle((0, 0, S, S), fill=CORAL)
        bloom(d, S)
        return
    k = 4
    big = Image.new("RGBA", (S * k, S * k), CORAL)
    bloom(ImageDraw.Draw(big), S * k)
    target.paste(big.resize((S, S), Image.LANCZOS), (0, 0))
