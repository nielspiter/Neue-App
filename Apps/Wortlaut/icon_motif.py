"""App-Symbol-Motiv für Wortlaut (Grunddesign „Graphit“, 14.12.2026): weiße Sprechblase auf Graphit mit Schreibzeilen und Aufnahme-Punkt."""


def draw(d, S, W):
    paper = (255, 255, 255, 255)
    ink = (20, 22, 27, 255)
    brick = (238, 75, 59, 255)
    # Sprechblase
    d.rounded_rectangle((212, 262, 812, 682), radius=70, fill=paper)
    d.polygon([(312, 662), (292, 812), (452, 672)], fill=paper)
    # Schreibzeilen
    d.rounded_rectangle((302, 372, 702, 412), radius=20, fill=ink)
    d.rounded_rectangle((302, 452, 622, 492), radius=20, fill=ink)
    d.rounded_rectangle((302, 532, 532, 572), radius=20, fill=(20, 22, 27, 140))
    # Aufnahme-Punkt
    d.ellipse((732, 202, 852, 322), fill=brick)
    d.ellipse((732, 202, 852, 322), outline=(20, 22, 27, 255), width=14)


# Erzeugen: python3 scripts/make_icon.py Apps/Wortlaut/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#2B2F38" "#14161B" Apps/Wortlaut/icon_motif.py
