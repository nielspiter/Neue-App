"""App-Symbol-Motiv für Entdeckerfuchs: Fuchskopf mit Lupe."""


def draw(d, S, W):
    orange = (226, 98, 43, 255)
    dark = (58, 42, 34, 255)
    # Ohren
    d.polygon([(250, 430), (330, 170), (470, 360)], fill=W)
    d.polygon([(774, 430), (694, 170), (554, 360)], fill=W)
    d.polygon([(300, 400), (335, 250), (420, 360)], fill=dark)
    d.polygon([(724, 400), (689, 250), (604, 360)], fill=dark)
    # Kopf (weiß) mit Schnauze
    d.polygon([(210, 420), (512, 330), (814, 420), (512, 860)], fill=W)
    d.ellipse((210, 330, 814, 640), fill=W)
    # Augen und Nase
    d.ellipse((380, 500, 440, 560), fill=dark)
    d.ellipse((584, 500, 644, 560), fill=dark)
    d.ellipse((470, 740, 554, 800), fill=dark)
    # Lupe unten rechts
    d.ellipse((600, 600, 860, 860), outline=orange, width=36)
    d.ellipse((636, 636, 824, 824), fill=(255, 255, 255, 120))
    d.line([(820, 820), (930, 930)], fill=orange, width=56)
