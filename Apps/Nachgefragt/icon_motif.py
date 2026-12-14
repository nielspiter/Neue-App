"""App-Symbol-Motiv für Nachgefragt: Zettel mit nummerierten Zeilen und einer Sprechblasen-Spitze (kein Funkeln)."""


def draw(d, S, W):
    ink = (11, 61, 145, 255)
    # Zettel als Sprechblase: fast eckig, Spitze unten links
    d.rectangle((200, 210, 824, 740), fill=W)
    d.polygon([(280, 738), (430, 738), (270, 870)], fill=W)
    # Drei nummerierte Zeilen: Punkt und Strich
    for i, width in enumerate((420, 360, 300)):
        y = 300 + i * 130
        d.rectangle((270, y, 330, y + 60), fill=ink)
        d.rectangle((370, y + 12, 370 + width, y + 48), fill=ink)
