"""App-Symbol von Briefklar: weißer Umschlag auf Postblau, darauf die markierte Zeile. Kein Verlauf, kein Schatten.
Aufruf: python3 icon_motif.py Resources/Assets.xcassets/AppIcon.appiconset/icon.png"""
import sys
from PIL import Image, ImageDraw

BLUE, WHITE, MARK = (0x17, 0x46, 0xD1), (255, 255, 255), (0xFF, 0xE5, 0x8A)
K = 4  # größer zeichnen, dann verkleinern: glatte Kanten


def make(path):
    img = Image.new("RGB", (1024 * K, 1024 * K), BLUE)
    d = ImageDraw.Draw(img)
    s = lambda *v: tuple(int(x * K) for x in v)
    d.rounded_rectangle(s(172, 282, 852, 762), radius=44 * K, fill=WHITE)
    # Klappe des Umschlags
    d.line([s(150, 270), s(512, 562), s(874, 270)], fill=BLUE, width=34 * K, joint="curve")
    # Die markierte Stelle
    d.rounded_rectangle(s(252, 630, 560, 690), radius=10 * K, fill=MARK)
    img.resize((1024, 1024), Image.LANCZOS).save(path)


if __name__ == "__main__":
    make(sys.argv[1])
