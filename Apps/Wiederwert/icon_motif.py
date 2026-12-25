"""App-Symbol-Motiv für Wiederwert: Preisschild mit Euro-Zeichen."""
from PIL import ImageDraw


def draw(d, S, W):
    # Preisschild: Rechteck mit Spitze nach links oben, leicht gedreht wirkt es durch die Form.
    tag = [(300, 250), (760, 250), (840, 330), (840, 800), (300, 800), (220, 720), (220, 330)]
    d.polygon(tag, fill=W)
    # Loch für das Band
    d.ellipse((290, 320, 370, 400), fill=(0, 0, 0, 0))
    d.ellipse((290, 320, 370, 400), outline=(255, 255, 255, 120), width=10)
    # Euro-Zeichen, ausgestanzt
    cut = (91, 61, 245, 255)
    d.arc((420, 400, 700, 700), start=45, end=315, fill=cut, width=52)
    d.rounded_rectangle((380, 505, 620, 545), radius=12, fill=cut)
    d.rounded_rectangle((380, 575, 600, 615), radius=12, fill=cut)
