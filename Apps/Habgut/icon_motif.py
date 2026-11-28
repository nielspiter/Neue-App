"""App-Symbol-Motiv für Habgut: Haus mit Liste und Haken."""


def draw(d, S, W):
    # Haus: Dach und Körper
    d.polygon([(512, 210), (830, 470), (194, 470)], fill=W)
    d.rectangle((262, 450, 762, 820), fill=W)
    # Liste mit drei Zeilen, ausgestanzt in Tintenblau
    ink = (43, 76, 126, 255)
    for i, y in enumerate((540, 640, 740)):
        d.rounded_rectangle((440, y - 18, 690, y + 18), radius=18, fill=ink)
        # Haken links
        d.line([(320, y - 2), (350, y + 26), (400, y - 30)], fill=(184, 137, 59, 255), width=24, joint="curve")
