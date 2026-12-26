# Setzt den erfundenen Beispielbrief (keine echte Behörde) auf das Foto eines leeren, gefalteten Blatts (Bildmodell, siehe APP.md).
# Aufruf: python3 beispielbrief.py blatt-brief.png Resources   → demo-scan.jpg (Beispiel in der App) und welcome-letter.jpg (Begrüßung)
import sys
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

S = 2                     # Text doppelt so fein wie das Foto
W, H = 1240, 1754         # A4
FONT = "/usr/share/fonts/truetype/liberation/LiberationSans-"
INK = (34, 35, 40)


def letter():
    page = Image.new("RGB", (W * S, H * S), (255, 255, 255))
    d = ImageDraw.Draw(page)

    def put(x, y, text, size, bold=False, fill=INK, anchor="la"):
        f = ImageFont.truetype(FONT + ("Bold" if bold else "Regular") + ".ttf", size * S)
        d.text((x * S, y * S), text, font=f, fill=fill, anchor=anchor)

    left, right = 96, 1144
    put(left, 78, "Finanzamt Musterstadt", 46, True)
    put(left, 136, "Steuerstraße 1 · 12345 Musterstadt", 25, fill=(80, 82, 90))
    put(right, 92, "Beispiel, kein echter Bescheid", 25, fill=(80, 82, 90), anchor="ra")
    for i, line in enumerate(["Frau", "Erika Beispiel", "Lindenweg 7", "12345 Musterstadt"]):
        put(left, 262 + i * 42, line, 32)
    # Kein Datum im Bild: Das Briefdatum im Beispiel wandert mit (immer eine Woche alt).
    put(right, 262, "Steuernummer 214/5032/1187", 27, anchor="ra")
    put(right, 304, "Geburtsdatum: 14.03.1985", 27, anchor="ra")
    put(left, 622, "Bescheid für 2025 über Einkommensteuer", 42, True)
    rows = [("Festgesetzte Einkommensteuer", "3.865,00 €"), ("Bereits gezahlt", "3.453,00 €"), ("Abschlusszahlung", "412,00 €")]
    for i, (a, b) in enumerate(rows):
        y = 718 + i * 48
        if i == 2:
            d.line((left * S, (y - 5) * S, right * S, (y - 5) * S), fill=(120, 122, 130), width=2 * S)
        put(left, y, a, 34, i == 2)
        put(right, y, b, 34, i == 2, anchor="ra")
    y = 896
    for block, size, bold, step in [
        (["Bei der Entfernungspauschale wurden 180 Arbeitstage anerkannt."], 34, False, 40),
        (["Die Abschlusszahlung ist innerhalb eines Monats nach", "Bekanntgabe dieses Bescheids zu entrichten."], 34, False, 48),
        (["Bankverbindung: Bundesbank, IBAN DE46 3705 0198 0000 1234 56,", "Verwendungszweck: 214/5032/1187 ESt 2025"], 29, False, 38),
        (["Rechtsbehelfsbelehrung"], 34, True, 52),
        (["Dieser Bescheid kann mit dem Einspruch angefochten werden. Der",
          "Einspruch ist innerhalb eines Monats nach Bekanntgabe dieses",
          "Bescheids beim oben genannten Finanzamt schriftlich oder", "elektronisch einzulegen."], 32, False, 46),
    ]:
        if bold:
            y = 1204      # unter dem zweiten Falz
        for line in block:
            put(left, y, line, size, bold)
            y += step
        y += 24 if not bold else 8
    put(left, H - 96, "Beispielbrief für Briefklar · erfunden, keine echte Behörde", 25, fill=(110, 112, 120))
    return np.asarray(page)[:, :, ::-1].astype(np.float32) / 255


# Ecken und Falze des Blatts im Foto (1024 × 1536): links, rechts von oben nach unten
EDGES = [((77, 281), (941, 286)), ((64, 688), (952, 689)), ((48, 1088), (968, 1082)), ((34, 1513), (985, 1508))]


def photo(path):
    base = cv2.imread(path)
    size = (base.shape[1] * S, base.shape[0] * S)
    base = cv2.resize(base, size, interpolation=cv2.INTER_LANCZOS4).astype(np.float32) / 255
    # Tageslicht: etwas heller und neutraler, Schatten und Falten bleiben.
    base = np.clip(base * np.array([1.045, 1.08, 1.115], np.float32), 0, 1)
    text = letter()
    ink = np.ones_like(base)
    for i in range(3):
        top, bottom = H * S * i / 3, H * S * (i + 1) / 3
        src = np.float32([[0, top], [W * S, top], [W * S, bottom], [0, bottom]])
        dst = np.float32([EDGES[i][0], EDGES[i][1], EDGES[i + 1][1], EDGES[i + 1][0]]) * S
        warped = cv2.warpPerspective(text, cv2.getPerspectiveTransform(src, dst), size, flags=cv2.INTER_AREA, borderValue=(1, 1, 1))
        mask = np.zeros(ink.shape[:2], np.uint8)
        cv2.fillConvexPoly(mask, dst.astype(np.int32), 1)
        ink = np.where(mask[:, :, None] == 1, warped, ink)
    # So weich wie eine Handykamera; Toner schluckt nicht alles Licht.
    ink = cv2.GaussianBlur(ink, (0, 0), 0.8)
    out = base * (0.06 + 0.94 * ink)
    grain = np.random.default_rng(7).normal(0, 0.006, out.shape[:2])[:, :, None]
    return np.clip(out + cv2.GaussianBlur(grain, (0, 0), 0.7)[:, :, None], 0, 1)


def fade_to_page(image):
    """Unten wird das Papier rein weiß wie die Seite darunter: Der Marker behält über die Bildkante hinweg denselben Gelbton."""
    height = image.shape[0]
    small = cv2.resize(image, (image.shape[1] // 8, height // 8), interpolation=cv2.INTER_AREA)
    # Helligkeit des Papiers ohne die Schrift
    paper = cv2.GaussianBlur(cv2.dilate(small, np.ones((9, 9), np.uint8)), (0, 0), 3)
    paper = cv2.resize(paper, (image.shape[1], height), interpolation=cv2.INTER_LINEAR)
    share = np.linspace(0, 1, height, dtype=np.float32)[:, None, None]
    ramp = np.clip((share - 0.72) / 0.17, 0, 1)
    ramp = ramp * ramp * (3 - 2 * ramp)
    # Kleine Reserve, damit auch das Korn des Papiers weiß wird.
    white = np.clip(image / paper * 1.06, 0, 1)
    # Rechts neben dem Blatt bleibt sonst ein Rest Tischkante stehen.
    side = np.clip((np.linspace(0, 1, image.shape[1], dtype=np.float32)[None, :, None] - 0.9) / 0.05, 0, 1)
    white = white * (1 - side) + side
    return image * (1 - ramp) + white * ramp


def save(image, width, path, quality=86):
    height = round(image.shape[0] * width / image.shape[1])
    small = cv2.resize(image, (width, height), interpolation=cv2.INTER_AREA)
    Image.fromarray((small[:, :, ::-1] * 255).round().astype(np.uint8)).save(path, quality=quality, optimize=True)


if __name__ == "__main__":
    full = photo(sys.argv[1])
    save(full, 1440, sys.argv[2] + "/demo-scan.jpg", 84)
    # Begrüßung: Umschlag, Briefkopf und der Fristsatz; darunter abgeschnitten.
    x, y, w, h = 58, 79, 934, 940
    save(fade_to_page(full[y * S:(y + h) * S, x * S:(x + w) * S]), 1290, sys.argv[2] + "/welcome-letter.jpg")
