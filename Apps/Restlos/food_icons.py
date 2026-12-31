#!/usr/bin/env python3
"""Zeichnet die 25 Lebensmittel von Restlos als Linienzeichnungen (Design-Prüfung D8, Markenzeichen).

Raster 28 x 28 pt, Strich 1,5 pt, runde Enden und Ecken, je ein Detail. Schreibt je Lebensmittel ein PDF-Template
(Vektor, Farbe kommt in der App über `foregroundStyle`) in `Resources/Assets.xcassets/Food/<name>.imageset`.
Optional mit `--preview DIR` zusätzlich SVG-Dateien zum Ansehen.

Aufruf (im Ordner Apps/Restlos):  python3 food_icons.py
Koordinaten unten sind wie in SVG: Ursprung oben links, y nach unten. Beim Schreiben ins PDF wird y gespiegelt.
"""
import json
import math
import pathlib
import sys

SIZE = 28.0
STROKE = 1.5
K = 0.5522847498  # Bezier-Näherung für Viertelkreise


# ---------- Bausteine: jede Form ist eine Liste von Befehlen ("M", x, y) / ("L", x, y) / ("C", x1, y1, x2, y2, x, y) / ("Z",)

def path(text):
    """Kleiner SVG-Pfad-Leser für absolute Befehle M L C Z (Zahlen durch Leerzeichen getrennt)."""
    tokens = text.replace(",", " ").split()
    out, i, cmd = [], 0, None
    counts = {"M": 2, "L": 2, "C": 6, "Z": 0}
    while i < len(tokens):
        if tokens[i] in counts:
            cmd = tokens[i]
            i += 1
            if cmd == "Z":
                out.append(("Z",))
                continue
        n = counts[cmd]
        nums = [float(t) for t in tokens[i:i + n]]
        out.append((cmd, *nums))
        i += n
        if cmd == "M":
            cmd = "L"
    return out


def line(x1, y1, x2, y2):
    return [("M", x1, y1), ("L", x2, y2)]


def ellipse(cx, cy, rx, ry, angle=0.0):
    """Ellipse aus vier Bezier-Bögen, optional um `angle` Grad gedreht."""
    pts = [
        ("M", rx, 0),
        ("C", rx, ry * K, rx * K, ry, 0, ry),
        ("C", -rx * K, ry, -rx, ry * K, -rx, 0),
        ("C", -rx, -ry * K, -rx * K, -ry, 0, -ry),
        ("C", rx * K, -ry, rx, -ry * K, rx, 0),
        ("Z",),
    ]
    return transform(pts, angle, cx, cy)


def circle(cx, cy, r):
    return ellipse(cx, cy, r, r)


def arc(cx, cy, r, a0, a1):
    """Kreisbogen von a0 bis a1 Grad (0 = rechts, im Uhrzeigersinn, weil y nach unten zeigt)."""
    segs = max(1, int(math.ceil(abs(a1 - a0) / 90.0)))
    step = (a1 - a0) / segs
    out = []
    for s in range(segs):
        t0 = math.radians(a0 + s * step)
        t1 = math.radians(a0 + (s + 1) * step)
        k = 4.0 / 3.0 * math.tan((t1 - t0) / 4.0)
        p0 = (cx + r * math.cos(t0), cy + r * math.sin(t0))
        p3 = (cx + r * math.cos(t1), cy + r * math.sin(t1))
        p1 = (p0[0] - k * r * math.sin(t0), p0[1] + k * r * math.cos(t0))
        p2 = (p3[0] + k * r * math.sin(t1), p3[1] - k * r * math.cos(t1))
        if s == 0:
            out.append(("M", *p0))
        out.append(("C", *p1, *p2, *p3))
    return out


def rounded_rect(x, y, w, h, r):
    return path(
        f"M {x + r} {y} L {x + w - r} {y} C {x + w - r + r * K} {y} {x + w} {y + r - r * K} {x + w} {y + r} "
        f"L {x + w} {y + h - r} C {x + w} {y + h - r + r * K} {x + w - r + r * K} {y + h} {x + w - r} {y + h} "
        f"L {x + r} {y + h} C {x + r - r * K} {y + h} {x} {y + h - r + r * K} {x} {y + h - r} "
        f"L {x} {y + r} C {x} {y + r - r * K} {x + r - r * K} {y} {x + r} {y} Z"
    )


def leaf(bx, by, length, width, angle):
    """Blatt (Mandelform) ab dem Stielpunkt (bx, by) in Richtung `angle` Grad."""
    w = width / 2
    pts = path(f"M 0 0 C {length * 0.3} {-w * 1.3} {length * 0.75} {-w} {length} 0 "
               f"C {length * 0.75} {w} {length * 0.3} {w * 1.3} 0 0 Z")
    return transform(pts, angle, bx, by)


def transform(cmds, angle, dx, dy):
    a = math.radians(angle)
    ca, sa = math.cos(a), math.sin(a)

    def tp(x, y):
        return (x * ca - y * sa + dx, x * sa + y * ca + dy)

    out = []
    for c in cmds:
        if c[0] == "Z":
            out.append(c)
            continue
        nums = c[1:]
        pts = []
        for i in range(0, len(nums), 2):
            pts.extend(tp(nums[i], nums[i + 1]))
        out.append((c[0], *pts))
    return out


# ---------- Die 24 Lebensmittel (Name = Asset-Name ohne „food_“, wie `FoodArt` in Sources/FoodArt.swift)

def egg():
    return [path("M 14 4 C 19.2 4 22 12.5 22 17 C 22 21.6 18.6 24.5 14 24.5 C 9.4 24.5 6 21.6 6 17 C 6 12.5 8.8 4 14 4 Z"),
            path("M 10 14.5 C 10.2 12.4 11 10.4 12.2 9.2")]


def tomato():
    return [path("M 14 9.5 C 19.5 9.5 23 12.5 23 16.5 C 23 21 19 24 14 24 C 9 24 5 21 5 16.5 C 5 12.5 8.5 9.5 14 9.5 Z"),
            path("M 9.5 9.8 L 14 12 L 18.5 9.8"), line(14, 12, 14, 6.5), path("M 14 7.5 C 15.2 6.5 16.4 6 17.6 6.2")]


def zucchini():
    body = path("M 0 -3 L 15 -3.6 C 18 -3.6 19.5 -2 19.5 0 C 19.5 2 18 3.6 15 3.6 L 0 3 C -2 3 -3 1.5 -3 0 C -3 -1.5 -2 -3 0 -3 Z")
    stem = path("M 19.5 0 L 22 0")
    stripe = path("M 3 0 L 13 0")
    return [transform(s, -45, 7.6, 20.4) for s in (body, stem, stripe)]


def pepper():
    return [path("M 7.5 12 C 7 9.8 9 8.8 11 9.4 C 12.5 9.8 15.5 9.8 17 9.4 C 19 8.8 21 9.8 20.5 12 "
                 "C 22 16 21.5 21.5 19 23.6 C 17.8 24.6 16.6 24.4 15.8 23.6 C 15 24.6 13 24.6 12.2 23.6 "
                 "C 11.4 24.4 10.2 24.6 9 23.6 C 6.5 21.5 6 16 7.5 12 Z"),
            path("M 14 9.8 C 14 7.5 14.6 6 16.4 5"),
            path("M 12.2 23.6 C 11.6 19.5 11.7 15.5 12.4 12.6"), path("M 15.8 23.6 C 16.4 19.5 16.3 15.5 15.6 12.6")]


def potato():
    return [path("M 5.5 15.5 C 5.2 10.8 9.8 8 15.2 8.3 C 20.5 8.6 23.2 11.6 22.6 15.8 C 22 20.2 18.2 22.6 13.4 22.3 "
                 "C 8.8 22 5.8 19.6 5.5 15.5 Z"),
            line(10.5, 13, 11.6, 13.4), line(16.4, 12, 17.4, 11.8), line(15, 18, 16, 18.6)]


def carrot():
    return [path("M 15.2 8.2 L 19.8 12.8 L 7 22.8 C 5.8 23.7 4.3 22.2 5.2 21 Z"),
            line(17.6, 10.4, 21.6, 5.2), line(18.6, 11.4, 23.6, 8.8), line(16.4, 9.2, 17.6, 4.2),
            line(11.4, 13.2, 13.2, 15)]


def broccoli():
    return [path("M 8.6 15 C 5.2 15 4.6 10.2 7.8 9.4 C 8 5.6 12.6 4.4 14.4 7.2 C 16.4 4.4 21.2 5.4 21 9.4 "
                 "C 24.2 10 23.6 15 20 15 Z"),
            path("M 11 15 L 12 23.5 L 16 23.5 L 17 15"), line(14, 15, 14, 19)]


def greens():
    return [path("M 5.5 22.5 C 5.5 12.5 12 5.5 22.5 5.5 C 22.5 15.5 15.5 22.5 5.5 22.5 Z"),
            line(5.5, 22.5, 17, 11), line(11, 17, 11, 12.6), line(14, 14, 18.4, 14)]


def rice():
    return [path("M 4.5 14.5 L 23.5 14.5 C 23.5 19.8 19.4 23.5 14 23.5 C 8.6 23.5 4.5 19.8 4.5 14.5 Z"),
            path("M 7 14.5 C 7.4 10.4 10.4 8.6 14 8.6 C 17.6 8.6 20.6 10.4 21 14.5"),
            line(10.2, 12.6, 11, 11.6), line(13.4, 11.2, 14.6, 10.8), line(16.6, 12.2, 17.2, 13.2)]


def cheese():
    return [path("M 4.5 13.5 L 23.5 13.5 L 23.5 21.5 L 4.5 21.5 Z"), path("M 4.5 13.5 L 18.5 6.5 L 23.5 13.5"),
            circle(10.5, 17.5, 1.6), circle(18, 16.8, 1.1)]


def feta():
    return [path("M 4 13 L 14.500 7 L 24 11 L 24 18.500 L 13.500 24 L 4 20 Z"), path("M 4 13 L 13.500 17 L 24 11"), line(13.5, 17, 13.5, 24),
            circle(8.5, 18.5, 0.9), circle(18.5, 17.5, 0.9)]


def yogurt():
    return [rounded_rect(6, 6.5, 16, 3, 1),
            path("M 7.2 9.5 L 9 22.6 C 9.1 23.4 9.7 24 10.5 24 L 17.5 24 C 18.3 24 18.9 23.4 19 22.6 L 20.8 9.5"),
            line(8, 15, 20, 15)]


def milk():
    return [path("M 8 12.5 L 8 23 C 8 23.6 8.4 24 9 24 L 19 24 C 19.6 24 20 23.6 20 23 L 20 12.5 L 17 7.5 L 11 7.5 Z"),
            line(8, 12.5, 20, 12.5), path("M 11 7.5 L 11 4.5 L 17 4.5 L 17 7.5"),
            path("M 10.5 18.5 C 12 17 13.5 17 14 18.2 C 14.5 19.4 16 19.4 17.5 18")]


def pasta():
    left = path("M 12.4 12.2 C 10 9.6 7.2 7.8 5 8.2 C 4.4 12 4.4 16 5 19.8 C 7.2 20.2 10 18.4 12.4 15.8")
    right = path("M 15.6 12.2 C 18 9.6 20.8 7.8 23 8.2 C 23.6 12 23.6 16 23 19.8 C 20.8 20.2 18 18.4 15.6 15.8")
    return [left, right, rounded_rect(12.4, 10.8, 3.2, 6.4, 1.4), line(7.6, 11.6, 7.6, 16.4)]


def bread():
    return [path("M 5 14.5 C 4 10.5 8 7 14 7 C 20 7 24 10.5 23 14.5 L 23 22 C 23 22.6 22.6 23 22 23 L 6 23 "
                 "C 5.4 23 5 22.6 5 22 Z"),
            line(9, 12, 11, 9.8), line(13, 12, 15, 9.8), line(17, 12, 19, 9.8)]


def oats():
    return [path("M 8 8.5 L 20 8.5 L 20 23 C 20 23.6 19.6 24 19 24 L 9 24 C 8.4 24 8 23.6 8 23 Z"),
            path("M 8 8.5 L 9.5 4.5 L 18.5 4.5 L 20 8.5"),
            leaf(11.2, 19.6, 7.8, 4.4, -60), line(11.2, 19.6, 14.4, 14.2)]


def apple():
    return [path("M 14 9.4 C 11 7.4 5 7.8 5 14.2 C 5 20 8.8 24.5 11.4 24.5 C 12.7 24.5 13.2 24 14 24 "
                 "C 14.8 24 15.3 24.5 16.6 24.5 C 19.2 24.5 23 20 23 14.2 C 23 7.8 17 7.4 14 9.4 Z"),
            path("M 14 9.4 C 14 7.4 14.4 5.8 15.4 4.6"),
            leaf(15.2, 6.8, 5.6, 3, -30)]


def lemon():
    return [path("M 4.5 14 C 5.6 13.4 6 12 7 11 C 9 8.6 11.8 8 14 8 C 16.2 8 19 8.6 21 11 C 22 12 22.4 13.4 23.5 14 "
                 "C 22.4 14.6 22 16 21 17 C 19 19.4 16.2 20 14 20 C 11.8 20 9 19.4 7 17 C 6 16 5.6 14.6 4.5 14 Z"),
            path("M 9.2 12.6 C 10.2 11.2 11.6 10.6 13 10.5")]


def onion():
    return [path("M 14 5.5 C 14 9.5 7 12 7 17.6 C 7 21.6 10 24 14 24 C 18 24 21 21.6 21 17.6 C 21 12 14 9.5 14 5.5"),
            line(14, 5.5, 14, 3.6), path("M 14 10 C 12 12.6 11 15.2 11 18 C 11 20.4 12 22.4 13.6 23.6"),
            line(12.4, 24, 11.8, 25.6), line(15.6, 24, 16.2, 25.6)]


def garlic():
    return [path("M 14 4 C 14 8 5.5 10.5 5.5 16.8 C 5.5 20.8 8.2 23 11 23 L 17 23 C 19.8 23 22.5 20.8 22.5 16.8 "
                 "C 22.5 10.5 14 8 14 4"),
            path("M 14 9.2 C 11 12 10.2 18 11.4 23"), path("M 14 9.2 C 17 12 17.8 18 16.6 23")]


def chicken():
    meat = path("M 8.4 -1.2 C 10.4 -5.6 20 -7.2 20.4 -0.4 C 20.8 6.6 10.6 5.4 8.4 1.2")
    bone = [line(8.4, -1.2, 2.4, -1.1), line(8.4, 1.2, 2.4, 1.1)]
    # Knochenenden: zwei Kreise, offen zur Knochenseite hin.
    knobs = [arc(1.0, -2.1, 1.6, 50, 395), arc(1.0, 2.1, 1.6, -35, 310)]
    parts = [meat] + bone + knobs
    return [transform(p, -45, 6.4, 21.6) for p in parts] + [transform(path("M 15 -1.6 C 16.2 -2.6 17.4 -2.8 18.2 -2.4"), -45, 6.4, 21.6)]


def fish():
    return [path("M 4 14 C 8 8 16 7.8 20 14 C 16 20.2 8 20 4 14 Z"), path("M 20 14 L 24 10 L 24 18 Z"),
            circle(8.4, 13, 0.9), path("M 11.6 10.6 C 12.8 12.6 12.8 15.4 11.6 17.4")]


def sausage():
    cx, cy, a0, a1 = 14.0, 6.5, 35.0, 145.0
    mid, cap = 11.0, 3.2
    outer = arc(cx, cy, mid + cap, a0, a1)
    inner = arc(cx, cy, mid - cap, a1, a0)
    end0 = (cx + mid * math.cos(math.radians(a0)), cy + mid * math.sin(math.radians(a0)))
    end1 = (cx + mid * math.cos(math.radians(a1)), cy + mid * math.sin(math.radians(a1)))
    # Runde Enden als Halbkreise zwischen innerem und äußerem Bogen.
    cap1 = arc(end1[0], end1[1], cap, a1, a1 + 180)
    cap0 = arc(end0[0], end0[1], cap, a0 + 180, a0 + 360)
    joined = outer + cap1[1:] + inner[1:] + cap0[1:] + [("Z",)]
    # Detail: Glanzlinie innen entlang.
    return [joined, arc(cx, cy, mid + 0.6, 72, 108)]


def herbs():
    return [path("M 14 25 C 14 18 14.4 11 15.4 5"),
            leaf(14.1, 20, 6.6, 3.6, 205), leaf(14.2, 16, 6.6, 3.6, -25),
            leaf(14.6, 11.6, 5.8, 3.2, 200), leaf(15.2, 7.6, 4.8, 3, -40)]


def jar():
    return [rounded_rect(8, 4.5, 12, 3.5, 1),
            path("M 9 8 L 9 9.4 C 6.6 10.4 6 12 6 14 L 6 22 C 6 23.4 7 24.4 8.4 24.4 L 19.6 24.4 C 21 24.4 22 23.4 22 22 "
                 "L 22 14 C 22 12 21.4 10.4 19 9.4 L 19 8"),
            line(6, 15, 22, 15), line(6, 20.5, 22, 20.5)]


ICONS = {
    "egg": egg, "tomato": tomato, "zucchini": zucchini, "pepper": pepper, "potato": potato, "carrot": carrot,
    "broccoli": broccoli, "greens": greens, "rice": rice, "cheese": cheese, "feta": feta, "yogurt": yogurt, "milk": milk,
    "pasta": pasta, "bread": bread, "oats": oats, "apple": apple, "lemon": lemon, "onion": onion, "garlic": garlic,
    "chicken": chicken, "fish": fish, "sausage": sausage, "herbs": herbs, "jar": jar,
}


# ---------- Ausgabe

def fmt(v):
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def pdf_stream(shapes):
    ops = [f"{fmt(STROKE)} w 1 J 1 j 0 0 0 RG"]
    for shape in shapes:
        for c in shape:
            if c[0] == "Z":
                ops.append("h")
                continue
            nums = list(c[1:])
            for i in range(1, len(nums), 2):
                nums[i] = SIZE - nums[i]
            op = {"M": "m", "L": "l", "C": "c"}[c[0]]
            ops.append(" ".join(fmt(n) for n in nums) + " " + op)
        ops.append("S")
    return "\n".join(ops) + "\n"


def write_pdf(target, shapes):
    stream = pdf_stream(shapes).encode("ascii")
    objects = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {fmt(SIZE)} {fmt(SIZE)}] /Contents 4 0 R /Resources << >> >>".encode("ascii"),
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
    target.write_bytes(bytes(out))


def svg(shapes):
    parts = []
    for shape in shapes:
        d = []
        for c in shape:
            d.append("Z" if c[0] == "Z" else c[0] + " " + " ".join(fmt(n) for n in c[1:]))
        parts.append(f'<path d="{" ".join(d)}"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{fmt(SIZE)}" height="{fmt(SIZE)}" viewBox="0 0 28 28" '
            f'fill="none" stroke="#12355B" stroke-width="{STROKE}" stroke-linecap="round" stroke-linejoin="round">'
            + "".join(parts) + "</svg>\n")


def main():
    here = pathlib.Path(__file__).resolve().parent
    folder = here / "Resources/Assets.xcassets/Food"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}) + "\n")
    preview = None
    if "--preview" in sys.argv:
        preview = pathlib.Path(sys.argv[sys.argv.index("--preview") + 1])
        preview.mkdir(parents=True, exist_ok=True)
    for name, draw in ICONS.items():
        shapes = draw()
        asset = folder / f"food_{name}.imageset"
        asset.mkdir(exist_ok=True)
        write_pdf(asset / f"food_{name}.pdf", shapes)
        contents = {
            "images": [{"filename": f"food_{name}.pdf", "idiom": "universal"}],
            "info": {"author": "xcode", "version": 1},
            "properties": {"preserves-vector-representation": True, "template-rendering-intent": "template"},
        }
        (asset / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")
        if preview:
            (preview / f"food_{name}.svg").write_text(svg(shapes))
    print(f"{len(ICONS)} Zeichnungen geschrieben nach {folder}")


if __name__ == "__main__":
    main()
