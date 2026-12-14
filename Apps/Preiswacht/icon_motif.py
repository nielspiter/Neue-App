"""App-Symbol-Motiv für Preiswacht: Pegellatte (Schwarz-Weiß-Felder) links, fallende Preistreppe, gelbe Wunschpreis-Marke."""


def draw(d, S, W):
    K = (13, 27, 30, 255)
    Y = (255, 204, 0, 255)
    # Pegellatte links: weiße Latte mit schwarzen Feldern
    d.rectangle((190, 170, 330, 860), fill=W)
    for i in range(7):
        if i % 2 == 0:
            d.rectangle((190, 170 + i * 98, 265, 170 + (i + 1) * 98), fill=K)
    # Preistreppe fällt von links oben nach rechts unten
    pts = [(360, 300), (500, 300), (500, 450), (640, 450), (640, 560), (840, 560)]
    d.line(pts, fill=W, width=54, joint="curve")
    # Wunschpreis-Marke (gelb) quer über Latte und Treppe
    d.rectangle((170, 640, 860, 690), fill=Y)
    d.polygon([(860, 610), (860, 720), (920, 665)], fill=Y)
