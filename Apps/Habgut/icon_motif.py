"""App-Symbol-Motiv für Habgut: ein Grundriss mit drei Räumen, offener Tür und einem Sofa. Weiß auf Tinte."""


def draw(d, S, W):
    def wall(*box):
        d.rectangle(box, fill=W)

    t = 44
    x0, y0, x1, y1 = 212, 212, 812, 812
    # Außenwände, unten rechts die Tür
    wall(x0, y0, x1, y0 + t)
    wall(x0, y0, x0 + t, y1)
    wall(x1 - t, y0, x1, y1)
    wall(x0, y1 - t, 560, y1)
    wall(720, y1 - t, x1, y1)
    # Innenwände mit Durchgang
    wall(x0, 520, 420, 520 + t)
    wall(520, 520, x1, 520 + t)
    wall(560, y0, 560 + t, 400)
    # Türblatt mit Bogen
    d.arc((560, y1 - 22 - 160, 880, y1 - 22 + 160), 180, 270, fill=(255, 255, 255, 150), width=14)
    # Sofa im Wohnzimmer
    d.rounded_rectangle((306, 306, 506, 402), radius=22, outline=W, width=20)
    d.line((306, 344, 506, 344), fill=W, width=16)
