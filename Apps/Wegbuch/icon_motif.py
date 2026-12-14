"""App-Symbol Kilovia (Ordner Wegbuch): „Straßenbuch“ – Straße mit Mittelstreifen im aufgeschlagenen Buch (Astra, Runde 1b).

QUELLE IST JETZT DIE SVG: Apps/Wegbuch/marke/logo-platz1-strassenbuch.svg (hell), -dunkel.svg, -getoent.svg.
Das App-Symbol (icon.png, icon-dark.png, icon-tinted.png) entsteht mit
    node Apps/Wegbuch/marke/render_appicon.js
(danach Alphakanal entfernen, siehe Kopf dieser Datei dort).
Diese Datei ist nur noch Ersatzweg für scripts/make_icon.py und zeichnet die helle Fassung
deckungsgleich nach (füllt die ganze Fläche, Verlauf und Schatten von make_icon.py bleiben unsichtbar).
Bei Änderungen am Motiv zuerst die SVG ändern, dann hier nachziehen."""


def draw(d, S, W):
    blau = (20, 80, 160, 255)      # #1450A0
    gelb = (246, 194, 0, 255)      # #F6C200
    nacht = (13, 27, 42, 255)      # #0D1B2A
    weiss = (255, 255, 255, 255)
    d.rectangle((0, 0, S, S), fill=blau)
    # Fahrbahnrand
    d.rectangle((0, 868, S, 891), fill=weiss)
    d.rectangle((0, 892, S, S), fill=nacht)
    for x in (96, 432, 768):
        d.rectangle((x, 948, x + 159, 967), fill=weiss)
    # Stein: Körper und Kappe mit Schrägen
    d.rectangle((262, 400, 761, 867), fill=weiss)
    d.polygon([(262, 400), (262, 262), (356, 120), (668, 120), (762, 262), (762, 400)], fill=gelb)
    d.rectangle((262, 380, 761, 399), fill=nacht)
    # Haken (eckige Enden wie in der SVG: als Streifen-Polygone)
    h = 42  # halbe Strichbreite 84
    import math
    def strich(p, q):
        dx, dy = q[0] - p[0], q[1] - p[1]
        l = math.hypot(dx, dy)
        ux, uy = dx / l * h, dy / l * h
        nx, ny = -uy, ux
        a, b = (p[0] - ux, p[1] - uy), (q[0] + ux, q[1] + uy)
        d.polygon([(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)], fill=nacht)
    strich((372, 628), (482, 738))
    strich((482, 738), (662, 558))
