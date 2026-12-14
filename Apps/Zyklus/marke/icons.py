"""Erzeugt die App-Symbol-Entwürfe (SVG, 1024x1024, flach) im Stil „Taschenkalender“.
Aufruf: python3 icons.py  -> logo-N.svg und logo-N-dunkel.svg in diesem Ordner."""
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))

HELL = dict(bg="#EDEDE7", ink="#1B1B1B", red="#E2462C", blue="#2E46C4", mustard="#E9B925", rule="#CFCFC6")
DUNKEL = dict(bg="#1B1B1B", ink="#EDEDE7", red="#EE5438", blue="#7186F2", mustard="#E9B925", rule="#34342F")


def svg(body, c, defs=""):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">'
            f'<defs>{defs}</defs><rect width="1024" height="1024" fill="{c["bg"]}"/>{body}</svg>\n')


def rules(c, ys):
    return "".join(f'<rect x="0" y="{y}" width="1024" height="6" fill="{c["rule"]}"/>' for y in ys)


def hatch(c, pid="h", col=None, gap=56, w=18):
    col = col or c["blue"]
    return (f'<pattern id="{pid}" width="{gap}" height="{gap}" patternUnits="userSpaceOnUse" '
            f'patternTransform="rotate(45)"><rect width="{w}" height="{gap}" fill="{col}"/></pattern>')


# 1  Tagesstempel „1“: schräger Doppelring-Stempel mit Tag 1 (Kalenden = erster Tag)
def logo1(c):
    ticks = ""
    for i in range(28):
        a = 2 * math.pi * i / 28
        x1, y1 = 512 + 300 * math.sin(a), 512 - 300 * math.cos(a)
        x2, y2 = 512 + 336 * math.sin(a), 512 - 336 * math.cos(a)
        ticks += f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{c["red"]}" stroke-width="16"/>'
    one = ('<path d="M470 300 L570 300 L570 660 L640 660 L640 730 L380 730 L380 660 L470 660 '
           'L470 410 L392 448 L392 370 Z" fill="' + c["red"] + '"/>')
    body = (rules(c, [180, 860]) +
            f'<g transform="rotate(-12 512 512)">'
            f'<circle cx="512" cy="512" r="380" fill="none" stroke="{c["red"]}" stroke-width="40"/>'
            f'{ticks}{one}</g>')
    return svg(body, c)


# 2  Linealband: Zyklus als Linealleiste (Periode gefüllt, fruchtbar schraffiert = geschätzt, Strich = heute)
def logo2(c):
    base_y = 700
    ticks = "".join(f'<rect x="{x}" y="{base_y - 80}" width="18" height="80" fill="{c["ink"]}"/>'
                    for x in (410, 770, 880))
    body = (rules(c, [170, 860]) + ticks +
            f'<rect x="110" y="{base_y - 300}" width="270" height="300" fill="{c["red"]}"/>'
            f'<rect x="460" y="{base_y - 280}" width="280" height="280" fill="url(#h)"/>'
            f'<rect x="472" y="{base_y - 268}" width="256" height="256" fill="none" stroke="{c["blue"]}" stroke-width="24"/>'
            f'<circle cx="600" cy="{base_y - 375}" r="62" fill="{c["mustard"]}"/>'
            f'<rect x="80" y="{base_y}" width="864" height="34" fill="{c["ink"]}"/>'
            f'<rect x="812" y="{base_y - 420}" width="40" height="540" fill="{c["ink"]}"/>')
    return svg(body, c, hatch(c, gap=64, w=24))


# 3  Ringelblume aus Tagesstrichen: 28 Tages-Keile als Blütenblätter (Calendula = Kalender-Blume)
def logo3(c):
    out = ""
    for i in range(28):
        a = 2 * math.pi * i / 28
        r0, r1 = 190, 400
        w0, w1 = 12, 30
        if i < 5:
            col = c["red"]
        elif 11 <= i <= 16:
            col = c["blue"]
        else:
            col = c["ink"]
        if i == 23:
            r1 = 450
        pts = []
        for r, w in ((r0, w0), (r1, w1), (r1, -w1), (r0, -w0)):
            px = 512 + r * math.sin(a) + w * math.cos(a)
            py = 512 - r * math.cos(a) + w * math.sin(a)
            pts.append(f"{px:.1f},{py:.1f}")
        out += f'<polygon points="{" ".join(pts)}" fill="{col}"/>'
    out += f'<circle cx="512" cy="512" r="130" fill="{c["mustard"]}"/>'
    return svg(out, c)


if __name__ == "__main__":
    for n, f in ((1, logo1), (2, logo2), (3, logo3)):
        for suffix, c in (("", HELL), ("-dunkel", DUNKEL)):
            with open(os.path.join(HERE, f"logo-{n}{suffix}.svg"), "w") as fh:
                fh.write(f(c))
    print("ok")
