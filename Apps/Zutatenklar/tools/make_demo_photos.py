#!/usr/bin/env python3
"""Erzeugt die Beispielbilder für Begrüßung, Ergebnis-Bildschirmfoto und Regal.
Alles selbst gezeichnet: erfundene Produkte, keine Marken, keine fremden Fotos.
Aufruf: python3 tools/make_demo_photos.py  (aus Apps/Zutatenklar)"""
import random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path(__file__).resolve().parent.parent / "Resources" / "DemoPhotos"
OUT.mkdir(parents=True, exist_ok=True)
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
COND = "/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed.ttf"
random.seed(7)


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.truetype(SANS, size)


def wrap(draw, text, fnt, width):
    words, lines, line = text.split(), [], ""
    for w in words:
        test = (line + " " + w).strip()
        if draw.textlength(test, font=fnt) <= width:
            line = test
        else:
            lines.append(line)
            line = w
    lines.append(line)
    return lines


def paper(size, base):
    img = Image.new("RGB", size, base)
    px = img.load()
    for _ in range(size[0] * size[1] // 18):
        x, y = random.randrange(size[0]), random.randrange(size[1])
        r, g, b = px[x, y]
        d = random.randint(-10, 10)
        px[x, y] = (max(0, min(255, r + d)), max(0, min(255, g + d)), max(0, min(255, b + d)))
    return img.filter(ImageFilter.GaussianBlur(0.6))


# Rückseite der Beispiel-Packung (dieselben Zutaten wie Resources/DemoLabel.json).
INGREDIENTS = ("Zutaten: Glukosesirup, Zucker, Gelatine, Dextrose, Säuerungsmittel: Citronensäure, "
               "Traubensaftkonzentrat, Aroma, Pflanzenöl (Kokos), Überzugsmittel: Bienenwachs, Carnaubawachs, "
               "Farbstoff: Echtes Karmin, Emulgator: Mono- und Diglyceride von Speisefettsäuren. "
               "Kann Spuren von Milch enthalten.")


def label():
    W, H = 1400, 900
    bg = Image.new("RGB", (W, H), (58, 92, 140))
    card = paper((1100, 600), (247, 243, 232))
    d = ImageDraw.Draw(card)
    d.text((48, 40), "Waldbeer-Fruchtgummi", font=font(BOLD, 46), fill=(40, 40, 46))
    d.line((48, 110, 1052, 110), fill=(170, 160, 140), width=3)
    body = font(COND, 34)
    y = 140
    for line in wrap(d, INGREDIENTS, body, 1000):
        d.text((48, y), line, font=body, fill=(35, 35, 38))
        y += 46
    y += 24
    d.text((48, y), "Mindestens haltbar bis: siehe Packungsboden", font=font(SANS, 26), fill=(90, 90, 96))
    d.text((48, y + 40), "Kühl und trocken lagern. 200 g", font=font(SANS, 26), fill=(90, 90, 96))
    card = card.rotate(-3.2, expand=True, resample=Image.BICUBIC, fillcolor=(58, 92, 140))
    shadow = Image.new("RGBA", card.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rectangle((10, 18, card.size[0] - 4, card.size[1] - 2), fill=(0, 0, 0, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(14))
    bg.paste(shadow, (140, 150), shadow)
    bg.paste(card, (130, 130))
    light = Image.new("L", (W, H), 0)
    ImageDraw.Draw(light).ellipse((-200, -300, 900, 600), fill=60)
    bg = Image.composite(Image.new("RGB", (W, H), (255, 255, 255)), bg, light.filter(ImageFilter.GaussianBlur(120)))
    bg.save(OUT / "demo-scan.jpg", quality=86)


# Packungs-Vorderseiten für das Regal (erfundene Produkte, keine Marken).
PACKS = {
    "fruchtgummi": ("Waldbeer-\nFruchtgummi", (122, 36, 72), (246, 196, 214)),
    "kekse": ("Haferkekse\nZimt", (164, 110, 52), (246, 228, 196)),
    "joghurt": ("Rahmjoghurt\nVanille", (236, 228, 205), (120, 92, 40)),
    "pizza": ("Salami-\nPizza", (176, 44, 30), (252, 232, 196)),
    "riegel": ("Schoko-\nRiegel", (72, 42, 28), (232, 198, 152)),
    "bruehe": ("Gemüse-\nbrühe", (46, 112, 64), (226, 242, 210)),
    "muesli": ("Nuss-\nMüsliriegel", (196, 150, 60), (60, 44, 20)),
}


def pack(key, title, color, ink):
    S = 360
    img = paper((S, S), color)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((26, 26, S - 26, S - 26), radius=28, outline=ink, width=5)
    f = font(BOLD, 44)
    lines = title.split("\n")
    y = S / 2 - len(lines) * 28
    for line in lines:
        w = d.textlength(line, font=f)
        d.text(((S - w) / 2, y), line, font=f, fill=ink)
        y += 56
    d.text((48, S - 76), "Beispiel", font=font(SANS, 22), fill=ink)
    img = img.rotate(random.uniform(-4, 4), resample=Image.BICUBIC, fillcolor=color)
    img.save(OUT / f"pack-{key}.jpg", quality=84)


label()
for key, (title, color, ink) in PACKS.items():
    pack(key, title, color, ink)
print("Bilder:", sorted(p.name for p in OUT.glob("*.jpg")))
