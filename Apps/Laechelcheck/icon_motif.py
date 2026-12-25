"""App-Symbol-Motiv für Lächelcheck: Zahn mit Funkeln und kleiner Farbleiste hell nach dunkel."""


def draw(d, S, W):
    clear = (0, 0, 0, 0)
    # Krone mit zwei Höckern
    d.ellipse((290, 200, 540, 450), fill=W)
    d.ellipse((484, 200, 734, 450), fill=W)
    d.rounded_rectangle((290, 320, 734, 600), radius=90, fill=W)
    # zwei Wurzeln, unten rund
    d.rounded_rectangle((322, 480, 486, 820), radius=82, fill=W)
    d.rounded_rectangle((538, 480, 702, 820), radius=82, fill=W)
    # Kerbe zwischen den Wurzeln ausstanzen
    d.ellipse((470, 560, 554, 740), fill=clear)
    d.rectangle((486, 650, 538, 840), fill=clear)
    # Funkeln oben rechts
    cx, cy = 790, 220
    d.polygon([(cx, cy - 92), (cx + 22, cy - 22), (cx + 92, cy), (cx + 22, cy + 22),
               (cx, cy + 92), (cx - 22, cy + 22), (cx - 92, cy), (cx - 22, cy - 22)], fill=W)
    # Farbleiste unten
    for i, alpha in enumerate((255, 185, 115)):
        x = 330 + i * 130
        d.rounded_rectangle((x, 868, x + 110, 906), radius=18, fill=(255, 255, 255, alpha))
