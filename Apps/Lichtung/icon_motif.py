"""App-Symbol-Motiv FotoSaldo „Auszug“ (25.12.2026, löst die Waage ab): derselbe Zettel wie in der Menüleiste und auf der
Bezahlseite (`SlipMark`). Tintenblauer Grund (make_icon mit #314E86 #1D3158), weißer Auszug mit Abrisskante, ein Posten mit
gepunkteter Linie, darunter die doppelt unterstrichene Summe."""

INK = (39, 64, 111, 255)
POST = (163, 179, 209, 255)


def draw(d, S, W):
    left, right, top, bottom = 232, 792, 158, 872
    # Auszug: oben gerundet, unten sechs Zähne
    d.rounded_rectangle((left, top, right, top + 200), radius=44, fill=W)
    step = (right - left) / 6
    pts = [(left, top + 60), (right, top + 60), (right, bottom - 74)]
    for i in range(6):
        pts += [(right - (i + 0.5) * step, bottom), (right - (i + 1) * step, bottom - 74)]
    d.polygon(pts, fill=W)
    # Ein Posten: Name, gepunktete Linie, Betrag
    d.rounded_rectangle((312, 284, 442, 326), radius=21, fill=POST)
    for x in range(484, 580, 42):
        d.ellipse((x, 296, x + 18, 314), fill=POST)
    d.rounded_rectangle((612, 284, 712, 326), radius=21, fill=POST)
    # Summe, doppelt unterstrichen
    d.rounded_rectangle((312, 412, 712, 520), radius=26, fill=INK)
    d.rectangle((312, 574, 712, 598), fill=INK)
    d.rectangle((312, 628, 712, 652), fill=INK)
