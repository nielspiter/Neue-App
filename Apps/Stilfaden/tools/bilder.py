#!/usr/bin/env python3
"""Macht aus freigestellten Kleidungsbildern EINEN Satz für Resources/Demo: gleiches flaches Licht, gleiche Kanten,
ohne Rand beschnitten, längste Seite 700. Die App stellt die Teile damit überall gleich groß und bündig.

    python3 tools/bilder.py <Bild> <Name>        z. B.  tools/bilder.py sneaker.png teil-sneaker

    python3 tools/bilder.py <Bild> stoff-knit    ersetzt den neutralen Pullover (Farbe weg, die App färbt ihn)

Heißt der Name wie eine Datei in Resources/Demo, wird genau dieses Teil ausgetauscht; am Code ändert sich nichts.
Das Bild ist eine PNG mit durchsichtigem Grund oder ein Foto von oben auf gleichmäßig hellem Grau (wird freigestellt).
Herkunft und Lizenz danach in BILDNACHWEISE.md eintragen. Braucht numpy, opencv-python und pillow."""
import pathlib, sys
import cv2
import numpy as np
from PIL import Image

SIDE = 700
OUT = pathlib.Path(__file__).resolve().parent.parent / "Resources" / "Demo"


def cut(image):
    """Freistellen vor gleichmäßigem Grund: was vom Rand her erreichbar ist und dem Grund gleicht, wird durchsichtig."""
    lab = cv2.cvtColor(image[..., :3], cv2.COLOR_BGR2LAB).astype(np.float32)
    edge = np.concatenate([lab[:8].reshape(-1, 3), lab[-8:].reshape(-1, 3), lab[:, :8].reshape(-1, 3), lab[:, -8:].reshape(-1, 3)])
    ground = np.median(edge, axis=0)
    near = np.linalg.norm(cv2.GaussianBlur(lab, (0, 0), 1.2) - ground, axis=2)
    # Grund ist nur, was am Bildrand hängt. Helle Stellen im Teil bleiben; Öffnungen (Henkel) nur, wenn sie genau dem Grund gleichen.
    count, labels, stats, _ = cv2.connectedComponentsWithStats((near < 6).astype(np.uint8), connectivity=4)
    border = set(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]).tolist()) - {0}
    for i in range(1, count):
        if i not in border and stats[i, cv2.CC_STAT_AREA] > labels.size * 0.01 and near[labels == i].mean() < 1.5:
            border.add(i)
    solid = (~np.isin(labels, list(border))).astype(np.uint8)
    solid = cv2.morphologyEx(solid, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    count, labels, stats, _ = cv2.connectedComponentsWithStats(solid)
    biggest = stats[1:, cv2.CC_STAT_AREA].max() if count > 1 else 0
    keep = [i for i in range(1, count) if stats[i, cv2.CC_STAT_AREA] > biggest * 0.2]
    alpha = np.isin(labels, keep).astype(np.float32) * 255
    return np.dstack([image[..., :3], cv2.GaussianBlur(alpha, (0, 0), 1.0)]).astype(np.uint8)


def even_light(image, strength=0.5):
    """Flaches Licht von oben: große Hell-Dunkel-Verläufe halbieren, Stoff und Falten bleiben. Dunkle Ränder heben."""
    bgr, alpha = image[..., :3].astype(np.float32), image[..., 3].astype(np.float32) / 255
    light = bgr.max(axis=2) + 1
    sigma = max(image.shape[:2]) * 0.028
    soft = cv2.GaussianBlur(light * alpha, (0, 0), sigma) / np.maximum(cv2.GaussianBlur(alpha, (0, 0), sigma), 0.02)
    solid = alpha > 0.9
    middle = float(np.median(light[solid]))
    gain = np.clip(np.power(middle / np.maximum(soft, 1), strength), 0.6, 1.9)
    return np.dstack([np.clip(bgr * gain[..., None], 0, 255), alpha * 255]).astype(np.uint8)


def trim(image, inset=1):
    """Einen Bildpunkt Kante wegnehmen (kein heller oder dunkler Saum) und ohne Rand beschneiden."""
    alpha = cv2.erode(image[..., 3], np.ones((3, 3), np.uint8), iterations=inset)
    solid = cv2.erode((image[..., 3] > 240).astype(np.uint8), np.ones((5, 5), np.uint8))
    # Farbe des Randes aus dem Inneren, sonst schimmert der alte Grund durch.
    weight = cv2.GaussianBlur(solid.astype(np.float32), (0, 0), 3)
    inner = cv2.GaussianBlur(image[..., :3].astype(np.float32) * solid[..., None], (0, 0), 3) / np.maximum(weight, 1e-3)[..., None]
    rim = (solid == 0) & (weight > 0.02) & (image[..., 3] < 250)
    bgr = image[..., :3].astype(np.float32)
    bgr[rim] = inner[rim]
    out = np.dstack([np.clip(bgr, 0, 255), alpha]).astype(np.uint8)
    ys, xs = np.where(alpha > 12)
    return out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def fit(image, side=SIDE):
    factor = side / max(image.shape[:2])
    pre = image.astype(np.float32)
    pre[..., :3] *= pre[..., 3:] / 255
    pre = cv2.resize(pre, None, fx=factor, fy=factor, interpolation=cv2.INTER_AREA if factor < 1 else cv2.INTER_CUBIC)
    alpha = np.clip(pre[..., 3:], 0, 255)
    pre[..., :3] = np.where(alpha > 1, pre[..., :3] / np.maximum(alpha, 1) * 255, 0)
    return np.dstack([np.clip(pre[..., :3], 0, 255), alpha]).astype(np.uint8)


def finish(image):
    return fit(trim(even_light(image)))


def neutral(image):
    """Stoff ohne Farbe, im Mittel fast weiß: Die App multipliziert die Farbe des Teils darüber."""
    gray = cv2.cvtColor(image[..., :3], cv2.COLOR_BGR2GRAY).astype(np.float32)
    middle = float(np.median(gray[image[..., 3] > 240]))
    gray = np.clip(gray * 236 / max(middle, 1), 0, 255)
    return np.dstack([gray, gray, gray, image[..., 3]]).astype(np.uint8)


def write(name, image):
    """Fertig in den Beispiel-Satz legen. `stoff-…` ohne Farbe und kleiner, alles andere wie fotografiert."""
    target = OUT / (name + ".png")
    if name.startswith("stoff-"):
        done = fit(trim(neutral(image)), 560)
        Image.fromarray(done[..., [0, 3]], "LA").save(target, optimize=True)
    else:
        cv2.imwrite(str(target), finish(image), [cv2.IMWRITE_PNG_COMPRESSION, 9])
    print(target)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    source = cv2.imread(sys.argv[1], cv2.IMREAD_UNCHANGED)
    if source is None:
        sys.exit("Bild nicht lesbar: " + sys.argv[1])
    if source.ndim == 2:
        source = cv2.cvtColor(source, cv2.COLOR_GRAY2BGR)
    if source.shape[2] == 3 or source[..., 3].min() > 250:
        source = cut(source[..., :3])
    write(sys.argv[2], source)
