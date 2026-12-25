"""App-Symbol für Farbsaison: das aufgeschlagene Musterbuch, vier Stoffstreifen mit Zickzackrand (Frühling, Herbst, Sommer,
Winter), unten links vernietet. Aufruf im App-Ordner: `python3 icon_motif.py` (braucht Pillow), schreibt das Symbol neu."""
from PIL import Image, ImageDraw, ImageFilter

SCALE = 3
SIDE = 1024 * SCALE
COLORS = [(0xFF, 0x7F, 0x50), (0xF9, 0xC4, 0x32), (0x3A, 0x8F, 0x8A), (0x19, 0x1E, 0x4F)]
PIVOT = (178 * SCALE, 846 * SCALE)


def strip(angle):
    """Maske eines Streifens, um die Niete gedreht."""
    width, length, below, teeth, depth = 262 * SCALE, 800 * SCALE, 104 * SCALE, 7, 27 * SCALE
    x, y = PIVOT
    left, top, bottom = x - width / 2, y - length + below, y + below
    step = width / teeth
    points = [(left, bottom), (left, top + depth)]
    for index in range(teeth):
        points += [(left + (index + 0.5) * step, top), (left + (index + 1) * step, top + depth)]
    points.append((left + width, bottom))
    layer = Image.new("L", (SIDE, SIDE), 0)
    ImageDraw.Draw(layer).polygon(points, fill=255)
    return layer.rotate(-angle, center=PIVOT, resample=Image.BICUBIC)


def main():
    image = Image.new("RGB", (SIDE, SIDE), (255, 255, 255))
    for index, color in enumerate(COLORS):
        mask = strip(3 + 84 * index / 3)
        shade = mask.filter(ImageFilter.GaussianBlur(9 * SCALE)).point(lambda v: v * 0.30)
        image.paste((20, 20, 26), (0, 0), shade)
        image.paste(color, (0, 0), mask)
    x, y = PIVOT
    draw = ImageDraw.Draw(image)
    for radius, color in ((34 * SCALE, (255, 255, 255)), (13 * SCALE, (206, 208, 214))):
        draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=color)
    image.resize((1024, 1024), Image.LANCZOS).save("Resources/Assets.xcassets/AppIcon.appiconset/icon.png")


if __name__ == "__main__":
    main()
