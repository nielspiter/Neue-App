#!/usr/bin/env python3
"""Zutatenformen von CookTab. Einzige Quelle: Hier stehen die Zeichnungen (Feld 100 x 100), daraus entstehen
Sources/Logic/ZutatFormen.swift und auf Wunsch eine Vorschau als HTML (python3 tools/formen.py --vorschau datei.html).
Alles sind flache Flaechen aus Geraden und Kurven, ohne Verlauf und ohne Kontur.
Eine Regel fuer alle: gerade von vorn gesehen, wo es geht aufgeschnitten. Licht von links oben, die dunklere Flaeche
liegt rechts und unten. Keine Schraegansicht (keine Quader) und keine Aufsicht (kein Topf von oben)."""
import math, pathlib, re, sys

K = 0.5522847

def num(v):
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s

def seg(parts):
    out = []
    for c, pts in parts:
        out.append(c + " ".join(num(v) for v in pts))
    return "".join(out).replace("-0 ", "0 ")

def norm(d):
    """Grossbuchstaben M L H V C S Q Z -> M L C Z."""
    tok = re.findall(r"[MLHVCSQZ]|-?\d*\.?\d+", d)
    out, i, cmd, x, y, sx, sy, last = [], 0, None, 0, 0, 0, 0, None
    def take(n):
        nonlocal i
        v = [float(t) for t in tok[i:i + n]]
        i += n
        return v
    while i < len(tok):
        if tok[i].isalpha():
            cmd = tok[i]; i += 1
            if cmd == "Z":
                out.append(("Z", [])); x, y = sx, sy; last = None
                continue
        if cmd == "M":
            x, y = take(2); sx, sy = x, y; out.append(("M", [x, y])); cmd = "L"; last = None
        elif cmd == "L":
            x, y = take(2); out.append(("L", [x, y])); last = None
        elif cmd == "H":
            x = take(1)[0]; out.append(("L", [x, y])); last = None
        elif cmd == "V":
            y = take(1)[0]; out.append(("L", [x, y])); last = None
        elif cmd == "C":
            p = take(6); out.append(("C", p)); last = p[2:4]; x, y = p[4:]
        elif cmd == "S":
            p = take(4); a = [2 * x - last[0], 2 * y - last[1]] if last else [x, y]
            out.append(("C", a + p)); last = p[:2]; x, y = p[2:]
        elif cmd == "Q":
            qx, qy, ex, ey = take(4)
            out.append(("C", [x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y), ex + 2 / 3 * (qx - ex), ey + 2 / 3 * (qy - ey), ex, ey]))
            x, y = ex, ey; last = None
    return out

def moved(parts, rot=0, at=(0, 0), about=(0, 0), scale=1.0, flip=False):
    a = math.radians(rot); ca, sa = math.cos(a), math.sin(a)
    def f(px, py):
        px, py = (px - about[0]) * scale * (-1 if flip else 1), (py - about[1]) * scale
        return [px * ca - py * sa + about[0] + at[0], px * sa + py * ca + about[1] + at[1]]
    return [(c, [v for k in range(0, len(p), 2) for v in f(p[k], p[k + 1])]) for c, p in parts]

def P(color, d, **kw):                      # Flaeche
    return (color, moved(norm(d), **kw), 0)

def S(color, w, d, **kw):                   # Strich mit runden Enden
    return (color, moved(norm(d), **kw), w)

def E(color, x, y, rx, ry=None, rot=0):     # Ellipse
    ry = rx if ry is None else ry
    a, b = rx * K, ry * K
    d = [("M", [x + rx, y]), ("C", [x + rx, y + b, x + a, y + ry, x, y + ry]), ("C", [x - a, y + ry, x - rx, y + b, x - rx, y]),
         ("C", [x - rx, y - b, x - a, y - ry, x, y - ry]), ("C", [x + a, y - ry, x + rx, y - b, x + rx, y]), ("Z", [])]
    return (color, moved(d, rot=rot, about=(x, y)), 0)

def R(color, x, y, w, h, q, rot=0, about=None):   # Rechteck mit runden Ecken
    k = q * (1 - K); X, Y = x + w, y + h
    d = [("M", [x + q, y]), ("L", [X - q, y]), ("C", [X - k, y, X, y + k, X, y + q]), ("L", [X, Y - q]), ("C", [X, Y - k, X - k, Y, X - q, Y]),
         ("L", [x + q, Y]), ("C", [x + k, Y, x, Y - k, x, Y - q]), ("L", [x, y + q]), ("C", [x, y + k, x + k, y, x + q, y]), ("Z", [])]
    return (color, moved(d, rot=rot, about=about or (x + w / 2, y + h / 2)), 0)

def pol(r, a, cx=50, cy=50):
    t = math.radians(a)
    return cx + math.cos(t) * r, cy + math.sin(t) * r

COOL, COOL2, COOL3 = "CDD6E2", "B4C0D0", "8E9AAC"

# ---------------------------------------------------------------- Obst

def citrus(skin, pith, flesh, n=8):
    o = [E(skin, 50, 50, 46), E(pith, 50, 50, 39)]
    for k in range(n):
        a = k * 360 / n + 180 / n
        h = 180 / n - 5.5
        x0, y0 = pol(6.5, a); x1, y1 = pol(33.5, a - h); x2, y2 = pol(33.5, a + h); mx, my = pol(37.8, a)
        i1, j1 = pol(22, a - h * 1.05); i2, j2 = pol(22, a + h * 1.05)
        o.append(P(flesh, f"M{x0} {y0}L{i1} {j1}L{x1} {y1}Q{mx} {my} {x2} {y2}L{i2} {j2}Z"))
    return o

def whole_lemon(skin, shade):
    return [P(skin, "M4 55C6 49 11 47 15 41C22 27 36 19 51 19C67 19 79 27 85 38C88 43 94 43 97 48C98 52 94 55 90 58C84 72 69 83 51 83C35 83 22 76 15 65C11 61 3 61 4 55Z"),
            P(shade, "M90 58C84 72 69 83 51 83C35 83 22 76 15 65C32 73 66 74 85 40C88 43 94 43 97 48C98 52 94 55 90 58Z"),
            S("F2B90F", 2.6, "M24 48C27 42 32 37 38 34"), S("F2B90F", 2.6, "M50 31H52"), S("F2B90F", 2.6, "M64 36H66"), S("F2B90F", 2.6, "M52 46H54")]

def apple(skin, flesh, seed):
    d = "M50 24C58 12 93 12 93 48C93 76 73 97 60 95C54 94 46 94 40 95C27 97 7 76 7 48C7 12 42 12 50 24Z"
    return [S("7A5A3A", 5, "M50 24C50 16 52 10 57 5"), P(skin, d), P(flesh, d, about=(50, 58), scale=.84),
            P("D3E3A2", "M50 34C62 42 64 66 50 78C36 66 38 42 50 34Z"),
            P(seed, "M44 48C50 54 49 62 43 66C39 60 39 53 44 48Z"), P(seed, "M56 48C50 54 51 62 57 66C61 60 61 53 56 48Z")]

def pear():
    d = "M50 14C62 14 65 26 68 38C72 50 88 56 88 72C88 88 70 96 50 96C30 96 12 88 12 72C12 56 28 50 32 38C35 26 38 14 50 14Z"
    return [S("7A5A3A", 5, "M50 16C50 11 52 7 57 4"), P("A9C93C", d), P("F4F6D2", d, about=(50, 60), scale=.84),
            P("DCE5A6", "M50 52C60 58 61 74 50 82C39 74 40 58 50 52Z"),
            P("6B5230", "M45 60C49 65 48 71 44 74C41 69 41 64 45 60Z"), P("6B5230", "M55 60C51 65 52 71 56 74C59 69 59 64 55 60Z")]

def berry():
    d = "M50 26C62 14 92 18 92 42C92 66 66 92 50 96C34 92 8 66 8 42C8 18 38 14 50 26Z"
    o = [P("E3303F", d), P("FF8F92", "M50 38C58 30 76 32 76 46C76 60 60 78 50 82C40 78 24 60 24 46C24 32 42 30 50 38Z"),
         P("FFE3DF", "M50 48C56 44 64 47 63 54C61 63 54 70 50 72C46 70 39 63 37 54C36 47 44 44 50 48Z")]
    for x, y, r in [(16, 44, 10), (84, 44, -10), (24, 64, -30), (76, 64, 30), (37, 80, -40), (63, 80, 40)]:
        o.append(E("FFD9A0", x, y, 1.8, 3.2, rot=r))
    return o + [P("3F9A4A", "M50 30C42 32 30 32 22 24C30 20 38 18 42 18C38 14 36 10 37 5C43 7 48 11 50 15C52 11 57 7 63 5C64 10 62 14 58 18C62 18 70 20 78 24C70 32 58 32 50 30Z")]

def blueberries():
    o = []
    for x, y, r in [(30, 34, 24), (71, 38, 23), (47, 73, 23)]:
        o += [E("4C5FA8", x, y, r), P("33407F", star(x, y, r * .5, r * .24, 5))]
    return o

def star(cx, cy, R_, r_, n, rot=-90):
    pts = []
    for k in range(2 * n):
        pts.append("%.2f %.2f" % pol(R_ if k % 2 == 0 else r_, rot + k * 180 / n, cx, cy))
    return "M" + "L".join(pts) + "Z"

def cherries():
    o = [S("4E8F3A", 4.5, "M30 62C32 40 44 20 66 8C66 30 68 44 72 56"), P("5FA646", "M66 8C78 4 92 10 96 22C84 26 70 20 66 8Z")]
    for x, y in [(29, 72), (72, 68)]:
        o += [E("B3213F", x, y, 23)]
    return o

def banana():
    return [P("FFD23B", "M22 8C28 6 32 9 32 14C32 44 52 68 88 72C94 73 96 78 92 82C78 94 52 92 34 74C18 58 12 36 18 14C18 11 19 9 22 8Z"),
            P("E9AE1E", "M18 14C12 36 18 58 34 74C52 92 78 94 92 82C70 84 48 76 36 62C24 48 20 32 18 14Z"),
            P("7A5A3A", "M19 11C20 5 32 4 32 10V16C28 14 22 14 18 16Z")]

# ---------------------------------------------------------------- Gemuese

def onion(skin, line, flesh, dark, root="B98A5E"):
    bulb = "M50 6C53 18 60 24 70 30C86 39 95 50 95 63C95 79 76 88 50 88C24 88 5 79 5 63C5 50 14 39 30 30C40 24 47 18 50 6Z"
    o = [S(root, 3, f"M{x} 86C{x} 91 {x2} 93 {x3} 97") for x, x2, x3 in [(42, 40, 36), (50, 50, 50), (58, 60, 64)]]
    o += [P(skin, bulb), P(flesh, "M50 24C56 32 64 35 71 39C81 45 87 53 87 62C87 74 71 81 50 81C29 81 13 74 13 62C13 53 19 45 29 39C36 35 44 32 50 24Z")]
    o += [S(line, 4.2, "M49 32C40 42 26 46 26 61C26 69 36 74 46 76"), S(line, 4.2, "M51 32C60 42 74 46 74 61C74 69 64 74 54 76"),
          S(line, 4.2, "M49 44C44 50 38 54 38 62C38 67 42 70 47 72"), S(line, 4.2, "M51 44C56 50 62 54 62 62C62 67 58 70 53 72"),
          P(dark, "M50 52C54 57 55 64 50 73C45 64 46 57 50 52Z"), R(root, 39, 80, 22, 7, 3.5)]
    return o

def garlic():
    skin = "M58 3C60 14 66 22 74 32C86 46 92 58 88 72C84 86 72 92 58 93H40C24 92 10 84 9 66C8 48 24 36 38 26C47 19 54 12 58 3Z"
    return [P("DCCBE8", skin),
            P("FFE9B4", "M56 24C66 34 76 46 79 58C82 72 74 83 60 86C51 78 46 68 47 54C48 43 51 33 56 24Z"), P("F1CF86", "M79 58C82 72 74 83 60 86C57 83 54 80 52 76C64 76 74 70 79 58Z"),
            P("F3EAF8", "M56 24C44 36 38 50 40 64C42 76 50 83 60 86C52 74 50 62 52 48L57 40Z"),
            S("AF90C8", 3.2, "M44 29C30 40 20 52 21 66C22 74 25 79 29 83"), S("AF90C8", 3.2, "M36 48C32 56 31 66 36 78"), S("AF90C8", 3.2, "M64 27C76 40 85 54 82 68"),
            P("A98A66", "M36 90C44 87 56 87 64 90C64 96 58 98 50 98C42 98 36 96 36 90Z")]

def ginger():
    return [P("E2B878", "M10 60C6 46 18 36 32 42C34 28 38 12 52 12C64 12 64 26 60 38C74 32 92 34 94 48C95 60 82 64 70 62C74 72 74 88 60 90C46 92 44 78 44 68C32 74 14 74 10 60Z"),
            E("FFE9B0", 52, 24, 8.5, 9.5), S("C69650", 3, "M22 50C24 54 24 58 22 62"), S("C69650", 3, "M78 42C76 46 76 50 78 54"), S("C69650", 3, "M50 76C55 78 60 77 64 75")]

def pepper(red, light, pith="FFE9D6"):
    body = "M50 24C60 14 84 14 91 32C96 48 86 62 82 76C79 90 68 97 60 91C56 88 53 88 50 91C47 88 44 88 40 91C32 97 21 90 18 76C14 62 4 48 9 32C16 14 40 14 50 24Z"
    return [P(red, body),
            P(light, "M42 34C36 27 23 27 19 37C16 48 24 60 27 73C29 82 35 85 39 80C44 74 44 58 44 48Z"),
            P(light, "M58 34C64 27 77 27 81 37C84 48 76 60 73 73C71 82 65 85 61 80C56 74 56 58 56 48Z"),
            P(pith, "M50 26C58 26 65 32 64 40C63 48 56 50 54 58C53 64 53 72 50 78C47 72 47 64 46 58C44 50 37 48 36 40C35 32 42 26 50 26Z"),
            *[E("F2B04A", x, y, 2.5, 3.3, rot=r) for x, y, r in [(41, 38, 30), (47, 45, 10), (54, 46, -10), (59, 38, -30), (50, 36, 0)]],
            P("3F8F3C", "M26 21C34 14 42 16 45 16C45 11 43 7 40 5C44 1 52 1 55 4C54 9 55 13 56 16C62 15 68 15 74 21C68 26 58 23 50 29C42 23 32 26 26 21Z")]

def chili():
    return [S("3F8F3C", 6, "M80 18C84 14 87 10 88 5"), P("E23A24", "M66 16C78 10 92 20 90 34C86 62 50 88 8 94C4 94 4 90 8 88C40 72 52 52 58 30C60 24 62 19 66 16Z"),
            P("B82A18", "M90 34C86 62 50 88 8 94C44 80 72 58 84 24C88 27 90 30 90 34Z"), P("3F8F3C", "M62 20C64 11 80 9 88 20C90 24 89 28 87 28C80 22 72 20 64 24C62 24 61 22 62 20Z")]

def tomato():
    o = [E("E2331F", 50, 50, 46), E("F5644C", 50, 50, 39)]
    for a in (0, 120, 240):
        c = [("M", [36, 40]), ("C", [31, 20, 69, 20, 64, 40]), ("C", [61, 46, 39, 46, 36, 40]), ("Z", [])]
        o.append(("FFA48C", moved(c, rot=a, about=(50, 50)), 0))
        for x, y, r in [(43, 34, 20), (50, 31, 0), (57, 34, -20)]:
            px, py = pol(math.hypot(x - 50, y - 50), math.degrees(math.atan2(y - 50, x - 50)) + a)
            o.append(E("FFE59A", px, py, 2, 3.4, rot=a + r))
    return o

def whole_tomato():
    return [P("E2331F", "M50 22C74 12 96 28 95 54C94 80 74 95 50 95C26 95 6 80 5 54C4 28 26 12 50 22Z"),
            P("C22413", "M95 50C96 80 74 95 50 95C32 95 16 87 9 73C40 88 78 78 92 38C94 42 95 46 95 50Z"),
            P("3F8F3C", "M50 30C44 34 38 42 36 50C32 42 32 36 34 30C26 32 20 32 14 28C22 22 32 20 42 21C43 14 46 9 51 5C55 6 57 9 56 12C54 15 53 18 54 21C66 19 76 20 86 26C78 32 72 32 65 30C68 36 68 42 66 49C62 41 56 34 50 30Z")]

def courgette(skin, flesh, seed, ring):
    o = [E(skin, 50, 50, 46), E(ring, 50, 50, 39.5), E(flesh, 50, 50, 36)]
    for a in range(0, 360, 60):
        x, y = pol(17.5, a + 30)
        o.append(E(seed, x, y, 6.4, 3.2, rot=a + 30))
    return o

def carrot():
    r = dict(rot=38, about=(50, 50))
    o = [P("4C9A3F", "M50 24C40 18 34 6 38 -6C46 0 49 8 50 14C49 4 51 -8 58 -14C65 -4 60 8 55 16C60 8 66 4 74 4C72 14 62 22 52 25Z", **r),
         P("F5822B", "M50 20C62 18 68 24 67 34C65 60 58 90 50 112C42 90 35 60 33 34C32 24 38 18 50 20Z", **r),
         P("FFB45E", "M50 30C56 30 58 34 57 40C56 60 53 78 50 94C47 78 44 60 43 40C42 34 44 30 50 30Z", **r)]
    return o + [S("D9651A", 3, "M34 48L41 49", **r), S("D9651A", 3, "M59 60L64 59", **r), S("D9651A", 3, "M39 72L44 73", **r)]

def potato():
    d = "M22 26C38 8 74 8 88 28C100 48 92 80 70 88C46 96 14 88 8 64C4 50 10 38 22 26Z"
    return [P("B98A55", d), P("FBE08C", d, about=(50, 50), scale=.86),
            *[E("E2B95A", x, y, rx, ry, rot=a) for x, y, rx, ry, a in [(36, 38, 5, 2.6, -30), (66, 34, 4, 2.2, 20), (58, 66, 5.4, 2.8, -10), (30, 62, 3.6, 2, 30)]]]

def mushroom():
    return [P("B98F6E", "M50 8C78 8 96 28 95 46C95 56 86 60 76 58C70 56 66 55 63 56L66 84C67 92 60 95 50 95C40 95 33 92 34 84L37 56C34 55 30 56 24 58C14 60 5 56 5 46C4 28 22 8 50 8Z"),
            P("FAEFE2", "M50 16C73 16 88 31 88 45C88 52 80 52 73 50C66 48 60 47 56 50L59 83C59 87 56 88 50 88C44 88 41 87 41 83L44 50C40 47 34 48 27 50C20 52 12 52 12 45C12 31 27 16 50 16Z"),
            P("9A7152", "M14 47C20 40 32 38 44 41L43 52C39 47 34 48 27 50C22 52 16 51 14 47Z"), P("9A7152", "M86 47C80 40 68 38 56 41L57 52C61 47 66 48 73 50C78 52 84 51 86 47Z")]

def aubergine():
    return [P("5B2E72", "M70 22C82 30 84 46 80 58C74 80 54 96 34 95C14 94 4 78 8 62C14 42 36 44 48 30C54 22 62 17 70 22Z"),
            P("4C9A3F", "M58 30C54 24 56 17 62 14C68 10 74 10 78 12L88 4C92 3 95 7 93 10L84 20C88 28 86 36 80 42C78 36 74 32 70 32C66 34 62 34 58 30Z")]

def pumpkin():
    o = [S("5F8A3A", 9, "M50 24C49 16 53 9 60 7")]
    o += [E("EE7A1C", 22, 58, 19, 31), E("EE7A1C", 78, 58, 19, 31), E("F8943A", 36, 57, 19, 35), E("F8943A", 64, 57, 19, 35), E("FFB061", 50, 57, 13, 36)]
    return o

def broccoli():
    return [P("9CCB62", "M40 52H62C62 64 66 70 66 88C66 94 60 96 51 96C42 96 36 94 36 88C36 72 42 64 40 52Z"), S("9CCB62", 9, "M40 66L26 52"), S("9CCB62", 9, "M62 66L76 52"),
            *[E("2F8B46", x, y, r) for x, y, r in [(22, 44, 17), (78, 44, 17), (36, 26, 18), (64, 26, 18), (50, 46, 17)]],
            *[E("55AE5E", x, y, r) for x, y, r in [(18, 39, 5), (34, 19, 6), (62, 18, 6), (48, 40, 5.5), (76, 37, 5)]]]

def leek():
    r = dict(rot=35, about=(50, 50))
    return [P("2E8B4E", "M40 44L22 -10L40 2L48 -14L54 2L74 -12L60 44Z", **r), P("A9D77A", "M40 30H60L59 66H41Z", **r),
            P("EEF6D8", "M41 60H59V96C59 104 41 104 41 96Z", **r), S("C9DDA2", 2.6, "M47 62V96", **r), S("C9DDA2", 2.6, "M53 62V96", **r),
            *[S("BFA57A", 2.6, f"M{x} 102L{x2} 112", **r) for x, x2 in [(45, 41), (50, 50), (55, 59)]]]

def corn():
    r = dict(rot=30, about=(50, 50))
    o = [P("FFC928", "M50 -2C64 2 68 24 67 50C66 76 60 92 50 92C40 92 34 76 33 50C32 24 36 2 50 -2Z", **r)]
    for y in range(8, 72, 12):
        for x in (42, 50, 58):
            c = E("EDA80F", x, y + (4 if x == 50 else 0), 2.7, 3.6)
            o.append((c[0], moved(c[1], **r), 0))
    return o + [P("4C9A3F", "M50 104C30 98 20 74 26 44C36 56 46 74 50 92C54 74 64 56 74 44C80 74 70 98 50 104Z", **r)]

def peas():
    return [P("4C9A3F", "M6 24C4 14 14 12 18 20C30 46 56 62 84 62C92 62 97 66 95 70C88 82 60 88 36 72C18 60 8 42 6 24Z"),
            *[E("9BD35A", x, y, 9.5) for x, y in [(23, 43), (38, 57), (56, 66), (74, 69)]], S("4C9A3F", 4, "M10 18C8 13 6 10 4 9")]

def salad():
    return [P("6DB545", "M50 96C38 92 22 88 18 76C10 74 6 64 10 56C4 48 8 36 16 34C16 22 28 14 36 18C42 6 58 6 64 18C72 14 84 22 84 34C92 36 96 48 90 56C94 64 90 74 82 76C78 88 62 92 50 96Z"),
            S("D7EDA6", 5.5, "M50 92V34"), *[S("D7EDA6", 3.6, d) for d in ["M50 78L30 66", "M50 78L70 66", "M50 60L28 46", "M50 60L72 46", "M50 44L38 32", "M50 44L62 32"]]]

def cauliflower():
    return [P("8FC45A", "M10 44C4 66 20 94 50 94C80 94 96 66 90 44C84 52 76 58 66 60H34C24 58 16 52 10 44Z"),
            *[E("E9EEF2", x, y, r) for x, y, r in [(26, 44, 16), (74, 44, 16), (38, 26, 17), (62, 26, 17), (50, 50, 19)]],
            *[E("C6D1DC", x, y, r) for x, y, r in [(24, 50, 4), (41, 32, 4.5), (63, 34, 4.5), (52, 57, 5), (76, 50, 4)]]]

def beet():
    return [S("B3315F", 6, "M50 34C50 24 44 14 38 6"), S("B3315F", 6, "M50 34C52 22 58 14 66 8"), P("4C9A3F", "M40 14C30 14 24 8 24 1C34 0 42 4 44 12Z"), P("4C9A3F", "M62 16C62 6 70 0 80 1C81 10 74 17 64 18Z"),
            P("8E1F4C", "M50 30C74 26 92 40 90 60C88 78 66 84 52 98C40 84 12 78 10 60C8 40 26 26 50 30Z"), S("D4608F", 4, "M50 42C32 42 24 52 26 62C28 70 38 74 50 78C62 74 72 70 74 62C76 52 68 42 50 42Z"),
            S("D4608F", 4, "M50 54C42 54 39 58 40 62C42 66 46 67 50 68C54 67 58 66 60 62C61 58 58 54 50 54Z")]

def leaf(rot, color, s=1.0, x=50, y=50):
    return (color, moved(moved(norm("M0 0C-22 -14 -22 -38 0 -52C22 -38 22 -14 0 0Z"), scale=s), rot=rot, at=(x, y)), 0)

def parsley():
    lobe = "M0 0C-8 -4 -20 -8 -22 -18C-26 -22 -24 -30 -17 -30C-16 -38 -8 -40 -5 -36C-4 -44 4 -44 5 -36C8 -40 16 -38 17 -30C24 -30 26 -22 22 -18C20 -8 8 -4 0 0Z"
    o = [S("2B8148", 4.5, "M50 97C50 82 50 70 50 54"), S("2B8148", 4, "M50 78C44 70 38 66 30 62"), S("2B8148", 4, "M50 78C56 70 62 66 70 62")]
    for a, x, y, s, c in [(-52, 33, 64, .92, "2E9E5B"), (52, 67, 64, .92, "2E9E5B"), (0, 50, 56, 1.18, "3FB06A")]:
        o.append((c, moved(moved(norm(lobe), scale=s), rot=a, at=(x, y)), 0))
    return o

def oregano():
    o = [S("7E9A52", 4, "M50 97C52 72 48 48 50 20")]
    for y, s in [(78, .62), (54, .56), (32, .46)]:
        o += [leaf(-62, "6E9440", s, 50, y), leaf(62, "8DB356", s, 50, y)]
    return o + [leaf(0, "8DB356", .42, 50, 24)]

def spinach():
    d = "M50 4C72 14 88 34 84 54C82 68 66 72 54 72H46C34 72 18 68 16 54C12 34 28 14 50 4Z"
    return [S("8FC45A", 7, "M50 97V60"), P("2F8B46", d), S("7CC07A", 4, "M50 72V22"), *[S("7CC07A", 3, x) for x in ["M50 60L32 48", "M50 60L68 48", "M50 42L36 30", "M50 42L64 30"]]]

# ---------------------------------------------------------------- Kuehlregal

def feta():
    """Weisser Laib mit Loechern und Bruchkante, vorn ein abgebroecktes Stueck. Oregano darauf unterscheidet ihn klein von Tofu."""
    block = "M12 34L22 31L36 33L52 30L68 33L84 31L90 36L88 48L91 60L88 72L90 80L84 84H14Q8 84 8 78V40Q8 35 12 34Z"
    return [P("A9CBEE", block), P("F4F9FF", "M12 34L22 31L36 33L52 30L68 33L76 32L74 44L78 56L74 66L76 76H14Q8 76 8 70V40Q8 35 12 34Z"),
            *[E("A9CBEE", x, y, rx, ry) for x, y, rx, ry in [(24, 47, 4.6, 3.6), (44, 42, 3, 2.4), (57, 56, 5, 3.8), (33, 63, 3.6, 2.8), (64, 41, 2.4, 2), (17, 63, 2.4, 2)]],
            P("A9CBEE", "M66 80L74 73L86 74L95 82L92 92L70 93Z"), P("F4F9FF", "M66 80L74 73L83 74L88 80L84 88L70 89Z"), E("A9CBEE", 76, 81, 2.6, 2),
            P("2F8B46", "M28 32C24 18 36 8 50 10C52 24 42 34 28 32Z"), P("5FA646", "M48 31C50 18 62 13 73 18C71 29 60 35 48 31Z"), S("BFE59A", 2.4, "M33 28C38 24 42 19 46 14"), S("DDF2B8", 2.4, "M53 28C58 25 63 22 68 20")]

def tofu():
    """Glatter Block, vorn eine Scheibe; Fruehlingszwiebel darauf."""
    return [R("C5CEDA", 8, 26, 74, 58, 7), R("F1F4F8", 8, 26, 64, 52, 7), R("AEBAC7", 40, 46, 54, 46, 7), R("DDE4EC", 40, 46, 46, 40, 7),
            *[q for x, y in [(24, 22), (40, 19), (56, 22)] for q in (E("3F9A4A", x, y, 7.5, 6), E("D7EDA6", x, y, 3.4, 2.6))]]

def mozzarella():
    return [E(COOL2, 50, 54, 45, 40), E("E6ECF3", 48, 48, 42, 34), S(COOL2, 3, "M62 72C72 68 80 60 82 50")]

def cheese():
    """Keil von der Seite, Rinde rechts."""
    return [P("F29A1C", "M4 74L82 16Q92 12 96 22V78Q96 86 88 86H10Q2 86 4 74Z"), P("FFC93A", "M4 74L82 16Q85 15 86 18V78H4Z"),
            *[E("E08A10", x, y, r) for x, y, r in [(68, 44, 8.5), (44, 64, 7), (71, 67, 5.5), (27, 70, 4)]]]

def parmesan():
    """Hoher gebrochener Keil mit brauner Rinde und hellen Kristallen; daneben Spaene."""
    return [P("A9651A", "M30 12Q34 6 40 8L92 26Q97 28 97 34V84Q97 90 90 90H80V30Z"), P("F2B632", "M12 84L20 70L17 58L26 46L24 34L31 24L30 12L84 30V90H16Q10 90 12 84Z"),
            P("FFDB70", "M12 84L20 70L17 58L26 46L24 34L31 24L30 12L74 27L70 42L75 56L69 70L72 82H12Z"),
            *[E("FFF3C4", x, y, 3, 2.2, rot=a) for x, y, a in [(40, 34, 20), (56, 44, -10), (36, 58, 15), (54, 66, 0), (30, 74, 10)]],
            S("E0A024", 3, "M44 48L52 53"), S("E0A024", 3, "M42 74L49 70"), S("FFDB70", 5, "M4 95C8 88 14 90 16 95"), S("F2B632", 5, "M88 96C90 91 95 91 97 95")]

def butter():
    """Stueck Butter, halb aus dem Papier, davor eine abgeschnittene Scheibe."""
    return [R("E9B21E", 10, 32, 64, 48, 5), R("FFE062", 10, 32, 60, 42, 5), R("FFF0A8", 10, 32, 60, 9, 4),
            P("8FB8DE", "M52 28L58 32L64 28L70 32L76 28L82 32L88 28L92 31V78Q92 84 86 84H52L56 76L51 68L56 60L51 52L56 44L51 36Z"),
            P("C9DDF1", "M52 28L58 32L64 28L70 32L76 28L82 32V78H54L56 76L51 68L56 60L51 52L56 44L51 36Z"),
            R("E9B21E", 4, 50, 28, 40, 4, rot=-8), R("FFE97F", 4, 50, 24, 36, 4, rot=-8)]

def egg():
    return [P("CBD5E2", "M50 3C70 3 87 34 87 60C87 83 71 97 50 97C29 97 13 83 13 60C13 34 30 3 50 3Z"),
            P("EEF2F7", "M50 11C65 11 79 37 79 60C79 78 67 89 50 89C33 89 21 78 21 60C21 37 35 11 50 11Z"), E("FFA62B", 50, 62, 20)]

def milk(fill="F3F6FA", glass="B9C5D5", low="D5DDE8"):
    return [P(glass, "M17 6H83L76 88C75 93 72 96 67 96H33C28 96 25 93 24 88Z"), P(low, "M25 26H75L69 84C69 87 67 89 64 89H36C33 89 31 87 31 84Z"),
            P(fill, "M25 26C33 21 41 31 50 26C59 21 67 31 75 26L71 66H29Z")]

# ---------------------------------------------------------------- Vorrat

def rice(big=False):
    grain = "M-15 0C-12 -6.4 8 -7.4 15 -2C16.5 0 15.500 3 12 4.400C4 7.400 -12 6.400 -15 0Z"
    a = [20, -50, 70, -20, 40, -70, 60, -30, 10, 80, -40, 30, -10]
    o, i = [], 0
    if big:
        for y in range(6):
            for x in range(5 + y % 2):
                X = (8 if y % 2 else 17) + x * 16.8; Y = 8 + y * 16.8
                o.append((COOL2 if (i * 7) % 4 == 1 else COOL, moved(moved(norm(grain), scale=.58), rot=a[(i * 5 + y) % 13], at=(X, Y)), 0)); i += 1
        return o
    # Schale mit gehaeuftem Reis: nur so unterscheidet er sich klein von Mehl, Salz und Zucker.
    o.append(P(COOL, "M10 50C12 26 30 12 50 12C70 12 88 26 90 50Z"))
    for x, y in [(50, 18), (32, 26), (67, 27), (48, 34), (20, 42), (36, 44), (64, 43), (80, 42)]:
        o.append(("F3F6FA" if i % 3 else COOL2, moved(moved(norm(grain), scale=.62), rot=a[i], at=(x, y)), 0)); i += 1
    return o + [P("4F6BB0", "M3 48H97C97 70 84 86 66 91H34C16 86 3 70 3 48Z"), P("3E5796", "M97 48C97 70 84 86 66 91H52C72 84 82 68 83 48Z"),
                S("C9D5F5", 2.6, "M10 58H88"), S("C9D5F5", 2.6, "M15 67H82")]

def lentils(c="C96A3A", l="E59364"):
    o = []
    for x, y, a in [(24, 24, -20), (58, 18, 15), (84, 40, 40), (44, 48, -10), (16, 60, 30), (70, 68, -25), (40, 82, 10), (86, 88, 0)]:
        o += [E(c, x, y, 13, 10, rot=a), E(l, x - 2, y - 2.500, 7.500, 4.600, rot=a)]
    return o

def beans(c="8C2F33", l="C46064"):
    b = "M-20 2C-20 -10 -8 -14 2 -10C8 -8 12 -13 18 -8C24 -2 20 10 10 12C-2 14 -20 14 -20 2Z"
    o = []
    for x, y, a in [(30, 24, -20), (72, 34, 35), (28, 62, 10), (68, 76, -30)]:
        o += [(c, moved(norm(b), rot=a, at=(x, y)), 0), (l, moved(norm("M-13 0C-12 -5 -6 -7 0 -6C-3 -3 -7 -1 -9 3C-11 5 -13 3 -13 0Z"), rot=a, at=(x, y)), 0)]
    return o

def chickpeas():
    o = []
    for x, y, a in [(30, 28, -20), (72, 32, 30), (24, 72, 10), (66, 76, -30)]:
        o += [(c, moved(norm(d), rot=a, at=(x, y)), 0) for c, d in [("E3B261", "M0 -22C4 -18 20 -16 20 2C20 14 10 19 0 19C-10 19 -20 14 -20 2C-20 -16 -4 -18 0 -22Z"), ("F6D693", "M-13 0C-13 -8 -7 -11 -2 -12C-5 -7 -7 -3 -7 3C-8 6 -13 5 -13 0Z")]]
        o.append((("C28E3C"), moved(norm("M0 -20V-4"), rot=a, at=(x, y)), 3))
    return o

def pot(c="F7981D", spots="FFC766"):
    """Topf von vorn, die Wand aufgeschnitten: Man sieht die Bruehe mit Moehre und Kraeutern."""
    return [S(COOL3, 7, "M12 46H4V58H12"), S(COOL3, 7, "M88 46H96V58H88"),
            P(COOL2, "M10 34H90V80Q90 95 75 95H25Q10 95 10 80Z"), P(COOL, "M10 34H80V80Q80 91 69 91H25Q10 91 10 80Z"), R(COOL3, 6, 28, 88, 9, 4.5),
            P(c, "M18 50C27 45 35 55 45 50C55 45 63 55 73 50C77 48 80 48 82 49V77Q82 87 72 87H28Q18 87 18 77Z"), P("E67C0C", "M74 50C77 48 80 48 82 49V77Q82 87 72 87H58C70 80 75 66 74 50Z"),
            E("FF6A1F", 38, 68, 9), E("FFA94D", 38, 68, 4.4), *[E(spots, x, y, q) for x, y, q in [(58, 62, 4), (27, 58, 3), (56, 78, 3), (68, 72, 2.6)]],
            P("2F8B46", "M50 50C46 40 52 34 60 34C62 43 58 49 50 50Z"), P("5FA646", "M38 49C30 46 27 40 29 34C37 35 41 41 38 49Z"),
            S("C6D1DC", 4, "M42 20C38 15 46 11 42 5"), S("C6D1DC", 4, "M58 20C54 15 62 11 58 5")]

def wine(f, g):
    return [R(COOL2, 46, 56, 8, 34, 3), R(COOL2, 28, 88, 44, 7, 3.5), P(COOL, "M25 5H75C79 40 70 63 50 63C30 63 21 40 25 5Z"),
            P(f, "M29 26C36 22 43 30 50 26C57 22 64 30 71 26C71 45 64 57 50 57C36 57 29 45 29 26Z"), P(g, "M71 26C71 45 64 57 50 57C60 50 63 40 62 28C66 28 69 27 71 26Z")]

def bottle(f, g, cap="6B7A2A", glass=COOL):
    return [R(cap, 41, 2, 18, 13, 4), P(glass, "M43 15H57V30C57 38 74 40 74 54V89Q74 97 66 97H34Q26 97 26 89V54C26 40 43 38 43 30Z"),
            P(f, "M32 54H68V85Q68 91 62 91H38Q32 91 32 85Z"), P(g, "M55 54H68V85Q68 91 62 91H55Z")]

def cubes(a, b, c):
    """Drei Wuerfel gerade von vorn, zwei unten, einer darauf."""
    def one(x, y, s):
        return [R(c, x, y, s, s, 6), R(b, x, y, s - 7, s - 7, 6), R(a, x + 5, y + 5, s - 22, 6, 3)]
    return one(28, 7, 42) + one(4, 51, 42) + one(51, 51, 42)

def heap(a, b, dots=None):
    o = [P(a, "M3 84C20 82 30 28 50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92H12C8 92 2 90 3 84Z"),
         P(b, "M50 22C62 26 66 40 74 56C80 68 88 82 97 84C98 90 92 92 88 92H60C70 76 62 44 50 22Z")]
    return o + [E(dots, x, y, 1.9) for x, y in [(42, 48), (34, 66), (48, 74), (25, 80), (52, 58)]] if dots else o

def flour():
    """Mehlhaufen mit Holzkelle: ohne Kelle sieht er klein aus wie ein Berg Salz."""
    spoon = [S("9A6236", 8, "M66 44L92 8"), S("C68B57", 3, "M69 38L90 9")]
    lines = [S("BCC8D7", 2.6, "M22 74C30 66 34 56 40 44"), S("BCC8D7", 2.6, "M34 80C40 72 44 64 47 54")]
    return spoon + heap("DDE4ED", "BCC8D7") + lines

def seeds(f, g):
    o = []
    for x, y, a in [(24, 22, 30), (58, 16, -40), (84, 36, 60), (46, 46, 10), (16, 56, -60), (72, 62, -20), (40, 80, 50), (84, 86, 20)]:
        o.append((f, moved(norm("M-15 0C-9 -7 7 -7 15 0C7 7 -9 7 -15 0Z"), rot=a, at=(x, y)), 0)); o.append((g, moved(norm("M-9 0H9"), rot=a, at=(x, y)), 2.2))
    return o

def cinnamon():
    r = dict(rot=-36, about=(50, 50)); o = []
    for y, c, d in [(29, "A85A34", "7E3F22"), (51, "C1764D", "8F4A2A")]:
        for q in (R(c, 1, y, 98, 20, 9), E("E3A57C", 91, y + 10, 7.5, 9.4)):
            o.append((q[0], moved(q[1], **r), 0))
        o += [S(d, 2.8, f"M91 {y+4}C96 {y+6} 96 {y+14} 91 {y+15}C87 {y+14} 87 {y+9} 91 {y+9}", **r), S(d, 2.6, f"M12 {y+7}H62", **r), S(d, 2.6, f"M28 {y+13}H74", **r)]
    return o

def sachet():
    return [P("8FB8DE", "M19 10L25 5L31 10L37 5L43 10L50 5L57 10L63 5L69 10L75 5L81 10V90L75 95L69 90L63 95L57 90L50 95L43 90L37 95L31 90L25 95L19 90Z"), R("6E9FCD", 19, 20, 62, 5, 0),
            E("FFFFFF", 50, 58, 19), P("8FB8DE", "M37 64C43 63 45 52 50 50C55 52 57 63 63 64C64 67 61 68 59 68H41C39 68 36 67 37 64Z")]

def salt():
    o = []
    for x, y, a, s in [(22, 26, 15, 22), (56, 18, -20, 18), (80, 42, 30, 21), (44, 52, 10, 24), (18, 74, -25, 18), (66, 78, 20, 22)]:
        o += [R(COOL2, x - s / 2, y - s / 2, s, s, 3.4, rot=a), R("DDE4ED", x - s / 2 + 1.5, y - s / 2 + 1.5, s * .55, s * .55, 2.4, rot=a, about=(x, y))]
    return o

def pepperc():
    o = []
    for x, y, q in [(26, 26, 14), (62, 20, 12), (82, 50, 14), (48, 54, 15), (18, 70, 12), (64, 84, 13)]:
        o += [E("555B6A", x, y, q), S("8E94A3", 2.2, f"M{x-q*.5} {y-q*.1}C{x-q*.2} {y-q*.6} {x+q*.2} {y-q*.1} {x+q*.45} {y-q*.45}"), S("8E94A3", 2.2, f"M{x-q*.35} {y+q*.5}C{x} {y+q*.1} {x+q*.2} {y+q*.6} {x+q*.5} {y+q*.2}")]
    return o

def olives(c, l):
    o = []
    for x, y, a in [(30, 32, -25), (71, 42, 20), (40, 74, 10)]:
        o += [E(c, x, y, 21, 18, rot=a)]
        px, py = pol(11, a, x, y)
        o += [E("E8562F", px, py, 6.6)]
    return o

def capers():
    o = []
    for x, y, a in [(28, 26, 10), (66, 22, -30), (46, 54, 40), (82, 56, 0), (20, 74, -20), (62, 84, 25)]:
        o += [E("6F9A3C", x, y, 13, 11.5, rot=a), (("A9C76A"), moved(norm("M-9 1C-5 -6 4 -7 9 -3C4 -2 -3 0 -5 5C-7 6 -9 4 -9 1Z"), rot=a, at=(x, y)), 0)]
        o.append(("4E7429", moved(norm("M12 0H17"), rot=a, at=(x, y)), 3))
    return o

def noodles():
    r = dict(rot=45, about=(50, 50)); o = []
    for k, x in enumerate([-15, -9, -3, 3, 9, 15]):
        o.append(S("F4C44F" if k % 2 else "FFDD80", 5.4, f"M{50+x*1.9} -6C{50+x} 30 {50+x*.8} 70 {50+x*1.9} 106", **r))
    c = R("D5513B", 36, 45, 28, 10, 4)
    return o + [(c[0], moved(c[1], **r), 0)]

def farfalle():
    bow = "M50 40C40 30 26 24 14 22L18 28L10 32L16 38L8 43L15 49L8 55L16 61L10 67L18 71L14 78C26 75 40 69 50 60C60 69 74 75 86 78L82 71L90 67L84 61L92 55L85 49L92 43L84 38L90 32L82 28L86 22C74 24 60 30 50 40Z"
    return [P("FFD76B", bow), P("E8AE32", "M50 38C56 38 60 44 60 50C60 56 56 62 50 62C44 62 40 56 40 50C40 44 44 38 50 38Z"), S("E8AE32", 3, "M38 45C32 40 27 37 22 35"), S("E8AE32", 3, "M38 56C32 60 27 63 22 65"), S("E8AE32", 3, "M62 45C68 40 73 37 78 35"), S("E8AE32", 3, "M62 56C68 60 73 63 78 65")]

def bread():
    d = "M50 9C74 9 95 16 95 33C95 41 90 46 86 48V84C86 90 83 93 77 93H23C17 93 14 90 14 84V48C10 46 5 41 5 33C5 16 26 9 50 9Z"
    return [P("C07F3E", d), P("FBE3B4", d, about=(50, 51), scale=.85), *[E("E9C481", x, y, rx, ry, rot=a) for x, y, rx, ry, a in [(36, 34, 5, 3, -20), (60, 30, 4, 2.4, 10), (68, 52, 4.6, 3, 40), (42, 60, 4, 2.6, 0), (58, 76, 5, 3, -20), (32, 76, 3, 2, 20)]]]

def nut():
    return [P("B87B42", "M50 4C78 4 95 26 95 52C95 78 76 96 50 96C24 96 5 78 5 52C5 26 22 4 50 4Z"), P("7F4F26", "M50 14C72 14 85 31 85 52C85 73 70 87 50 87C30 87 15 73 15 52C15 31 28 14 50 14Z"),
            P("EBC58C", "M47 22C42 16 32 22 32 29C24 31 21 40 25 45C19 50 20 60 26 63C25 72 34 78 40 75C43 80 47 79 47 74Z"), P("EBC58C", "M53 22C58 16 68 22 68 29C76 31 79 40 75 45C81 50 80 60 74 63C75 72 66 78 60 75C57 80 53 79 53 74Z"),
            S("C4935A", 3, "M34 38C38 36 40 40 38 44"), S("C4935A", 3, "M32 58C36 55 40 58 39 63"), S("C4935A", 3, "M66 38C62 36 60 40 62 44"), S("C4935A", 3, "M68 58C64 55 60 58 61 63")]

def almonds():
    d = "M0 -34C16 -20 22 -2 18 14C15 28 8 32 0 32C-8 32 -15 28 -18 14C-22 -2 -16 -20 0 -34Z"; o = []
    for a, x, y, c, g in [(-24, 32, 42, "B9743A", "8D5526"), (28, 66, 60, "CC894C", "9C6230")]:
        o += [(c, moved(norm(d), rot=a, at=(x, y)), 0)] + [(g, moved(norm(q), rot=a, at=(x, y)), 2.6) for q in ("M0 -20V22", "M-8 -8C-10 2 -9 10 -7 18", "M8 -8C10 2 9 10 7 18")]
    return o

def chocolate():
    r = dict(rot=-14, about=(50, 50))
    o = [P("5A3322", "M14 14C14 10 16 8 20 8H64L70 18L78 16L80 26L88 30V84C88 88 86 90 82 90H20C16 90 14 88 14 84Z", **r)]
    for x in (20, 43, 66):
        for y in (14, 39, 64):
            if (x, y) == (66, 14): continue
            for q in (R("7B4A33", x, y, 18, 20, 2.5), R("96624A", x + 2.5, y + 2.5, 13, 3.4, 1.6)):
                o.append((q[0], moved(q[1], **r), 0))
    return o

def honey(f="F6A623", g="D98512", lid="8E9AAC"):
    return [R(lid, 24, 6, 52, 15, 5), P(COOL, "M28 21H72C82 25 86 32 86 42V82C86 90 81 95 73 95H27C19 95 14 90 14 82V42C14 32 18 25 28 21Z"),
            P(f, "M21 42C32 36 42 48 52 42C62 36 70 46 79 42V80C79 85 76 88 71 88H29C24 88 21 85 21 80Z"), P(g, "M66 43C71 44 75 44 79 42V80C79 85 76 88 71 88H60C68 78 68 58 66 43Z")]

def tin():
    """Dose gerade von vorn. Steht auch fuer unbekannten Vorrat, deshalb nur ein schlichtes Etikett."""
    return [R("8E9AAC", 14, 6, 72, 90, 7), R("CDD6E2", 14, 6, 62, 90, 7), R("B4C0D0", 11, 6, 78, 9, 4), R("B4C0D0", 11, 88, 78, 9, 4),
            R("3E7FC1", 14, 24, 72, 54, 0), R("5B9BDB", 14, 24, 62, 54, 0), R("FFFFFF", 25, 38, 40, 8, 4), R("BFD9F2", 25, 54, 26, 6, 3)]

# ---------------------------------------------------------------- Fleisch und Fisch

def steak():
    return [P("F9C9BD", "M30 10C52 2 84 8 93 32C100 54 84 72 68 78C54 84 52 96 34 94C14 92 4 72 6 50C8 32 14 16 30 10Z"),
            P("D4483F", "M33 18C52 11 78 16 85 36C90 53 77 64 64 69C50 74 48 87 35 86C20 84 13 69 14 51C15 36 21 23 33 18Z"),
            E("F9D9CF", 36, 38, 9.5, 8.5), E("C9A58C", 36, 38, 4.5, 4), S("F59C90", 4, "M56 30C64 32 70 38 72 46"), S("F59C90", 4, "M54 46C58 50 58 56 54 60"), S("F59C90", 4, "M30 62C34 66 34 72 32 76")]

def mince():
    o = [P("B93A35", "M6 78C4 58 22 34 50 32C78 34 96 58 94 78C94 88 82 92 50 92C18 92 6 88 6 78Z")]
    return o + [S(c, 7, d) for c, d in [("E4675C", "M18 76C16 66 28 62 32 70"), ("E4675C", "M42 78C38 66 54 62 56 74"), ("E4675C", "M68 76C66 64 82 64 82 74"), ("F39488", "M30 56C32 46 44 46 44 56"), ("F39488", "M56 58C54 46 70 46 70 56"), ("F39488", "M42 40C46 36 54 36 58 40")]]

def chicken():
    r = dict(rot=42, about=(50, 50))
    return [P("E6EAEF", "M44 66H56V94C64 92 68 104 59 107C58 114 48 114 48 107C38 108 36 95 44 94Z", **r),
            P("E0924F", "M50 -8C74 -6 84 18 80 40C77 58 66 66 58 76H42C34 66 23 58 20 40C16 18 26 -6 50 -8Z", **r)]

def bacon():
    r = dict(rot=-12, about=(50, 50)); o = []
    w = lambda y: f"M4 {y}C16 {y-12} 26 {y-12} 36 {y}C46 {y+12} 56 {y+12} 66 {y}C76 {y-12} 86 {y-12} 96 {y}"
    for y in (28, 68):
        o += [S("C93F3A", 24, w(y), **r), S("FFD9CF", 7, w(y - 3), **r), S("F08F88", 4, w(y + 6), **r)]
    return o

def fish():
    return [P("7FA8C9", "M4 50C18 26 48 20 70 40C78 34 88 28 97 26C92 40 92 60 97 74C88 72 78 66 70 60C48 80 18 74 4 50Z"), P("DCE8F1", "M4 50C22 56 48 58 70 54C71 58 70 60 70 60C48 80 18 74 4 50Z"),
            E("FFFFFF", 20, 45, 5), E("1F2A38", 20, 45, 2.6), S("4F7C9F", 3.4, "M34 36C40 44 40 56 34 64"), S("B4CFE2", 3, "M48 40C52 44 52 48 50 52"), S("B4CFE2", 3, "M60 42C62 45 62 49 60 52")]

def salmon():
    o = [P("8FA3B5", "M50 8C82 8 97 32 94 58C92 78 82 92 72 92C64 92 62 78 58 66C55 58 45 58 42 66C38 78 36 92 28 92C18 92 8 78 6 58C3 32 18 8 50 8Z"),
         P("FF8A66", "M50 16C76 16 89 35 87 57C85 72 78 84 72 84C68 84 67 72 64 62C60 50 40 50 36 62C33 72 32 84 28 84C22 84 15 72 13 57C11 35 24 16 50 16Z")]
    return o + [S("FFD0BC", 3.6, d) for d in ["M50 16V46", "M38 20C36 32 30 42 22 48", "M62 20C64 32 70 42 78 48", "M16 62C22 62 27 62 31 60", "M84 62C78 62 73 62 69 60"]] + [E("F3EDE6", 50, 48, 6), E("8FA3B5", 50, 48, 2.6)]

def shrimp():
    return [P("F2795A", "M78 20C52 8 20 18 12 46C6 70 26 92 52 88C62 86 66 78 60 74C46 74 34 66 36 52C38 40 54 36 68 40C80 42 88 36 88 30C88 25 84 22 78 20Z"), P("E05A3B", "M60 74C56 80 56 88 60 95C70 92 76 86 74 80C70 78 66 76 60 74Z"),
            *[S("FFC0AA", 4, d) for d in ["M52 17C48 24 48 30 52 37", "M30 24C32 30 36 38 42 42", "M14 44C22 46 30 48 36 52", "M16 68C24 66 32 64 39 62", "M34 84C38 78 42 74 47 72"]], E("1F2A38", 76, 28, 3), S("E05A3B", 2.6, "M86 26C92 20 95 14 96 7")]

def ham():
    return [P("FBCFC6", "M50 8C80 6 97 28 94 54C91 80 70 94 46 92C20 90 4 72 6 46C8 22 26 10 50 8Z"), P("F2848A", "M50 17C74 15 88 32 86 53C83 75 66 86 47 84C26 82 13 68 15 47C17 28 30 19 50 17Z"),
            S("FFC6C6", 5, "M30 40C40 34 48 40 56 36"), S("FFC6C6", 5, "M46 62C56 56 66 62 74 54"), S("FFC6C6", 4, "M28 62C32 60 34 62 36 64")]

FORMS = {
    # Obst
    "zitrone": citrus("FFD02B", "FFF6CF", "FFDC4A"), "zitroneGanz": whole_lemon("FFD02B", "F2B90F"), "limette": citrus("7DB82F", "F2F9D8", "BFDD68"), "orange": citrus("F78A1D", "FFEBCB", "FFAE4A", 9),
    "apfel": apple("D8402F", "F6F8DA", "5B3A22"), "birne": pear(), "erdbeere": berry(), "blaubeere": blueberries(), "kirsche": cherries(), "banane": banana(),
    # Gemuese
    "zwiebel": onion("D98A45", "F0BE92", "FFF3E4", "E2B06F"), "zwiebelRot": onion("8E2F66", "C46C9F", "F9E3EF", "A8447C", "9C7A84"), "knoblauch": garlic(), "ingwer": ginger(),
    "paprika": pepper("E2331F", "F9775E"), "chili": chili(), "tomate": tomato(), "tomateGanz": whole_tomato(),
    "zucchini": courgette("2E8B4E", "E2F2B4", "A9CF6E", "9BCB6B"), "gurke": courgette("1F7A45", "D8F0C2", "8CC98A", "A5DB9A"), "moehre": carrot(), "kartoffel": potato(), "pilz": mushroom(), "aubergine": aubergine(),
    "kuerbis": pumpkin(), "brokkoli": broccoli(), "blumenkohl": cauliflower(), "lauch": leek(), "mais": corn(), "erbsen": peas(), "salat": salad(), "spinat": spinach(), "rotebete": beet(),
    "petersilie": parsley(), "oregano": oregano(), "olive": olives("4A4768", "8186B4"), "kapern": capers(),
    # Kuehlregal
    "feta": feta(), "tofu": tofu(), "mozzarella": mozzarella(), "kaese": cheese(), "parmesan": parmesan(), "butter": butter(), "ei": egg(), "milch": milk(),
    # Vorrat
    "reis": rice(), "reisGross": rice(True), "linsen": lentils(), "bohnen": beans(), "kichererbsen": chickpeas(), "bruehe": pot(), "weissweinGlas": wine("CFDD62", "AEBF38"), "rotweinGlas": wine("A02246", "7E1738"),
    "oel": bottle("E0C62E", "C3A81E"), "sojasosse": bottle("4A2B20", "33190F", "C2352A"), "essig": bottle("D98A5C", "BD6E42", "8E9AAC"), "zucker": cubes("FFFFFF", "DCE6F2", "A9BFDA"), "mehl": flour(),
    "paprikapulver": heap("E8593C", "CB3A1E", "FF9A7E"), "kurkuma": heap("F2AE27", "D88E10", "FFD577"), "gewuerz": heap("C98A4B", "A86C32", "E9B67E"), "zimt": cinnamon(), "backpulver": sachet(), "kreuzkuemmel": seeds("C98232", "8E5718"), "salz": salt(), "pfeffer": pepperc(),
    "spaghetti": noodles(), "nudeln": farfalle(), "brot": bread(), "nuss": nut(), "mandel": almonds(), "schokolade": chocolate(), "honig": honey(), "senf": honey("E3B91F", "C49A0C", "C2352A"), "dose": tin(), "wasser": milk("CFE6F4", "B9C5D5", "A9D0E8"),
    # Fleisch und Fisch
    "fleisch": steak(), "hackfleisch": mince(), "haehnchen": chicken(), "speck": bacon(), "schinken": ham(), "fisch": fish(), "lachs": salmon(), "garnele": shrimp(),
    # Rueckfall ohne Treffer: neutrale Wuerfel
    "wuerfelGruen": cubes("DDF2B8", "8CCB4F", "5FA02E"), "wuerfelGrau": cubes("E6ECF3", "BCC8D6", "94A3B6"),
}

def fitted(parts):
    """Was ueber das Feld hinausragt, wird gleichmaessig verkleinert und mittig gesetzt."""
    xs, ys = [], []
    for _, d, w in parts:
        for _, p in d:
            xs += [v + e for v in p[0::2] for e in (-w / 2, w / 2)]; ys += [v + e for v in p[1::2] for e in (-w / 2, w / 2)]
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    if min(x0, y0) >= -1 and max(x1, y1) <= 101:
        return parts
    s = min(1, 98 / max(x1 - x0, y1 - y0)); dx, dy = 50 - (x0 + x1) / 2 * s, 50 - (y0 + y1) / 2 * s
    return [(c, moved(d, scale=s, at=(dx, dy)), round(w * s, 2)) for c, d, w in parts]

FORMS = {n: fitted(f) for n, f in FORMS.items()}

def svg(name, size, extra=""):
    o = [f'<svg width="{size}" height="{size}" viewBox="0 0 100 100" {extra}>']
    for c, d, w in FORMS[name]:
        o.append(f'<path d="{seg(d)}" ' + (f'fill="none" stroke="#{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>' if w else f'fill="#{c}"/>'))
    return "".join(o) + "</svg>"

def swift():
    o = ["import Foundation", "", "// Erzeugt von tools/formen.py. Nicht von Hand ändern: Zeichnungen dort anpassen und das Skript erneut starten.", "",
         "/// Eine Zutat als flache, aufgeschnittene Form im Feld 100 × 100. Gezeichnet wird in Views/ZutatView.swift.",
         "enum ZutatForm: String, CaseIterable, Sendable {"]
    o += [f"    case {n}" for n in FORMS]
    o += ["", "    /// Flächen von unten nach oben: Farbe, Strichbreite (0 = gefüllt) und Pfad aus M, L, C und Z.",
          "    var parts: [ZutatPart] {", "        switch self {"]
    o += [f"        case .{n}: return Self.{n}Parts" for n in FORMS] + ["        }", "    }", "}", "",
          "struct ZutatPart: Sendable {", "    let hex: UInt32", "    let line: Double", "    let path: String", "",
          "    init(_ hex: UInt32, _ line: Double, _ path: String) {", "        self.hex = hex", "        self.line = line", "        self.path = path", "    }", "}", "", "private extension ZutatForm {"]
    for n, f in FORMS.items():
        o.append(f"    static let {n}Parts: [ZutatPart] = [")
        o += [f'        ZutatPart(0x{c}, {num(w)}, "{seg(d)}"),' for c, d, w in f]
        o[-1] = o[-1][:-1]
        o.append("    ]")
    return "\n".join(o + ["}", ""])

if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "--vorschau":
        cell = lambda n: f'<div>{svg(n,160)}<span>{svg(n,20)} {svg(n,34)}</span><small>{n}</small></div>'
        pathlib.Path(sys.argv[2]).write_text('<meta charset=utf-8><style>body{margin:0;display:grid;grid-template-columns:repeat(8,180px);gap:14px;padding:14px;font:12px sans-serif;background:#fff}'
            'body.d{background:#0B0B0F;color:#fff}div{display:grid;gap:4px;justify-items:center}svg{overflow:visible}</style><body>' + "".join(map(cell, FORMS)))
    else:
        ziel = pathlib.Path(__file__).resolve().parent.parent / "Sources/Logic/ZutatFormen.swift"
        ziel.write_text(swift(), encoding="utf-8")
        print(ziel, len(FORMS), "Formen")
