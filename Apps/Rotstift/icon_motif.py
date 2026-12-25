"""App-Symbol-Motiv für Rotstift: Blatt mit Zeilen und großem Haken."""


def draw(d, S, W):
    # Blatt Papier
    d.rounded_rectangle((262, 190, 762, 834), radius=48, fill=W)
    line = (226, 228, 234, 255)
    for y in (330, 420, 510, 600, 690):
        d.rounded_rectangle((330, y, 694, y + 22), radius=11, fill=line)
    # Großer Haken in Rot über dem Blatt
    red = (198, 47, 58, 255)
    d.line([(352, 548), (474, 676), (736, 352)], fill=red, width=78, joint="curve")
    d.ellipse((313, 509, 391, 587), fill=red)
    d.ellipse((697, 313, 775, 391), fill=red)
