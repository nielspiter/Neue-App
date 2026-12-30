#!/usr/bin/env python3
"""Macht aus freigestellten Kleidungsbildern den Satz in Resources/Demo und zeigt ihn gefärbt, so wie die App ihn zeigt.

    python3 tools/kleider.py bauen <Ordner>          kleid-<Schnitt>.png werden zu stoff-<Schnitt>.png, dazu die Teile des Beispiel-Schranks
    python3 tools/kleider.py fotos <Ordner>          jetziger Satz: faden2-stoff-<Schnitt>.png und faden2-teil-<Name>.png (Zweig claude/freie-fotos, erzeugt/)
    python3 tools/kleider.py blatt <Ziel.png>        alle Kombis aus Fragebogen und Beispiel-Schrank, hell und dunkel, auf einem Blatt

`curve` ist der Zwilling von `Cloth.curve` in Style.swift, `PLACE` von `StagePlan`: Änderungen immer an beiden Stellen.
Braucht numpy, opencv-python und pillow."""
import pathlib, re, sys
import cv2
import numpy as np
from PIL import Image, ImageDraw

APP = pathlib.Path(__file__).resolve().parent.parent
OUT = APP / "Resources" / "Demo"
MIDDLE = 200          # Grauwert, der genau die Farbe des Teils bekommt
SIDE = 720


# MARK: Färben

def light(value):
    """sRGB 0…1 → lineares Licht."""
    value = np.asarray(value, float)
    return np.where(value <= 0.04045, value / 12.92, ((value + 0.055) / 1.055) ** 2.4)


def coded(value):
    value = np.clip(value, 0, 1)
    return np.where(value <= 0.0031308, value * 12.92, 1.055 * value ** (1 / 2.4) - 0.055)


def tone(y):
    """Helligkeit, wie das Auge sie sieht (0…100), aus linearem Licht."""
    return np.where(y > 0.008856, 116 * np.cbrt(y) - 16, 903.3 * y)


def untone(l):
    return np.where(l > 8, ((l + 16) / 116) ** 3, l / 903.3)


def tint(text, floor=0.24):
    r, g, b = (int(text.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
    lift = max(floor - (r + g + b) / 3, 0)
    return min(r + lift, 1), min(g + lift, 1), min(b + lift, 1)


THREAD = (0.72, 0.53, 0.32)


def curve(text, denim=False, floor=0.24):
    """256 Grauwerte → Farbe. Falten dunkler Stoffe heben sich durch Licht ab, die heller durch Schatten; Weiß bleibt weiß.
    Jeans: Abgeriebenes wird fast weiß statt nur heller, und die Werte über 250 sind die Ziernaht."""
    colour = light(np.array(tint(text, floor)))
    y = max(float(colour @ [0.2126, 0.7152, 0.0722]), 0.0001)
    base = float(tone(y))
    dark = 1 - base / 100
    white = 0.75 if denim else 0.4
    step = tone(light(np.arange(256) / 255)) - float(tone(light(MIDDLE / 255)))
    up = base + step * min(0.45 + 1.2 * dark, (99.5 - base) / 16)
    down = base * np.maximum(1 + step / 80 * (0.75 + 0.95 * dark), 0.12)
    goal = untone(np.where(step > 0, up, down))
    ratio = goal / y
    sheen = np.maximum(goal - y, 0)
    out = np.where((step > 0)[:, None], colour + sheen[:, None] * ((1 - white) * colour / y + white), colour * ratio[:, None])
    out = coded(out)
    if denim:
        for index in range(251, 256):
            share = (index - 250) / 5 * 0.85
            out[index] = out[MIDDLE] * (1 - share) + np.array(THREAD) * share
    return np.round(out * 255).astype(np.uint8)


def dyed(name, text, floor=0.24):
    image = np.array(Image.open(OUT / f"stoff-{name}.png").convert("LA"))
    return Image.fromarray(np.dstack([curve(text, name == "jeans", floor)[image[..., 0]], image[..., 1]]), "RGBA")


# MARK: Bauen

def clean(path):
    """Ohne Rand, ohne Flusen, Kante ohne Saum: Der Rand bekommt die Farbe von innen."""
    image = np.array(Image.open(path).convert("RGBA")).astype(np.float32)
    alpha = image[..., 3]
    count, labels, stats, _ = cv2.connectedComponentsWithStats((alpha > 60).astype(np.uint8))
    biggest = stats[1:, cv2.CC_STAT_AREA].max()
    keep = np.isin(labels, [i for i in range(1, count) if stats[i, cv2.CC_STAT_AREA] > biggest * 0.02])
    keep = cv2.dilate(keep.astype(np.uint8), np.ones((3, 3), np.uint8))
    alpha = np.where(alpha > 225, 255, alpha) * keep
    alpha = cv2.erode(alpha, np.ones((3, 3), np.uint8))
    solid = cv2.erode((alpha > 250).astype(np.uint8), np.ones((3, 3), np.uint8)).astype(np.float32)
    weight = cv2.GaussianBlur(solid, (0, 0), 2)
    inner = cv2.GaussianBlur(image[..., :3] * solid[..., None], (0, 0), 2) / np.maximum(weight, 1e-3)[..., None]
    rim = (solid == 0) & (weight > 0.01)
    image[..., :3][rim] = inner[rim]
    image[..., 3] = alpha
    ys, xs = np.where(alpha > 40)
    return image[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def fit(image, side=SIDE):
    factor = min(side / max(image.shape[:2]), 1)
    pre = image.copy()
    pre[..., :3] *= pre[..., 3:] / 255
    pre = cv2.resize(pre, None, fx=factor, fy=factor, interpolation=cv2.INTER_AREA)
    alpha = np.clip(pre[..., 3:], 0, 255)
    return np.dstack([np.where(alpha > 1, pre[..., :3] / np.maximum(alpha, 1) * 255, 0), alpha])


def cloth(image, folds=1.5, grain=1.5, contrast=1.0):
    """Stoff ohne Farbe: mittlerer Ton auf MIDDLE, Falten und Nähte so kräftig, dass sie auch klein zu sehen sind."""
    gray, alpha = image[..., :3].mean(axis=2), image[..., 3] / 255
    solid = alpha > 0.95

    def soft(sigma):
        return cv2.GaussianBlur(gray * alpha, (0, 0), sigma) / np.maximum(cv2.GaussianBlur(alpha, (0, 0), sigma), 0.02)

    wide, fine = soft(max(gray.shape) * 0.045), soft(1.6)
    out = (wide - np.median(wide[solid])) * contrast + (fine - wide) * folds + (gray - fine) * grain
    out -= np.median(out[solid])
    # Lichter laufen weich aus, damit nichts ausfrisst.
    out = np.where(out > 0, 48 * np.tanh(out / 48), out)
    return np.dstack([np.clip(MIDDLE + out, 0, 255), image[..., 3]])


# Nähte der Jeans in Punkten des fertigen Bildes (720 hoch), am Foto abgelesen.
SEAMS = [[(24, 22.5), (62, 32.5), (100, 37), (136, 39)], [(144, 38.5), (180, 36.5), (215, 33), (262, 22.5)],
         [(58, 36), (56, 52), (46, 71), (28, 82.5), (10, 86.5)], [(61.5, 58), (53, 75), (36, 88), (9, 94)],
         [(226, 38), (231, 58), (243, 76), (258, 84), (278, 88)], [(224, 52), (232, 72), (246, 87), (277, 95)],
         [(163.5, 44), (163.5, 104), (157, 122), (142, 132)], [(166, 44), (166, 108), (159, 126), (143, 135)],
         [(21, 43), (57, 50)], [(20, 708), (98, 708)], [(186, 708), (264, 708)]]


def smooth(points, count=160):
    points = np.array(points, float)
    way = np.r_[0, np.cumsum(np.hypot(*np.diff(points, axis=0).T))]
    grid = np.linspace(0, way[-1], count)
    line = np.stack([np.interp(grid, way, points[:, i]) for i in (0, 1)], 1)
    pad = np.pad(line, ((8, 8), (0, 0)), mode="reflect", reflect_type="odd")
    return np.stack([np.convolve(pad[:, i], np.ones(17) / 17, "valid") for i in (0, 1)], 1)


def denim(image):
    """Ausgewaschen auf Schenkel und Knie, dazu die helle Ziernaht (Grauwerte 251 bis 255, siehe `curve`)."""
    high, wide = image.shape[:2]
    yy, xx = np.mgrid[:high, :wide].astype(float)
    wash = 0
    for top, low in ((76, 56), (210, 228)):
        middle = top + (low - top) * (yy - 200) / 500
        wash = wash + np.exp(-((xx - middle) / 27) ** 2)
    wash = wash * np.clip((yy - 90) / 150, 0, 1) * np.clip((640 - yy) / 230, 0, 1)
    image[..., 0] = np.minimum(image[..., 0] + wash * 24 - 7, 250)
    seam = np.zeros((high * 4, wide * 4), np.uint8)
    for points in SEAMS:
        line = smooth(points)
        way = np.r_[0, np.cumsum(np.hypot(*np.diff(line, axis=0).T))]
        for start in np.arange(0, way[-1], 5.2):
            part = np.linspace(start, min(start + 3.9, way[-1]), 5)
            dash = np.stack([np.interp(part, way, line[:, i]) for i in (0, 1)], 1)
            cv2.polylines(seam, [np.round(dash * 4 + 2).astype(np.int32)], False, 255, 5, cv2.LINE_AA)
    cv2.circle(seam, (146 * 4, 31 * 4), 26, 130, -1, cv2.LINE_AA)
    seam = cv2.resize(seam, (wide, high), interpolation=cv2.INTER_AREA) / 255 * (image[..., 1] > 200)
    level = np.ceil(np.clip(seam, 0, 1) * 5)
    image[..., 0] = np.where(seam > 0.12, 250 + level, image[..., 0])
    return image


def save(name, image):
    image = np.clip(np.round(image), 0, 255).astype(np.uint8)
    Image.fromarray(image, "LA" if image.shape[2] == 2 else "RGBA").save(OUT / f"{name}.png", optimize=True)


def leather(image):
    """Der Lederschuh ist braun fotografiert: nur seine Helligkeit behalten, so weit gespreizt wie die hellen Teile."""
    tone_ = tone(light(image[..., :3] / 255) @ np.array([0.2126, 0.7152, 0.0722]))
    solid = image[..., 3] > 240
    gray = 200 + (tone_ - np.median(tone_[solid])) * 1.7
    return np.dstack([gray, gray, gray, image[..., 3]])


def brass(image, spots):
    """Knopf und Ringe der Tasche aus Messing."""
    lum = image[..., :3].astype(float).mean(axis=2)
    yy, xx = np.mgrid[:lum.shape[0], :lum.shape[1]]
    out = image.astype(float)
    for x, y, inner, outer in spots:
        far = np.hypot(xx - x, yy - y)
        if inner > 0:
            far = np.where((yy < y - 7) & (np.abs(xx - x) < 14), 0, far)   # hier liegt der Henkel über dem Ring
        share = (np.clip(outer - far + 0.5, 0, 1) * np.clip(far - inner + 0.5, 0, 1))[..., None]
        lit = np.clip(lum / max(lum[share[..., 0] > 0.5].mean(), 1), 0.45, 1.7)[..., None]
        out[..., :3] = out[..., :3] * (1 - share) + np.clip(np.array([176, 142, 84.0]) * lit, 0, 255) * share
    return out


def apart(image, gap=0.42):
    """Schuhe so weit auseinander, wie sie unter zwei Hosenbeinen stehen. `gap` in Schuhbreiten."""
    wide = image.shape[1]
    middle = wide // 2 + int(np.argmin(image[:, wide // 2 - 40:wide // 2 + 40, 3].sum(axis=0))) - 40
    left, right = image[:, :middle].copy(), image[:, middle:].copy()
    left[:, -1:, 3] *= 0.4
    right[:, :1, 3] *= 0.4
    return np.hstack([left, np.zeros((image.shape[0], int(wide / 2 * gap), 4), image.dtype), right])


def opened(image):
    """Der Mantel, wie er über einer Kombi liegt: Statt des Futters sieht man, was darunter ist."""
    hole = np.zeros((image.shape[0] * 4, image.shape[1] * 4), np.uint8)
    cv2.fillPoly(hole, [np.round(np.array(OPEN) * 4 + 2).astype(np.int32)], 255)
    hole = cv2.resize(hole, (image.shape[1], image.shape[0]), interpolation=cv2.INTER_AREA) / 255
    out = image.copy()
    out[..., -1] = out[..., -1] * (1 - hole)
    return out


def slim(image, share=0.9, end=150):
    """Der Bund etwas schmaler, damit er neben dem Bündchen des Pullovers nicht hervorsteht."""
    high, wide = image.shape[:2]
    yy, xx = np.mgrid[:high, :wide].astype(np.float32)
    ease = np.clip(yy / end, 0, 1)
    factor = share + (1 - share) * ease * ease * (3 - 2 * ease)
    pre = image.astype(np.float32)
    pre[..., :3] *= pre[..., 3:] / 255
    pre = cv2.remap(pre, (xx - wide / 2) / factor + wide / 2, yy, cv2.INTER_CUBIC, borderValue=(0, 0, 0, 0))
    alpha = np.clip(pre[..., 3:], 0, 255)
    return np.dstack([np.where(alpha > 1, pre[..., :3] / np.maximum(alpha, 1) * 255, 0), alpha])


def build(folder):
    folder = pathlib.Path(folder)
    source = {"tee": "tee-neu", "sneaker": "sneaker-vorn", "loafer": "loafer-vorn"}
    for name in CUTS:
        image = clean(folder / f"kleid-{source.get(name, name)}.png")
        image = fit(apart(image) if name in ("sneaker", "loafer") else image)
        image = cloth(leather(image) if name == "loafer" else image, **LOOK.get(name, {}))
        save("stoff-" + name, denim(image) if name == "jeans" else image)
        if name == "coat":
            save("stoff-coat-offen", opened(image))
    # Der Beispiel-Schrank: dieselben Teile fertig gefärbt, dazu zwei farbig fotografierte.
    for name, (cut, colour) in SAMPLES.items():
        image = np.array(dyed(cut, colour))
        save("teil-" + name, brass(image, BRASS) if cut == "bag" else image)
    save("teil-hemd", fit(clean(folder / "stilfaden-hemd.png")))
    chino = fit(clean(folder / "stilfaden-hose-chino.png"))
    chino[..., :3] = chino[..., :3] * 1.18 + 6   # etwas heller, sonst versinkt sie im Dunkelmodus
    save("teil-chino", slim(chino))


def cast(image, name):
    """Auf die Maße des bisherigen Bildes, damit `StagePlan`, `SEAMS` und die Mantelöffnung weiter passen."""
    wide, high = Image.open(OUT / f"{name}.png").size
    pre = image.copy()
    pre[..., :3] *= pre[..., 3:] / 255
    pre = cv2.resize(pre, (wide, high), interpolation=cv2.INTER_AREA)
    alpha = np.clip(pre[..., 3:], 0, 255)
    return np.dstack([np.where(alpha > 1, pre[..., :3] / np.maximum(alpha, 1) * 255, 0), alpha])


def tight(image):
    """Der schmale Spalt zwischen Ärmel und Mantel wird Schatten, sonst blitzt dort das Hemd durch."""
    alpha = np.pad(image[..., 1], ((0, 0), (40, 40)))
    closed = cv2.morphologyEx(alpha, cv2.MORPH_CLOSE, np.ones((1, 39), np.uint8))[:, 40:-40]
    gap = closed > image[..., 1]
    gap[:, 170:292] = False
    gap[:150] = False
    image[..., 0][gap] = image[..., 0][gap] * image[..., 1][gap] / 255 + 120 * (1 - image[..., 1][gap] / 255)
    image[..., 1][gap] = closed[gap]
    return image


def photos(folder):
    """Echte, getragene Stoffe: weniger nachgeschärft als `build`, die Falten sind schon im Foto."""
    folder = pathlib.Path(folder)
    for name in CUTS + ["coat-offen"]:
        image = cloth(cast(clean(folder / f"faden2-stoff-{name}.png"), "stoff-" + name), folds=1.15, grain=1.2, contrast=0.8)
        save("stoff-" + name, denim(image) if name == "jeans" else tight(image) if name == "coat-offen" else image)
    for name in list(SAMPLES) + ["hemd", "chino"]:
        image = cast(clean(folder / f"faden2-teil-{name}.png"), "teil-" + name)
        if name == "chino":
            image[..., :3] = image[..., :3] * 1.3 + 6   # etwas heller, sonst versinkt sie im Dunkelmodus
        save("teil-" + name, image)


CUTS = "jeans chino trousers shorts skirt tee shirt knit coat dress bag scarf loafer sneaker".split()
SAMPLES = {"jeans": ("jeans", "#2F4670"), "pullover": ("knit", "#E6DCC8"), "kleid": ("dress", "#E0B24A"),
           "schal": ("scarf", "#8E8E93"), "tasche": ("bag", "#1B1B1D")}
BRASS = [(53, 335, 14.5, 24), (476.5, 334, 14.5, 24), (263, 545.5, -1, 21)]
# Ränder der Mantelöffnung in Punkten des fertigen Bildes (720 hoch), am Foto abgelesen.
OPEN = [(177, 35), (188, 31), (200, 29), (231, 27), (262, 29), (274, 32), (284.5, 36), (280, 70), (271, 110), (265, 146), (260.3, 193),
        (258.4, 252), (259, 300), (261, 340), (261.5, 440), (262.5, 500), (264, 600), (265.8, 694), (266, 716), (190, 716), (191, 694),
        (195, 600), (198.3, 500), (199.3, 400), (200, 329), (201, 260), (200, 205), (196, 160), (189, 110), (183, 72)]
LOOK = {"jeans": dict(folds=1.9, grain=2.4), "chino": dict(folds=1.6, grain=1.2), "trousers": dict(folds=2.0, grain=1.0),
        "knit": dict(folds=1.5, grain=1.7), "scarf": dict(folds=1.0, grain=1.1), "sneaker": dict(folds=1.2, grain=1.4),
        "loafer": dict(folds=1.0, grain=1.0), "bag": dict(folds=1.4, grain=1.4)}


# MARK: Blatt

def place(kind, kinds, hem):
    """Zwilling von `StagePlan.frame`: x, y, Breite, Höhe des Feldes an der Figur."""
    coat = "outerwear" in kinds
    return {"outerwear": (-8, 0, 223, 348), "top": (0, 14 if coat else 0, 207, 222 if coat else 234),
            "dress": (0, 14 if coat else 0, 207, 440), "bottom": (20, 205, 167, 298), "shoes": (47, hem + 8, 113, 88)}[kind]


KIND = dict(jeans="bottom", chino="bottom", trousers="bottom", shorts="bottom", skirt="bottom", tee="top", shirt="top", hemd="top",
            knit="top", pullover="top", coat="outerwear", dress="dress", kleid="dress", loafer="shoes", sneaker="shoes")


def figure(pieces, scale, ground):
    """Eine Kombi, gelegt wie `OutfitFigure`. `pieces`: (Schnitt, Farbe) oder (teil-…, None)."""
    board = Image.new("RGBA", (int(207 * scale) + 40, int(612 * scale) + 8), (*ground, 255))
    kinds = [KIND[name] for name, _ in pieces]
    images = [Image.open(OUT / f"teil-{n}.png").convert("RGBA") if c is None else dyed("coat-offen" if n == "coat" else n, c, 0.12 if ground[0] > 128 else 0.24) for n, c in pieces]
    hem, spots = 504, {}
    for kind, image in sorted(zip(kinds, images), key=lambda pair: pair[0] not in ("bottom", "dress")):
        x, y, w, h = place(kind, kinds, hem)
        if kind == "shoes" and "bottom" in kinds and hem > 460:
            y -= 22   # `StagePlan.shoeLift`
        factor = min(w / image.width, h / image.height)
        wide, high = image.width * factor, image.height * factor
        top = y if kind in ("bottom", "outerwear", "shoes") else y + (h - high) / 2
        spots[kind] = (x + (w - wide) / 2, top, wide, high)
        if kind in ("bottom", "dress"):
            hem = top + high
    drawn = pieces[0][1] is not None
    order = {"shoes": 0, "bottom": 1, "top": 2, "dress": 3, "outerwear": 5 if drawn else 0}
    for kind, image in sorted(zip(kinds, images), key=lambda pair: order[pair[0]]):
        x, y, wide, high = spots[kind]
        part = image.resize((max(round(wide * scale), 1), max(round(high * scale), 1)), Image.LANCZOS)
        board.alpha_composite(part, (max(round(x * scale) + 20, 0), round(y * scale) + 4))
    return board


def outfits():
    """Die Kombis aus `StyleOutfit.pieces` (aus dem Quelltext gelesen) und die des Beispiel-Schranks."""
    text = (APP / "Sources" / "Views" / "StyleQuestions.swift").read_text(encoding="utf-8")
    text = text[text.index("enum StyleOutfit"):]
    found = [("Hemd, Jeans", [("hemd", None), ("jeans", None)]), ("Pullover, Chino", [("pullover", None), ("chino", None)]),
             ("Hemd, Chino", [("hemd", None), ("chino", None)]), ("Pullover, Jeans", [("pullover", None), ("jeans", None)]),
             ("Kleid", [("kleid", None)])]
    for case in re.split(r"case \"", text)[1:]:
        pieces = re.findall(r"\.(\w+), \"(#\w+)\"", case.split("default")[0])
        if len(pieces) > 1:
            found.append((case.split('"')[0], pieces))
    return found


def sheet(target, scale=0.95):
    sets = outfits()
    wide, high, columns = int(207 * scale) + 40, int(612 * scale) + 30, 10
    rows = (len(sets) + columns - 1) // columns
    board = Image.new("RGB", (wide * columns, high * rows * 2))
    for half, ground in enumerate([(255, 255, 255), (14, 14, 16)]):
        board.paste(ground, (0, half * rows * high, board.width, (half + 1) * rows * high))
        for index, (title, pieces) in enumerate(sets):
            spot = (index % columns * wide, (half * rows + index // columns) * high)
            board.paste(figure(pieces, scale, ground).convert("RGB"), spot)
            ImageDraw.Draw(board).text((spot[0] + 6, spot[1] + high - 14), title.split("::")[0], fill=(128, 128, 128))
    board.save(target)


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("bauen", "fotos", "blatt"):
        sys.exit(__doc__)
    {"bauen": build, "fotos": photos, "blatt": sheet}[sys.argv[1]](sys.argv[2])
