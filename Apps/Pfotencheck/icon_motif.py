"""App-Symbol-Motiv für Pfotencheck: Pfotenabdruck mit kleinem Herz im Ballen."""


def draw(d, S, W):
    # Vier Zehen
    for box in [(250, 330, 390, 510), (400, 220, 540, 410), (560, 220, 700, 410), (710, 330, 850, 510)]:
        x0, y0, x1, y1 = box
        d.ellipse((x0 - 60, y0, x1 - 60, y1), fill=W)
    # Großer Ballen
    d.rounded_rectangle((300, 480, 730, 830), radius=170, fill=W)
    # Herz, ausgestanzt in Akzentfarbe
    cut = (29, 127, 216, 255)
    d.ellipse((420, 580, 520, 680), fill=cut)
    d.ellipse((505, 580, 605, 680), fill=cut)
    d.polygon([(416, 632), (609, 632), (512, 762)], fill=cut)
