"""App-Symbol-Motiv für Fangbuch: Fisch auf einem Messbrett."""


def draw(d, S, W):
    olive = (28, 79, 214, 255)  # Seeblau
    # Messbrett unten mit Strichen
    d.rounded_rectangle((150, 640, 874, 760), radius=28, fill=W)
    for i, x in enumerate(range(190, 850, 44)):
        h = 70 if i % 5 == 0 else 40
        d.rounded_rectangle((x, 650, x + 10, 650 + h), radius=4, fill=olive)
    # Rückenflosse (hinter dem Körper)
    d.polygon([(380, 380), (470, 250), (580, 380)], fill=W)
    # Fisch: Körper als Ellipse, Schwanz als Dreieck
    d.ellipse((220, 330, 700, 590), fill=W)
    d.polygon([(660, 460), (850, 330), (810, 460), (850, 590)], fill=W)
    # Auge und Kiemenbogen
    d.ellipse((290, 420, 338, 468), fill=olive)
    d.arc((330, 370, 450, 550), start=300, end=60, fill=(28, 79, 214, 160), width=14)
