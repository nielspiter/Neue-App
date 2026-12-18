"""Motiv des App-Symbols „Calendula“ (Design v3.1, hell): das Zykluslineal als Zeichen. Weißer Grund, eine Linealleiste
in Hellgrau mit feinen Wochenstrichen, die Periode als gefülltes Ringelblumen-Feld am Anfang, heute als dunkler Strich.
Flach, kein Verlauf. Der Grund wird hier selbst gemalt (deckend), daher bleiben Verlauf und Schatten aus
scripts/make_icon.py unsichtbar. Aufruf (Repo-Wurzel):
python3 scripts/make_icon.py Apps/Zyklus/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#FFFFFF" Apps/Zyklus/icon_motif.py
"""

BG = (255, 255, 255, 255)
TRACK = (230, 231, 235, 255)  # Palette.track
TICK = (196, 199, 206, 255)
MARIGOLD = (232, 115, 28, 255)  # Palette.marigold (#E8731C), nur Fläche
INK = (17, 17, 20, 255)  # Palette.ink (#111114)


def draw(d, S, W):
    d.rectangle((0, 0, S, S), fill=BG)
    left, right = 132, S - 132
    cy, h = S // 2, 124
    top, bottom = cy - h // 2, cy + h // 2
    # Wochenstriche über der Leiste (28 Tage = 4 Wochen)
    for k in range(5):
        x = left + h // 2 + (right - left - h) * k / 4
        d.rounded_rectangle((x - 10, top - 100, x + 10, top - 36), radius=10, fill=TICK)
    # Leiste
    d.rounded_rectangle((left, top, right, bottom), radius=h // 2, fill=TRACK)
    # Periode (gefüllt)
    d.rounded_rectangle((left, top, left + 320, bottom), radius=h // 2, fill=MARIGOLD)
    # heute (zwischen zwei Wochenstrichen)
    x = left + h // 2 + (right - left - h) * 0.625
    d.rounded_rectangle((x - 27, top - 140, x + 27, bottom + 140), radius=27, fill=INK)
