"""App-Symbol-Motiv für Lichtung: Kontaktbogen – Filmstreifen mit drei Bildern,
das gute Bild rot eingekreist (Fettstift), die anderen rot durchgekreuzt."""


def draw(d, S, W):
    red = (215, 38, 30, 255)
    paper = (241, 242, 240, 255)
    ink = (20, 20, 20, 255)
    # Fotopapier-Streifen
    d.rectangle((96, 330, 928, 694), fill=paper)
    # Perforation oben und unten
    for x in range(126, 900, 64):
        d.rectangle((x, 348, x + 30, 372), fill=ink)
        d.rectangle((x, 652, x + 30, 676), fill=ink)
    # drei Bildfelder
    frames = [(130, 400, 360, 624), (397, 400, 627, 624), (664, 400, 894, 624)]
    for f in frames:
        d.rectangle(f, fill=(138, 151, 163, 255))
        x0, y0, x1, y1 = f
        d.polygon([(x0, y1), (x0, y0 + 130), (x1, y0 + 90), (x1, y1)], fill=(80, 88, 96, 255))
    # Kreuze über Bild 1 und 3
    for x0, y0, x1, y1 in (frames[0], frames[2]):
        d.line((x0 + 14, y0 + 14, x1 - 14, y1 - 14), fill=red, width=26)
        d.line((x0 + 14, y1 - 14, x1 - 14, y0 + 14), fill=red, width=26)
    # Fettstift-Kreis um Bild 2
    d.ellipse((345, 300, 679, 724), outline=red, width=30)
