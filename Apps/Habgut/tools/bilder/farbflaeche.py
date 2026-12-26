"""Farbfläche je Möbel: nur der Teil, der die erkannte Farbe annimmt (Bezug, Holz, Lack), als Graustufen mit Licht und
Schatten. Helle Kissen, Griffe, Bücher und Bildschirme bleiben, wie sie sind. Die App legt die Fläche eingefärbt über das Bild.
python3 Apps/Habgut/tools/bilder/farbflaeche.py   (liest m-*-frei, schreibt m-*-farbe)"""
import json, pathlib
import numpy as np
from PIL import Image, ImageFilter
ORT = pathlib.Path(__file__).resolve().parents[2] / "Resources/Assets.xcassets/Moebel"
# Sättigung (von, bis) der Töne, die zum Stück selbst gehören, Angleichung heller und dunkler Flächen, Anteil der Höhe
STUECKE = {
    "sofa": (.36, 1.1, .8, 1), "sessel": (.36, 1.1, .8, 1), "tisch": (.3, 1.1, .8, 1), "esstisch": (0, 1.1, .6, 1),
    "regal": (0, .4, .6, 1), "regal2": (0, .4, .6, 1), "lampe": (.1, .5, .8, .36), "teppich": (.2, .6, .8, 1),
    "bett": (.42, .7, .7, 1), "schrank": (.1, .61, .6, 1), "schreibtisch": (.1, .5, .7, 1), "laptop": (0, .2, .7, 1),
    "kommode": (0, .5, .6, 1), "herd": (0, .6, .55, 1), "waschmaschine": (0, .5, .6, 1), "kiste": (0, 1.1, .5, 1),
}

def weich(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

for name, (von, bis, g, hoehe) in STUECKE.items():
    bild = np.asarray(Image.open(ORT / f"m-{name}-frei.imageset/m-{name}-frei.png").convert("RGBA")).astype(float) / 255
    rgb, deck = bild[..., :3], bild[..., 3]
    hell, dunkel = rgb.max(-1), rgb.min(-1)
    satt = (hell - dunkel) / np.maximum(hell, 1e-6)
    maske = (1 - weich(satt, bis - .012, bis + .012)) * (weich(satt, von - .02, von + .02) if von > 0 else 1)
    if name in ("herd", "waschmaschine"): maske = maske * weich(hell, .36, .42)
    # Kochfelder und Topf stehen auf der hellen Platte.
    if name == "herd": maske[:90] *= weich(hell[:90], .66, .74)
    if name in ("sofa", "sessel", "bett"):
        flaeche = Image.fromarray((maske * 255).astype("uint8")).filter(ImageFilter.MedianFilter(5))
        maske = np.asarray(flaeche).astype(float) / 255
    maske[int(maske.shape[0] * hoehe):] = 0
    # Beine der Lampe: in jeder Farbe fast schwarz, blau bleiben sie nur in der Zeichnung ohne echte Sachen.
    beine = np.zeros_like(maske)
    if name == "lampe":
        beine = weich(satt, .52, .6)
        beine[int(beine.shape[0] * hoehe):] = 1
    licht = rgb @ np.array([.3, .59, .11])
    licht = np.clip(licht / np.percentile(licht[(maske > .9) & (deck > .9)], 97), 0, 1.04) ** g
    licht = np.where(beine > maske, .2 + .1 * licht, licht)
    maske = np.maximum(maske, beine)
    aus = np.dstack([np.clip(licht, 0, 1)] * 3 + [maske * deck])
    ziel = ORT / f"m-{name}-farbe.imageset"
    ziel.mkdir(exist_ok=True)
    Image.fromarray((aus * 255).round().astype("uint8")).save(ziel / f"m-{name}-farbe.png", optimize=True)
    inhalt = {"images": [{"filename": f"m-{name}-farbe.png", "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}
    (ziel / "Contents.json").write_text(json.dumps(inhalt, indent=2) + "\n", encoding="utf-8")
print(f"{len(STUECKE)} Farbflächen")
