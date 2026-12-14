"""App-Symbol-Motiv für Zeilenweise: drei Zeilen-Streifen wie im Ergebnis, darin spitze Kurrent-Bögen,
die mittlere Zeile mit Zinnober-Lesemarke (Platzhalter bis zur Logo-Abstimmung Claude + Astra)."""
import math


def kurrent(d, x0, x1, y_mid, amp, step, ink, width):
    # Kurrent ist spitz: Auf- und Abstriche als schräge Zickzack-Linie mit kleinen Schleifen oben.
    pts = []
    x, up = x0, True
    while x <= x1:
        pts.append((x + (10 if up else 0), y_mid - amp if up else y_mid + amp * 0.55))
        x += step
        up = not up
    d.line(pts, fill=ink, width=width, joint="curve")


def draw(d, S, W):
    ink = (20, 24, 27, 255)
    strip = (218, 214, 203, 255)
    for i, y in enumerate((230, 440, 650)):
        d.rectangle((150, y, 874, y + 150), fill=strip)
        end = (800, 760, 690)[i]
        kurrent(d, 200, end, y + 82, 46, 34 + 4 * i, ink, 15)
    d.rectangle((96, 440, 128, 590), fill=(217, 64, 27, 255))
