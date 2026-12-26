#!/usr/bin/env python3
"""Setzt die Beispielbilder aus den Fotos ohne Schrift zusammen (Herkunft: Resources/DemoPhotos/LIZENZEN.md).
Packungen: auf die Packung zugeschnitten. Rückseite: Die Zutatenliste aus DemoLabel*.json wird perspektivisch in das leere
Feld gesetzt; wo „Gelatine“ steht, wird danach an den fertigen Bildpunkten gemessen und in DemoMarks.json gelegt.
Aufruf: python3 tools/make_demo_photos.py <Ordner mit listinta-*.png>"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

SRC = Path(sys.argv[1])
RES = Path(__file__).resolve().parent.parent / "Resources"
OUT = RES / "DemoPhotos"
SANS = "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf"
BOLD = "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"
PACKS = ["fruchtgummi", "muesli", "kekse", "joghurt", "pizza", "riegel", "bruehe"]
LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
INK = (34, 33, 38)
# Ecken des leeren Feldes in listinta-rueckseite.png (links oben, rechts oben, rechts unten, links unten).
FIELD = [(170, 381), (869, 381), (852, 1084), (175, 1085)]
Z = 2                           # gerechnet wird in doppelter Größe, damit die Druckschrift scharf bleibt
FLAT = (1400, 1408)             # das Feld, gerade gelegt
CROP = (96, 335, 936, 765)      # Ausschnitt für den Einstieg (Bildpunkte der Vorlage)


def pack(key):
    img = Image.open(SRC / f"listinta-{key}.png").convert("RGB")
    a = np.asarray(img).astype(int)
    # Packung = deutlich farbig oder dunkel; der weiche Schatten zählt nicht mit.
    solid = (a.max(2) - a.min(2) > 40) | (a.max(2) < 150)
    ys, xs = np.where(solid.sum(1) > 12)[0], np.where(solid.sum(0) > 12)[0]
    x0, x1, y0, y1 = xs[0], xs[-1], ys[0], ys[-1]
    side = int(max(x1 - x0, y1 - y0) * 1.08)
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    canvas = Image.new("RGB", (side, side), "white")
    canvas.paste(img, (side // 2 - cx, side // 2 - cy))
    # Fast-Weiß des Studiogrunds zu Weiß, damit keine Kante zum Rand entsteht.
    canvas = canvas.point(lambda v: min(255, round(v * 255 / 251)))
    canvas.resize((360, 360), Image.LANCZOS).save(OUT / f"pack-{key}.jpg", quality=86)


def wrap(text, font, width):
    lines, line = [], ""
    for word in text.split(" "):
        test = f"{line} {word}".strip()
        if font.getlength(test) <= width:
            line = test
        else:
            lines.append(line)
            line = word
    return lines + [line]


def printed(label):
    """Das Etikett flach gesetzt; dazu der Kasten des Wortes „Gelatine“."""
    # Französisch: Der Doppelpunkt bleibt an seinem Wort.
    text, name, word = label["raw_text"].replace(" :", "\u00a0:"), label["product"]["name"], label["ingredients"][2]["printed"]
    w, h, m = *FLAT, 76
    size = 80
    while True:
        font, bold = ImageFont.truetype(SANS, size), ImageFont.truetype(BOLD, round(size * 1.12))
        head, body = wrap(name, bold, w - 2 * m), wrap(text, font, w - 2 * m)
        if m + len(head) * size * 1.35 + 30 + len(body) * size * 1.36 + m <= h:
            break
        size -= 1
    flat = Image.new("RGB", FLAT, "white")
    d = ImageDraw.Draw(flat)
    y, box = m, None
    for line in head:
        d.text((m, y), line, font=bold, fill=INK)
        y += size * 1.35
    y += 30
    for line in body:
        d.text((m, y), line, font=font, fill=INK)
        at = line.lower().find(word.lower())
        if at >= 0 and box is None:
            x = m + font.getlength(line[:at])
            box = (x, y + size * 0.1, x + font.getlength(line[at:at + len(word)]), y + size * 1.12)
        y += size * 1.36
    assert box, word
    return flat, box


def homography(src, dst):
    rows, right = [], []
    for (x, y), (u, v) in zip(src, dst):
        rows += [[x, y, 1, 0, 0, 0, -u * x, -u * y], [0, 0, 0, x, y, 1, -v * x, -v * y]]
        right += [u, v]
    return np.linalg.solve(np.array(rows, float), np.array(right, float))


def back(code, photo):
    label = json.loads((RES / ("DemoLabel.json" if code == "de" else f"DemoLabel.{code}.json")).read_text())
    flat, box = printed(label)
    w, h = FLAT
    corners = [(0, 0), (w, 0), (w, h), (0, h)]
    field = [(x * Z, y * Z) for x, y in FIELD]
    ink = flat.transform(photo.size, Image.PERSPECTIVE, homography(field, corners), Image.BICUBIC, fillcolor="white")
    done = ImageChops.multiply(photo, ink.filter(ImageFilter.GaussianBlur(0.7)))
    # Grob über die Abbildung, genau über die dunklen Bildpunkte darin.
    H = np.append(homography(corners, field), 1).reshape(3, 3)
    pts = [(H @ (x, y, 1)) for x, y in [(box[0], box[1]), (box[2], box[1]), (box[2], box[3]), (box[0], box[3])]]
    pts = [(p[0] / p[2], p[1] / p[2]) for p in pts]
    x0, x1 = int(min(p[0] for p in pts)) - 3, int(max(p[0] for p in pts)) + 1
    y0, y1 = int(min(p[1] for p in pts)), int(max(p[1] for p in pts)) + 1
    dark = np.asarray(done.convert("L").crop((x0, y0, x1, y1))) < 130
    xs, ys = np.where(dark.any(0))[0], np.where(dark.any(1))[0]
    return done, (x0 + xs[0], y0 + ys[0], x0 + xs[-1] + 1, y0 + ys[-1] + 1)


for key in PACKS:
    pack(key)

photo = Image.open(SRC / "listinta-rueckseite.png").convert("RGB")
photo = photo.resize((photo.width * Z, photo.height * Z), Image.LANCZOS)
marks = {}
for code in LANGS:
    done, box = back(code, photo)
    if code == "de":
        done.resize((1066, 1600), Image.LANCZOS).save(OUT / "demo-scan.jpg", quality=86)
    x0, y0, x1, y1 = [v * Z for v in CROP]
    cut = done.crop((x0, y0, x1, y1))
    marks[code] = [round(v, 4) for v in ((box[0] - x0) / cut.width, (box[1] - y0) / cut.height,
                                        (box[2] - box[0]) / cut.width, (box[3] - box[1]) / cut.height)]
    cut.resize((1200, round(1200 * cut.height / cut.width)), Image.LANCZOS).save(OUT / f"etikett-{code}.jpg", quality=84)
(RES / "DemoMarks.json").write_text("{\n" + ",\n".join(f'  "{k}": {json.dumps(v)}' for k, v in marks.items()) + "\n}\n")
print(marks)
