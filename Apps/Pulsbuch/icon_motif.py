"""App-Symbol-Motiv für Pulsbuch: aufgeschlagenes Heft mit Pulslinie."""


def draw(d, S, W):
    petrol = (36, 88, 82, 255)
    apricot = (229, 139, 78, 255)
    # Heft
    d.rounded_rectangle((200, 230, 824, 800), radius=60, fill=W)
    d.rectangle((505, 250, 519, 780), fill=(36, 88, 82, 60))
    # Zeilen
    for y in (380, 470, 560, 650):
        d.rounded_rectangle((270, y, 460, y + 14), radius=7, fill=(36, 88, 82, 70))
    # Pulslinie über die rechte Seite
    pts = [(560, 520), (610, 520), (640, 420), (680, 640), (715, 470), (740, 520), (770, 520)]
    d.line(pts, fill=apricot, width=30, joint="curve")
    d.ellipse((540, 505, 572, 537), fill=apricot)
    d.ellipse((758, 505, 790, 537), fill=apricot)
