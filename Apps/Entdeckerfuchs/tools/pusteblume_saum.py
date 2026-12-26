"""Nimmt der Pusteblume den grauen Saum: Die Schirmchen am Rand werden weiß wie im Licht, der Umriss (Deckkraft) bleibt.

Aufruf im Ordner der App: python3 tools/pusteblume_saum.py [Quelle] [Ziel]
Mehrmals ausführen schadet nicht: Was schon hell ist, bleibt, wie es ist.
"""
import math
import sys

from PIL import Image

FILE = "Resources/DemoPhotos/cut-dandelion.png"
CENTER = (210, 200)      # Mitte des Kopfes in Bildpunkten
INNER, OUTER = 128, 176  # ab hier wird es heller, ab hier ganz hell
STEM_TOP = 372           # darunter ist nur noch der grüne Stiel
WHITE = (255, 255, 252)


def is_stem(x, y, green, blue):
    """Der Stiel ragt oben in die Schirmchen hinein und bleibt grün."""
    if not 184 < x < 222:
        return False
    return y >= STEM_TOP or (y > 340 and green > blue + 30)


def clean(image):
    pixels = image.load()
    for y in range(image.height):
        for x in range(image.width):
            red, green, blue, alpha = pixels[x, y]
            if alpha == 0:
                continue
            if is_stem(x, y, green, blue):
                continue
            reach = (math.hypot(x - CENTER[0], y - CENTER[1]) - INNER) / (OUTER - INNER)
            ring = min(max(reach, 0), 1)
            # Halb durchsichtige Punkte am Rand sind immer Schirmchen.
            share = max(ring * ring * (3 - 2 * ring), (255 - alpha) / 255)
            # Feine Zeichnung bleibt: Nur ein Rest des alten Tons ist noch zu sehen.
            share *= 0.9
            old = (red, green, blue)
            new = [max(o, round(o + (w - o) * share)) for o, w in zip(old, WHITE)]
            pixels[x, y] = (new[0], new[1], new[2], alpha)
    return image


if __name__ == "__main__":
    source = sys.argv[1] if len(sys.argv) > 1 else FILE
    target = sys.argv[2] if len(sys.argv) > 2 else source
    clean(Image.open(source).convert("RGBA")).save(target, optimize=True)
