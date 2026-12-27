#!/usr/bin/env python3
"""Zeichnet die Gesichter von Spurenfrei (Lauf 9, Design „Küchenbeleg“) als PDF-Vektorbilder.

Vorlage: Sieger-Entwurf D, `face()` in entwuerfe2/src/common.js (64 x 64, runde Fläche, flach, ohne Kontur).
- `face_ich_<stimmung>`: die eigene Person (dunkles Haar, blaues Oberteil, Grund #E3E9F5)
- `face_mia_<stimmung>`: jede weitere Person (Zöpfe, oranges Oberteil, Grund #FCE3CF)
Stimmungen: `ok` (ruhig), `sorry` (besorgt, bei „Nicht für …“), `happy` (froh, im Stempel bei „Kein Treffer“).

Ausgabe: `Resources/Assets.xcassets/Faces/<name>.imageset` mit „preserves-vector-representation“ (Originalfarben).
Nur Python-Standardbibliothek. Muster wie Apps/Restlos/warm_art.py (Zweig claude/pruefung-restlos).
Aufruf (im Ordner Apps/Spurenfrei):  python3 face_art.py   (optional `--preview DIR` schreibt SVG-Dateien zum Ansehen)
Koordinaten wie in SVG (Ursprung oben links, y nach unten); das PDF dreht die y-Achse einmal am Anfang.
"""
import json
import pathlib
import re
import sys

K = 0.5522847498
SIZE = 64


def P(d):
    """SVG-Pfad (M L H V C S Q T Z, groß und klein) in Befehle M/L/C/Z mit absoluten Koordinaten umrechnen."""
    tokens = re.findall(r"[MmLlHhVvCcSsQqTtZz]|-?(?:\d+\.?\d*|\.\d+)", d)
    counts = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "S": 4, "Q": 4, "T": 2, "Z": 0}
    out = []
    i = 0
    cmd = None
    x = y = sx = sy = 0.0
    lc = lq = None
    while i < len(tokens):
        t = tokens[i]
        if re.match(r"[A-Za-z]", t):
            cmd = t
            i += 1
            if cmd in "Zz":
                out.append(("Z",))
                x, y = sx, sy
                lc = lq = None
                continue
        rel = cmd.islower()
        c = cmd.upper()
        v = [float(n) for n in tokens[i:i + counts[c]]]
        i += counts[c]
        if c == "M":
            x, y = (x + v[0], y + v[1]) if rel else (v[0], v[1])
            sx, sy = x, y
            out.append(("M", x, y))
            cmd = "l" if rel else "L"
            lc = lq = None
        elif c == "L":
            x, y = (x + v[0], y + v[1]) if rel else (v[0], v[1])
            out.append(("L", x, y))
            lc = lq = None
        elif c == "H":
            x = x + v[0] if rel else v[0]
            out.append(("L", x, y))
            lc = lq = None
        elif c == "V":
            y = y + v[0] if rel else v[0]
            out.append(("L", x, y))
            lc = lq = None
        elif c == "C":
            pts = [(x + v[k], y + v[k + 1]) if rel else (v[k], v[k + 1]) for k in (0, 2, 4)]
            out.append(("C", *pts[0], *pts[1], *pts[2]))
            lc = pts[1]
            x, y = pts[2]
            lq = None
        elif c == "S":
            c1 = (2 * x - lc[0], 2 * y - lc[1]) if lc else (x, y)
            pts = [(x + v[k], y + v[k + 1]) if rel else (v[k], v[k + 1]) for k in (0, 2)]
            out.append(("C", *c1, *pts[0], *pts[1]))
            lc = pts[0]
            x, y = pts[1]
            lq = None
        else:  # Q, T
            if c == "Q":
                q = (x + v[0], y + v[1]) if rel else (v[0], v[1])
                end = (x + v[2], y + v[3]) if rel else (v[2], v[3])
            else:
                q = (2 * x - lq[0], 2 * y - lq[1]) if lq else (x, y)
                end = (x + v[0], y + v[1]) if rel else (v[0], v[1])
            c1 = (x + 2 / 3 * (q[0] - x), y + 2 / 3 * (q[1] - y))
            c2 = (end[0] + 2 / 3 * (q[0] - end[0]), end[1] + 2 / 3 * (q[1] - end[1]))
            out.append(("C", *c1, *c2, *end))
            lq = q
            lc = None
            x, y = end
    return out


def circle(cx, cy, r):
    return [("M", cx + r, cy), ("C", cx + r, cy + r * K, cx + r * K, cy + r, cx, cy + r),
            ("C", cx - r * K, cy + r, cx - r, cy + r * K, cx - r, cy),
            ("C", cx - r, cy - r * K, cx - r * K, cy - r, cx, cy - r),
            ("C", cx + r * K, cy - r, cx + r, cy - r * K, cx + r, cy), ("Z",)]


def rect(x, y, w, h, r):
    return P(f"M{x + r} {y}H{x + w - r}Q{x + w} {y} {x + w} {y + r}V{y + h - r}Q{x + w} {y + h} {x + w - r} {y + h}"
             f"H{x + r}Q{x} {y + h} {x} {y + h - r}V{y + r}Q{x} {y} {x + r} {y}Z")


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def fmt(v):
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


class Canvas:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.ops = []
        self.alphas = {}
        self.svg = []

    def _alpha(self, o):
        key = fmt(o)
        if key not in self.alphas:
            self.alphas[key] = f"GS{len(self.alphas)}"
        return self.alphas[key]

    @staticmethod
    def _path(cmds):
        out = []
        for c in cmds:
            if c[0] == "Z":
                out.append("h")
            else:
                out.append(" ".join(fmt(n) for n in c[1:]) + " " + {"M": "m", "L": "l", "C": "c"}[c[0]])
        return out

    @staticmethod
    def _svg_d(cmds):
        return " ".join("Z" if c[0] == "Z" else c[0] + " ".join(fmt(n) for n in c[1:]) for c in cmds)

    def clip(self, cmds):
        """Alles bis `unclip()` innerhalb der Form zeichnen."""
        self.ops += ["q"] + self._path(cmds) + ["W n"]
        self.svg.append(f'<clipPath id="c"><path d="{self._svg_d(cmds)}"/></clipPath><g clip-path="url(#c)">')

    def unclip(self):
        self.ops.append("Q")
        self.svg.append("</g>")

    def fill(self, cmds, color, opacity=1.0):
        r, g, b = hexrgb(color)
        pre = ["q"] + ([f"/{self._alpha(opacity)} gs"] if opacity < 1 else [])
        self.ops += pre + [f"{fmt(r)} {fmt(g)} {fmt(b)} rg"] + self._path(cmds) + ["f", "Q"]
        self.svg.append(f'<path d="{self._svg_d(cmds)}" fill="{color}" opacity="{fmt(opacity)}"/>')

    def stroke(self, cmds, color, width):
        r, g, b = hexrgb(color)
        self.ops += ["q", f"{fmt(width)} w 1 J 1 j {fmt(r)} {fmt(g)} {fmt(b)} RG"] + self._path(cmds) + ["S", "Q"]
        self.svg.append(f'<path d="{self._svg_d(cmds)}" fill="none" stroke="{color}" stroke-width="{fmt(width)}" '
                        f'stroke-linecap="round" stroke-linejoin="round"/>')

    def pdf(self):
        body = f"1 0 0 -1 0 {fmt(self.h)} cm\n" + "\n".join(self.ops) + "\n"
        stream = body.encode("ascii")
        gs = " ".join(f"/{name} << /ca {key} /CA {key} >>" for key, name in self.alphas.items())
        res = f"<< /ExtGState << {gs} >> >>" if gs else "<< >>"
        objects = [
            b"<< /Type /Catalog /Pages 2 0 R >>",
            b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
            f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {fmt(self.w)} {fmt(self.h)}] /Contents 4 0 R "
            f"/Resources {res} >>".encode("ascii"),
            b"<< /Length " + str(len(stream)).encode("ascii") + b" >>\nstream\n" + stream + b"endstream",
        ]
        out = bytearray(b"%PDF-1.4\n")
        offsets = []
        for i, obj in enumerate(objects, 1):
            offsets.append(len(out))
            out += f"{i} 0 obj\n".encode("ascii") + obj + b"\nendobj\n"
        xref = len(out)
        out += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n".encode("ascii")
        for off in offsets:
            out += f"{off:010d} 00000 n \n".encode("ascii")
        out += f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode("ascii")
        return bytes(out)

    def svg_text(self):
        return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{fmt(self.w * 2)}" height="{fmt(self.h * 2)}" '
                f'viewBox="0 0 {fmt(self.w)} {fmt(self.h)}">' + "".join(self.svg) + "</svg>\n")


# ---------- Gesicht (wie face() im Entwurf)

INK = "#2B1E1A"
KINDS = {
    # Haut, Haar, Oberteil, Grund
    "ich": ("#E9B48F", "#3A2A24", "#5C6FB8", "#E3E9F5"),
    "mia": ("#F7D3B6", "#9A5B34", "#F29E6B", "#FCE3CF"),
}


def face(cv, kind, mood):
    skin, hair, shirt, bg = KINDS[kind]
    cy, r = (37, 15) if kind == "mia" else (36, 15.5)
    cv.clip(circle(32, 32, 32))
    cv.fill(circle(32, 32, 32.5), bg)
    if kind == "mia":
        cv.fill(circle(13, 33, 7), hair)
        cv.fill(circle(51, 33, 7), hair)
        cv.fill(circle(17, 28, 2.3), "#B8A7E6")
        cv.fill(circle(47, 28, 2.3), "#B8A7E6")
    else:
        cv.fill(P("M14 40c-2-14 6-25 18-25s20 9 18 25c-1 5-3 9-5 11h-26c-3-2-5-6-5-11z"), hair)
    cv.fill(P("M10 66c2-10 11-15 22-15s20 5 22 15z"), shirt)
    cv.fill(rect(28, 46, 8, 7, 3), skin)
    cv.fill(circle(32, cy, r), skin)
    if kind == "mia":
        cv.fill(P("M17 35c0-10 7-16 15-16s15 6 15 16c-4-4-7-7-8-10-3 4-11 6-22 10z"), hair)
    else:
        cv.fill(P("M16 34c1-10 8-16 16-16 9 0 15 5 16 14-6-1-12-4-15-9-3 6-9 10-17 11z"), hair)
    cv.fill(circle(22.5, cy + 5, 2.6), "#F08A7A", 0.45)
    cv.fill(circle(41.5, cy + 5, 2.6), "#F08A7A", 0.45)
    if mood == "sorry":
        # Innere Enden der Brauen oben (besorgt); im Entwurf zeigten sie nach unten und wirkten böse.
        cv.stroke(P(f"M23.5 {cy - 3.4}l5 -1.6M40.5 {cy - 3.4}l-5 -1.6"), INK, 1.6)
    if mood == "happy":
        cv.stroke(P(f"M24.5 {cy + .5}q2-2.6 4 0M35.5 {cy + .5}q2-2.6 4 0"), INK, 1.8)
        cv.fill(P(f"M27 {cy + 5}q5 0 10 0q-1 5.5-5 5.5t-5-5.5z"), "#8E3B36")
    else:
        cv.fill(circle(26.5, cy, 1.9), INK)
        cv.fill(circle(37.5, cy, 1.9), INK)
        if mood == "sorry":
            cv.stroke(P(f"M28.5 {cy + 8}q3.5 -2.2 7 0"), INK, 1.8)
        else:
            cv.stroke(P(f"M27.5 {cy + 6.5}q4.5 3.6 9 0"), INK, 1.8)
    cv.unclip()


# ---------- Ausgabe

def write_set(folder, name, cv):
    asset = folder / f"{name}.imageset"
    asset.mkdir(parents=True, exist_ok=True)
    (asset / f"{name}.pdf").write_bytes(cv.pdf())
    contents = {
        "images": [{"filename": f"{name}.pdf", "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
        "properties": {"preserves-vector-representation": True, "template-rendering-intent": "original"},
    }
    (asset / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def main():
    here = pathlib.Path(__file__).resolve().parent
    folder = here / "Resources/Assets.xcassets/Faces"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}) + "\n")
    preview = None
    if "--preview" in sys.argv:
        preview = pathlib.Path(sys.argv[sys.argv.index("--preview") + 1])
        preview.mkdir(parents=True, exist_ok=True)
    count = 0
    for kind in KINDS:
        for mood in ("ok", "sorry", "happy"):
            name = f"face_{kind}_{mood}"
            cv = Canvas(SIZE, SIZE)
            face(cv, kind, mood)
            write_set(folder, name, cv)
            if preview:
                (preview / f"{name}.svg").write_text(cv.svg_text())
            count += 1
    print(f"{count} Bilder geschrieben nach {folder}")


if __name__ == "__main__":
    main()
