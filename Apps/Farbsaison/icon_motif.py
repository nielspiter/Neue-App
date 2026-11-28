"""App-Symbol-Motiv für Farbsaison: Farbkreis aus vier Jahreszeiten-Farben mit weißer Mitte."""


def draw(d, S, W):
    box = (192, 192, 832, 832)
    # Vier Viertel: Frühling (Koralle), Sommer (Rauchblau), Herbst (Rost), Winter (Kobalt)
    colors = [(255, 127, 80, 255), (140, 157, 173, 255), (183, 65, 14, 255), (0, 71, 171, 255)]
    d.ellipse(box, fill=W)
    for i, color in enumerate(colors):
        start = -90 + i * 90
        d.pieslice(box, start + 2, start + 88, fill=color)
    # Weißer Rand und Mitte wie ein Farbfächer
    d.ellipse(box, outline=W, width=26)
    d.ellipse((372, 372, 652, 652), fill=W)
    # Kleiner Tropfen in Pflaume in der Mitte
    d.ellipse((462, 462, 562, 562), fill=(122, 46, 110, 255))
