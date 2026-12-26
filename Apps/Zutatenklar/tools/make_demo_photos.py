#!/usr/bin/env python3
"""Setzt die Beispielbilder aus den Fotos ohne Schrift zusammen (Herkunft: Resources/DemoPhotos/LIZENZEN.md).
Packungen: freigestellt (durchsichtiger Grund), jede trägt den erfundenen Schriftzug „Muster“, der Schoko-Riegel dazu
Streifen und Tafel. Rückseite: Die Zutatenliste aus DemoLabel*.json wird in die knittrige Folie gedruckt: Feld und Schrift folgen den Falten, Schatten und
Glanz liegen darüber. Lage und Neigung des Wortes „Gelatine“ stehen danach in DemoMarks.json.
Aufruf: python3 tools/make_demo_photos.py <Ordner mit listinta-*.png>"""
import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.interpolate import LinearNDInterpolator
from scipy.ndimage import distance_transform_edt, gaussian_filter, label as regions

SRC = Path(sys.argv[1])
RES = Path(__file__).resolve().parent.parent / "Resources"
OUT = RES / "DemoPhotos"
SANS = "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf"
BOLD = "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"
HEAVY = "/usr/share/fonts/opentype/inter/InterDisplay-ExtraBold.otf"
PACKS = ["fruchtgummi", "muesli", "kekse", "joghurt", "pizza", "riegel", "bruehe"]
LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
INK = (26, 12, 36)              # dunkles Violett: dieselbe Druckfarbe wie die Folie
# Ecken des leeren Feldes in listinta-rueckseite.png (links oben, rechts oben, rechts unten, links unten).
FIELD = [(170, 381), (869, 381), (852, 1084), (175, 1085)]
Z = 2                           # gerechnet wird in doppelter Größe, damit die Druckschrift scharf bleibt
FLAT = (1400, 1408)             # das Feld, gerade gelegt
BEND = 95                       # wie weit Feld und Schrift den Falten nachgeben
BOW = 9                         # so weit hängen die Zeilen zum Rand hin durch: Der Beutel ist prall gefüllt
SIDES = (96, 936)               # Ausschnitt für den Einstieg, links und rechts (Bildpunkte der Vorlage)
ROWS = 9.05                     # neun ganze Zeilen und etwas Luft, „Gelatine“ in der mittleren (`LabelPhoto` zeigt gekürzt fünf)
LEADING = 1.26
NAME_GAP = 0.3                  # Luft unter dem Produktnamen, in Zeilen
# Schriftzug je Packung: Mitte und Breite in der Vorlage, Farbe.
BRAND = "Muster"
BRANDS = {"bruehe": (512, 262, 330, (255, 255, 255)), "fruchtgummi": (512, 262, 330, (255, 255, 255)),
          "joghurt": (480, 432, 260, (96, 62, 30)), "kekse": (512, 232, 340, (18, 62, 110)),
          "muesli": (318, 420, 220, (92, 52, 14)), "pizza": (512, 200, 250, (255, 255, 255)),
          "riegel": (512, 328, 230, (84, 44, 26))}


def brand(img, key):
    """Der Schriftzug, mit der Helligkeit der Packung gerechnet: Falten und Glanz laufen durch die Buchstaben."""
    x, y, width, color = BRANDS[key]
    a, big = np.asarray(img).astype(float), 4
    font = ImageFont.truetype(HEAVY, 200)
    font = ImageFont.truetype(HEAVY, round(200 * width * big / font.getlength(BRAND)))
    mask = Image.new("L", (img.width * big, img.height * big), 0)
    ImageDraw.Draw(mask).text((x * big, y * big), BRAND, font=font, fill=255, anchor="mm")
    alpha = gaussian_filter(np.asarray(mask.resize(img.size, Image.LANCZOS)).astype(float) / 255, 0.5)[..., None]
    light = gaussian_filter(a.mean(2), 1.2)
    level = np.median(light[alpha[..., 0] > 0.5])
    shade = np.clip(0.95 + (light - level) / 260, 0.7, 1.15)[..., None]
    done = a * (1 - alpha) + np.clip(np.array(color) * shade, 0, 255) * alpha
    return Image.fromarray(done.round().astype(np.uint8))


def chocolate(img):
    """Aufdruck für den Schoko-Riegel: helle Welle, zwei Streifen, eine Tafel Schokolade. Den Schriftzug setzt
    `brand`."""
    a = np.asarray(img).astype(float)
    light = gaussian_filter(a.mean(2), 0.8)
    solid = light < 150
    ys, xs = np.where(solid.sum(1) > 40)[0], np.where(solid.sum(0) > 40)[0]
    x0, x1, y0, y1 = xs[0], xs[-1], ys[0], ys[-1]
    w, h, big = x1 - x0, y1 - y0, 4
    art = Image.new("RGBA", (w * big, h * big), (0, 0, 0, 0))
    d = ImageDraw.Draw(art)

    def wave(top, bottom, color):
        xx = np.linspace(0, w * big, 200)
        bend = np.sin(xx / (w * big) * np.pi * 1.1 + 0.4) * h * big * 0.035
        up = [(x, top * h * big - b) for x, b in zip(xx, bend)]
        down = [(x, bottom * h * big - b) for x, b in zip(xx, bend)]
        d.polygon(up + down[::-1], fill=color)

    wave(0.20, 0.225, (226, 150, 62, 255))
    wave(0.245, 0.77, (240, 222, 190, 255))
    wave(0.79, 0.815, (226, 150, 62, 255))
    # Tafel: drei mal vier Stücke mit heller Ober- und dunkler Unterkante.
    n, m, side = 3, 4, w * big * 0.2
    left, top = (w * big - n * side) / 2, h * big * 0.54 - m * side / 2
    d.rounded_rectangle((left - 14, top - 14, left + n * side + 14, top + m * side + 14), 20, fill=(84, 44, 26, 255))
    for i in range(n):
        for j in range(m):
            x, y = left + i * side, top + j * side
            d.rounded_rectangle((x + 8, y + 8, x + side - 8, y + side - 8), 12, fill=(62, 31, 18, 255))
            d.rounded_rectangle((x + 8, y + 8, x + side - 14, y + side - 14), 12, fill=(142, 84, 54, 255))
            d.rounded_rectangle((x + 20, y + 20, x + side - 20, y + side - 20), 8, fill=(112, 62, 38, 255))
    art = np.asarray(art.resize((w, h), Image.LANCZOS)).astype(float)
    full = np.zeros((*a.shape[:2], 4))
    full[y0:y1, x0:x1] = art
    alpha = full[..., 3] / 255 * gaussian_filter(solid.astype(float), 1.0)
    # Falten der Packung bleiben sichtbar: Der Druck wird mit ihrer Helligkeit gerechnet.
    level = np.median(light[solid])
    shade = np.clip(0.86 + (light - level) / 150, 0.5, 1.25)
    done = a * (1 - alpha[..., None]) + np.clip(full[..., :3] * shade[..., None], 0, 255) * alpha[..., None]
    return Image.fromarray(done.round().astype(np.uint8))


def pack(key):
    img = Image.open(SRC / f"listinta-{key}.png").convert("RGB")
    a = np.asarray(img).astype(int)
    # Packung = deutlich farbig oder dunkel; der weiche Schatten zählt nicht mit.
    solid = (a.max(2) - a.min(2) > 40) | (a.max(2) < 150)
    ys, xs = np.where(solid.sum(1) > 12)[0], np.where(solid.sum(0) > 12)[0]
    x0, x1, y0, y1 = xs[0], xs[-1], ys[0], ys[-1]
    side = int(max(x1 - x0, y1 - y0) * 1.08)
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    if key == "riegel":
        img = chocolate(img)
    img = brand(img, key)
    canvas = Image.new("RGB", (side, side), "white")
    canvas.paste(img, (side // 2 - cx, side // 2 - cy))
    outline = [(x + side // 2 - cx, y + side // 2 - cy) for x, y in OUTLINE.get(key, [])]
    cut_out(canvas, outline, key).resize((240, 240), Image.LANCZOS).save(OUT / f"pack-{key}.png", optimize=True)


# Der weiße Becher hebt sich vom weißen Grund nicht ab: Umriss in listinta-joghurt.png von Hand.
OUTLINE = {"joghurt": [
    (300, 141), (700, 140), (765, 150), (815, 172), (850, 205), (866, 245), (874, 268), (868, 296), (852, 325), (842, 352), (826, 364),
    (808, 358), (797, 350), (795, 385), (790, 402), (775, 420), (770, 450), (750, 580), (735, 720), (717, 856), (708, 876), (680, 900),
    (640, 916), (580, 920), (400, 919), (340, 911), (300, 893), (276, 870), (264, 845), (258, 770), (240, 580), (225, 420), (206, 398),
    (199, 375), (195, 336), (170, 312), (155, 288), (150, 262), (154, 225), (170, 193), (200, 167), (245, 148)]}


def cut_out(img, outline, key):
    """Studiogrund weg: Was vom Rand her hell und farblos zusammenhängt, wird durchsichtig."""
    a = np.asarray(img).astype(float)
    mask = np.full(a.shape[:2], cv2.GC_PR_FGD, np.uint8)
    pale = (a.min(2) > 247)
    names, _ = regions(pale)
    edge = set(np.concatenate([names[0], names[-1], names[:, 0], names[:, -1]])) - {0}
    outside = np.isin(names, list(edge))
    grey = (a.max(2) - a.min(2) < 14) & (a.min(2) > 150)
    mask[grey & (distance_transform_edt(~outside) < 60)] = cv2.GC_PR_BGD
    mask[outside] = cv2.GC_BGD
    strong = (a.max(2) - a.min(2) > 60) | (a.max(2) < 110)
    mask[strong] = cv2.GC_FGD
    cv2.grabCut(np.asarray(img)[..., ::-1].copy(), mask, None, np.zeros((1, 65)), np.zeros((1, 65)), 6, cv2.GC_INIT_WITH_MASK)
    keep = np.isin(mask, (cv2.GC_FGD, cv2.GC_PR_FGD))
    names, count = regions(keep)
    keep = names == 1 + np.argmax(np.bincount(names.ravel())[1:])
    # Löcher füllen (weiße Flächen auf der Packung), das Aufhängeloch bleibt.
    open_holes = np.zeros(keep.shape, bool)
    names, count = regions(~keep)
    for n in range(1, count + 1):
        hole = names == n
        if hole[0].any() or hole[-1].any() or hole[:, 0].any() or hole[:, -1].any():
            continue
        # Offen bleibt nur das Aufhängeloch ganz oben.
        if (hole & pale).sum() < 0.6 * hole.sum() or np.where(hole)[0].mean() > 0.15 * keep.shape[0]:
            keep |= hole
        else:
            open_holes |= hole
    # Kerben im Rand schließen.
    keep = cv2.morphologyEx(np.pad(keep, 40).astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (31, 31)))[40:-40, 40:-40] > 0
    keep &= ~open_holes
    if outline:
        shape = np.zeros(keep.shape, np.uint8)
        cv2.fillPoly(shape, [np.array(outline, np.int32)], 1)
        keep = shape > 0
    # Schatten unter dem Müsliriegel: Im Dunkeln stand dort ein heller Streifen. Die Folie ist gelb, der Schatten fast farblos.
    if key == "muesli":
        shadow = a[..., 2] > 0.28 * a[..., 0]
        for x in np.where(keep.any(0))[0]:
            y = np.where(keep[:, x])[0][-1]
            while keep[y, x] and shadow[y, x]:
                keep[y, x] = False
                y -= 1
        keep = cv2.morphologyEx(keep.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)) > 0
    # Einen Bildpunkt nach innen und weich, die Farbe am Rand kommt von innen: kein heller Saum.
    inner = cv2.erode(keep.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
    alpha = np.clip(gaussian_filter(cv2.erode(keep.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(float), 1.0), 0, 1)
    near = distance_transform_edt(~inner, return_distances=False, return_indices=True)
    rgb = np.where(inner[..., None], a, a[near[0], near[1]])
    return Image.fromarray(np.dstack([rgb, alpha * 255]).round().astype(np.uint8), "RGBA")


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
    size = 77
    while True:
        font = ImageFont.truetype(SANS, size)
        body = wrap(text, font, w - 2 * m)
        if m + (1 + NAME_GAP + len(body)) * size * LEADING + m <= h:
            break
        size -= 1
    # Der Name steht abgesetzt über der Liste, immer in einer Zeile.
    big = round(size * 1.1)
    while ImageFont.truetype(BOLD, big).getlength(name) > w - 2 * m:
        big -= 1
    bold = ImageFont.truetype(BOLD, big)
    flat = Image.new("RGB", FLAT, "white")
    d = ImageDraw.Draw(flat)
    pitch, box = size * LEADING, None
    base = m + size * 0.95
    d.text((m, base), name, font=bold, fill=INK, anchor="ls")
    for number, line in enumerate(body, 1):
        y = base + (number + NAME_GAP) * pitch
        d.text((m, y), line, font=font, fill=INK, anchor="ls")
        at = line.lower().find(word.lower())
        if at >= 0 and box is None:
            x = m + font.getlength(line[:at])
            box = (x, y - size * 0.82, x + font.getlength(line[at:at + len(word)]), y + size * 0.24)
            # Ganze Zeilen um die markierte: Die Schnittkanten liegen mitten zwischen Unter- und Oberlänge.
            middle = y - size * 0.29
            rows = (middle - ROWS / 2 * pitch, middle + ROWS / 2 * pitch)
    # Unten der übliche Rest: Füllmenge und ein Strichcode ohne Ziffern (erfunden, gehört zu keinem Produkt).
    if h - m - y > 190:
        foot = h - m
        d.text((m, foot), "200 g", font=ImageFont.truetype(BOLD, 88), fill=INK, anchor="ls")
        x, rng = w - m - 400, np.random.default_rng(8)
        while x < w - m - 8:
            bar = int(rng.integers(1, 4)) * 4
            d.rectangle((x, foot - 130, x + bar - 1, foot), fill=INK)
            x += bar + int(rng.integers(1, 4)) * 4
    assert box, word
    return flat, box, rows


def homography(src, dst):
    rows, right = [], []
    for (x, y), (u, v) in zip(src, dst):
        rows += [[x, y, 1, 0, 0, 0, -u * x, -u * y], [0, 0, 0, x, y, 1, -v * x, -v * y]]
        right += [u, v]
    return np.linalg.solve(np.array(rows, float), np.array(right, float))


def foil(photo):
    """Die Folie unter dem Feld: Höhe (Falten als kleine ebene Flächen), Licht und Glanz. Am Rand des Feldes laufen Hell und
    Dunkel der fotografierten Folie weiter hinein, damit die Falten nicht an der Kante enden."""
    h, w = photo.shape[0] // 4, photo.shape[1] // 4
    small = cv2.resize(photo, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32)
    corners = np.array([(x * Z / 4, y * Z / 4) for x, y in FIELD], np.float32)
    hole = np.zeros((h, w), np.uint8)
    cv2.fillConvexPoly(hole, corners.round().astype(np.int32), 1)
    hole = cv2.dilate(hole, np.ones((5, 5), np.uint8)) > 0
    grey = small.mean(2)
    tone = np.log((grey + 12) / (np.median(grey[cv2.dilate(hole.astype(np.uint8), np.ones((31, 31), np.uint8)).astype(bool) & ~hole]) + 12))
    near = distance_transform_edt(hole, return_distances=False, return_indices=True)
    run = np.where(hole, tone[near[0], near[1]], tone)
    for _ in range(900):
        run = np.where(hole, cv2.blur(run, (3, 3)), tone)
    rng = np.random.default_rng(11)
    yy, xx = np.mgrid[0:h, 0:w]
    inside = distance_transform_edt(hole)
    # Ungleich dichte Punkte: kleine Knicke zum Rand hin, weite ruhige Flächen in der prall gefüllten Mitte.
    pts = [(x, y) for x in range(-40, w + 60, 40) for y in (-40, h + 40)] + [(x, y) for y in range(0, h, 40) for x in (-40, w + 40)]
    while len(pts) < 420:
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        if rng.uniform() < 0.10 + 0.9 * np.exp(-inside[int(y), int(x)] / 20):
            pts.append((x, y))
    fine = LinearNDInterpolator(pts, rng.normal(0, 1, len(pts)))(xx, yy)
    height = 1.9 * gaussian_filter(fine, 1.6) + 1.2 * gaussian_filter(fine, 4)
    wide = gaussian_filter(rng.normal(0, 1, (h, w)), 26)
    height = height + wide / wide.std() * 2.0
    gy, gx = np.gradient(height)
    # Knicke liegen verstreut, dazwischen bleibt die Folie glatt.
    patch = gaussian_filter(rng.normal(0, 1, (h, w)), 16)
    patch = np.clip(0.55 + 0.45 * patch / patch.std(), 0.12, 1.2)
    crumple = patch * (0.62 + 0.60 * np.exp(-inside / 18))
    slope = -(gx * 0.75 + gy * 0.65) * crumple
    slope = 0.30 * np.tanh(slope / 0.30)
    light = 0.905 + 0.80 * slope + 0.10 * np.clip(run, -1.6, 0.8)
    shine = np.clip((slope - 0.075) / 0.14, 0, 1) ** 1.4
    size = (photo.shape[1], photo.shape[0])
    up = lambda v: cv2.resize(v.astype(np.float32), size, interpolation=cv2.INTER_CUBIC)
    return up(np.clip(light, 0.62, 1.0)), up(shine), up(gaussian_filter(gx * crumple, 9)), up(gaussian_filter(gy * crumple, 9))


def back(code, photo, sheet):
    label = json.loads((RES / ("DemoLabel.json" if code == "de" else f"DemoLabel.{code}.json")).read_text())
    flat, box, rows = printed(label)
    light, shine, gx, gy = sheet
    w, h = FLAT
    corners = [(0, 0), (w, 0), (w, h), (0, h)]
    H = np.append(homography([(x * Z, y * Z) for x, y in FIELD], corners), 1).reshape(3, 3)
    yy, xx = np.mgrid[0:photo.shape[0], 0:photo.shape[1]].astype(np.float32)
    px, py = xx + gx * BEND, yy + gy * BEND
    middle, half = (FIELD[0][0] + FIELD[1][0]) * Z / 2, (FIELD[1][0] - FIELD[0][0]) * Z / 2
    py = py + BOW * (((xx - middle) / half) ** 2 - 0.4)
    base = H[2, 0] * px + H[2, 1] * py + H[2, 2]
    u = ((H[0, 0] * px + H[0, 1] * py + H[0, 2]) / base).astype(np.float32)
    v = ((H[1, 0] * px + H[1, 1] * py + H[1, 2]) / base).astype(np.float32)
    ink = cv2.remap(np.asarray(flat).astype(np.float32), u, v, cv2.INTER_CUBIC, borderValue=(255, 255, 255)) / 255
    ink = cv2.GaussianBlur(np.clip(ink, 0, 1), (0, 0), 0.9)
    # Druckfarbe deckt nie ganz gleichmäßig.
    spots = np.random.default_rng(5).normal(0, 1, photo.shape[:2]).astype(np.float32)
    spots = cv2.GaussianBlur(spots, (0, 0), 1.6)
    ink = 1 - (1 - ink) * np.clip(0.93 + spots / spots.std() * 0.045, 0.78, 1)[..., None]
    # Gedrucktes Feld: etwas größer als das leere im Foto, runde Ecken, weiche Kante, folgt denselben Falten.
    over, r = 14, 32
    dx = np.abs(u - w / 2) - (w / 2 + over - r)
    dy = np.abs(v - h / 2) - (h / 2 + over - r)
    far = np.hypot(np.maximum(dx, 0), np.maximum(dy, 0)) + np.minimum(np.maximum(dx, dy), 0) - r
    cover = cv2.GaussianBlur(np.clip(0.5 - far / 2, 0, 1).astype(np.float32), (0, 0), 1.6)[..., None]
    # Weiß auf violetter Folie: Schatten werden leicht violett, der Glanz liegt auch über der Schrift.
    dark = (1 - light)[..., None]
    paper = np.clip(light[..., None] - dark * np.array([0.06, 0.22, 0.0], np.float32), 0, 1) * np.array([0.985, 0.975, 0.99], np.float32)
    film = ink * paper
    film = film + (1 - film) * (shine * 0.34)[..., None]
    noise = np.random.default_rng(3).normal(0, 1, (photo.shape[0] // Z, photo.shape[1] // Z)).astype(np.float32)
    film = film + cv2.resize(noise, (photo.shape[1], photo.shape[0]))[..., None] * 0.020
    done = np.clip(photo * (1 - cover) + film * 255 * cover, 0, 255)
    # Das Wort allein, durch dieselbe Verformung geschickt: daraus Lage, Größe und Neigung des Strichs.
    word = np.zeros((h, w), np.float32)
    x0, y0, x1, y1 = [round(c) for c in box]
    word[y0:y1, x0:x1] = 255 - np.asarray(flat.convert("L"))[y0:y1, x0:x1]
    ys, xs = np.where(cv2.remap(word, u, v, cv2.INTER_LINEAR, borderValue=0) > 90)
    # Neigung an der Zeile gemessen, nicht an den Buchstaben (ein g am Anfang täuschte sonst ein Gefälle vor).
    row = np.zeros((h, w), np.float32)
    row[y0:y1, x0:x1] = 1
    ry, rx = np.where(cv2.remap(row, u, v, cv2.INTER_LINEAR, borderValue=0) > 0.5)
    columns = np.arange(rx.min() + 8, rx.max() - 8)
    middle = np.bincount(rx - rx.min(), ry) / np.bincount(rx - rx.min())
    angle = np.arctan(np.polyfit(columns, middle[columns - rx.min()], 1)[0])
    cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    a = (xs - cx) * np.cos(angle) + (ys - cy) * np.sin(angle)
    b = (ys - cy) * np.cos(angle) - (xs - cx) * np.sin(angle)
    ma, mb = (a.min() + a.max()) / 2, (b.min() + b.max()) / 2
    cx, cy = cx + ma * np.cos(angle) - mb * np.sin(angle), cy + ma * np.sin(angle) + mb * np.cos(angle)
    # Schnittkanten im Foto: die beiden Zeilengrenzen, in der Mitte des Feldes zurückgerechnet.
    back_to_photo = np.linalg.inv(H)
    edges = []
    for row_y in rows:
        point = back_to_photo @ np.array([w / 2, row_y, 1.0])
        edges.append(point[1] / point[2] / Z)
    bw, bh = np.ptp(a) + 1, np.ptp(b) + 1
    return Image.fromarray(done.round().astype(np.uint8)), (cx - bw / 2, cy - bh / 2, bw, bh, np.degrees(angle)), edges


for key in PACKS:
    pack(key)

photo = Image.open(SRC / "listinta-rueckseite.png").convert("RGB")
photo = np.asarray(photo.resize((photo.width * Z, photo.height * Z), Image.LANCZOS)).astype(np.float32)
sheet = foil(photo)
marks = {}
for code in LANGS:
    done, box, edges = back(code, photo, sheet)
    if code == "de":
        done.resize((1066, 1600), Image.LANCZOS).save(OUT / "demo-scan.jpg", quality=86)
    x0, y0, x1, y1 = [round(v * Z) for v in (SIDES[0], edges[0], SIDES[1], edges[1])]
    cut = done.crop((x0, y0, x1, y1))
    marks[code] = [round(float(v), 4) for v in ((box[0] - x0) / cut.width, (box[1] - y0) / cut.height,
                                               box[2] / cut.width, box[3] / cut.height, box[4])]
    cut.resize((1200, round(1200 * cut.height / cut.width)), Image.LANCZOS).save(OUT / f"etikett-{code}.jpg", quality=84)
(RES / "DemoMarks.json").write_text("{\n" + ",\n".join(f'  "{k}": {json.dumps(v)}' for k, v in marks.items()) + "\n}\n")
print(marks)
