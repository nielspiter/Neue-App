"""App-Symbol-Motiv für Wortfang (Platzhalter bis zur Entwurfs-Abstimmung): Karteikasten mit drei gefangenen Wortkarten."""


def draw(d, S, W):
    # Drei gestaffelte Wortkarten, die vorderste mit Schriftzeilen
    d.rounded_rectangle((300, 250, 760, 520), radius=36, fill=(255, 255, 255, 120))
    d.rounded_rectangle((260, 330, 720, 600), radius=36, fill=(255, 255, 255, 175))
    d.rounded_rectangle((220, 410, 680, 680), radius=36, fill=W)
    ink = (29, 106, 87, 255)
    d.rounded_rectangle((270, 470, 520, 510), radius=18, fill=ink)
    d.rounded_rectangle((270, 545, 610, 575), radius=14, fill=(29, 106, 87, 150))
    d.rounded_rectangle((270, 605, 470, 635), radius=14, fill=(29, 106, 87, 150))
    # Kasten davor
    d.rounded_rectangle((180, 600, 844, 830), radius=40, fill=(255, 255, 255, 235))
    d.rounded_rectangle((440, 680, 584, 716), radius=18, fill=(224, 122, 58, 255))
