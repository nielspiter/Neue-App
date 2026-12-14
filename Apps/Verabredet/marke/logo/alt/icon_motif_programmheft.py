"""App-Symbol-Motiv (vorläufig, bis Name und Logo feststehen): Programmzettel mit doppelter Kopflinie,
Uhrzeit-Balken und gelbem Leuchtmarker. Kein Herz, keine Flamme."""


def draw(d, S, W):
    # Blatt (eckig, weiß)
    d.rectangle((262, 200, 762, 840), fill=W)
    ink = (16, 18, 20, 255)
    # doppelte Kopflinie
    d.rectangle((312, 300, 712, 318), fill=ink)
    d.rectangle((312, 330, 712, 336), fill=ink)
    # Programmzeilen: Uhrzeit-Block links, Text rechts
    for i, y in enumerate((400, 520, 640)):
        d.rectangle((312, y, 402, y + 44), fill=ink)
        d.rectangle((430, y + 6, 712 - i * 60, y + 18), fill=(80, 86, 93, 255))
        d.rectangle((430, y + 30, 640 - i * 40, y + 40), fill=(200, 205, 210, 255))
    # Leuchtmarker auf der mittleren Zeile
    d.rectangle((298, 506, 416, 578), outline=(255, 224, 58, 255), width=14)
