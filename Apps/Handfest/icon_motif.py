"""App-Symbol-Motiv für Handfest: Haus mit Schraubenschlüssel."""
from PIL import ImageDraw


def draw(d, S, W):
    # Haus: Dach und Körper
    d.polygon([(512, 210), (830, 470), (760, 470), (760, 820), (264, 820), (264, 470), (194, 470)], fill=W)
    cut = (226, 87, 15, 255)
    # Schraubenschlüssel diagonal, ausgestanzt
    d.line([(400, 720), (610, 510)], fill=cut, width=70)
    d.ellipse((560, 410, 720, 570), fill=cut)
    d.ellipse((612, 462, 668, 518), fill=W)
    d.polygon([(640, 420), (720, 420), (720, 500)], fill=W)
    d.ellipse((365, 685, 435, 755), fill=cut)
