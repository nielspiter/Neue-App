"""Erzeugt die erfundene Beispielseite „Feldpost an die Mutter, 1916“ (Resources/demo-feldpost.jpg) für Demo und
Bildschirmfotos und druckt die Zeilen-Lagen (top/bottom als Anteil der Bildhöhe) für Resources/DemoReading.json.
Schrift: Herr Von Muellerhoff (SIL OFL), nur für das Bild, nicht in der App enthalten.
Aufruf: python3 beispielseite.py <pfad-zur-HerrVonMuellerhoff-Regular.ttf>"""
import random, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

LINES = [
    "Rendsburg, d. 3. Mai 1916",
    "Liebe Mutter!",
    "Wir sind gestern in Rendsburg angekommen",
    "u. liegen nun in der Kaserne am Paradeplatz.",
    "Das Essen ist gut, nur das Brod ist knapp.",
    "Wir exerzieren den ganzen Tag u. Abends",
    "putzen wir die Stiefel bis spät.",
    "Grüße an Vater u. die Geschwister.",
    "Dein treuer Sohn Heinrich",
]
W, H = 1200, 1600
TOP, STEP = 150, 150


def main(font_path: str, out: str = "Resources/demo-feldpost.jpg") -> None:
    random.seed(1916)
    img = Image.new("RGB", (W, H), (226, 219, 201))
    d = ImageDraw.Draw(img)
    for _ in range(9000):  # Papierkorn
        x, y = random.randrange(W), random.randrange(H)
        g = random.randint(-14, 8)
        d.point((x, y), fill=(226 + g, 219 + g, 201 + g))
    font = ImageFont.truetype(font_path, 92)
    for i, text in enumerate(LINES):
        y = TOP + i * STEP
        x = 90 + (560 if i == 0 else 0) + random.randint(-6, 6)
        d.line([(60, y + 104), (W - 60, y + 104)], fill=(204, 196, 178), width=2)
        d.text((x, y), text if i != 0 else text, font=font if i else ImageFont.truetype(font_path, 70), fill=(52, 44, 66))
        print(f'line {i + 1}: top {(y + 8) / H:.3f} bottom {(y + STEP - 8) / H:.3f}')
    # Wasserfleck über „Abends“ (Zeile 6): macht ein Wort unlesbar
    blot = Image.new("L", (W, H), 0)
    ImageDraw.Draw(blot).ellipse((860, TOP + 5 * STEP - 10, 1150, TOP + 5 * STEP + 120), fill=170)
    blot = blot.filter(ImageFilter.GaussianBlur(18))
    img = Image.composite(Image.new("RGB", (W, H), (176, 160, 128)), img, blot)
    img.filter(ImageFilter.GaussianBlur(0.6)).save(out, quality=82)


if __name__ == "__main__":
    main(sys.argv[1])
