"""App-Symbol-Motiv für Margino (Grundstil Graphit + Marker, 15.12.2026):
weißes Blatt mit feiner Randspalte, Haken im Rand, eine Zeile mit Textmarker-Gelb unterlegt."""


def draw(d, S, W):
    # Blatt
    d.rounded_rectangle((232, 176, 792, 848), radius=64, fill=W)
    # Randspalte (Markenzeichen)
    d.rectangle((388, 236, 396, 788), fill=(17, 19, 23, 255))
    # Zeilen in hellem Grau
    line = (222, 224, 229, 255)
    for y in (300, 560, 690):
        d.rounded_rectangle((440, y, 720, y + 26), radius=13, fill=line)
    # Textmarker-Gelb unter der geprüften Zeile
    d.rounded_rectangle((424, 398, 740, 482), radius=18, fill=(255, 228, 92, 255))
    d.rounded_rectangle((440, 427, 690, 453), radius=13, fill=(17, 19, 23, 255))
    # Haken im Rand, Graphit
    g = (17, 19, 23, 255)
    d.line([(282, 440), (316, 476), (362, 404)], fill=g, width=22, joint="curve")
    for x, y in ((282, 440), (362, 404)):
        d.ellipse((x - 11, y - 11, x + 11, y + 11), fill=g)
