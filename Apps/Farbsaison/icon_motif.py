"""App-Symbol für Farbsaison: vier hängende Stoffstreifen mit Zickzackrand (Frühling, Herbst, Sommer, Winter), einer länger,
wie der passende Streifen in der App. Aufruf im App-Ordner: `python3 icon_motif.py` (braucht Pillow), schreibt das Symbol neu."""
from PIL import Image, ImageDraw, ImageFilter

SCALE = 3
SIDE = 1024 * SCALE
COLORS = [(0xFF, 0x7F, 0x50), (0xF9, 0xC4, 0x32), (0x3A, 0x8F, 0x8A), (0x19, 0x1E, 0x4F)]
LENGTHS = [560, 560, 850, 560]
TEETH, DEPTH = 6, 28 * SCALE


def strip(index):
    """Maske eines Streifens, der von der Oberkante herabhängt."""
    width = SIDE / len(COLORS)
    left, bottom = index * width, LENGTHS[index] * SCALE
    step = width / TEETH
    points = [(left, 0), (left + width, 0), (left + width, bottom - DEPTH)]
    for tooth in range(TEETH, 0, -1):
        points += [(left + (tooth - 0.5) * step, bottom), (left + (tooth - 1) * step, bottom - DEPTH)]
    layer = Image.new("L", (SIDE, SIDE), 0)
    ImageDraw.Draw(layer).polygon(points, fill=255)
    return layer


def main():
    image = Image.new("RGB", (SIDE, SIDE), (255, 255, 255))
    # Der lange Streifen liegt obenauf.
    for index in sorted(range(len(COLORS)), key=lambda i: LENGTHS[i]):
        mask = strip(index)
        shade = mask.filter(ImageFilter.GaussianBlur(9 * SCALE)).point(lambda v: v * 0.30)
        image.paste((20, 20, 26), (0, 0), shade)
        image.paste(COLORS[index], (0, 0), mask)
    image.resize((1024, 1024), Image.LANCZOS).save("Resources/Assets.xcassets/AppIcon.appiconset/icon.png")


if __name__ == "__main__":
    main()
