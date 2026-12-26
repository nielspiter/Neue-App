"""Letzter Schritt nach zuschnitt.py und farbflaeche.py, ohne neue Bilder zu rechnen:
- Teppich perspektivisch (hinten schmaler), damit er flach unter Sofa und Tisch liegt
- Schatten laufen vor dem Bildrand aus; der Schreibtisch steht mit Schatten an den Füßen auf dem Boden
- m-*-beispiel: Kissen, Bücher und Tischholz in den Farben von demo-scan.jpg, nur für das Beispielzimmer
python3 Apps/Habgut/tools/bilder/beispielfarben.py   (mehrfaches Ausführen ändert nichts mehr)"""
import json, pathlib
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
ORT = pathlib.Path(__file__).resolve().parents[2] / "Resources/Assets.xcassets/Moebel"
NAVY = np.array((18, 44, 86)) / 255

def pfad(name): return ORT / f"{name}.imageset/{name}.png"
def lade(name): return np.asarray(Image.open(pfad(name)).convert("RGBA")).astype(float) / 255
def schreib(bild, name):
    ziel = pfad(name)
    if not ziel.parent.exists():
        ziel.parent.mkdir()
        inhalt = {"images": [{"filename": ziel.name, "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}
        (ziel.parent / "Contents.json").write_text(json.dumps(inhalt, indent=2) + "\n", encoding="utf-8")
    Image.fromarray((bild.clip(0, 1) * 255).round().astype("uint8")).save(ziel, optimize=True)

def weich(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def perspektive(bild, einzug):
    """Hinterkante um `einzug` je Seite schmaler, Vorderkante bleibt; Tiefe entsprechend verkürzt."""
    h, w = bild.shape[:2]
    y, x = np.mgrid[0:h, 0:w].astype(float)
    t = (y + .5) / h
    breite = 1 - 2 * einzug * (1 - t)
    u = ((x + .5) / w - .5) / breite + .5
    v = 1 - (1 - t) / breite * (1 - 2 * einzug) 
    deck = np.dstack([bild[..., :3] * bild[..., 3:], bild[..., 3]])
    ort = [v * h - .5, u * w - .5]
    aus = np.dstack([ndimage.map_coordinates(deck[..., k], ort, order=1, mode="constant") for k in range(4)])
    aus[..., :3] /= np.maximum(aus[..., 3:], 1e-6)
    return aus

if lade("m-teppich-frei")[20, 12, 3] > .5:
    for name in ("m-teppich", "m-teppich-frei", "m-teppich-farbe"): schreib(perspektive(lade(name), .09), name)

# Lage des freien Stücks im Bild mit Schatten, in Pixeln (picture und body in Furniture.swift, 200 je Meter)
for name, (dx, dy) in {"lampe": (3, 0), "schreibtisch": (0, 0)}.items():
    ganz, frei = lade(f"m-{name}"), lade(f"m-{name}-frei")
    h, w = ganz.shape[:2]
    stueck = np.zeros((h, w))
    stueck[dy:dy + frei.shape[0], dx:dx + frei.shape[1]] = frei[..., 3][:h - dy, :w - dx]
    if name == "schreibtisch":
        # Kernschatten an beiden Füßen und unter der Platte; neu gesetzt statt addiert.
        y, x = np.mgrid[0:h, 0:w].astype(float)
        fuss = sum(np.exp(-((x - m) / 13) ** 2 - ((y - 203) / 8) ** 2) for m in (30, 278))
        unten = weich(x, 14, 40) * (1 - weich(x, 285, 325)) * weich(y, 108, 122) * (1 - weich(y, 196, 226))
        schatten = np.maximum(.3 * unten, .5 * np.clip(fuss, 0, 1))
    else:
        schatten = np.where(stueck < .02, ganz[..., 3], 0)
        y, x = np.mgrid[0:h, 0:w].astype(float)
        rand = weich(w - 1 - x, 0, 26) * weich(h - 1 - y, 0, 10)
        if schatten[:, -1].max() < .004: rand = 1
        schatten = schatten * rand
    farbe = np.zeros((h, w, 3)); fh, fw = frei.shape[:2]
    farbe[dy:dy + fh, dx:dx + fw] = frei[:h - dy, :w - dx, :3]
    deck = stueck + schatten * (1 - stueck)
    rgb = (farbe * stueck[..., None] + NAVY * (schatten * (1 - stueck))[..., None]) / np.maximum(deck[..., None], 1e-6)
    schreib(np.dstack([rgb, deck]), f"m-{name}")

def licht(bild, maske):
    wert = bild[..., :3] @ np.array([.3, .59, .11])
    return np.clip(wert / np.percentile(wert[maske > .9], 85), 0, 1.12)

# Sofa: linkes Kissen orange, rechtes blau, Füße aus Holz
sofa = lade("m-sofa-frei")
hell = sofa[..., :3].max(-1); satt = (hell - sofa[..., :3].min(-1)) / np.maximum(hell, 1e-6)
def groesstes(maske):
    teile, n = ndimage.label(ndimage.binary_opening(maske, iterations=2))
    groessen = ndimage.sum(maske, teile, range(1, n + 1))
    stueck = ndimage.binary_dilation(teile == 1 + int(np.argmax(groessen)), iterations=1)
    return ndimage.binary_closing(ndimage.binary_fill_holes(stueck), iterations=4)
h, w = hell.shape
y, x = np.mgrid[0:h, 0:w]
links = groesstes((satt < .3) & (x < w * .45))
# Das dunkle Kissen hebt sich in der Sättigung kaum vom Schatten ab: sein Umriss, am Bild gemessen.
umriss = [(293, 60), (299, 54), (311, 52), (340, 56), (371, 61), (378, 67), (378, 96), (376, 122), (373, 139), (366, 143), (336, 140), (306, 134), (295, 128), (292, 115), (291, 90)]
form = Image.new("L", (w * 4, h * 4))
ImageDraw.Draw(form).polygon([(a * 4, b * 4) for a, b in umriss], fill=255)
rechts = np.asarray(form.resize((w, h), Image.LANCZOS)) > 127
fuesse = (y > 209)
aus = np.zeros_like(sofa)
for maske, ton in ((links, (228, 146, 66)), (rechts, (56, 98, 150)), (fuesse, (196, 150, 98))):
    m = np.asarray(Image.fromarray((maske * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(.7))).astype(float) / 255
    l = licht(sofa, m * (sofa[..., 3] > .9))[..., None]
    if maske is links: l = np.maximum(l, .62)
    if maske is fuesse: l = .75 + .25 * l
    farbig = np.array(ton) / 255 * l
    aus[..., :3] = np.where(m[..., None] > .004, farbig, aus[..., :3]); aus[..., 3] = np.maximum(aus[..., 3], m * sofa[..., 3])
schreib(aus, "m-sofa-beispiel")

# Bücher: jeder Rücken ein Ton aus dem Foto
TOENE = [(74, 90, 118), (103, 128, 98), (196, 72, 56), (28, 52, 84), (222, 178, 74), (172, 140, 192), (230, 110, 72), (122, 156, 192), (240, 238, 232), (52, 96, 150)]
for nummer, name in enumerate(("regal", "regal2")):
    bild = lade(f"m-{name}-frei"); hell = bild[..., :3].max(-1); satt = (hell - bild[..., :3].min(-1)) / np.maximum(hell, 1e-6)
    buch = ndimage.binary_opening((satt > .42) & (bild[..., 3] > .9), iterations=1)
    aus = np.zeros_like(bild); zaehler = nummer * 3
    faecher, n = ndimage.label(ndimage.binary_closing(buch, np.ones((1, 9))))
    for fach in range(1, n + 1):
        ys, xs = np.where((faecher == fach) & buch)
        if len(xs) < 150: continue
        y0, y1 = ys.min(), ys.max() + 1
        # Kanten zwischen den Rücken: Sprung der Farbe in der Mitte des Fachs
        band = bild[(y0 + y1) // 2:y1 - 4, :, :3].mean(0)
        sprung = np.abs(np.diff(band, axis=0)).sum(-1)
        kanten, letzte = [xs.min()], xs.min()
        for k in range(xs.min() + 5, xs.max() - 4):
            if sprung[k] > .05 and sprung[k] == sprung[max(k - 3, 0):k + 4].max() and k - letzte > 6: kanten.append(k + 1); letzte = k
        kanten.append(xs.max() + 1)
        for a, b in zip(kanten, kanten[1:]):
            m = np.zeros_like(buch); m[y0:y1, a:b] = (bild[y0:y1, a:b, 3] > .9) & (satt[y0:y1, a:b] > .3)
            m = ndimage.binary_opening(ndimage.binary_closing(m), iterations=1)
            if not m.any(): continue
            wert = bild[..., :3] @ np.array([.3, .59, .11]); l = np.clip(wert / np.median(wert[m]), .55, 1.12)[..., None]
            ton = np.array(TOENE[(zaehler * 7 + fach * 3) % len(TOENE)]) / 255; zaehler += 1
            aus[m] = np.concatenate([ton * l, np.ones_like(l)], -1)[m]
    schreib(aus, f"m-{name}-beispiel")

# Couchtisch: das rötliche Holz aus dem Foto
tisch = lade("m-tisch-farbe")
schreib(np.dstack([tisch[..., :3] * np.array((186, 128, 84)) / 255, tisch[..., 3]]), "m-tisch-beispiel")
