"""App-Symbol (1024 px): die Monatsrampe aus der App, weiß auf Violett. Aufruf: python3 werkzeuge/symbol.py"""
import pathlib
from PIL import Image, ImageDraw
Z = 4
S = 1024 * Z
AC, TIEF, WEISS = (101, 66, 206), (84, 51, 184), (255, 255, 255)
STUETZEN = [(-120, 262), (60, 270), (215, 330), (330, 470), (470, 520), (590, 640), (716, 690)]

def kurve(p, schritte=60):
    """Catmull-Rom durch die Stützpunkte."""
    q = [p[0]] + p + [p[-1]]
    aus = []
    for i in range(1, len(q) - 2):
        a, b, c, d = q[i - 1:i + 3]
        for s in range(schritte):
            t = s / schritte
            aus.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                                    + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) * Z for k in (0, 1)))
    return aus + [(p[-1][0] * Z, p[-1][1] * Z)]

img = Image.new("RGB", (S, S), AC)
d = ImageDraw.Draw(img)
linie = kurve(STUETZEN)
d.polygon(linie + [(linie[-1][0], S), (linie[0][0], S)], fill=TIEF)
r = 29 * Z
for x, y in linie:
    d.ellipse([x - r, y - r, x + r, y + r], fill=WEISS)
x, y = linie[-1]
r = 92 * Z
d.ellipse([x - r, y - r, x + r, y + r], fill=WEISS)
ziel = pathlib.Path(__file__).resolve().parent.parent / "Resources/Assets.xcassets/AppIcon.appiconset/icon.png"
img.resize((1024, 1024), Image.LANCZOS).save(ziel)
