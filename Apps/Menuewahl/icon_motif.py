"""App-Symbol-Motiv für Menüwahl: aufgeklappte Speisekarte mit Gabel und Häkchen."""


def draw(d, S, W):
    # Aufgeklappte Karte: zwei leicht schräge Seiten
    d.polygon([(200, 300), (505, 250), (505, 800), (200, 830)], fill=W)
    d.polygon([(519, 250), (824, 300), (824, 830), (519, 800)], fill=(255, 255, 255, 215))
    line = (155, 29, 76, 255)
    # Linke Seite: Gabel
    d.rounded_rectangle((340, 520, 372, 740), radius=14, fill=line)
    for x in (300, 342, 384):
        d.rounded_rectangle((x, 360, x + 22, 500), radius=10, fill=line)
    d.rounded_rectangle((300, 470, 406, 540), radius=26, fill=line)
    # Rechte Seite: Zeilen, die oberste mit Häkchen markiert
    gold = (232, 163, 61, 255)
    d.line([(575, 395), (615, 435), (690, 350)], fill=gold, width=30, joint="curve")
    d.rounded_rectangle((585, 500, 770, 530), radius=14, fill=(155, 29, 76, 140))
    d.rounded_rectangle((585, 580, 750, 610), radius=14, fill=(155, 29, 76, 140))
    d.rounded_rectangle((585, 660, 770, 690), radius=14, fill=(155, 29, 76, 140))
