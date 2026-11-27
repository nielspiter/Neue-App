"""App-Symbol-Motiv für Kartenwert: zwei aufgefächerte Sammelkarten, vorne ein Funkel-Stern."""
from PIL import ImageDraw


def draw(d, S, W):
    # Hintere Karte, leicht versetzt und halbtransparent
    d.rounded_rectangle((330, 210, 750, 790), radius=46, fill=(255, 255, 255, 110))
    # Vordere Karte
    d.rounded_rectangle((260, 260, 680, 840), radius=46, fill=W)
    # Bildfenster der Karte, ausgestanzt
    cut = (14, 138, 125, 255)
    d.rounded_rectangle((310, 310, 630, 560), radius=24, fill=cut)
    # Funkel-Stern im Bildfenster
    cx, cy, r, k = 470, 435, 95, 22
    d.polygon([(cx, cy - r), (cx + k, cy - k), (cx + r, cy), (cx + k, cy + k), (cx, cy + r), (cx - k, cy + k), (cx - r, cy), (cx - k, cy - k)], fill=W)
    # Textzeilen der Karte
    d.rounded_rectangle((310, 610, 630, 640), radius=14, fill=cut)
    d.rounded_rectangle((310, 670, 560, 700), radius=14, fill=cut)
    d.rounded_rectangle((310, 730, 500, 760), radius=14, fill=cut)
