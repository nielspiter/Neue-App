# App-Symbol v2 „Smaragd leicht“ (DESIGN_STANDARD 23:25): flaches Smaragd, weiße runde Sprechblase (wie der runde Sprech-Knopf),
# darin drei kurze Schritt-Zeilen mit Punkt (der Antwort-Zettel). Kein Stempel, kein Papier, keine Schrift, kein Funkeln, kein Verlauf.
# Aufruf: python3 marke/logo_v2.py → Resources/Assets.xcassets/AppIcon.appiconset/icon.png + marke/logo/v2-hell.svg/.png
import os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
AC, W, INK = (14, 124, 83), (255, 255, 255), (14, 124, 83)
K = 4  # Überabtastung für glatte Kanten
S = 1024 * K


def draw(bg, fg, ink):
    im = Image.new("RGB", (S, S), bg)
    d = ImageDraw.Draw(im)
    cx, cy, r = 512 * K, 492 * K, 330 * K
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=fg)
    # Spitze unten links
    d.polygon([(300 * K, 690 * K), (420 * K, 790 * K), (236 * K, 846 * K)], fill=fg)
    for i, w in enumerate((300, 250, 190)):
        y = (392 + i * 100) * K
        d.ellipse((330 * K, y, 380 * K, y + 50 * K), fill=ink)
        d.rounded_rectangle((410 * K, y + 6 * K, (410 + w) * K, y + 44 * K), radius=19 * K, fill=ink)
    return im.resize((1024, 1024), Image.LANCZOS)


SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><rect width="1024" height="1024" fill="{bg}"/>
<circle cx="512" cy="492" r="330" fill="{fg}"/><path d="M300 690 L420 790 L236 846 Z" fill="{fg}"/>
{rows}</svg>'''


def svg(bg, fg, ink):
    rows = "".join('<circle cx="355" cy="%d" r="25" fill="%s"/><rect x="410" y="%d" width="%d" height="38" rx="19" fill="%s"/>' % (392 + i * 100 + 25, ink, 398 + i * 100, w, ink)
                   for i, w in enumerate((300, 250, 190)))
    return SVG.format(bg=bg, fg=fg, rows=rows)


if __name__ == "__main__":
    out = os.path.join(HERE, "..", "Resources", "Assets.xcassets", "AppIcon.appiconset", "icon.png")
    draw(AC, W, INK).save(out)
    draw(AC, W, INK).resize((240, 240), Image.LANCZOS).save(os.path.join(HERE, "logo", "v2-hell.png"))
    open(os.path.join(HERE, "logo", "v2-hell.svg"), "w").write(svg("#0E7C53", "#FFFFFF", "#0E7C53"))
    dark = draw((11, 11, 15), (92, 203, 152), (11, 11, 15))
    dark.resize((240, 240), Image.LANCZOS).save(os.path.join(HERE, "logo", "v2-dunkel.png"))
    print("ok")
