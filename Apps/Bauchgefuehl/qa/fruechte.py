#!/usr/bin/env python3
"""Zeichnet die Früchte der Wochenseite als Strichpfade (Feld 100 × 100) und schreibt Sources/FruitPaths.swift.
Aufruf: python3 qa/fruechte.py            (Swift-Datei schreiben)
        python3 qa/fruechte.py --svg x.html  (zusätzlich eine Übersicht zum Ansehen)
Befehle: M x y, L x y, Q cx cy x y, C ax ay bx by x y, Z, E mx my rx ry (Ellipse). Der erste Teil wird gefüllt und umrandet."""
import math, pathlib, sys
F = {}
def n(v): return f"{v:.1f}".rstrip("0").rstrip(".")
def p(*a): return " ".join(x if isinstance(x, str) else n(x) for x in a)
def E(x, y, rx, ry=None): return p("E", x, y, rx, ry or rx)
def pol(cx, cy, r, deg, ry=None): t = math.radians(deg); return cx + r * math.cos(t), cy + (ry or r) * math.sin(t)
def seg(x1, y1, x2, y2): return p("M", x1, y1, "L", x2, y2)
def leaf(x, y, deg, length, width):
    t = math.radians(deg); dx, dy = math.cos(t), math.sin(t); ex, ey = x + dx * length, y + dy * length
    mx, my = x + dx * length * .5, y + dy * length * .5
    return p("M", x, y, "Q", mx - dy * width, my + dx * width, ex, ey, "Q", mx + dy * width, my - dx * width, x, y, "Z")
def rib(x, top, bottom, bend): return p("M", x, top, "Q", x + bend, (top + bottom) / 2, x, bottom)
def add(key, fill, *lines): F[key] = (fill if isinstance(fill, list) else [fill], list(lines))

add("poppy", "M 30 38 C 44 18 76 26 80 50 C 84 76 58 86 42 74 C 34 68 44 60 38 54 C 32 48 24 48 30 38 Z",
    "M 50 34 Q 56 44 50 54 Q 56 64 52 72", "M 64 34 Q 70 48 64 58 Q 68 68 64 74", "M 38 40 Q 56 46 76 42", "M 44 58 Q 60 60 80 58")
add("sesame", "M 50 12 C 66 28 78 50 74 66 C 70 84 30 84 26 66 C 22 50 34 28 50 12 Z", "M 50 26 Q 46 46 50 68", "M 38 54 Q 38 66 44 72")
add("lentil", E(50, 52, 38, 30), "M 24 58 Q 50 76 76 58", E(50, 46, 20, 11))
add("blueberry", E(50, 54, 36), "M 50 30 L 54 38 L 63 36 L 58 44 L 64 51 L 55 51 L 50 59 L 45 51 L 36 51 L 42 44 L 37 36 L 46 38 Z", "M 22 66 Q 28 80 42 84")
r = [(38, 38), (50, 34), (62, 38), (32, 50), (44, 50), (56, 50), (68, 50), (38, 62), (50, 63), (62, 62), (44, 74), (56, 74), (50, 85)]
add("raspberry", [E(x, y, 8.4) for x, y in r], leaf(50, 28, -160, 22, 9), leaf(50, 28, -20, 22, 9), leaf(50, 28, -125, 18, 8), leaf(50, 28, -55, 18, 8), "M 50 28 L 50 10")
add("cherry", E(50, 66, 25), "M 50 46 Q 52 24 66 10", leaf(63, 15, 165, 34, 12), "M 42 46 Q 50 51 58 46", "M 34 68 Q 35 78 43 83")
add("strawberry", "M 50 90 C 30 80 16 56 20 40 C 24 26 42 28 50 32 C 58 28 76 26 80 40 C 84 56 70 80 50 90 Z",
    leaf(50, 31, 172, 26, 9), leaf(50, 31, 8, 26, 9), leaf(50, 31, 125, 17, 7), leaf(50, 31, 55, 17, 7), "M 50 31 Q 50 20 56 12",
    *[p("M", x, y, "L", x, y + 4) for x, y in [(30, 50), (43, 53), (57, 53), (70, 50), (37, 64), (50, 66), (63, 64), (45, 77), (56, 77)]])
add("fig", "M 50 12 C 56 22 54 30 66 42 C 82 58 78 86 50 88 C 22 86 18 58 34 42 C 46 30 44 22 50 12 Z", "M 50 26 Q 48 56 50 86", "M 44 34 Q 28 58 38 84", "M 56 34 Q 72 58 62 84")
def citrus(key, R, inner, count, extra=()):
    lines = [E(50, 50, inner)]
    for i in range(count):
        a = i * 360 / count - 90; b = a + 360 / count; m = (a + b) / 2; g = 7
        x0, y0 = pol(50, 50, 6, m); x1, y1 = pol(50, 50, inner - 5, a + g); x2, y2 = pol(50, 50, inner - 5, b - g); cx, cy = pol(50, 50, inner + 0.5, m)
        lines.append(p("M", x0, y0, "L", x1, y1, "Q", cx, cy, x2, y2, "Z"))
    add(key, E(50, 50, R), *lines, *extra)
citrus("lime", 38, 32, 8)
citrus("grapefruit", 42, 34, 10)
add("peapod", "M 8 34 C 22 74 66 88 94 62 C 88 60 86 58 84 54 C 64 66 32 58 18 32 C 14 30 11 31 8 34 Z", "M 8 34 Q 4 26 8 18", "M 94 62 Q 97 62 98 59",
    E(32, 56, 6.5), E(45, 64, 7), E(59, 67.5, 7), E(73, 65.5, 6))
add("kiwi", E(50, 50, 42, 38), E(50, 50, 34, 30), E(50, 50, 9, 6),
    *[p("M", *pol(50, 50, 15, a, 12), "L", *pol(50, 50, 20, a, 16.5)) for a in range(0, 360, 24)])
add("lemon", "M 10 58 C 16 54 18 52 22 44 C 32 24 60 20 74 34 C 80 40 84 40 90 38 C 90 46 86 48 84 56 C 78 80 46 88 28 74 C 22 68 16 66 10 58 Z", "M 34 44 Q 42 34 54 34", "M 60 72 Q 70 68 74 58")
add("peach", "M 50 28 C 74 14 92 34 88 56 C 84 78 66 90 50 88 C 34 90 16 78 12 56 C 8 34 26 14 50 28 Z", "M 50 28 Q 34 54 48 82", "M 50 28 Q 50 18 54 12", leaf(53, 17, 5, 32, 11))
add("apple", "M 50 32 C 66 20 88 30 86 54 C 84 76 66 92 56 88 Q 50 85 44 88 C 34 92 16 76 14 54 C 12 30 34 20 50 32 Z", "M 50 34 Q 49 20 56 10", leaf(54, 18, -8, 28, 11), "M 38 36 Q 50 43 62 36", "M 24 52 Q 24 64 32 74")
add("pear", "M 50 22 C 62 20 62 34 66 44 C 70 54 84 58 82 72 C 80 90 62 92 50 90 C 38 92 20 90 18 72 C 16 58 30 54 34 44 C 38 34 38 20 50 22 Z", "M 50 22 Q 50 12 56 6", leaf(54, 11, 10, 26, 10), "M 28 70 Q 29 79 37 83")
add("avocado", "M 50 8 C 64 8 66 28 74 44 C 86 66 74 92 50 92 C 26 92 14 66 26 44 C 34 28 36 8 50 8 Z", "M 50 16 C 60 16 61 32 68 47 C 78 67 69 85 50 85 C 31 85 22 67 32 47 C 39 32 40 16 50 16 Z", E(50, 62, 15), "M 41 60 Q 43 52 50 51")
add("tomato", "M 50 28 C 62 18 78 22 84 32 C 94 46 90 74 74 82 Q 62 90 50 84 Q 38 90 26 82 C 10 74 6 46 16 32 C 22 22 38 18 50 28 Z",
    "M 50 28 L 62 24 L 57 32 L 68 40 L 54 38 L 50 50 L 46 38 L 32 40 L 43 32 L 38 24 Z", "M 50 28 Q 49 20 53 14", "M 30 34 Q 18 56 32 78", "M 70 34 Q 82 56 68 78")
add("mango", "M 34 18 C 58 10 88 36 88 62 C 88 84 66 92 46 84 C 24 76 10 56 14 38 C 17 26 24 21 34 18 Z", "M 34 18 Q 34 12 30 7", leaf(33, 13, 2, 32, 10), "M 28 40 Q 28 58 42 70")
add("cucumber", "M 14 80 C 4 68 20 54 38 42 C 56 30 72 10 84 16 C 98 22 88 42 70 56 C 52 70 26 94 14 80 Z", "M 87 18 Q 93 14 94 8", "M 26 74 Q 50 60 72 38", "M 22 66 Q 42 54 60 38", "M 38 76 Q 60 62 80 40")
add("papaya", "M 50 6 C 64 6 70 26 74 44 C 80 68 70 94 50 94 C 30 94 20 68 26 44 C 30 26 36 6 50 6 Z", "M 50 26 C 57 26 61 42 62 54 C 64 70 58 82 50 82 C 42 82 36 70 38 54 C 39 42 43 26 50 26 Z",
    *[E(x, y, 2.6) for x, y in [(50, 36), (46, 45), (54, 46), (50, 54), (44, 60), (56, 61), (50, 66), (46, 74), (54, 74)]])
fl = [(34, 34, 13), (50, 26, 14), (67, 34, 13), (28, 48, 11), (43, 44, 12), (58, 44, 12), (73, 48, 11), (50, 56, 12)]
add("cauliflower", ["M 14 50 C 8 74 26 92 50 92 C 74 92 92 74 86 50 C 76 52 72 64 64 68 L 36 68 C 28 64 24 52 14 50 Z"] + [E(x, y, q) for x, y, q in fl], "M 50 90 L 50 70", "M 24 62 Q 32 78 44 88", "M 76 62 Q 68 78 56 88")
add("coconut", E(50, 52, 40), E(38, 38, 4.5), E(56, 34, 4.5), E(50, 48, 4.5), "M 18 62 Q 30 70 34 86", "M 30 60 Q 44 70 48 90", "M 66 86 Q 70 70 86 62", "M 56 88 Q 58 72 74 58", "M 74 26 Q 80 34 82 44")
add("pointedcabbage", "M 50 6 C 60 18 84 48 82 68 C 80 86 64 92 50 92 C 36 92 20 86 18 68 C 16 48 40 18 50 6 Z", "M 50 90 Q 52 50 50 18", "M 51 74 Q 62 66 72 64", "M 51 58 Q 62 50 70 48", "M 50 42 Q 57 36 61 34", "M 50 66 Q 40 58 29 56", "M 50 50 Q 42 43 35 41", "M 22 78 Q 32 72 40 88")
add("butternut", "M 50 12 C 66 12 66 28 64 42 C 63 52 80 58 80 74 C 80 90 64 94 50 94 C 36 94 20 90 20 74 C 20 58 37 52 36 42 C 34 28 34 12 50 12 Z", "M 46 12 L 45 5 L 56 5 L 55 12", "M 44 20 Q 42 44 32 62", "M 28 72 Q 28 82 38 87")
def pumpkin(key, top, stem, extra=()):
    add(key, top, *stem, *extra)
pumpkin("hokkaido", "M 50 24 C 62 20 88 40 90 60 C 90 80 72 88 50 88 C 28 88 10 80 10 60 C 12 40 38 20 50 24 Z", ["M 45 24 L 43 11 Q 50 7 58 10 L 55 24"], ["M 46 26 Q 22 52 34 86", "M 54 26 Q 78 52 66 86", "M 50 28 L 50 86"])
pin = ["M 27 52 Q 48 62 68 88", "M 26 66 Q 40 74 52 93", "M 33 42 Q 58 52 75 76", "M 44 36 Q 64 44 76 62", "M 73 52 Q 52 62 32 88", "M 74 66 Q 60 74 48 93", "M 67 42 Q 42 52 25 76", "M 56 36 Q 36 44 24 62"]
add("pineapple", "M 50 34 C 68 34 78 48 78 66 C 78 84 66 95 50 95 C 34 95 22 84 22 66 C 22 48 32 34 50 34 Z", *pin,
    leaf(50, 34, -90, 30, 9), leaf(47, 35, -125, 28, 8), leaf(53, 35, -55, 28, 8), leaf(43, 36, -155, 22, 7), leaf(57, 36, -25, 22, 7))
add("redcabbage", E(50, 50, 42), "M 50 90 L 50 62 M 50 76 L 40 66 M 50 76 L 60 66", "M 22 74 C 10 40 36 14 56 18 C 78 22 88 48 76 72", "M 32 74 C 18 48 38 26 54 28 C 72 30 78 52 68 72", "M 40 58 C 30 44 42 36 52 38 C 64 40 66 52 60 58", "M 46 52 Q 50 44 55 51")
add("cabbage", "M 50 10 C 74 6 94 28 92 54 C 90 80 70 94 50 92 C 30 94 10 80 8 54 C 6 28 26 6 50 10 Z", "M 50 90 C 24 78 20 40 46 22 C 76 34 78 72 50 90 Z", "M 50 88 Q 50 54 47 26", "M 50 70 Q 60 62 66 54", "M 49 54 Q 56 47 61 40", "M 50 66 Q 40 58 32 54", "M 49 48 Q 42 43 37 40", "M 16 40 Q 14 60 30 78", "M 84 40 Q 86 60 70 78")
add("honeydew", E(50, 54, 42, 36), "M 50 18 L 50 9 M 42 9 L 58 9", "M 40 22 Q 14 52 38 86", "M 60 22 Q 86 52 62 86", "M 50 19 L 50 88")
net = ["M 17 44 Q 50 58 83 44", "M 12 60 Q 50 76 88 60", "M 28 28 Q 50 38 72 28", "M 24 82 Q 50 90 76 82", "M 38 18 Q 24 54 40 90", "M 62 18 Q 76 54 60 90", "M 26 28 Q 8 56 26 82", "M 74 28 Q 92 56 74 82", "M 50 16 L 50 92"]
add("melon", E(50, 54, 39), *net, "M 50 15 L 50 7 M 43 7 L 57 7")
add("spaghettisquash", "M 8 54 C 8 32 30 24 52 24 C 76 24 92 36 92 54 C 92 72 76 84 52 84 C 30 84 8 76 8 54 Z", "M 92 50 L 99 47 M 92 58 L 99 60", "M 9 50 Q 50 30 91 50", "M 9 58 Q 50 78 91 58", "M 9 54 L 91 54", "M 18 36 Q 50 20 82 36")
def zig(x, top, bottom, amp, steps=6):
    out = ["M", x, top]
    for i in range(1, steps + 1): out += ["L", x + (amp if i % 2 else -amp), top + (bottom - top) * i / steps]
    return p(*out)
add("watermelon", E(50, 54, 38), zig(50, 17, 91, 3), "M 38 18 Q 14 54 38 90", "M 31 21 Q 5 54 31 87", "M 62 18 Q 86 54 62 90", "M 69 21 Q 95 54 69 87", "M 50 16 Q 50 8 57 6")
ribs = ["M 50 32 Q 34 60 50 88", "M 50 32 Q 66 60 50 88", "M 40 30 Q 14 58 34 86", "M 60 30 Q 86 58 66 86"]
pum = "M 50 32 C 60 24 72 26 78 32 C 94 36 98 56 90 70 C 84 86 68 90 50 88 C 32 90 16 86 10 70 C 2 56 6 36 22 32 C 28 26 40 24 50 32 Z"
pumpkin("smallpumpkin", pum, ["M 46 30 Q 47 18 42 10 L 53 8 Q 54 20 55 30"], ribs)
spots = [(38, 26), (52, 24), (64, 30), (30, 38), (44, 38), (58, 40), (71, 44), (26, 52), (39, 52), (52, 54), (66, 57), (76, 60), (30, 66), (44, 68), (58, 70), (70, 72), (38, 80), (52, 83), (63, 83)]
add("jackfruit", "M 46 14 C 70 12 88 36 86 62 C 84 84 68 94 50 92 C 28 92 14 74 16 48 C 18 28 30 16 46 14 Z", "M 46 14 Q 46 8 40 4", *[p("M", x - 3, y + 2, "L", x, y - 3, "L", x + 3, y + 2) for x, y in spots])
add("bigwatermelon", "M 4 54 C 4 32 26 22 50 22 C 74 22 96 32 96 54 C 96 76 74 86 50 86 C 26 86 4 76 4 54 Z",
    p("M 5 50", *sum([["L", 5 + 90 * i / 10, 50 + (3 if i % 2 else -3)] for i in range(1, 11)], [])), "M 8 42 Q 50 22 92 42", "M 14 34 Q 50 14 86 34", "M 8 62 Q 50 82 92 62", "M 14 70 Q 50 92 86 70", "M 96 54 Q 100 50 99 44")
pumpkin("pumpkin", pum, ["M 46 30 Q 47 20 40 13 L 51 9 Q 54 20 55 30"], ribs + [leaf(56, 24, -12, 34, 15), "M 58 23 L 82 18", "M 40 26 Q 26 26 26 17 Q 27 10 32 13 Q 35 17 29 20"])

ORDER = ["poppy", "sesame", "lentil", "blueberry", "raspberry", "cherry", "strawberry", "fig", "lime", "peapod", "kiwi", "lemon", "peach", "apple", "pear", "avocado", "tomato", "mango", "cucumber", "grapefruit",
         "papaya", "cauliflower", "coconut", "pointedcabbage", "butternut", "hokkaido", "pineapple", "redcabbage", "cabbage", "honeydew", "melon", "spaghettisquash", "watermelon", "smallpumpkin", "jackfruit", "bigwatermelon", "pumpkin"]
assert set(ORDER) == set(F), set(ORDER) ^ set(F)

def svg(key, size=170):
    def el(path, fill):
        out, d, t = [], [], path.split(); i = 0
        while i < len(t):
            if t[i] == "E":
                x, y, rx, ry = t[i + 1:i + 5]; out.append(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}"/>'); i += 5
            else: d.append(t[i]); i += 1
        if d: out.append(f'<path d="{" ".join(d)}" fill="{fill}"/>')
        return "".join(out)
    fills, lines = F[key]; w = 2.5 * 100 / size
    return f'<svg width="{size}" height="{size}" viewBox="0 0 100 100" stroke="#B23A7A" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" overflow="visible">' + "".join(el(x, "#F9E3EE") for x in fills) + "".join(el(x, "none") for x in lines) + "</svg>"

here = pathlib.Path(__file__).resolve().parent.parent
swift = ["// Erzeugt von qa/fruechte.py. Nicht von Hand ändern.", "", "/// Strichpfade der Früchte im Feld 100 × 100 (Befehle siehe `FruitPath.parse`).", "enum FruitPaths {",
         "    /// Umriss: gefüllt und umrandet.", "    static let outline: [String: [String]] = ["]
swift += [f'        "{k}": [{", ".join(chr(34) + x + chr(34) for x in F[k][0])}]' + ("," if k != ORDER[-1] else "") for k in ORDER]
swift += ["    ]", "    /// Innenlinien: nur Strich.", "    static let detail: [String: [String]] = ["]
swift += [f'        "{k}": [\n' + ",\n".join(f'            "{x}"' for x in F[k][1]) + "\n        ]" + ("," if k != ORDER[-1] else "") for k in ORDER]
swift += ["    ]", "}", ""]
(here / "Sources/FruitPaths.swift").write_text("\n".join(swift), encoding="utf-8")
if "--svg" in sys.argv:
    out = pathlib.Path(sys.argv[sys.argv.index("--svg") + 1])
    out.write_text('<body style="margin:12px;font:13px sans-serif;display:flex;flex-wrap:wrap;gap:14px;background:#F6F8FB">' + "".join(f'<div style="text-align:center">{svg(k)}<br>{4 + i} {k}</div>' for i, k in enumerate(ORDER)), encoding="utf-8")
