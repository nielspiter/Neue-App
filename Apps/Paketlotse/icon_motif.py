"""App-Symbol-Motiv für Paketlotse: Paket (Würfel von schräg) mit Weg-Punkten zum Ziel."""


def draw(d, S, W):
    # Paket als Würfel: Deckel, linke und rechte Seite
    top = [(512, 250), (760, 380), (512, 510), (264, 380)]
    left = [(264, 380), (512, 510), (512, 800), (264, 670)]
    right = [(512, 510), (760, 380), (760, 670), (512, 800)]
    d.polygon(top, fill=W)
    d.polygon(left, fill=(255, 255, 255, 215))
    d.polygon(right, fill=(255, 255, 255, 170))
    # Klebeband über den Deckel
    d.polygon([(388, 315), (450, 283), (698, 413), (636, 445)], fill=(214, 140, 30, 255))
    # Weg-Punkte unten rechts
    for i, (x, y) in enumerate([(800, 760), (860, 700), (900, 620)]):
        r = 22 + i * 6
        d.ellipse((x - r, y - r, x + r, y + r), fill=W)
