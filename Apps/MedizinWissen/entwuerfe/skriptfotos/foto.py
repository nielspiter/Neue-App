"""Legt die gesetzten Beispielseiten perspektivisch auf das Foto eines leeren Blatts und schreibt Bilder und Wortlagen in Resources.
Aufruf: python3 foto.py <Arbeitsordner von seiten.js> <blatt-skript.png>
Das Blatt ist ein mit KI erzeugtes Beispielbild (OpenAI), Dezember 2026. Vier Lagen (gespiegelt, gedreht), damit jede Seite ein eigenes Foto ist."""
import json, pathlib, sys
import cv2, numpy as np

work, sheet = pathlib.Path(sys.argv[1]), cv2.imread(sys.argv[2]).astype(np.float32) / 255
RES = pathlib.Path(__file__).resolve().parents[2] / "Resources"
H, W = sheet.shape[:2]
# Ecken des Blatts: oben links, oben rechts, unten rechts, unten links.
CORNERS = np.float32([[37, 117], [974, 113], [999, 1497], [22, 1500]])
# Spiegeln waagerecht/senkrecht, Ausschnitt (x, y, Breite) im Bild, Belichtung, Farbton (B, G, R).
LOOK = {
    "diabetes": (0, 0, (0, 46, 1024), 1.07, (1.0, 1.0, 1.0)),
    "kidney": (1, 0, (0, 42, 1024), 1.10, (1.012, 1.0, .992)),
    "antidiabetics": (1, 1, (0, 8, 1024), 1.05, (.985, 1.0, 1.012)),
    "pancreas": (0, 1, (0, 14, 1024), 1.09, (1.0, 1.0, 1.0)),
}
ASPECT = 1.43
OUT_W = 1432

words = json.loads((work / "woerter.json").read_text())
for name, entry in words.items():
    fx, fy, (cx, cy, cw), gain, tint = LOOK[name.split("-")[0]]
    photo, corners = sheet, CORNERS.copy()
    if fx: photo, corners = photo[:, ::-1], corners[[1, 0, 3, 2]] * [-1, 1] + [W, 0]
    if fy: photo, corners = photo[::-1], corners[[3, 2, 1, 0]] * [1, -1] + [0, H]
    s = OUT_W / cw
    size = (OUT_W, round(OUT_W * ASPECT))
    move = np.float32([[s, 0, -cx * s], [0, s, -cy * s]])
    ground = cv2.warpAffine(np.ascontiguousarray(photo), move, size, flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
    target = np.float32((corners - [cx, cy]) * s)
    page = cv2.imread(str(work / f"{name}.png")).astype(np.float32) / 255
    ph, pw = page.shape[:2]
    # Vor dem Verkleinern weichzeichnen, sonst flimmert die Schrift.
    page = cv2.GaussianBlur(page, (0, 0), 1.15)
    M = cv2.getPerspectiveTransform(np.float32([[0, 0], [pw, 0], [pw, ph], [0, ph]]), target)
    print_ = cv2.warpPerspective(page, M, size, flags=cv2.INTER_AREA, borderValue=(1, 1, 1))
    # Druckfarbe ist nie ganz schwarz und nimmt das Licht des Papiers an: Multiplikation.
    out = ground * (.09 + .91 * print_) * gain * np.float32(tint)
    out = np.where(out > .9, .9 + .1 * np.tanh((out - .9) / .1), out)   # helle Stellen weich begrenzen
    out += np.random.default_rng(3).normal(0, .006, out.shape[:2])[..., None]
    cv2.imwrite(str(RES / f"Sample-{name}.jpg"), np.uint8(np.clip(out, 0, 1) * 255 + .5), [cv2.IMWRITE_JPEG_QUALITY, 84])

    k = pw / 1000
    boxes = []
    for row in entry["rows"]:
        line = []
        for i, (a, z) in enumerate(row["words"]):
            # Die schräge blaue Tinte läuft am Zeilenende über das gemessene Wort hinaus.
            if name.startswith("antidiabetics") and i == len(row["words"]) - 1: z += 8.6
            quad = np.float32([[[a, row["y"]], [z, row["y"]], [z, row["y"] + 42], [a, row["y"] + 42]]]) * k
            q = cv2.perspectiveTransform(quad, M)[0] / size
            # Waagerechtes Rechteck um die Wortmitte: So bleibt die Höhe die echte Zeilenhöhe, auch wenn die Zeile einen Hauch schräg liegt.
            (x0, _), (x1, _) = q.min(0), q.max(0)
            height = (q[3, 1] - q[0, 1] + q[2, 1] - q[1, 1]) / 2
            line.append([round(float(v), 4) for v in (x0, q[:, 1].mean() - height / 2, x1 - x0, height)])
        boxes.append(line)
    path = RES / f"{entry['file']}.json"
    data = json.loads(path.read_text())
    data.pop("boxes", None); data.pop("corners", None)
    text = json.dumps(data, ensure_ascii=False, indent=1)
    path.write_text(text[:-2] + ',\n "corners": ' + json.dumps([[round(float(v), 4) for v in p] for p in target / size]) + ',\n "boxes": ' + json.dumps(boxes, separators=(",", ":")) + "\n}\n")
