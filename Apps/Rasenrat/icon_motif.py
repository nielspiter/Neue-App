"""App-Symbol-Motiv für Rasenrat: Grashalme mit einem Blatt-Häkchen darüber."""


def draw(d, S, W):
    # Rasenkante unten
    d.rounded_rectangle((150, 760, 874, 830), radius=34, fill=W)
    # Grashalme unterschiedlich hoch
    blades = [(190, 520), (270, 420), (350, 560), (430, 360), (510, 470), (590, 330), (670, 500), (750, 400), (830, 540)]
    for x, top in blades:
        d.polygon([(x - 34, 770), (x + 6, top), (x + 34, 770)], fill=W)
    # Goldener Kreis mit Haken: "geprüft"
    gold = (212, 167, 44, 255)
    d.ellipse((600, 150, 860, 410), fill=gold)
    d.line([(660, 285), (715, 340), (805, 225)], fill=W, width=34, joint="curve")
