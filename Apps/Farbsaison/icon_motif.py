"""App-Symbol für Farbsaison: der Farbfächer mit vier Streifen (Frühling, Herbst, Sommer, Winter) auf Weiß.
Aufruf im App-Ordner: `python3 icon_motif.py` (braucht Pillow), schreibt das Symbol neu."""
from PIL import Image, ImageDraw

SCALE = 4
SIDE = 1024 * SCALE
COLORS = [(0xFF, 0x7F, 0x50), (0xF9, 0xC4, 0x32), (0x3A, 0x8F, 0x8A), (0x19, 0x1E, 0x4F)]


def strip(grow, angle):
    length, width, radius, below, gap = 640 * SCALE, 172 * SCALE, 40 * SCALE, 70 * SCALE, grow * SCALE
    x, y = SIDE / 2, 756 * SCALE
    layer = Image.new("L", (SIDE, SIDE), 0)
    ImageDraw.Draw(layer).rounded_rectangle(
        (x - width / 2 - gap, y - length + below - gap, x + width / 2 + gap, y + below + gap), radius + gap, fill=255)
    return layer.rotate(-angle, center=(x, y), resample=Image.BICUBIC)


def main():
    image = Image.new("RGB", (SIDE, SIDE), (255, 255, 255))
    for index, color in enumerate(COLORS):
        angle = -43 + 86 * index / 3
        image.paste((255, 255, 255), (0, 0), strip(9, angle))
        image.paste(color, (0, 0), strip(0, angle))
    x, y, r = SIDE / 2, 756 * SCALE, 24 * SCALE
    ImageDraw.Draw(image).ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255))
    image.resize((1024, 1024), Image.LANCZOS).save("Resources/Assets.xcassets/AppIcon.appiconset/icon.png")


if __name__ == "__main__":
    main()
