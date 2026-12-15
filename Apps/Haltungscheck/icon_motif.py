"""App-Symbol-Motiv für Setfolio (Grundstil „Bogen“, gemeinsamer Platz 1 Claude + Astra, frage-design-satzbuch-3):
drei Satz-Bögen nebeneinander auf einer feinen Grundlinie, der letzte (aktuelle) Bogen in Orange – das Markenzeichen der App.
Hell und leicht: Tinte #19212D und Orange #BE450F auf Weiß/kühlem Hellgrau.
Erzeugen: python3 scripts/make_icon.py Apps/Haltungscheck/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#EAF0F7" Apps/Haltungscheck/icon_motif.py"""

INK = (25, 33, 45, 255)
ORANGE = (190, 69, 15, 255)


def draw(d, S, W):
    # flache Halbbögen mit deutlichem Abstand (Höhe = Wiederholungen 5 · 5 · 4), damit kein „M“ entsteht
    base, w, gap, stroke = 580, 246, 40, 58
    x = (S - (3 * w + 2 * gap)) / 2
    for col, hh in [(INK, 1.0), (INK, 1.0), (ORANGE, 0.78)]:
        rh = w * 0.8 * hh
        d.arc((x, base - rh, x + w, base + rh), start=180, end=360, fill=col, width=stroke)
        for px in (x + stroke / 2, x + w - stroke / 2):
            r = stroke / 2
            d.ellipse((px - r, base - r, px + r, base + r), fill=col)
        x += w + gap
    d.rounded_rectangle((120, 650, 904, 668), radius=9, fill=(25, 33, 45, 60))
