"""ALT (Zollstock-Stil, abgelöst 15.12.2026): Das App-Symbol kommt jetzt aus marke/symbol/c2-faltmass-linie.svg (Einigung Claude + Astra).
App-Symbol-Motiv für Handfest (Angebote & E-Rechnung), Grundstil „Zollstock“:
schwarzes Rechnungsblatt mit gelben Zeilen und Meterstab-Teilstrichen auf Gelb.
Aufruf über scripts/make_icon.py mit #FFD000 #F5B400."""


def draw(d, S, W):
    ink = (17, 17, 17, 255)
    yellow = (255, 208, 0, 255)
    # Blatt mit umgeknickter Ecke oben rechts
    d.polygon([(250, 150), (650, 150), (774, 274), (774, 874), (250, 874)], fill=ink)
    d.polygon([(650, 150), (650, 274), (774, 274)], fill=(70, 70, 70, 255))
    # Zeilen
    for y, w in ((330, 300), (410, 400), (490, 340)):
        d.rectangle((318, y, 318 + w, y + 36), fill=yellow)
    # Summe rechts
    d.rectangle((520, 600, 706, 660), fill=yellow)
    # Meterstab-Teilstriche unten
    for i, x in enumerate(range(318, 712, 28)):
        h = 70 if i % 5 == 0 else 40
        d.rectangle((x, 806 - h, x + 10, 806), fill=yellow)
