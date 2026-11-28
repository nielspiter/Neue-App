"""App-Symbol-Motiv für Kaufradar: Radarschirm mit Strahl und Preis-Punkt."""
from PIL import ImageDraw


def draw(d, S, W):
    c = S // 2
    for r, a in ((330, 255), (220, 170), (110, 120)):
        d.ellipse((c - r, c - r, c + r, c + r), outline=(255, 255, 255, a), width=30)
    # Strahl als Tortenstück
    d.pieslice((c - 330, c - 330, c + 330, c + 330), start=-90, end=-30, fill=(255, 255, 255, 110))
    d.line((c, c, c, c - 330), fill=W, width=26)
    # Mittelpunkt und "Fund"
    d.ellipse((c - 34, c - 34, c + 34, c + 34), fill=W)
    d.ellipse((c + 120, c - 250, c + 220, c - 150), fill=(255, 214, 10, 255))
