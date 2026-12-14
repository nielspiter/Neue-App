"""App-Symbol-Motiv für Handfest (Angebote & E-Rechnung): Rechnungsblatt mit Zeilen und gelbem Haken.
Grunddesign „Kobalt & Signalgelb“ (entwuerfe/auswahl.html). Aufruf über scripts/make_icon.py mit #1D3FCF #142C9A."""


def draw(d, S, W):
    cut = (29, 63, 207, 255)       # Kobalt (Zeilen ausgestanzt)
    yellow = (255, 210, 31, 255)   # Signalgelb
    # Blatt mit umgeknickter Ecke oben rechts
    d.polygon([(250, 170), (640, 170), (770, 300), (770, 850), (250, 850)], fill=W)
    d.polygon([(640, 170), (640, 300), (770, 300)], fill=(200, 210, 245, 255))
    # Zeilen
    for y, w in ((340, 300), (420, 380), (500, 340), (580, 380)):
        d.rounded_rectangle((320, y, 320 + w, y + 34), radius=12, fill=cut)
    # Summenbalken
    d.rounded_rectangle((470, 680, 700, 730), radius=14, fill=cut)
    # Gelber Kreis mit Haken unten rechts
    d.ellipse((600, 640, 880, 920), fill=yellow)
    d.line([(668, 780), (725, 840), (822, 720)], fill=cut, width=48, joint="curve")
