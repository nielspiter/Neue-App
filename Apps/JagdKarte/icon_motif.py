"""App-Symbol-Motiv für VentoMap (Arbeitsname Jagd-Karte): Hochsitz mit Witterungskeil.
Einigung Claude + Astra (blind, `marke/SYMBOL.md`), Farben nach Projektstandard Design: Hintergrund Warnwesten-Gelb #FFC700
(beim Aufruf von scripts/make_icon.py zweimal dieselbe Farbe, also ohne Verlauf), Motiv fast Schwarz #111214.
Aufruf: python3 scripts/make_icon.py Apps/JagdKarte/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFC700" "#FFC700" Apps/JagdKarte/icon_motif.py"""


def draw(d, S, W):
    k = (17, 18, 20, 255)
    # Hochsitz: Dach, Kanzel mit Sehschlitz, zwei Holme, zwei Sprossen (links im Bild, damit rechts Platz für die Witterung ist)
    d.polygon([(200, 300), (390, 210), (580, 300)], fill=k)               # Dach
    d.rectangle((230, 300, 550, 470), fill=k)                              # Kanzel
    d.rectangle((280, 350, 500, 395), fill=(255, 199, 0, 255))             # Sehschlitz in Hintergrundfarbe
    d.polygon([(262, 470), (330, 470), (262, 840), (186, 840)], fill=k)    # linker Holm
    d.polygon([(450, 470), (518, 470), (594, 840), (518, 840)], fill=k)    # rechter Holm
    d.rectangle((250, 590, 530, 640), fill=k)                              # Sprosse
    d.rectangle((228, 720, 556, 770), fill=k)                              # Sprosse
    # Witterungskeil: öffnet sich von der Kanzel nach rechts, zwei Einschnitte zeigen die Windrichtung
    d.polygon([(580, 385), (880, 245), (880, 525)], fill=k)
    for y0, y1 in ((330, 350), (420, 440)):
        d.polygon([(700, y0 + (385 - y0) * 0.55), (880, y0), (880, y1), (700, y1 + (385 - y1) * 0.55)], fill=(255, 199, 0, 255))
