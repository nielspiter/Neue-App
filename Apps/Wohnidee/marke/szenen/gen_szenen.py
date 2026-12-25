"""Zeichnet die Raumbilder der App (eigene Zeichnungen, keine fremden Bilder): ein Raum je Stil und das Beispiel vorher/nachher.
Aufruf: python3 gen_szenen.py <Ausgabeordner>  (danach render.js <Ausgabeordner> <Assets.xcassets>)."""
import sys, pathlib, random, math
W, H, F = 1200, 900, 640  # Bild, Oberkante Boden

def shade(h, f):
    c = [int(h[i:i+2], 16) for i in (1, 3, 5)]
    c = [max(0, min(255, round(v * f if f <= 1 else v + (255 - v) * (f - 1)))) for v in c]
    return "#%02X%02X%02X" % tuple(c)

def r(x, y, w, h, c, rx=0, extra=""): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{c}" {extra}/>'
def e(x, y, a, b, c, extra=""): return f'<ellipse cx="{x}" cy="{y}" rx="{a}" ry="{b}" fill="{c}" {extra}/>'
def p(d, c, extra=""): return f'<path d="{d}" fill="{c}" {extra}/>'
def l(d, c, w, extra=""): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'
def soft(x, y, a, b, o=.28): return e(x, y, a, b, "url(#sh)", f'opacity="{o/.28:.2f}"')

# --- Wand
def wall(kind, c):
    s = r(0, 0, W, F, c)
    if kind == "panel":
        for x in (40, 420, 800):
            s += f'<rect x="{x}" y="60" width="340" height="360" fill="none" stroke="{shade(c,.86)}" stroke-width="7"/><rect x="{x+12}" y="72" width="316" height="336" fill="none" stroke="{shade(c,1.4)}" stroke-width="3"/>'
        s += r(0, 462, W, 12, shade(c, 1.35)) + r(0, 474, W, 4, shade(c, .85))
    if kind == "brick":
        random.seed(4)
        for i, y in enumerate(range(0, F, 32)):
            for x in range(-60 if i % 2 else 0, W, 104):
                s += r(x + 2, y + 2, 100, 28, shade(c, random.uniform(.88, 1.1)), 2)
    if kind == "boards":
        for x in range(0, W, 75): s += r(x, 0, 3, F, shade(c, .9)) + r(x + 3, 0, 2, F, shade(c, 1.4))
    if kind == "slats":
        for x in range(700, W, 26): s += r(x, 0, 18, F, "#B98B5E" if (x // 26) % 3 else "#AD7F53") + r(x + 18, 0, 8, F, "#6B4A2E")
    if kind == "half":
        lower = "#9FC4BE" if c == "#EDF1EF" else "#E3B4A8"
        s += r(0, 300, W, F - 300, lower) + r(0, 296, W, 6, shade(lower, .85))
    if kind == "concrete":
        for x in (400, 800): s += r(x, 0, 3, F, shade(c, .85))
        for x in (40, 360, 440, 760, 840, 1160):
            for y in (60, 580): s += e(x, y, 6, 6, shade(c, .75))
    if kind == "deco":
        for cx in range(0, W + 1, 150):
            for q in (150, 112, 74, 36): s += f'<path d="M{cx-q/2} 470 A{q/2} {q/2} 0 0 1 {cx+q/2} 470" fill="none" stroke="#C9A24A" stroke-width="3" opacity=".55"/>'
        s += r(0, 470, W, 5, "#C9A24A")
    if kind == "arch":
        s += p(f"M330 {F} V330 A290 290 0 0 1 910 330 V{F} Z", "#F0B9A3")
    if kind == "shapes":
        s += e(980, 180, 250, 250, "#F3B72E") + p(f"M0 {F} V360 A330 330 0 0 1 330 {F} Z", "#E45C86") + r(0, 0, 210, 170, "#3F7FB5")
    s += '<rect width="1200" height="640" fill="url(#wl)"/>'
    return s

def floor(kind, c):
    s = r(0, F, W, H - F, c)
    if kind == "planks":
        random.seed(2)
        for i, y in enumerate((F, 684, 742, 816)):
            h = (44, 58, 74, 84)[i]; x = -random.randint(0, 200)
            while x < W:
                w = random.randint(260, 420); s += r(x, y, w, h, shade(c, random.uniform(.93, 1.1))); s += r(x, y, 2, h, shade(c, .78)); x += w
            s += r(0, y, W, 2, shade(c, .8))
    if kind == "herring":
        for row in range(5):
            for x in range(-120, W + 120, 120):
                y = F + row * 56 - 10
                s += p(f"M{x} {y} l60 46 v26 l-60 -46 Z", shade(c, .92)) + p(f"M{x+60} {y+46} l60 -46 v26 l-60 46 Z", shade(c, 1.1))
        s = f'<svg x="0" y="{F}" width="{W}" height="{H-F}" viewBox="0 {F} {W} {H-F}">{s}</svg>'
    if kind == "tiles":
        for i, y in enumerate((F, 690, 756, 836)):
            s += r(0, y, W, 3, shade(c, .84))
        for x in range(-9, 22): s += l(f"M{600+(x-6)*95} {F} L{600+(x-6)*190} {H}", shade(c, .84), 3)
    s += r(0, F - 16, W, 16, "#FFFFFF", 0, 'opacity=".92"') + r(0, F, W, 5, "#000000", 0, 'opacity=".12"')
    return s

# --- Fenster und Vorhang
def window(kind, fr="#FFFFFF", curtain=None):
    x, y, w, h = 60, 80, 270, 430; s = ""
    if kind == "none": return ""
    if kind == "arch":
        s += p(f"M{x} {y+h} V{y+w/2} A{w/2} {w/2} 0 0 1 {x+w} {y+w/2} V{y+h} Z", fr) + p(f"M{x+14} {y+h-14} V{y+w/2} A{w/2-14} {w/2-14} 0 0 1 {x+w-14} {y+w/2} V{y+h-14} Z", "url(#sky)")
        s += r(x + w/2 - 5, y + 10, 10, h - 20, fr) + r(x + 8, y + 240, w - 16, 10, fr)
    elif kind == "steel":
        w = 330; s += r(x-10, y, w, h, "#24272B") + r(x, y + 10, w - 20, h - 20, "url(#sky)")
        for i in range(1, 4): s += r(x + i * 78, y, 7, h, "#24272B")
        for i in range(1, 4): s += r(x - 10, y + i * 107, w, 7, "#24272B")
    else:
        s += r(x, y, w, h, fr, 4) + r(x + 16, y + 16, w - 32, h - 32, "url(#sky)")
        s += p(f"M{x+16} {y+h-16} v-90 q60 -46 120 -12 t118 -14 v116 Z", "#A9C29A", 'opacity=".75"')
        s += r(x + w/2 - 6, y + 10, 12, h - 20, fr)
        if kind == "grid":
            for i in (1, 2): s += r(x + 10, y + i * 143, w - 20, 8, fr)
        s += r(x - 14, y + h - 4, w + 28, 16, fr, 3)
        if kind == "shutter":
            for sx in (x - 58, x + w + 2):
                s += r(sx, y, 56, h, "#4F86A8", 3) + "".join(r(sx + 8, y + 14 + i * 26, 40, 14, "#3E6F8E", 2) for i in range(16))
    if curtain:
        s += r(x - 50, y - 34, w + 110, 8, shade(curtain, .45), 4)
        for sx, d in ((x - 44, 1), (x + w - 20, -1)):
            for i in range(5):
                s += r(sx + i * 17, y - 28, 18, F - y + 14, shade(curtain, (1.0, .92, 1.12, .95, 1.06)[i]), 6)
    s += p(f"M{x+20} {F} L{x+w-10} {F} L{x+w+210} {H} L{x+130} {H} Z", "#FFFFFF", 'opacity=".20"') if kind != "none" else ""
    return s

# --- Sitzmöbel
def sofa(kind, c, legs="#8A6644", cush=()):
    x, y, w = 400, 420, 560; d, m = shade(c, .86), shade(c, 1.12); s = soft(x + w/2, 668, w * .56, 26)
    if kind == "chesterfield":
        s += r(x, y + 10, w, 170, c, 34) + "".join(e(x + 50 + i * 58 + (29 if j else 0), y + 46 + j * 36, 5, 5, d) for j in range(2) for i in range(9 - j))
        s += r(x - 26, y + 40, 86, 190, d, 40) + r(x + w - 60, y + 40, 86, 190, d, 40) + r(x + 50, y + 120, w - 100, 62, m, 16) + r(x + 30, y + 176, w - 60, 48, d, 8)
        s += "".join(r(q, y + 224, 16, 22, legs, 4) for q in (x + 20, x + w - 36))
    elif kind == "curved":
        s += p(f"M{x-30} {y+150} Q{x-40} {y+10} {x+110} {y} H{x+w-110} Q{x+w+40} {y+10} {x+w+30} {y+150} Z", c) + r(x - 36, y + 118, w + 72, 112, m, 52) + r(x - 20, y + 214, w + 40, 22, d, 10)
    elif kind == "modular":
        s += r(x - 20, y + 60, w + 40, 90, c, 14) + "".join(r(x - 20 + i * 200, y + 116, 196, 116, m if i % 2 else c, 16) for i in range(3)) + r(x - 20, y + 222, w + 40, 16, d, 4)
    elif kind == "frame":
        s += r(x, y + 40, w, 110, c, 14) + r(x + 10, y + 130, w - 20, 58, m, 12)
        s += r(x - 18, y + 186, w + 36, 18, legs, 8) + r(x - 22, y + 96, 20, 140, legs, 8) + r(x + w + 2, y + 96, 20, 140, legs, 8) + r(x - 34, y + 90, 50, 14, legs, 7) + r(x + w - 14, y + 90, 50, 14, legs, 7)
    else:
        s += r(x, y + 20, w, 150, c, 26) + r(x - 24, y + 60, 66, 160, d, 26) + r(x + w - 42, y + 60, 66, 160, d, 26)
        s += r(x + 34, y + 120, w/2 - 38, 66, m, 14) + r(x + w/2 + 4, y + 120, w/2 - 38, 66, m, 14) + r(x + 14, y + 180, w - 28, 40, c, 8)
        s += "".join(p(f"M{q} {y+218} h16 l-4 30 h-8 Z", legs) for q in (x + 16, x + w - 32))
    for i, k in enumerate(cush):
        cx = (x + 70, x + w - 180, x + 200)[i]
        s += r(cx, y + 44, 104, 84, k, 18, f'transform="rotate({(-7,6,3)[i]} {cx+52} {y+86})"') + l(f"M{cx+20} {y+62} q32 10 64 0", shade(k, .85), 3, f'transform="rotate({(-7,6,3)[i]} {cx+52} {y+86})"')
    return s

def bed(c, k1, k2, wood):
    x, y = 400, 380
    return soft(700, 690, 380, 26) + r(x, y, 600, 220, wood, 16) + r(x + 14, y + 14, 572, 200, shade(wood, 1.12), 10) + r(x + 70, y + 86, 200, 90, "#FFFFFF", 28) + r(x + 330, y + 86, 200, 90, "#FAFAFA", 28) + r(x + 130, y + 110, 130, 74, k2, 22) + r(x - 8, y + 160, 616, 130, c, 26) + r(x - 8, y + 220, 616, 70, k1, 18) + r(x + 6, y + 284, 16, 26, wood) + r(x + 578, y + 284, 16, 26, wood)

# --- Licht
def lamp(kind, c, m="#24272B"):
    if kind == "paper": return l("M840 0 V120", m, 3) + e(840, 200, 104, 88, c) + "".join(f'<ellipse cx="840" cy="200" rx="104" ry="{q}" fill="none" stroke="{shade(c,.88)}" stroke-width="2"/>' for q in (20, 44, 66)) + e(840, 200, 170, 150, "url(#gl)")
    if kind == "dome": return l("M840 0 V130", m, 4) + p("M760 220 Q764 128 840 126 Q916 128 920 220 Z", c) + r(754, 216, 172, 10, shade(c, .7), 5) + e(840, 228, 40, 12, "#FFF3C9") + p("M770 230 L910 230 L1010 470 L670 470 Z", "#FFF3C9", 'opacity=".12"')
    if kind == "globes": return "".join(l(f"M{x} 0 V{y}", m, 3) + e(x, y + 42, 42, 42, c) + e(x - 12, y + 30, 12, 12, "#FFFFFF", 'opacity=".7"') for x, y in ((760, 90), (850, 160), (940, 70)))
    if kind == "rattan": return l("M840 0 V110", m, 4) + p("M740 240 Q748 116 840 110 Q932 116 940 240 Z", c) + "".join(l(f"M{x} 238 Q{(x+840)/2+ (x-840)*.12} 150 840 112", shade(c, .72), 3) for x in range(750, 940, 24)) + l("M752 200 H928 M766 166 H914", shade(c, .72), 3)
    if kind == "sputnik": return l("M840 0 V170", m, 5) + "".join(l(f"M840 170 L{840+math.cos(a)*110:.0f} {170+math.sin(a)*78:.0f}", m, 5) + e(840 + math.cos(a) * 110, 170 + math.sin(a) * 78, 15, 15, "#FFF3C9") for a in [i * math.pi / 4 for i in range(8)]) + e(840, 170, 16, 16, m)
    if kind == "chandelier": return l("M840 0 V120", m, 4) + l("M750 160 Q770 220 840 220 Q910 220 930 160 M795 160 Q800 200 840 220 Q880 200 885 160", m, 6) + "".join(r(x - 6, 128, 12, 32, "#FFFFFF", 3) + e(x, 120, 7, 13, "#FFD98A") for x in (750, 795, 885, 930))
    if kind == "arc": return l(f"M1120 {F+10} Q1130 60 880 130", m, 8) + p("M820 190 Q826 122 882 120 Q938 122 944 190 Z", c) + r(1076, F, 90, 16, m, 8)
    if kind == "floor": return r(1006, 250, 8, F - 240, m) + e(1010, F + 10, 50, 10, m) + p("M950 250 L974 150 H1046 L1070 250 Z", c) + e(1010, 250, 130, 110, "url(#gl)")
    if kind == "tripod": return l(f"M1020 260 L960 {F+14} M1020 260 L1080 {F+14} M1020 260 L1024 {F}", "#A97C50", 9) + r(940, 130, 160, 130, c, 8) + e(1020, 240, 150, 120, "url(#gl)")
    return ""

# --- Bilder, Spiegel, Regale
def art(kind, a, b, c, fr="#24272B"):
    if kind == "big": return r(490, 130, 300, 230, fr, 3) + r(500, 140, 280, 210, "#FFFFFF") + p("M500 320 Q570 210 640 280 T780 240 V350 H500 Z", a) + e(710, 200, 32, 32, b) + l("M520 230 Q600 180 680 250", c, 6)
    if kind == "pair": return "".join(r(x, 140, 160, 210, fr, 3) + r(x + 9, 149, 142, 192, "#FFFFFF") for x in (470, 660)) + e(541, 235, 44, 62, a) + e(541, 262, 30, 34, b) + p("M690 320 V250 a50 50 0 0 1 100 0 V320 Z", c)
    if kind == "gallery":
        s = ""
        for x, y, w, h, k in ((430, 120, 130, 170, a), (580, 90, 180, 130, b), (580, 240, 110, 130, c), (710, 240, 150, 110, a), (450, 310, 110, 90, b)):
            s += r(x, y, w, h, fr, 2) + r(x + 8, y + 8, w - 16, h - 16, "#FFFFFF") + (e(x + w/2, y + h/2, w * .24, w * .24, k) if w < 140 else p(f"M{x+18} {y+h-18} L{x+w*.42} {y+34} L{x+w*.62} {y+h*.6} L{x+w*.75} {y+h*.42} L{x+w-18} {y+h-18} Z", k))
        return s
    if kind == "mirror": return e(660, 240, 128, 128, fr) + e(660, 240, 116, 116, "url(#mir)")
    if kind == "sun": return "".join(l(f"M{660+math.cos(t)*92:.0f} {235+math.sin(t)*92:.0f} L{660+math.cos(t)*(150 if i%2 else 126):.0f} {235+math.sin(t)*(150 if i%2 else 126):.0f}", fr, 7) for i, t in enumerate([k * math.pi / 12 for k in range(24)])) + e(660, 235, 90, 90, fr) + e(660, 235, 78, 78, "url(#mir)")
    if kind == "shelf":
        s = r(450, 250, 420, 14, a, 4)
        for i, (w, h, k) in enumerate(((18, 80, b), (22, 96, c), (16, 74, fr), (24, 88, a))): s += r(480 + i * 26, 250 - h, w, h, k, 2)
        return s + p("M640 250 q-22 -46 0 -80 h26 q22 34 0 80 Z", c) + e(760, 214, 36, 36, b) + r(816, 176, 36, 74, "#FFFFFF", 3)
    if kind == "macrame":
        s = l("M560 130 H780", "#8A6644", 9) + p("M575 134 H765 V260 L670 370 L575 260 Z", a)
        return s + "".join(l(f"M{x} 140 V{262+ (95-abs(x-670))*.95:.0f}", shade(a, .85), 3) for x in range(585, 765, 14)) + l("M600 180 L670 240 L740 180 M600 215 L670 275 L740 215", shade(a, .75), 4)
    if kind == "plates": return "".join(e(x, y, q, q, "#FFFFFF") + f'<circle cx="{x}" cy="{y}" r="{q-10}" fill="none" stroke="{k}" stroke-width="6"/>' + e(x, y, q * .3, q * .3, k) for x, y, q, k in ((540, 200, 56, a), (680, 160, 66, b), (800, 240, 50, a), (640, 310, 46, c)))
    return ""

# --- Pflanzen und Beistelltes (rechts)
def side(kind, a, b, g="#5E8A63"):
    x = 1090; s = soft(x, F + 18, 90, 14)
    if kind == "monstera":
        for t, q in ((-60, 150), (-28, 200), (4, 230), (34, 190), (64, 140)):
            ex, ey = x + math.sin(math.radians(t)) * q, 540 - math.cos(math.radians(t)) * q
            s += l(f"M{x} 545 Q{x+(ex-x)*.3:.0f} {ey+80:.0f} {ex:.0f} {ey:.0f}", shade(g, .75), 5) + f'<g transform="translate({ex:.0f} {ey:.0f}) rotate({t})">' + p("M0 26 C-62 20 -58 -50 0 -74 C58 -50 62 20 0 26 Z", shade(g, 1.05 if t % 4 else .92)) + l("M0 20 V-58 M0 -8 L-34 -26 M0 -8 L34 -26 M0 -32 L-26 -48 M0 -32 L26 -48", shade(g, .78), 3) + "</g>"
        return s + p(f"M{x-52} 540 H{x+52} L{x+40} {F+18} H{x-40} Z", a)
    if kind == "olive":
        s += l(f"M{x} 560 Q{x-12} 430 {x+6} 300", "#8A6A4E", 9); random.seed(7)
        for i in range(70):
            t, q = random.uniform(0, 6.28), random.uniform(10, 105); s += e(x + math.cos(t) * q, 290 + math.sin(t) * q * .95, 17, 7, shade(g, random.uniform(.85, 1.25)), f'transform="rotate({random.randint(0,180)} {x+math.cos(t)*q:.0f} {290+math.sin(t)*q*.95:.0f})"')
        return s + p(f"M{x-50} 548 Q{x-62} 600 {x-34} {F+18} H{x+34} Q{x+62} 600 {x+50} 548 Z", a)
    if kind == "cactus": return s + r(x - 24, 330, 48, 220, g, 24) + r(x - 78, 400, 30, 90, g, 15) + r(x - 78, 470, 70, 28, g, 14) + r(x + 48, 370, 30, 90, g, 15) + r(x + 8, 436, 70, 28, g, 14) + p(f"M{x-48} 545 H{x+48} L{x+36} {F+18} H{x-36} Z", a)
    if kind == "pampas": return s + "".join(l(f"M{x} 520 Q{x+t*.4} 400 {x+t} {260+abs(t)*.5}", "#C9B391", 4) + e(x + t, 250 + abs(t) * .5, 14, 58, b, f'transform="rotate({t*.3} {x+t} {250+abs(t)*.5})"') for t in (-70, -36, 0, 34, 72)) + p(f"M{x-24} 510 H{x+24} Q{x+62} 580 {x+30} {F+18} H{x-30} Q{x-62} 580 {x-24} 510 Z", a)
    if kind == "sideboard": return soft(1060, F + 22, 190, 14) + r(990, 480, 230, 130, a, 8) + r(1000, 490, 100, 110, shade(a, 1.12), 4) + r(1108, 490, 100, 110, shade(a, 1.12), 4) + e(1090, 545, 5, 5, b) + e(1118, 545, 5, 5, b) + r(1006, 608, 10, 44, a) + p("M1050 480 q-16 -40 0 -66 h30 q16 26 0 66 Z", b) + l("M1065 412 q-14 -50 -34 -60 M1065 412 q4 -60 2 -84 M1065 412 q16 -40 38 -52", g, 5)
    if kind == "chair": return soft(1070, F + 24, 130, 14) + p("M990 420 Q1000 380 1070 380 Q1150 380 1160 420 L1146 560 H1004 Z", a) + r(976, 540, 196, 54, shade(a, 1.12), 20) + l(f"M1000 590 L984 {F+26} M1150 590 L1168 {F+26}", b, 10)
    if kind == "books": return soft(1080, F + 20, 120, 12) + r(1000, 230, 170, 430, a, 4) + "".join(r(1010, 240 + i * 84, 150, 74, shade(a, .72)) for i in range(5)) + "".join(r(1016 + j * 17 + (i % 2) * 20, 314 + i * 84 - q, 14, q, k, 1) for i in range(5) for j, (q, k) in enumerate(((56, b), (62, "#FFFFFF"), (50, g), (60, "#D8A24A"), (54, b)) )) 
    return ""

def rug(kind, a, b):
    if kind == "round": return e(660, 780, 400, 84, a) + f'<ellipse cx="660" cy="780" rx="370" ry="74" fill="none" stroke="{b}" stroke-width="6"/>'
    if kind == "berber": return p("M250 720 H1050 L1130 868 H170 Z", a) + "".join(l(f"M{260+i*160-20} 722 L{340+i*160} 862 M{420+i*160-20} 722 L{260+i*160-20} 862", b, 6) for i in range(5))
    if kind == "stripes": return "".join(p(f"M{250-i*16} {720+i*30} H{1050+i*16} l16 30 H{250-(i+1)*16} Z", a if i % 2 else b) for i in range(5))
    if kind == "persian": return p("M250 720 H1050 L1130 868 H170 Z", a) + p("M284 734 H1016 L1082 854 H218 Z", b) + p("M312 746 H988 L1042 842 H258 Z", a) + p("M650 756 L790 794 L650 834 L510 794 Z", b) + "".join(p(f"M{x} 780 l28 14 l-28 14 l-28 -14 Z", b) for x in (370, 430, 870, 930))
    if kind == "plain": return p("M250 720 H1050 L1130 868 H170 Z", a) + l("M264 734 H1036 L1106 856 H194 Z", b, 4)
    return ""

def table(kind, c, o1, o2):
    s = soft(660, 806, 230, 20)
    if kind == "round": return s + r(560, 744, 12, 66, shade(c, .8), 5) + r(748, 744, 12, 66, shade(c, .8), 5) + e(660, 740, 180, 26, shade(c, .85)) + e(660, 732, 180, 26, c) + objs(o1, o2, 728)
    if kind == "drum": return s + p("M520 730 V796 A140 24 0 0 0 800 796 V730 Z", shade(c, .85)) + e(660, 730, 140, 24, c) + objs(o1, o2, 726)
    if kind == "glass": return s + l("M530 742 L560 812 M790 742 L760 812 M530 812 H790", o1, 7) + e(660, 738, 180, 24, "#DCE8EC", 'opacity=".85"') + objs(o1, o2, 734)
    if kind == "block": return s + r(490, 722, 340, 26, c, 5) + r(506, 748, 18, 62, shade(c, .8)) + r(796, 748, 18, 62, shade(c, .8)) + r(506, 786, 308, 10, shade(c, .9)) + objs(o1, o2, 722)
    if kind == "trunk": return s + r(520, 716, 280, 96, c, 8) + r(520, 744, 280, 7, shade(c, .7)) + r(560, 716, 12, 96, shade(c, .7)) + r(748, 716, 12, 96, shade(c, .7)) + objs(o1, o2, 716)
    return ""
def objs(a, b, y): return r(590, y - 14, 84, 12, a, 2) + r(596, y - 25, 72, 11, b, 2) + p(f"M716 {y-2} q-14 -24 0 -40 h22 q14 16 0 40 Z", b) + l(f"M727 {y-42} q-8 -26 -22 -34 M727 {y-42} q6 -30 20 -40", "#6E8E68", 4)

S = {
 "scandinavian": ("plain","#EEF1F3","planks","#DCC5A4",("grid","#FFFFFF","#F4F6F7"),("std","#C3CDD4","#C9A277",("#5E7F94","#F1F3F4")),("dome","#FFFFFF"),("pair","#9DB3BF","#E3B7A0","#5E7F94","#C9A277"),("olive","#F7F8F9","#8FA88B"),("plain","#F6F7F8","#C3CDD4"),("round","#DDBE93","#5E7F94","#FFFFFF")),
 "japandi": ("slats","#E4E6E3","planks","#C8A47A",("plain","#6B4A2E",None),("frame","#E9EAE6","#8A6040",("#8D9A84","#4A4F4B")),("paper","#FDFCF7"),("macrame","#E9E9E4","#8D9A84","#2F3432"),("none","#FFFFFF","#FFFFFF"),("round","#EFEFEA","#D6D8D2"),("block","#8A6040","#2F3432","#C4CBBF")),
 "industrial": ("brick","#A9604A","concrete","#A5A9AC",("steel","",None),("std","#6A4632","#24272B",("#C9CDD0",)),("dome","#2A2E33"),("big","#8A9096","#D98B3A","#24272B","#24272B"),("books","#3A3F45","#C96A3A"),("plain","#7D848A","#5F666C"),("block","#8C5E3C","#24272B","#D98B3A")),
 "country": ("boards","#DFE8E6","planks","#B98E5F",("grid","#FFFFFF","#C7D7DD"),("std","#F5F5F2","#A97C50",("#6F93A5","#D98C7E","#FFFFFF")),("chandelier","#FFFFFF","#5B4632"),("plates","#6F93A5","#D98C7E","#7FA08A"),("sideboard","#8FB0A6","#FFFFFF"),("stripes","#F5F7F7","#9DB7C2"),("trunk","#A97C50","#FFFFFF","#D98C7E")),
 "modern": ("plain","#F1F3F5","tiles","#D5DADF",("plain","#24272B",None),("modular","#8E979F","#24272B",("#F0562E",)),("arc","#FFFFFF"),("big","#24272B","#F0562E","#8E979F"),("monstera","#24272B","#5A8A68"),("plain","#FFFFFF","#C5CBD1"),("glass","#24272B","#F0562E","#24272B")),
 "boho": ("arch","#F4F0F2","planks","#C99A6A",("plain","#FFFFFF",None),("frame","#F1E7E4","#A06B3F",("#D0643F","#E2A83E","#7B8F55")),("rattan","#D9AC72"),("macrame","#FBF7F2","#D0643F","#E2A83E"),("pampas","#D0643F","#E9D3B7"),("berber","#FBF9F7","#8A5A42"),("drum","#C58A52","#D0643F","#E2A83E")),
 "midcentury": ("half","#EDF1EF","herring","#B47B48",("plain","#8A5A34",None),("frame","#2F7F7C","#8A5A34",("#E7A52C","#E07A3E")),("sputnik","#D8A24A","#B98A2F"),("sun","#D8A24A","#2F7F7C","#E07A3E","#C9973A"),("sideboard","#9A6238","#E7A52C"),("round","#F2C65C","#E07A3E"),("round","#9A6238","#E07A3E","#F7F7F5")),
 "minimal": ("plain","#FAFBFC","concrete","#E3E6E9",("plain","#FFFFFF",None),("curved","#CDD3D9","#24272B",()),("none","#FFFFFF"),("none","#FFFFFF","#FFFFFF","#FFFFFF"),("olive","#E3E6E9","#93A593"),("none","#FFFFFF","#FFFFFF"),("drum","#D9BC92","#24272B","#FFFFFF")),
 "classic": ("panel","#5D7388","herring","#A7744A",("grid","#FFFFFF","#EDF0F3"),("chesterfield","#EDEFF2","#6B4A2E",("#C9A24A","#5D7388")),("chandelier","#FFFFFF","#C9A24A"),("mirror","#C9A24A","#FFFFFF","#FFFFFF","#C9A24A"),("chair","#A83E4A","#6B4A2E"),("persian","#8E3342","#F0E6E4"),("block","#6B4A2E","#C9A24A","#FFFFFF")),
 "mediterranean": ("plain","#FBFBF9","tiles","#D98A62",("shutter","#FFFFFF",None),("std","#FFFFFF","#A97C50",("#2F78A8","#F0B53C","#2F78A8")),("rattan","#DDB27A"),("plates","#2F78A8","#F0B53C","#2F78A8"),("olive","#D0744A","#86A07B"),("stripes","#FFFFFF","#7FB3CF"),("round","#E8E2DA","#2F78A8","#F0B53C")),
 "artdeco": ("deco","#174A4C","herring","#4B3A34",("arch","#C9A24A","#0F3436"),("curved","#E28C97","#C9A24A",("#C9A24A",)),("globes","#FFF1D0","#C9A24A"),("sun","#C9A24A","#FFFFFF","#FFFFFF","#C9A24A"),("chair","#174A4C","#C9A24A"),("round","#F2EFEA","#C9A24A"),("glass","#C9A24A","#C9A24A","#E28C97")),
 "natural": ("plain","#E3ECE2","planks","#D1A878",("plain","#D1A878","#F7FAF6"),("std","#FAFBF8","#A97C50",("#7FA37A","#C9B391")),("rattan","#E0B987"),("shelf","#C79A66","#7FA37A","#E9D3B7","#5E8A63"),("monstera","#E9D3B7","#4F8A5B"),("round","#F6F7F3","#C9D7C4"),("round","#D1A878","#7FA37A","#FFFFFF")),
 "coastal": ("boards","#F7FAFC","planks","#D9CBB8",("grid","#FFFFFF","#FFFFFF"),("std","#4A7FA8","#D9BE98",("#FFFFFF","#BBD6E6","#FFFFFF")),("paper","#FFFFFF","#8A9AA6"),("big","#4A7FA8","#F3C86A","#BBD6E6","#D9BE98"),("pampas","#BBD6E6","#EADFCB"),("stripes","#FFFFFF","#A9CADD"),("trunk","#D9BE98","#4A7FA8","#FFFFFF")),
 "cozy": ("half","#F0DAD3","planks","#A8744B",("grid","#FFFFFF","#C9705A"),("std","#D9A48F","#7A5033",("#FFFFFF","#B5533F","#F2C6A0")),("floor","#FFF0D6"),("shelf","#7A5033","#B5533F","#F2C6A0","#6F8F7A"),("none","#FFFFFF","#FFFFFF"),("round","#FBF6F4","#E4BBAE"),("round","#A8744B","#B5533F","#FFFFFF")),
 "colorful": ("shapes","#F7F8FA","planks","#D9B27F",("plain","#FFFFFF",None),("modular","#6A4BC4","#24272B",("#F3B72E","#E45C86","#38B6A0")),("globes","#FF7A4A"),("none","#FFFFFF","#FFFFFF","#FFFFFF"),("cactus","#E45C86","#38B6A0","#2F9E77"),("round","#BFE3F5","#E45C86"),("drum","#38B6A0","#F3B72E","#E45C86")),
 "loft": ("concrete","#BFC4C8","planks","#8B6242",("steel","",None),("chesterfield","#9A5A32","#24272B",("#DDE1E4","#2F4858")),("tripod","#FFFFFF"),("gallery","#2F4858","#C98B4E","#8E979F"),("none","#24272B","#C98B4E"),("persian","#2F4858","#C9CED2"),("block","#8B6242","#24272B","#DDE1E4")),
}
def style_scene(k):
    w, wc, f, fc, win, so, la, ar, si, ru, ta = S[k]
    body = wall(w, wc) + floor("concrete" if f == "concrete" else f, fc)
    body += window(*win) + art(*ar) + rug(*ru)
    body += f'<g transform="translate(85 0)">{lamp(*la)}</g>' if la[0] not in ("floor", "tripod", "arc") else ""
    body += sofa(*so) + side(*si) + (lamp(*la) if la[0] in ("floor", "tripod", "arc") else "") + table(*ta)
    return svg(body)
def svg(body): return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs>
<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#BFDDF0"/><stop offset="1" stop-color="#F4FAFD"/></linearGradient>
<linearGradient id="mir" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F6FAFC"/><stop offset=".5" stop-color="#CBD8E0"/><stop offset="1" stop-color="#EAF1F5"/></linearGradient>
<linearGradient id="wl" x1="0" y1="0" x2="1" y2=".5"><stop offset="0" stop-color="#FFF" stop-opacity=".34"/><stop offset=".55" stop-color="#FFF" stop-opacity="0"/><stop offset="1" stop-color="#0B1020" stop-opacity=".09"/></linearGradient>
<radialGradient id="sh"><stop offset="0" stop-color="#0B1020" stop-opacity=".28"/><stop offset="1" stop-color="#0B1020" stop-opacity="0"/></radialGradient>
<radialGradient id="gl"><stop offset="0" stop-color="#FFE9B0" stop-opacity=".5"/><stop offset="1" stop-color="#FFE9B0" stop-opacity="0"/></radialGradient></defs>{body}</svg>'''

def demo(new):
    """Dasselbe Wohnzimmer vorher und nachher: Fenster, Sofa und Boden bleiben; Wand, Vorhang, Tisch, Licht und Deko sind neu."""
    b = wall("plain", "#A9BBA6" if new else "#E9EBEC") + floor("planks", "#C8A47A") + window("plain", "#FFFFFF", "#F7F8F6" if new else None)
    if new: b += art("pair", "#5F7D63", "#E08A62", "#24343C", "#C9A277") + rug("round", "#F4F5F2", "#D5DCD2") + sofa("std", "#C9CED2", "#8A6644", ("#E08A62", "#F6F7F5", "#5F7D63")) + side("monstera", "#F6F7F5", "#FFFFFF", "#4F8A5B") + '<g transform="translate(85 -20)">' + lamp("paper", "#FFFDF6") + "</g>" + table("round", "#D8B484", "#24343C", "#E08A62")
    else: b += r(560, 190, 130, 96, "#6B7278", 2) + r(568, 198, 114, 80, "#C9D0D4") + sofa("std", "#C9CED2", "#8A6644") + l("M840 0 V60", "#6B7278", 3) + e(840, 74, 34, 16, "#F6F7F8") + table("glass", "#9AA1A7", "#9AA1A7", "#C9D0D4") + r(1010, 470, 170, 180, "#7B6A5C", 3) + r(1018, 480, 154, 50, "#8D7B6C") + r(1018, 536, 154, 50, "#8D7B6C") + r(1018, 592, 154, 50, "#8D7B6C") + r(1040, 430, 70, 40, "#B9C0C5", 2) + r(1120, 446, 40, 24, "#D3A29A", 2)
    return svg(b)

def bedroom():
    """Zweites Beispiel-Zimmer (nur vorher): schlichtes Schlafzimmer mit einem Fenster, Bett und Hocker."""
    b = wall("plain", "#E6EAEE") + floor("planks", "#B9A48C") + window("grid", "#FFFFFF", None)
    b += bed("#C4CDD6", "#8FA1B1", "#DDE3E8", "#A98A6A")
    b += soft(1110, 690, 70, 12) + r(1060, 560, 104, 14, "#7B848C", 5) + "".join(r(x, 574, 9, 110, "#69727A", 3) for x in (1070, 1146))
    b += p("M1086 560 q-10 -30 0 -48 h50 q10 18 0 48 Z", "#F3F5F6") + l("M700 0 V70", "#6B7278", 3) + p("M650 116 Q654 70 700 68 Q746 70 750 116 Z", "#F6F7F8")
    return svg(b)

if __name__ == "__main__":
    out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    for k in S: (out / f"Stil-{k}.svg").write_text(style_scene(k), encoding="utf-8")
    (out / "DemoBefore.svg").write_text(demo(False), encoding="utf-8")
    (out / "DemoRoom.svg").write_text(demo(True), encoding="utf-8")
    (out / "DemoBedroom.svg").write_text(bedroom(), encoding="utf-8")
    print(len(S) + 3, "Szenen")
