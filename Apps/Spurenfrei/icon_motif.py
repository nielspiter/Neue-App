"""App-Symbol-Motiv für Spurenfrei: Schutzschild mit Lupe über einer Zutatenliste."""


def draw(d, S, W):
    # Schild
    d.polygon([(512, 170), (790, 270), (770, 560), (512, 860), (254, 560), (234, 270)], fill=W)
    plum = (122, 46, 142, 255)
    peach = (255, 138, 101, 255)
    # Zutatenliste im Schild, eine Zeile markiert
    d.rounded_rectangle((360, 330, 640, 360), radius=15, fill=(122, 46, 142, 120))
    d.rounded_rectangle((360, 410, 600, 440), radius=15, fill=peach)
    d.rounded_rectangle((360, 490, 620, 520), radius=15, fill=(122, 46, 142, 120))
    # Lupe
    d.ellipse((470, 520, 650, 700), outline=plum, width=34)
    d.line([(630, 680), (720, 770)], fill=plum, width=46)
