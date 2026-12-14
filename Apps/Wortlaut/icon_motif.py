"""App-Symbol-Motiv für Wortlaut (Gesamt-B1 „Tinte & Papier“): Papier-Sprechblase mit Schreibzeilen und Aufnahme-Punkt."""


def draw(d, S, W):
    paper = (246, 240, 228, 255)
    ink = (31, 42, 38, 255)
    brick = (184, 69, 42, 255)
    # Sprechblase
    d.rounded_rectangle((212, 262, 812, 682), radius=70, fill=paper)
    d.polygon([(312, 662), (292, 812), (452, 672)], fill=paper)
    # Schreibzeilen
    d.rounded_rectangle((302, 372, 702, 412), radius=20, fill=ink)
    d.rounded_rectangle((302, 452, 622, 492), radius=20, fill=ink)
    d.rounded_rectangle((302, 532, 532, 572), radius=20, fill=(31, 42, 38, 150))
    # Aufnahme-Punkt
    d.ellipse((732, 202, 852, 322), fill=brick)
    d.ellipse((732, 202, 852, 322), outline=(31, 42, 38, 255), width=14)
