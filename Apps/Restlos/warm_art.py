#!/usr/bin/env python3
"""Zeichnet die warmen, flachen Bilder von Restlos (Lauf 5, Design „Küchentisch“) als PDF-Vektorbilder.

Stil wie im Sieger-Entwurf A: flache Flächen ohne Kontur, je ein Glanzlicht und eine dunklere Seite, warme Farben.
- 25 Lebensmittel (100 x 100, Name `warm_<FoodArt>`, dieselben Namen wie `FoodArt` in Sources/FoodArt.swift)
- 6 Gerichte von oben (200 x 150, `dish_pan`, `dish_ricepan` (Lauf 19), `dish_bowl`, `dish_bake`, `dish_pasta`, `dish_salad`)
- Kühlschrank-Szene für das Ergebnis und den leeren Kühlschrank (350 x 176, `scene_fridge`, hell und dunkel)
- Glas für „Gerettet“ (120 x 150, `art_glass`, hell und dunkel); der Füllstand kommt als Form aus SwiftUI.
- Offener, leerer Kühlschrank für den leeren Start (240 x 120, `scene_fridge_open`, hell und dunkel, Lauf 12 M6)

Ausgabe: `Resources/Assets.xcassets/Warm/<name>.imageset` mit „preserves-vector-representation“ (Originalfarben,
keine Vorlage). Nur Python-Standardbibliothek, keine Netz-Bilder.
Aufruf (im Ordner Apps/Restlos):  python3 warm_art.py   (optional `--preview DIR` schreibt SVG-Dateien zum Ansehen)
Koordinaten wie in SVG (Ursprung oben links, y nach unten); das PDF dreht die y-Achse einmal am Anfang.
"""
import json
import math
import pathlib
import re
import sys

K = 0.5522847498


# ---------- SVG-Pfade lesen (M L H V C S Q T A Z, groß und klein) -> nur M L C Z in absoluten Koordinaten

def _arc_to_cubic(x1, y1, rx, ry, phi, large, sweep, x2, y2):
    if rx == 0 or ry == 0:
        return [("L", x2, y2)]
    rx, ry = abs(rx), abs(ry)
    p = math.radians(phi)
    cp, sp = math.cos(p), math.sin(p)
    dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
    x1p = cp * dx + sp * dy
    y1p = -sp * dx + cp * dy
    lam = (x1p ** 2) / (rx ** 2) + (y1p ** 2) / (ry ** 2)
    if lam > 1:
        s = math.sqrt(lam)
        rx, ry = rx * s, ry * s
    num = rx ** 2 * ry ** 2 - rx ** 2 * y1p ** 2 - ry ** 2 * x1p ** 2
    den = rx ** 2 * y1p ** 2 + ry ** 2 * x1p ** 2
    co = math.sqrt(max(num / den, 0)) if den else 0
    if large == sweep:
        co = -co
    cxp = co * rx * y1p / ry
    cyp = -co * ry * x1p / rx
    cx = cp * cxp - sp * cyp + (x1 + x2) / 2
    cy = sp * cxp + cp * cyp + (y1 + y2) / 2

    def ang(ux, uy, vx, vy):
        a = math.atan2(ux * vy - uy * vx, ux * vx + uy * vy)
        return a

    t1 = ang(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
    dt = ang((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry)
    if not sweep and dt > 0:
        dt -= 2 * math.pi
    elif sweep and dt < 0:
        dt += 2 * math.pi
    segs = max(1, int(math.ceil(abs(dt) / (math.pi / 2))))
    step = dt / segs
    out = []
    for i in range(segs):
        a0 = t1 + i * step
        a1 = a0 + step
        k = 4 / 3 * math.tan((a1 - a0) / 4)

        def pt(a):
            return (cx + rx * math.cos(a) * cp - ry * math.sin(a) * sp, cy + rx * math.cos(a) * sp + ry * math.sin(a) * cp)

        def d(a):
            return (-rx * math.sin(a) * cp - ry * math.cos(a) * sp, -rx * math.sin(a) * sp + ry * math.cos(a) * cp)

        p0, p3 = pt(a0), pt(a1)
        d0, d1 = d(a0), d(a1)
        out.append(("C", p0[0] + k * d0[0], p0[1] + k * d0[1], p3[0] - k * d1[0], p3[1] - k * d1[1], p3[0], p3[1]))
    return out


def P(d):
    """SVG-Pfad (Zeichenkette) in Befehle M/L/C/Z umrechnen."""
    tokens = re.findall(r"[MmLlHhVvCcSsQqTtAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?", d)
    out = []
    i = 0
    cmd = None
    x = y = sx = sy = 0.0
    lc = None  # letzter Kontrollpunkt (für S/T)
    lq = None
    counts = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "S": 4, "Q": 4, "T": 2, "A": 7, "Z": 0}

    def nums(n):
        nonlocal i
        vals = [float(t) for t in tokens[i:i + n]]
        i += n
        return vals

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
        v = nums(counts[c])
        if c == "M":
            nx, ny = (x + v[0], y + v[1]) if rel else (v[0], v[1])
            out.append(("M", nx, ny))
            x, y, sx, sy = nx, ny, nx, ny
            cmd = "l" if rel else "L"
            lc = lq = None
        elif c == "L":
            nx, ny = (x + v[0], y + v[1]) if rel else (v[0], v[1])
            out.append(("L", nx, ny))
            x, y = nx, ny
            lc = lq = None
        elif c == "H":
            nx = x + v[0] if rel else v[0]
            out.append(("L", nx, y))
            x = nx
            lc = lq = None
        elif c == "V":
            ny = y + v[0] if rel else v[0]
            out.append(("L", x, ny))
            y = ny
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
        elif c in "QT":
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
        elif c == "A":
            end = (x + v[5], y + v[6]) if rel else (v[5], v[6])
            out += _arc_to_cubic(x, y, v[0], v[1], v[2], int(v[3]), int(v[4]), end[0], end[1])
            x, y = end
            lc = lq = None
    return out


def ellipse(cx, cy, rx, ry):
    return [("M", cx + rx, cy), ("C", cx + rx, cy + ry * K, cx + rx * K, cy + ry, cx, cy + ry),
            ("C", cx - rx * K, cy + ry, cx - rx, cy + ry * K, cx - rx, cy),
            ("C", cx - rx, cy - ry * K, cx - rx * K, cy - ry, cx, cy - ry),
            ("C", cx + rx * K, cy - ry, cx + rx, cy - ry * K, cx + rx, cy), ("Z",)]


def circle(cx, cy, r):
    return ellipse(cx, cy, r, r)


def rect(x, y, w, h, r=0):
    r = min(r, w / 2, h / 2)
    if r <= 0:
        return [("M", x, y), ("L", x + w, y), ("L", x + w, y + h), ("L", x, y + h), ("Z",)]
    return P(f"M{x + r} {y}H{x + w - r}A{r} {r} 0 0 1 {x + w} {y + r}V{y + h - r}A{r} {r} 0 0 1 {x + w - r} {y + h}"
             f"H{x + r}A{r} {r} 0 0 1 {x} {y + h - r}V{y + r}A{r} {r} 0 0 1 {x + r} {y}Z")


def polygon(points):
    out = [("M", *points[0])] + [("L", *p) for p in points[1:]] + [("Z",)]
    return out


def star(cx, cy, ro, ri, n=5, rot=-90):
    pts = []
    for i in range(n * 2):
        r = ri if i % 2 else ro
        a = math.radians(rot + i * 180 / n)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return polygon(pts)


# ---------- Leinwand: sammelt PDF-Befehle

def rot(a, cx=0.0, cy=0.0):
    r = math.radians(a)
    c, s = math.cos(r), math.sin(r)
    return (c, s, -s, c, cx - c * cx + s * cy, cy - s * cx - c * cy)


def tr(dx, dy):
    return (1, 0, 0, 1, dx, dy)


def sc(s, sy=None):
    return (s, 0, 0, s if sy is None else sy, 0, 0)


def mul(m1, m2):
    """Erst m2, dann m1 anwenden (wie SVG transform="m1 m2")."""
    a1, b1, c1, d1, e1, f1 = m1
    a2, b2, c2, d2, e2, f2 = m2
    return (a1 * a2 + c1 * b2, b1 * a2 + d1 * b2, a1 * c2 + c1 * d2, b1 * c2 + d1 * d2,
            a1 * e2 + c1 * f2 + e1, b1 * e2 + d1 * f2 + f1)


def chain(*ms):
    m = (1, 0, 0, 1, 0, 0)
    for x in ms:
        m = mul(m, x)
    return m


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
        self.stack = [(1, 0, 0, 1, 0, 0)]

    # Gruppen mit Verschiebung/Drehung
    def push(self, m):
        self.ops.append("q " + " ".join(fmt(v) for v in m) + " cm")
        self.stack.append(mul(self.stack[-1], m))

    def pop(self):
        self.ops.append("Q")
        self.stack.pop()

    def _alpha(self, o):
        key = fmt(o)
        if key not in self.alphas:
            self.alphas[key] = f"GS{len(self.alphas)}"
        return self.alphas[key]

    def _path(self, cmds):
        out = []
        for c in cmds:
            if c[0] == "Z":
                out.append("h")
            else:
                out.append(" ".join(fmt(n) for n in c[1:]) + " " + {"M": "m", "L": "l", "C": "c"}[c[0]])
        return out

    def _svg_d(self, cmds):
        return " ".join("Z" if c[0] == "Z" else c[0] + " ".join(fmt(n) for n in c[1:]) for c in cmds)

    def _svg_m(self):
        return "matrix(" + " ".join(fmt(v) for v in self.stack[-1]) + ")"

    def fill(self, cmds, color, opacity=1.0, m=None):
        if m:
            self.push(m)
        r, g, b = hexrgb(color)
        pre = ["q"]
        if opacity < 1:
            pre.append(f"/{self._alpha(opacity)} gs")
        self.ops += pre + [f"{fmt(r)} {fmt(g)} {fmt(b)} rg"] + self._path(cmds) + ["f", "Q"]
        self.svg.append(f'<path transform="{self._svg_m()}" d="{self._svg_d(cmds)}" fill="{color}" opacity="{fmt(opacity)}"/>')
        if m:
            self.pop()

    def stroke(self, cmds, color, width, opacity=1.0, m=None):
        if m:
            self.push(m)
        r, g, b = hexrgb(color)
        pre = ["q"]
        if opacity < 1:
            pre.append(f"/{self._alpha(opacity)} gs")
        self.ops += pre + [f"{fmt(width)} w 1 J 1 j {fmt(r)} {fmt(g)} {fmt(b)} RG"] + self._path(cmds) + ["S", "Q"]
        self.svg.append(f'<path transform="{self._svg_m()}" d="{self._svg_d(cmds)}" fill="none" stroke="{color}" '
                        f'stroke-width="{fmt(width)}" stroke-linecap="round" stroke-linejoin="round" opacity="{fmt(opacity)}"/>')
        if m:
            self.pop()

    def pdf(self):
        body = f"1 0 0 -1 0 {fmt(self.h)} cm\n" + "\n".join(self.ops) + "\n"
        stream = body.encode("ascii")
        gs = " ".join(f"/{name} << /ca {key} /CA {key} >>" for key, name in self.alphas.items())
        res = f"<< /ExtGState << {gs} >> >>" if gs else "<< >>"
        objects = [
            b"<< /Type /Catalog /Pages 2 0 R >>",
            b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
            f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {fmt(self.w)} {fmt(self.h)}] /Contents 4 0 R /Resources {res} >>".encode("ascii"),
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


def hi(cv, x, y, rx, ry, o=0.55, r=-30):
    """Glanzlicht wie im Entwurf (Stil „warm“: 70 % der Deckkraft)."""
    cv.fill(ellipse(x, y, rx, ry), "#FFFFFF", o * 0.7, rot(r, x, y))


# ---------- Lebensmittel 100 x 100 (aus src/common.js, Stil „warm“; weitere im selben Stil)

LEAF = "M50 92C30 80 18 60 22 38 26 18 42 10 50 10s24 8 28 28c4 22-8 42-28 54z"


def greens(cv):
    cv.push(chain(rot(-28, 50, 62), tr(6, 10), sc(0.82)))
    cv.fill(P(LEAF), "#2E7D3A")
    cv.stroke(P("M50 88V24"), "#5FA663", 2.4)
    cv.pop()
    cv.push(chain(rot(22, 50, 62), tr(16, 8), sc(0.84)))
    cv.fill(P(LEAF), "#47A84E")
    cv.stroke(P("M50 88V22M50 44l-12-8M50 58l13-9M50 70l-11-7"), "#8ACB7E", 2.4)
    hi(cv, 36, 34, 5, 12, 0.35, 20)
    cv.pop()


def rice(cv):
    cv.fill(P("M18 54c2-18 17-27 32-27s30 9 32 27z"), "#FFFDF7")
    for i, (x, y) in enumerate([(34, 42), (44, 36), (56, 37), (64, 45), (48, 47), (38, 50), (58, 50), (70, 51), (28, 51)]):
        cv.fill(ellipse(x, y, 3.4, 1.6), "#E9DFC9", 1, rot(i * 37, x, y))
    cv.fill(P("M12 52h76c0 22-16 38-38 38S12 74 12 52z"), "#D9784A")
    cv.stroke(P("M16 62h68"), "#F2B38E", 3.5, 0.9)
    hi(cv, 26, 66, 4, 10, 0.5, 30)


def tomato_one(cv, x, y, r):
    cv.fill(circle(x, y, r), "#E53B2C")
    # dunklere Seite statt Verlauf
    cv.fill(P(f"M{x + r * 0.2} {y + r}A{r} {r} 0 0 0 {x + r} {y - r * 0.1}A{r * 1.15} {r * 1.15} 0 0 1 {x + r * 0.2} {y + r}Z"),
            "#B8231A", 0.45)
    hi(cv, x - r * 0.38, y - r * 0.38, r * 0.28, r * 0.17, 0.75)
    cv.fill(star(x, y - r + 3, 7.5, 2.6), "#3F8F3A")


def tomato(cv):
    tomato_one(cv, 33, 64, 20)
    tomato_one(cv, 66, 66, 19)
    tomato_one(cv, 50, 37, 18)


def cheese(cv):
    # Lauf 25 (AJ13): Käse-Ecke in kräftigem Gelb mit großen Löchern statt cremefarbenem Block (las sich bei 16–20 pt
    # auf hellem Bildfeld als weißer Fleck). Oben hell, Vorderseite satt, Schnittkante dunkler.
    cv.fill(polygon([(10, 58), (62, 26), (92, 46), (40, 78)]), "#FFD45C")
    cv.fill(polygon([(10, 58), (40, 78), (40, 90), (10, 70)]), "#E3A322")
    cv.fill(polygon([(40, 78), (92, 46), (92, 58), (40, 90)]), "#F2B731")
    for x, y, rx, ry in [(44, 50, 6, 3.6), (64, 42, 4, 2.4), (30, 60, 3.6, 2.2), (60, 60, 3.2, 2)]:
        cv.fill(ellipse(x, y, rx, ry), "#E0A126")
    for x, y, r in [(56, 76, 3.2), (76, 66, 2.6), (24, 72, 2.4)]:
        cv.fill(circle(x, y, r), "#C98A16")
    cv.stroke(P("M10 58L62 26L92 46"), "#FFE79A", 2.2, 0.9)


def feta(cv):
    # Weißer Block aus der Salzlake statt gelbem Lochkäse: krümelige Poren, eine abgeschnittene Scheibe, zwei Blättchen.
    # Blaugraue Seiten und Kante, damit er auf hellem Bildfeld nicht als weißer Fleck verschwindet.
    cv.fill(polygon([(8, 48), (52, 26), (92, 40), (48, 64)]), "#FFFFFF")
    cv.fill(polygon([(8, 48), (48, 64), (48, 88), (8, 71)]), "#D3DDE6")
    cv.fill(polygon([(48, 64), (92, 40), (92, 63), (48, 88)]), "#E9EFF4")
    cv.stroke(P("M8 48L52 26L92 40L92 63L48 88L8 71Z"), "#9FB0C0", 1.8)
    cv.stroke(P("M8 48L48 64L92 40M48 64V88"), "#B7C5D2", 1.5)
    cv.stroke(P("M63 55.800V79.500M63 55.800L23 40.500"), "#A9B9C7", 1.5)
    for x, y, rx, ry in [(38, 44, 3, 1.5), (56, 36, 2.4, 1.2), (72, 42, 2.6, 1.3), (28, 50, 1.8, 0.9)]:
        cv.fill(ellipse(x, y, rx, ry), "#CBD7E1")
    for x, y, r in [(20, 62, 1.7), (33, 73, 2), (40, 68, 1.2), (56, 72, 1.5), (74, 62, 1.9), (84, 55, 1.3)]:
        cv.fill(circle(x, y, r), "#B4C3D0")
    cv.fill(ellipse(52, 43, 7, 3), "#5E9A4B", 1, rot(-24, 52, 43))
    cv.fill(ellipse(62, 47, 5.5, 2.5), "#7DB765", 1, rot(28, 62, 47))


def zucchini(cv):
    cv.push(rot(-34, 50, 50))
    cv.fill(rect(8, 37, 80, 26, 13), "#3B7834")
    cv.stroke(P("M20 44h56M18 52h62M22 58h50"), "#6CA559", 2.2, 0.75)
    cv.fill(rect(84, 44, 12, 12, 4), "#B6C46E")
    hi(cv, 40, 42, 18, 2.5, 0.35, 0)
    cv.pop()


EGG_PATH = "M0-36c14 0 26 26 26 42 0 16-11 26-26 26S-26 22-26 6c0-16 12-42 26-42z"


def egg_one(cv, x, y, s, color, r, shade=None):
    cv.push(chain(tr(x, y), rot(r), sc(s)))
    # Lauf 19 (X4): dunklere Seite unten rechts (Stil „eine dunklere Seite“), damit das helle Ei auf hellem Kreis nicht
    # verschwindet und das braune Ei daneben nicht wie am Kreis abgeschnitten wirkt.
    if shade:
        cv.fill(P(EGG_PATH), shade)
        cv.push(chain(tr(-2.2, -2.4), sc(0.95)))
        cv.fill(P(EGG_PATH), color)
        cv.pop()
    else:
        cv.fill(P(EGG_PATH), color)
    hi(cv, -9, -14, 5, 9, 0.7, 20)
    cv.pop()


def egg(cv):
    egg_one(cv, 38, 54, 0.95, "#EFCFA2", -10, "#D9AE74")
    egg_one(cv, 64, 58, 0.9, "#FFF6E4", 12, "#E3CDA6")


def yogurt(cv):
    cv.fill(rect(20, 22, 60, 9, 3), "#D5DCE5")
    cv.fill(P("M24 31h52l-6 58H30z"), "#FFFFFF")
    cv.fill(P("M26.5 50h47l-1.8 19H28.3z"), "#7DB1E6")
    cv.fill(circle(50, 59.5, 5), "#FFFFFF")
    cv.stroke(P("M24 31h52l-6 58H30z"), "#E4DACB", 1.5)


def oats(cv):
    cv.fill(rect(24, 16, 52, 14, 4), "#B5835A")
    cv.fill(rect(26, 28, 48, 62, 10), "#EAF3F6")
    cv.fill(rect(30, 44, 40, 42, 7), "#E3C891")
    for x, y in [(38, 54), (50, 60), (61, 52), (44, 72), (58, 74), (36, 80)]:
        cv.fill(ellipse(x, y, 3.4, 2.4), "#C9A866")
    cv.fill(ellipse(33, 46, 2.5, 12), "#FFFFFF", 0.42)


def garlic(cv):
    body = P("M50 16c2 12 26 22 26 46 0 18-12 26-26 26S24 80 24 62c0-24 24-34 26-46z")
    cv.fill(body, "#F7F1E6")
    cv.stroke(body, "#E2D3B8", 2)
    cv.stroke(P("M50 30c-8 10-12 22-10 56M50 30c8 10 12 22 10 56"), "#DCCDB2", 2)


def jar(cv):
    """Glas mit Deckel (Pesto, Marmelade, Soße, Senf, Honig)."""
    cv.fill(rect(30, 14, 40, 12, 4), "#D84332")
    cv.fill(rect(30, 22, 40, 4, 1), "#B5321F", 0.6)
    cv.fill(P("M33 26h34c6 0 9 5 9 11v42c0 6-4 10-10 10H34c-6 0-10-4-10-10V37c0-6 3-11 9-11z"), "#F3F7F8")
    cv.fill(P("M27 46h46v33c0 5-3 7-8 7H35c-5 0-8-2-8-7z"), "#E0702E")
    cv.fill(P("M60 46h13v33c0 5-3 7-8 7h-6c4-2 1-30 1-40z"), "#B8501C", 0.45)
    cv.fill(rect(34, 52, 32, 18, 3), "#F4EBDD")
    cv.stroke(P("M40 59h20M40 64h13"), "#B8501C", 2.4)
    cv.fill(ellipse(31, 40, 2.4, 9), "#FFFFFF", 0.6)


def pepper(cv):
    cv.fill(P("M30 34c-6 4-10 14-9 28 1 16 8 28 16 28 5 0 8-4 13-4s8 4 13 4c8 0 15-12 16-28 1-14-3-24-9-28-6-4-13-2-20-2s-14-2-20 2z"),
            "#DE3B2A")
    cv.fill(P("M62 34c6 4 10 14 9 28-1 14-6 26-13 28 4-6 7-16 7-28 0-12-2-22-3-28z"), "#A9261A", 0.45)
    cv.stroke(P("M50 38c1 14 1 32-1 46"), "#B32C1E", 2.2, 0.55)
    cv.fill(P("M40 30c4-4 16-4 20 0-3 4-17 4-20 0z"), "#3F8F3A")
    cv.stroke(P("M50 30c0-8 3-14 9-18"), "#4E8A3A", 5)
    hi(cv, 32, 50, 4, 12, 0.6, 10)


def potato(cv):
    body = P("M18 56c-2-18 14-30 34-30 20 0 32 10 32 26 0 18-14 28-34 28-18 0-30-8-32-24z")
    cv.fill(body, "#D3A566")
    cv.fill(P("M84 52c0 18-14 28-34 28-14 0-24-5-29-13 8 5 18 7 28 6 20-1 33-11 35-27z"), "#A87A40", 0.45)
    for x, y, r in [(36, 46, 2.2), (60, 40, 1.8), (66, 60, 2), (44, 64, 1.6)]:
        cv.fill(circle(x, y, r), "#9C6E36", 0.7)
    hi(cv, 34, 38, 8, 4, 0.55, -20)


def carrot(cv):
    cv.push(rot(-40, 50, 50))
    cv.fill(P("M10 50L76 38c6 0 10 5 10 12s-4 12-10 12z"), "#F08A2C")
    cv.fill(P("M10 50L76 56c6 0 10-2 10-6 0 7-4 12-10 12z"), "#C8641A", 0.5)
    cv.stroke(P("M40 46l6 1M56 52l7 1M30 52l5-1M64 44l6 1"), "#C8641A", 2, 0.8)
    cv.stroke(P("M86 48l12-8M86 50l14 0M86 52l12 8"), "#4F9E43", 4.5)
    cv.pop()


def broccoli(cv):
    cv.fill(P("M42 56h16l4 32c0 3-3 5-6 5H44c-3 0-6-2-6-5z"), "#9CC97A")
    cv.fill(P("M52 56h6l4 32c0 3-3 5-6 5h-2z"), "#7DAE5C", 0.6)
    for x, y, r, c in [(32, 50, 16, "#3F8F3A"), (68, 50, 16, "#3F8F3A"), (50, 34, 19, "#4FA046"), (38, 30, 13, "#47993F"),
                       (63, 31, 13, "#47993F"), (50, 54, 14, "#3A8635")]:
        cv.fill(circle(x, y, r), c)
    for x, y in [(44, 26), (56, 22), (36, 44), (64, 44), (50, 40), (70, 36), (28, 36)]:
        cv.fill(circle(x, y, 2.6), "#6DBB5E", 0.8)
    hi(cv, 42, 22, 6, 3, 0.4, -20)


def milk(cv):
    # Lauf 25 (AJ13): breiter Milchkarton mit Giebel, blauer Körper und weißem Tropfen statt schmaler weißer Flasche
    # (bei 16–20 pt auf hellem Bildfeld kaum zu sehen). Die Umrisse tragen die Farbe, nicht das Weiß.
    cv.fill(polygon([(26, 34), (38, 14), (62, 14), (74, 34)]), "#2F6DB8")
    cv.fill(polygon([(50, 14), (62, 14), (74, 34), (62, 34)]), "#24589A")
    cv.fill(rect(40, 6, 20, 9, 2), "#24589A")
    cv.fill(rect(26, 34, 48, 58, 4), "#3D7CC9")
    cv.fill(P("M62 34h12v54c0 2-2 4-4 4h-8z"), "#2F6DB8")
    cv.fill(P("M44 52c0 0-9 11-9 17a9 9 0 0 0 18 0c0-6-9-17-9-17z"), "#FFFFFF")
    hi(cv, 32, 44, 2.5, 6, 0.45, 0)


def pasta(cv):
    def bow(x, y, r, color):
        cv.push(chain(tr(x, y), rot(r)))
        cv.fill(P("M0 0C-6-10-18-14-24-10-26 0-26 10-24 16-18 18-6 12 0 4z"), color)
        cv.fill(P("M0 0C6-10 18-14 24-10 26 0 26 10 24 16 18 18 6 12 0 4z"), color)
        cv.fill(P("M0 0C6-10 18-14 24-10 26 0 26 10 24 16 18 18 6 12 0 4z"), "#C9962E", 0.3)
        cv.fill(rect(-4, -4, 8, 12, 3), "#D9A53A")
        cv.stroke(P("M-18-4c4 2 6 6 6 12M18-4c-4 2-6 6-6 12"), "#D9A53A", 1.6, 0.8)
        cv.pop()

    # Lauf 25 (AJ14): zwei große Farfalle in zwei Tönen (hinten dunkler) statt dreier kleiner, die sich überlagerten
    # (las sich bei 16–20 pt als gelber Klecks). Die Schleifenform mit Mittelknoten bleibt auch klein erkennbar.
    cv.push(chain(tr(50, 50), sc(1.3), tr(-50, -50)))
    bow(44, 62, 14, "#E39E2E")
    bow(54, 40, -10, "#F5C85A")
    cv.pop()


def bread(cv):
    cv.fill(P("M14 60c0-22 16-36 36-36s36 14 36 36v14c0 4-3 8-8 8H22c-5 0-8-4-8-8z"), "#C98A45")
    cv.fill(P("M86 60v14c0 4-3 8-8 8H22c-5 0-8-4-8-8v-6c8 6 24 8 36 8 16 0 30-4 36-16z"), "#A06A30", 0.55)
    cv.stroke(P("M32 44l8 10M48 38l8 12M64 42l7 10"), "#F1C98C", 4)
    hi(cv, 30, 36, 8, 3.5, 0.45, -35)


def apple(cv):
    cv.fill(P("M50 32c-8-6-30-8-32 14-2 20 10 38 22 38 4 0 6-2 10-2s6 2 10 2c12 0 24-18 22-38-2-22-24-20-32-14z"), "#D93A2E")
    cv.fill(P("M70 30c8 4 13 12 12 22-1 18-12 32-22 32 8-6 14-18 14-30 0-10-2-18-4-24z"), "#A9241B", 0.4)
    cv.stroke(P("M50 32c0-8 2-14 6-18"), "#6B4A2E", 3.5)
    cv.fill(P("M56 20c4-8 14-10 20-8-2 8-12 12-20 8z"), "#4F9E43")
    hi(cv, 30, 44, 4, 9, 0.7, 20)


def lemon(cv):
    cv.fill(P("M14 52c4-2 6-6 10-10 8-10 18-12 26-12s18 2 26 12c4 4 6 8 10 10-4 2-6 6-10 10-8 10-18 12-26 12s-18-2-26-12c-4-4-6-8-10-10z"),
            "#F6C92E")
    cv.fill(P("M86 52c-4 2-6 6-10 10-8 10-18 12-26 12s-18-2-26-12c10 6 18 8 26 8 14 0 26-6 36-18z"), "#D9A514", 0.5)
    for x, y in [(40, 46), (56, 42), (62, 56), (46, 58)]:
        cv.fill(circle(x, y, 1.2), "#E2B21C", 0.8)
    cv.fill(P("M56 30c6-10 18-12 24-8-4 8-14 12-24 8z"), "#4F9E43")
    hi(cv, 34, 44, 8, 3.5, 0.65, -20)


def onion(cv):
    cv.fill(P("M50 22c4 8 30 18 30 40 0 16-14 26-30 26S20 78 20 62c0-22 26-32 30-40z"), "#C9733D")
    cv.fill(P("M66 34c9 7 14 16 14 28 0 16-14 26-30 26 14-6 22-16 22-30 0-10-3-18-6-24z"), "#9A4F25", 0.45)
    cv.stroke(P("M50 30c-10 10-16 22-14 54M50 30c8 12 12 26 10 54"), "#E3A06E", 2, 0.8)
    cv.stroke(P("M50 22c0-6 1-10 3-12"), "#B88A52", 3)
    cv.stroke(P("M44 88l-3 6M50 89v6M56 88l3 6"), "#CDBF9A", 2)
    hi(cv, 32, 56, 4, 9, 0.5, 15)


def chicken(cv):
    cv.push(rot(-35, 50, 50))
    cv.fill(rect(54, 45, 34, 10, 5), "#F4EBDC")
    cv.fill(circle(88, 44, 6), "#F4EBDC")
    cv.fill(circle(88, 56, 6), "#F4EBDC")
    cv.fill(P("M58 50c0-14-14-24-30-24S6 36 6 50s8 24 22 24 30-10 30-24z"), "#C9773A")
    cv.fill(P("M58 50c0 14-14 24-30 24-10 0-18-4-21-10 6 4 14 6 22 5 16-2 27-10 29-19z"), "#9A5424", 0.5)
    hi(cv, 22, 38, 8, 4, 0.55, -15)
    cv.pop()


def fish(cv):
    cv.fill(P("M80 50L94 36v28z"), "#4E86A8")
    cv.fill(P("M12 50c12-16 30-22 46-20 12 2 20 10 24 20-4 10-12 18-24 20-16 2-34-4-46-20z"), "#7FB0CF")
    cv.fill(P("M82 50c-4 10-12 18-24 20-16 2-34-4-46-20 16 8 34 10 48 8 10-2 18-4 22-8z"), "#4E86A8", 0.55)
    cv.fill(P("M44 32c6-6 14-8 20-6-2 4-8 6-14 8z"), "#4E86A8")
    cv.stroke(P("M34 38c4 6 4 18 0 24"), "#5E95B8", 2.2)
    cv.fill(circle(24, 46, 3), "#1F2A33")
    cv.fill(circle(23, 45, 1), "#FFFFFF")
    hi(cv, 50, 40, 10, 3, 0.55, -8)


def sausage(cv):
    arc = P("M20 48c8 18 22 26 30 26s22-8 30-26")
    cv.stroke(arc, "#B8573A", 20)
    cv.stroke(P("M22 54c8 16 20 24 28 24s20-8 28-24"), "#8A3A22", 8, 0.35)
    cv.stroke(P("M26 46c6 12 16 18 24 19"), "#D9876A", 3, 0.85)
    cv.fill(circle(19, 38, 3), "#8A3A22")
    cv.fill(circle(81, 38, 3), "#8A3A22")


def herbs(cv):
    cv.stroke(P("M50 92C50 72 48 52 44 28M50 92c2-18 8-34 18-48M50 92c-4-14-12-26-24-34"), "#4E8A3A", 2.4)
    for x, y, r, c in [(44, 24, -10, "#3F8F3A"), (66, 40, 35, "#47A84E"), (26, 56, -50, "#47A84E"), (38, 44, -30, "#2E7D3A"),
                       (58, 60, 30, "#3F8F3A"), (54, 30, 20, "#47A84E")]:
        cv.fill(ellipse(x, y, 7, 12), c, 1, rot(r, x, y))
        cv.stroke(P(f"M{x} {y + 9}V{y - 8}"), "#8ACB7E", 1.4, 0.8, rot(r, x, y))


FOODS = {
    "egg": egg, "tomato": tomato, "zucchini": zucchini, "pepper": pepper, "potato": potato, "carrot": carrot,
    "broccoli": broccoli, "greens": greens, "rice": rice, "cheese": cheese, "feta": feta, "yogurt": yogurt, "milk": milk,
    "pasta": pasta, "bread": bread, "oats": oats, "apple": apple, "lemon": lemon, "onion": onion, "garlic": garlic,
    "chicken": chicken, "fish": fish, "sausage": sausage, "herbs": herbs, "jar": jar,
}


# ---------- Gerichte von oben 200 x 150 (omelett, reis, ofentomaten aus src/common.js; Nudeln und Salat dazu)

def leafs(cv, pts, color):
    for x, y, r in pts:
        cv.fill(ellipse(x, y, 7, 3.6), color, 1, rot(r, x, y))


def half_tom(cv, x, y, r=8):
    cv.fill(circle(x, y, r), "#E23A2B")
    cv.fill(circle(x, y, r - 3), "#F26B5B")
    cv.fill(circle(x - 1.5, y, 1.2), "#FFD9A0")
    cv.fill(circle(x + 2, y + 1.5, 1.2), "#FFD9A0")


def drop(cv, shape):
    cv.fill(shape, "#000000", 0.10, tr(5, 7))


def dish_pan(cv):
    drop(cv, circle(96, 75, 64))
    cv.fill(rect(150, 66, 52, 16, 8), "#3B3633")
    cv.fill(circle(96, 75, 64), "#2C2927")
    cv.fill(circle(96, 75, 56), "#3A3532")
    cv.fill(circle(96, 75, 48), "#F2BE3A")
    cv.fill(P("M60 50a48 48 0 0 1 72 4c-20 6-46 4-72-4z"), "#F7D25E", 0.8)
    for x, y, r in [(78, 64, 6), (102, 92, 4), (118, 70, 5), (88, 98, 3), (70, 84, 5)]:
        cv.fill(circle(x, y, r), "#D99A1F", 0.35)
    leafs(cv, [(74, 72, 20), (110, 60, -30), (100, 100, 60), (124, 88, 10), (82, 94, -40), (94, 52, 80)], "#2F8A3C")
    half_tom(cv, 88, 68)
    half_tom(cv, 114, 80, 7.5)
    half_tom(cv, 78, 92, 7)
    for x, y, s in [(100, 64, 8), (70, 58, 7), (104, 94, 7), (122, 66, 6), (90, 82, 6)]:
        cv.fill(rect(x, y, s, s * 0.8, 2), "#FFFDF4")
    for x, y in [(84, 78), (118, 96), (72, 104), (106, 50)]:
        cv.fill(circle(x, y, 1.3), "#2A2522")


def dish_ricepan(cv):
    """Lauf 19 (X8): Reispfanne von oben (Stil wie die Omelett-Pfanne): gebratener Reis, Spinatblätter, Feta-Würfel."""
    drop(cv, circle(96, 75, 64))
    cv.fill(rect(150, 66, 52, 16, 8), "#3B3633")
    cv.fill(circle(96, 75, 64), "#2C2927")
    cv.fill(circle(96, 75, 56), "#3A3532")
    cv.fill(circle(96, 75, 48), "#E3C27E")
    cv.fill(P("M60 50a48 48 0 0 1 72 4c-20 6-46 4-72-4z"), "#F0D89E", 0.7)
    for i in range(90):
        a = i * 2.4
        r = 4 + (i * 7.3) % 42
        x, y = 96 + r * math.cos(a), 75 + r * math.sin(a)
        cv.fill(ellipse(x, y, 3, 1.4), "#FFF6E0" if i % 3 else "#F2DDA8", 1, rot(i * 41, x, y))
    for i, (x, y) in enumerate([(70, 70), (104, 56), (122, 82), (86, 100), (100, 80), (66, 92), (114, 104)]):
        cv.fill(ellipse(x, y, 13, 7.5), "#2F7A3A" if i % 2 else "#3F9A46", 1, rot(i * 47 - 20, x, y))
        cv.stroke(P(f"M{x - 10} {y}h20"), "#8ACB7E", 1.4, 0.8, rot(i * 47 - 20, x, y))
    for x, y, s in [(84, 58, 9), (112, 70, 8), (78, 84, 8), (104, 96, 9), (124, 96, 7), (92, 72, 7)]:
        cv.fill(rect(x, y, s, s * 0.85, 2), "#FFFDF4")
        cv.fill(rect(x, y + s * 0.55, s, s * 0.3, 1.5), "#E8E0CC", 0.8)
    for x, y in [(96, 62), (118, 90), (74, 102), (108, 48), (88, 88)]:
        cv.fill(circle(x, y, 1.3), "#2A2522")


def dish_bowl(cv):
    drop(cv, circle(100, 75, 64))
    cv.fill(rect(36, 2, 9, 120, 4.5), "#C99B68", 1, rot(-62, 100, 75))
    cv.fill(circle(100, 75, 64), "#F4EDE2")
    cv.stroke(circle(100, 75, 60), "#3D6FA8", 3, 0.8)
    cv.fill(circle(100, 75, 52), "#EDD39A")
    for i in range(70):
        a = i * 2.4
        r = 6 + (i * 7.3) % 42
        x, y = 100 + r * math.cos(a), 75 + r * math.sin(a)
        cv.fill(ellipse(x, y, 3, 1.4), "#FFF6E0", 1, rot(i * 41, x, y))
    for i, (x, y) in enumerate([(78, 60), (116, 58), (126, 84), (92, 96), (70, 86), (104, 76), (86, 74)]):
        m = rot(i * 23, x + 4, y + 4)
        cv.fill(rect(x, y, 9, 9, 2), "#5E9C48", 1, m)
        cv.fill(rect(x + 2.5, y + 2.5, 4, 4, 1), "#C9E3A6", 1, m)
    for i, (x, y, w, h) in enumerate([(96, 56, 12, 7), (120, 70, 10, 6), (80, 100, 11, 6), (110, 98, 9, 6), (66, 70, 9, 6)]):
        cv.fill(ellipse(x, y, w / 2 + 1, h / 2 + 1), "#F7CC3E", 1, rot(i * 30, x, y))
    for x, y in [(88, 66), (108, 88), (124, 60), (74, 94), (100, 108), (132, 96)]:
        cv.stroke(circle(x, y, 3.4), "#3E9A3E", 2.2)


def dish_bake(cv):
    drop(cv, rect(14, 18, 172, 118, 28))
    cv.fill(rect(14, 18, 172, 118, 28), "#EFE6D8")
    cv.fill(rect(26, 30, 148, 94, 19), "#B8442A")
    for i, (x, y) in enumerate([(48, 50), (70, 44), (128, 46), (152, 52), (44, 76), (152, 80), (50, 102), (76, 106), (124, 106),
                                (150, 104), (100, 112), (100, 42)]):
        cv.fill(circle(x, y, 11.5), "#E23A2B" if i % 3 else "#D12F22")
        cv.fill(ellipse(x - 4, y - 4, 3.5, 2), "#FFFFFF", 0.55, rot(-30, x - 4, y - 4))
        if i % 4 == 0:
            cv.stroke(P(f"M{x - 2} {y + 3}l5-4"), "#7A160E", 1.6)
    cv.fill(rect(74, 58, 52, 38, 6), "#FFF9EA")
    cv.stroke(P("M76 62h48M78 92h44"), "#E7B868", 3, 0.8)
    leafs(cv, [(90, 70, 30), (110, 84, -20), (64, 62, 70), (136, 92, 10), (62, 94, -30), (140, 64, 50)], "#3F9A46")
    for x, y in [(84, 80), (116, 66), (98, 90)]:
        cv.fill(circle(x, y, 1.3), "#2A2522")


def dish_pasta(cv):
    drop(cv, circle(100, 75, 64))
    cv.fill(circle(100, 75, 64), "#FFFFFF")
    cv.fill(circle(100, 75, 56), "#F4EDE2")
    cv.fill(circle(100, 75, 44), "#F2C863")
    for i in range(9):
        r = 8 + i * 4
        cv.stroke(P(f"M{100 - r} 75a{r} {r * 0.8} 0 0 1 {2 * r} 0"), "#E0AE45" if i % 2 else "#F7D885", 3, 0.9, rot(i * 37, 100, 75))
    cv.fill(circle(100, 72, 18), "#D9452F")
    cv.fill(circle(96, 68, 6), "#E8654E")
    leafs(cv, [(92, 64, 30), (110, 70, -20), (100, 84, 60)], "#2F8A3C")
    cv.fill(ellipse(86, 50, 10, 3), "#FFFFFF", 0.5, rot(-20, 86, 50))


def dish_salad(cv):
    drop(cv, circle(100, 75, 64))
    cv.fill(circle(100, 75, 64), "#F4EDE2")
    cv.stroke(circle(100, 75, 60), "#2C7A4B", 3, 0.5)
    cv.fill(circle(100, 75, 52), "#6DB25A")
    for i, (x, y, r) in enumerate([(80, 60, 20), (118, 58, -30), (128, 88, 60), (92, 98, -10), (72, 84, 45), (104, 76, 0),
                                   (100, 46, 80), (60, 70, 10), (140, 72, -60)]):
        cv.fill(ellipse(x, y, 16, 9), "#47A84E" if i % 2 else "#3A8E40", 1, rot(r, x, y))
        cv.stroke(P(f"M{x - 12} {y}h24"), "#8ACB7E", 1.6, 0.8, rot(r, x, y))
    half_tom(cv, 90, 70)
    half_tom(cv, 118, 92, 7.5)
    half_tom(cv, 112, 56, 7)
    for x, y, s in [(70, 92, 8), (124, 70, 7), (96, 104, 7)]:
        cv.fill(rect(x, y, s, s * 0.8, 2), "#FFFDF4")


DISHES = {"dish_pan": dish_pan, "dish_ricepan": dish_ricepan, "dish_bowl": dish_bowl, "dish_bake": dish_bake, "dish_pasta": dish_pasta, "dish_salad": dish_salad}


# ---------- Kühlschrank-Szene 350 x 176 (Regal + Bodenleiste) und Glas 120 x 150

def mix(a, b, t):
    ca, cb = hexrgb(a), hexrgb(b)
    return "#" + "".join(f"{round((x + (y - x) * t) * 255):02X}" for x, y in zip(ca, cb))


def scene_fridge(cv, dark=False):
    top, bottom = ("#2E261F", "#241D17") if dark else ("#FFFDF8", "#EFE5D3")
    bands = 22
    for i in range(bands):
        y0 = 176 * i / bands
        cv.fill(rect(0, y0, 350, 176 / bands + 0.6), mix(top, bottom, i / (bands - 1)))
    cv.fill(rect(0, 84, 350, 5), "#3D332A" if dark else "#E2D5BF")
    cv.fill(rect(0, 89, 350, 3), "#2A231C" if dark else "#F7F0E4")
    cv.fill(rect(0, 160, 350, 16), "#3A3128" if dark else "#E8DCC8")


def art_glass(cv, dark=False):
    lid, lid_dark = ("#B98C5E", "#8F6A44") if not dark else ("#8F6A44", "#6E5134")
    cv.fill(rect(26, 4, 68, 18, 6), lid)
    cv.fill(rect(26, 15, 68, 7, 3), lid_dark, 0.8)
    cv.fill(rect(32, 22, 56, 8, 2), "#FFFFFF" if not dark else "#5A4E42", 0.55)
    body = P("M30 30h60c8 0 14 7 14 16v84c0 9-7 16-16 16H32c-9 0-16-7-16-16V46c0-9 6-16 14-16z")
    # Lauf 12 (M2): Glas deutlicher auf dem Mint-Grund: kräftiger warmer Umriss (vorher keine Kante, „kontrastarm“);
    # der Körper etwas durchsichtiger (35 statt 45 % Weiß), damit die grüne Füllung darunter kräftiger durchkommt.
    cv.fill(body, "#FFFFFF" if not dark else "#3A3128", 0.35)
    cv.fill(P("M24 52c0-6 2-10 5-12v86c-3-2-5-6-5-12z"), "#FFFFFF", 0.7 if not dark else 0.25)
    cv.fill(P("M92 50c3 2 4 6 4 10v40c0 4-1 6-4 8z"), "#FFFFFF", 0.45 if not dark else 0.15)
    cv.stroke(body, "#7A6A58" if not dark else "#C9B79F", 2.2, 0.85)


def scene_fridge_open(cv, dark=False):
    """Lauf 12 (M6): offener, leerer Kühlschrank (240 x 120) für den leeren Start und die Seite nach dem Fragebogen.

    Grund durchsichtig (die Karte legt die warme Bildfläche darunter). Kühlschrank von vorn mit drei leeren Fächern und
    warmem Licht oben, Tür nach rechts offen (zwei Türfächer), Schatten am Boden, ringsum vier Sucher-Ecken als leiser
    Hinweis aufs Foto.
    """
    if dark:
        body, side, inside_top, inside_bottom = "#3A3128", "#2E261F", "#5A4A37", "#43382C"
        shelf, door, door_shelf, gasket = "#6E5D49", "#332B23", "#55483A", "#241D17"
        light, corner, spark, shadow = "#FFD98A", "#C2B5A3", "#F2C46B", "#000000"
    else:
        body, side, inside_top, inside_bottom = "#FFFDF8", "#EADFCC", "#FFF4DC", "#F6E8CF"
        shelf, door, door_shelf, gasket = "#E0CFB2", "#F3EADB", "#E4D6BE", "#D9CAB1"
        light, corner, spark, shadow = "#FFD98A", "#6E645A", "#E8A93A", "#8A7155"
    # Schatten am Boden
    cv.fill(ellipse(124, 113, 66, 4.5), shadow, 0.18)
    # Korpus mit dunklerer linker Seite
    cv.fill(rect(76, 8, 76, 106, 9), body)
    cv.fill(rect(76, 8, 7, 106, 4), side, 0.9)
    # Innenraum: warmes Licht von oben nach unten
    bands = 12
    for i in range(bands):
        y0 = 15 + 92 * i / bands
        cv.fill(rect(84, y0, 62, 92 / bands + 0.5), mix(inside_top, inside_bottom, i / (bands - 1)))
    # Lampe und Lichtkegel
    cv.fill(rect(106, 16, 18, 4, 2), light)
    cv.fill(polygon([(104, 20), (126, 20), (140, 44), (90, 44)]), light, 0.22 if not dark else 0.14)
    # drei leere Fächer (Glasböden) mit heller Vorderkante
    for y in (44, 66, 88):
        cv.fill(rect(84, y, 62, 3.2, 1.2), shelf)
        cv.fill(rect(84, y + 3.2, 62, 1.2), "#FFFFFF", 0.5 if not dark else 0.12)
    # Gemüsefach unten
    cv.fill(rect(88, 94, 54, 11, 3), shelf, 0.55)
    # Tür nach rechts offen (Innenseite), mit Dichtung und zwei Türfächern
    cv.fill(polygon([(152, 9), (190, 19), (190, 103), (152, 113)]), door)
    cv.fill(polygon([(152, 9), (156, 10), (156, 112), (152, 113)]), gasket, 0.9)
    for top in (40, 72):
        cv.fill(polygon([(160, top), (186, top + 5), (186, top + 12), (160, top + 8)]), door_shelf)
    cv.fill(rect(162, 20, 3, 14, 1.5), "#FFFFFF", 0.55 if not dark else 0.15)
    # Sucher-Ecken (Kamera-Hinweis)
    arm = 11
    for (x, y, dx, dy) in ((58, 4, 1, 1), (206, 4, -1, 1), (58, 116, 1, -1), (206, 116, -1, -1)):
        cv.stroke(P(f"M{x} {y + dy * arm}V{y}H{x + dx * arm}"), corner, 2.6, 0.9)
    # kleines Funkeln: der Kühlschrank wartet aufs Foto
    cv.fill(star(214, 30, 5.5, 2.2, 4, 0), spark, 0.9)
    cv.fill(star(36, 84, 4, 1.6, 4, 0), spark, 0.6)


SCENES = {"scene_fridge": (350, 176, scene_fridge), "art_glass": (120, 150, art_glass),
          "scene_fridge_open": (240, 120, scene_fridge_open)}


# ---------- Ausgabe

def write_set(folder, name, light, dark=None):
    asset = folder / f"{name}.imageset"
    asset.mkdir(parents=True, exist_ok=True)
    (asset / f"{name}.pdf").write_bytes(light.pdf())
    images = [{"filename": f"{name}.pdf", "idiom": "universal"}]
    if dark is not None:
        (asset / f"{name}_dark.pdf").write_bytes(dark.pdf())
        images.append({"appearances": [{"appearance": "luminosity", "value": "dark"}],
                       "filename": f"{name}_dark.pdf", "idiom": "universal"})
    contents = {
        "images": images,
        "info": {"author": "xcode", "version": 1},
        "properties": {"preserves-vector-representation": True, "template-rendering-intent": "original"},
    }
    (asset / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def main():
    here = pathlib.Path(__file__).resolve().parent
    folder = here / "Resources/Assets.xcassets/Warm"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}) + "\n")
    preview = None
    if "--preview" in sys.argv:
        preview = pathlib.Path(sys.argv[sys.argv.index("--preview") + 1])
        preview.mkdir(parents=True, exist_ok=True)
    count = 0
    for name, draw in FOODS.items():
        cv = Canvas(100, 100)
        draw(cv)
        write_set(folder, f"warm_{name}", cv)
        if preview:
            (preview / f"warm_{name}.svg").write_text(cv.svg_text())
        count += 1
    for name, draw in DISHES.items():
        cv = Canvas(200, 150)
        draw(cv)
        write_set(folder, name, cv)
        if preview:
            (preview / f"{name}.svg").write_text(cv.svg_text())
        count += 1
    for name, (w, h, draw) in SCENES.items():
        light, dark = Canvas(w, h), Canvas(w, h)
        draw(light)
        draw(dark, dark=True)
        write_set(folder, name, light, dark)
        if preview:
            (preview / f"{name}.svg").write_text(light.svg_text())
            (preview / f"{name}_dark.svg").write_text(dark.svg_text())
        count += 1
    print(f"{count} Bilder geschrieben nach {folder}")


if __name__ == "__main__":
    main()
