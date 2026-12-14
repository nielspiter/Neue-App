"""Motiv für das App-Symbol von Depotlupe: Lupe über einem Abrechnungs-Beleg mit drei Zeilen."""


def draw(d, S, W):
    # Beleg (Papierstreifen) mit gezackter Unterkante
    d.rectangle((250, 190, 640, 760), fill=W)
    zacken = [(250, 760)]
    for i in range(8):
        x = 250 + i * 48.75
        zacken += [(x + 24, 800), (x + 48.75, 760)]
    d.polygon(zacken, fill=W)
    # Zeilen auf dem Beleg (Tintenblau)
    tinte = (31, 42, 68, 255)
    for y, breite in ((300, 260), (390, 200), (480, 240)):
        d.rounded_rectangle((300, y, 300 + breite, y + 30), radius=15, fill=tinte)
    # Lupe (Messing)
    messing = (176, 141, 60, 255)
    d.ellipse((470, 470, 790, 790), outline=messing, width=56)
    d.line((750, 750, 880, 880), fill=messing, width=80)
