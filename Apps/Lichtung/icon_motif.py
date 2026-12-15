"""App-Symbol-Motiv FotoSaldo „Waage“ (Symbol-Runde 1, blinder Claude-Prüfer Platz 1 S2, mit seinen Verbesserungen):
weißer Grund (make_icon mit #FFFFFF #F6F7F9), schwarzer Drehpunkt, kräftiger Azur-Balken; links ein großes Foto
(schwer, unten), rechts drei kleine Screenshot-Kacheln in hellem Azur (leicht, oben) = Saldo aus Behalten und Weg.
Vorläufig bis zur Astra-Abstimmung (Guthaben leer, 15.12.2026)."""
import math

AZ = (29, 124, 242, 255)
AZ_LIGHT = (187, 215, 251, 255)
INK = (11, 11, 15, 255)
ANGLE = math.radians(-12)   # links tiefer (Bildschirm-Koordinaten, y nach unten)
CX, CY = 512, 560          # Drehpunkt des Balkens


def _rot(p):
    x, y = p[0] - CX, p[1] - CY
    # Drehung so, dass das linke Ende tiefer liegt (schweres Foto), rechts höher
    c, s = math.cos(ANGLE), math.sin(ANGLE)
    return (CX + x * c - y * s, CY + x * s + y * c)


def _rounded(x, y, w, h, r, steps=8):
    pts = []
    for cx, cy, a0 in ((x + w - r, y + r, -90), (x + w - r, y + h - r, 0), (x + r, y + h - r, 90), (x + r, y + r, 180)):
        for i in range(steps + 1):
            a = math.radians(a0 + 90 * i / steps)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def _poly(d, pts, fill):
    d.polygon([_rot(p) for p in pts], fill=fill)


def draw(d, S, W):
    # Drehpunkt
    d.polygon([(512, 590), (412, 830), (612, 830)], fill=INK)
    d.rounded_rectangle((352, 810, 672, 850), radius=20, fill=INK)
    # Balken
    _poly(d, _rounded(150, 524, 724, 72, 36), AZ)
    # Foto links (schwer)
    _poly(d, _rounded(170, 236, 300, 268, 48), AZ)
    _poly(d, [(204, 470), (290, 370), (350, 430), (386, 394), (436, 470)], W)
    d.ellipse([c - 26 for c in _rot((400, 300))] + [c + 26 for c in _rot((400, 300))], fill=W)
    # drei kleine Screenshot-Kacheln rechts (leicht)
    for i, (x, w) in enumerate(((640, 74), (726, 74), (683, 74))):
        y = 430 if i < 2 else 338
        _poly(d, _rounded(x, y, w, 84, 18), AZ_LIGHT)
