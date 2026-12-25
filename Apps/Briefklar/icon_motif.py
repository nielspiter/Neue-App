"""App-Symbol-Motiv für Briefklar: Brief mit Haken in einer Sprechblase."""


def draw(d, S, W):
    # Briefbogen mit Eselsohr oben rechts
    d.polygon([(250, 190), (650, 190), (780, 320), (780, 840), (250, 840)], fill=W)
    d.polygon([(650, 190), (650, 320), (780, 320)], fill=(210, 225, 245, 255))
    # Textzeilen
    line = (29, 78, 216, 90)
    for i, width in enumerate((360, 420, 300, 400)):
        y = 300 + i * 70
        d.rounded_rectangle((320, y, 320 + width, y + 26), radius=13, fill=line)
    # Runder Haken unten rechts
    d.ellipse((560, 600, 860, 900), fill=(15, 159, 143, 255))
    d.line([(632, 752), (692, 812), (792, 692)], fill=W, width=44, joint="curve")
