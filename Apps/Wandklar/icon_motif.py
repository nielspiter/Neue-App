"""App-Symbol-Motiv für Wandklar: Zimmerecke mit Tropfen und Haken."""


def draw(d, S, W):
    soft = (255, 255, 255, 110)
    # Zimmerecke: zwei Wandflächen, die sich in der Mitte treffen
    d.polygon([(200, 250), (512, 360), (512, 840), (200, 730)], fill=soft)
    d.polygon([(824, 250), (512, 360), (512, 840), (824, 730)], fill=(255, 255, 255, 60))
    # Tropfen vorne
    d.polygon([(512, 290), (657, 560), (367, 560)], fill=W)
    d.ellipse((364, 420, 660, 716), fill=W)
    # Haken, ausgestanzt in Salbeigrün
    cut = (79, 125, 87, 255)
    d.line([(430, 575), (492, 635), (600, 512)], fill=cut, width=44, joint="curve")
