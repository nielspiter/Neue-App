"""App-Symbol von Briefklar: ein weißes Blatt auf Postblau, der wichtige Satz gelb angestrichen, unten der gelochte Abriss.
Aufruf: python3 icon_motif.py Resources/Assets.xcassets/AppIcon.appiconset/icon.png"""
import sys
from PIL import Image, ImageDraw

BLUE, WHITE, MARK, INK = (0x17, 0x46, 0xD1), (255, 255, 255), (0xFF, 0xE2, 0x66), (0x14, 0x17, 0x1C)
K = 4  # größer zeichnen, dann verkleinern: glatte Kanten


def make(path):
    img = Image.new("RGB", (1024 * K, 1024 * K), BLUE)
    d = ImageDraw.Draw(img)
    s = lambda *v: tuple(int(x * K) for x in v)
    left, right, tear = 212, 812, 632
    d.rectangle(s(left, 172, right, tear), fill=WHITE)
    d.rectangle(s(left, tear + 10, right, 852), fill=WHITE)
    # Lochung: halbe Löcher auf beiden Seiten der Kante
    for i in range(7):
        x = left + 42 + i * (right - left - 84) / 6
        d.ellipse(s(x - 23, tear - 18, x + 23, tear + 28), fill=BLUE)
    # Der angestrichene Satz, auf dem Abriss das Datum
    d.rectangle(s(left + 74, 316, right - 74, 416), fill=MARK)
    d.rectangle(s(left + 74, 724, right - 220, 772), fill=INK)
    img.resize((1024, 1024), Image.LANCZOS).save(path)


if __name__ == "__main__":
    make(sys.argv[1])
