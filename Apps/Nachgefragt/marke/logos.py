# Erzeugt die App-Symbol-Entwürfe (SVG, 1024×1024) für den vorläufigen Namen „Klarilo“ im Grundstil Rätselheft
# und rendert PNG-Bilder: je Entwurf hell/dunkel, Übersicht mit 60-px-Probe und iPhone-Startbildschirm-Probe.
# Aufruf: python3 logos.py   (Playwright für Python, Chromium). Keine Schriften nötig: alle Buchstaben sind Formen.
import os
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "logo")
os.makedirs(OUT, exist_ok=True)

BLAU, GELB, SCHWARZ, WEISS, NACHT = "#1F44D6", "#FFD23F", "#111111", "#FFFFFF", "#14161C"
BLAU_D = "#4D6BFF"  # Rätselblau aufgehellt für dunklen Grund (Kontrast)


def k_glyph(x, y, s, fill):
    """Slab-K (Arvo-Anmutung) als Formen, Kasten s×s, links oben (x, y)."""
    u = s / 100.0
    P = lambda pts: " ".join("%.1f,%.1f" % (x + a * u, y + b * u) for a, b in pts)
    return (
        f'<rect x="{x + 14*u:.1f}" y="{y + 6*u:.1f}" width="{22*u:.1f}" height="{88*u:.1f}" fill="{fill}"/>'
        f'<rect x="{x + 4*u:.1f}" y="{y + 6*u:.1f}" width="{42*u:.1f}" height="{12*u:.1f}" fill="{fill}"/>'
        f'<rect x="{x + 4*u:.1f}" y="{y + 82*u:.1f}" width="{42*u:.1f}" height="{12*u:.1f}" fill="{fill}"/>'
        f'<polygon points="{P([(36,52),(70,6),(92,6),(54,58),(36,66)])}" fill="{fill}"/>'
        f'<polygon points="{P([(44,50),(94,94),(70,94),(36,62)])}" fill="{fill}"/>'
        f'<rect x="{x + 60*u:.1f}" y="{y + 6*u:.1f}" width="{38*u:.1f}" height="{12*u:.1f}" fill="{fill}"/>'
        f'<rect x="{x + 62*u:.1f}" y="{y + 82*u:.1f}" width="{36*u:.1f}" height="{12*u:.1f}" fill="{fill}"/>'
    )


def frage(cx, cy, r, w, fill):
    """Eckiges Fragezeichen (Strich + quadratischer Punkt), Mittelpunkt des Bogens (cx, cy)."""
    return (
        f'<path d="M {cx - r} {cy} A {r} {r} 0 1 1 {cx} {cy + r} V {cy + r + w*1.1}" '
        f'fill="none" stroke="{fill}" stroke-width="{w}" stroke-linecap="butt"/>'
        f'<rect x="{cx - w/2}" y="{cy + r + w*1.75}" width="{w}" height="{w}" fill="{fill}"/>'
    )


def svg(body, bg):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">'
            f'<rect width="1024" height="1024" fill="{bg}"/>{body}</svg>')


# A – Lösungskästchen: Ausschnitt aus dem Kreuzworträtsel, gelbes Lösungsfeld mit K, zwei blaue Sperrfelder
def entwurf_a(dunkel):
    bg = NACHT if dunkel else WEISS
    linie = WEISS if dunkel else SCHWARZ
    blau = BLAU_D if dunkel else BLAU
    o, n, lw = 116, 264, 40  # Ursprung, Feldgröße, Linienstärke (3 px bei 60 px ≈ 34 bei 1024)
    b = []
    felder = {(0, 0): blau, (2, 2): blau, (1, 1): GELB}
    for (c, r), f in felder.items():
        b.append(f'<rect x="{o + c*n}" y="{o + r*n}" width="{n}" height="{n}" fill="{f}"/>')
    b.append(k_glyph(o + n + 26, o + n + 26, n - 52, SCHWARZ))
    for i in range(4):
        b.append(f'<rect x="{o - lw/2}" y="{o + i*n - lw/2}" width="{3*n + lw}" height="{lw}" fill="{linie}"/>')
        b.append(f'<rect x="{o + i*n - lw/2}" y="{o - lw/2}" width="{lw}" height="{3*n + lw}" fill="{linie}"/>')
    return svg("".join(b), bg)


# B – Zettel mit Lochrand auf Rätselblau, gelb markierte Lösungszeile
def entwurf_b(dunkel):
    bg = NACHT if dunkel else BLAU
    papier = "#F4F4F0" if dunkel else WEISS
    x, y, w, h = 236, 168, 552, 688
    b = [f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{papier}" stroke="{SCHWARZ}" stroke-width="0"/>']
    for i in range(6):  # Lochrand links
        b.append(f'<rect x="{x + 34}" y="{y + 58 + i*108}" width="44" height="44" fill="{bg}"/>')
    lx = x + 132
    b.append(f'<rect x="{lx}" y="{y + 92}" width="{w - 200}" height="56" fill="{SCHWARZ}"/>')  # Überschrift
    b.append(f'<rect x="{lx - 16}" y="{y + 276}" width="{w - 168}" height="104" fill="{GELB}"/>')  # Lösung
    b.append(f'<rect x="{lx}" y="{y + 304}" width="{w - 230}" height="48" fill="{SCHWARZ}"/>')
    b.append(f'<rect x="{lx}" y="{y + 474}" width="{w - 260}" height="34" fill="{SCHWARZ}"/>')
    b.append(f'<rect x="{lx}" y="{y + 566}" width="{w - 320}" height="34" fill="{SCHWARZ}"/>')
    if dunkel:
        b.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="none" stroke="{BLAU_D}" stroke-width="34"/>')
    return svg("".join(b), bg)


# C – Fragekästchen: großes Rätselfeld, Fragezeichen, gelbe Lösungsecke (Frage → gelöst)
def entwurf_c(dunkel):
    bg = NACHT if dunkel else BLAU
    feld = "#F4F4F0" if dunkel else WEISS
    x, y, s = 192, 192, 640
    b = [f'<rect x="{x}" y="{y}" width="{s}" height="{s}" fill="{feld}"/>',
         f'<polygon points="{x + s},{y + s - 260} {x + s},{y + s} {x + s - 260},{y + s}" fill="{GELB}"/>',
         frage(512, 412, 118, 92, SCHWARZ),
         f'<rect x="{x}" y="{y}" width="{s}" height="{s}" fill="none" stroke="{SCHWARZ}" stroke-width="34"/>']
    return svg("".join(b), bg)


# D – Stempel: gedrehter Rechteck-Stempel mit K auf Lösungsgelb (Betrugs-Check als Markenzeichen)
def entwurf_d(dunkel):
    bg = NACHT if dunkel else GELB
    farbe = GELB if dunkel else BLAU
    b = [f'<g transform="rotate(-9 512 512)">',
         f'<rect x="212" y="212" width="600" height="600" fill="none" stroke="{farbe}" stroke-width="44"/>',
         f'<rect x="262" y="262" width="500" height="500" fill="none" stroke="{farbe}" stroke-width="16"/>',
         k_glyph(332, 332, 360, farbe), '</g>']
    return svg("".join(b), bg)


ENTWUERFE = {"A": entwurf_a, "B": entwurf_b, "C": entwurf_c, "D": entwurf_d}
IDEE = {"A": "Lösungskästchen", "B": "Zettel mit Lochrand", "C": "Fragekästchen", "D": "Stempel"}

# neutrale Platzhalter-Symbole (keine fremden Logos): flache Farbflächen mit einfacher Form
PLATZ = ["#8E8E93", "#5AC8FA", "#34C759", "#FF9500", "#AF52DE", "#FF3B30", "#C7C7CC", "#30B0C7",
         "#A2845E", "#64D2FF", "#FFCC00", "#5856D6", "#00C7BE", "#FF2D55", "#8E8E93", "#32ADE6",
         "#BF5AF2", "#30D158", "#FF9F0A", "#6E6E73"]
NAMEN = ["App %d" % (i + 1) for i in range(24)]  # neutrale Beschriftung, keine echten App-Namen


def platzhalter(i):
    f = PLATZ[i % len(PLATZ)]
    form = ['<circle cx="30" cy="30" r="13" fill="#fff" opacity=".85"/>',
            '<rect x="17" y="17" width="26" height="26" fill="#fff" opacity=".85"/>',
            '<rect x="14" y="26" width="32" height="8" fill="#fff" opacity=".85"/>'][i % 3]
    return f'<svg viewBox="0 0 60 60"><rect width="60" height="60" fill="{f}"/>{form}</svg>'


def startbild(svgtext, dunkel, name="Klarilo"):
    bg = "linear-gradient(#2b3a55,#5b6b84)" if not dunkel else "linear-gradient(#0b0d12,#1d2230)"
    zellen = []
    pos = 9  # dritte Reihe, zweite Spalte
    for i in range(24):
        if i == pos:
            ic, label = svgtext, name
        else:
            ic, label = platzhalter(i), NAMEN[i % len(NAMEN)]
        zellen.append(f'<div class=z><div class=i>{ic}</div><div class=l>{label}</div></div>')
    dock = "".join(f'<div class=i>{platzhalter(i + 3)}</div>' for i in range(4))
    return f"""<!doctype html><html><head><meta charset=utf-8><style>
    html,body{{margin:0;width:390px;height:844px;overflow:hidden;font-family:-apple-system,Helvetica,Arial,sans-serif}}
    body{{background:{bg}}}
    .bar{{height:54px;color:#fff;font:600 16px Helvetica;display:flex;justify-content:space-between;padding:16px 32px 0;box-sizing:border-box}}
    .g{{display:grid;grid-template-columns:repeat(4,60px);justify-content:space-between;row-gap:26px;padding:22px 27px}}
    .z{{display:flex;flex-direction:column;align-items:center}}
    .i{{width:60px;height:60px;border-radius:13.5px;overflow:hidden}} .i svg{{width:60px;height:60px;display:block}}
    .l{{color:#fff;font-size:11px;margin-top:5px;text-shadow:0 1px 2px rgba(0,0,0,.4)}}
    .dock{{position:absolute;left:14px;right:14px;bottom:14px;height:92px;border-radius:30px;background:rgba(255,255,255,.22);
      display:flex;justify-content:space-around;align-items:center}}
    </style></head><body><div class=bar><span>9:41</span><span>●●● ▮</span></div>
    <div class=g>{''.join(zellen)}</div><div class=dock>{dock}</div></body></html>"""


def launch(p):
    try:
        return p.chromium.launch()
    except Exception:  # vorinstalliertes Chromium der Arbeitsumgebung
        for c in ("/opt/pw-browsers/chromium-1243/chrome-linux64/chrome", "/usr/bin/google-chrome"):
            if os.path.exists(c):
                return p.chromium.launch(executable_path=c)
        raise


def main():
    svgs = {}
    for k, f in ENTWUERFE.items():
        for dunkel in (False, True):
            t = f(dunkel)
            name = f"claude-{k}-{'dunkel' if dunkel else 'hell'}"
            open(os.path.join(OUT, name + ".svg"), "w").write(t)
            svgs[name] = t
    with sync_playwright() as p:
        br = launch(p)
        pg = br.new_page(viewport={"width": 1024, "height": 1024})
        for name, t in svgs.items():
            pg.set_content(f'<html><body style="margin:0">{t}</body></html>')
            pg.screenshot(path=os.path.join(OUT, name + ".png"))
        # Übersicht: je Entwurf groß (iOS-Maske), 60 px, 29 px; hell und dunkel
        reihen = []
        for k in ENTWUERFE:
            zellen = []
            for v in ("hell", "dunkel"):
                t = svgs[f"claude-{k}-{v}"]
                zellen.append(f'<div class=c><div class=big>{t}</div><div class=m>{t}</div><div class=s>{t}</div><p>{k} {v}</p></div>')
            reihen.append(f'<div class=r><h2>{k} · {IDEE[k]}</h2>{"".join(zellen)}</div>')
        html = """<!doctype html><html><head><meta charset=utf-8><style>body{margin:0;padding:20px;background:#E9E9EC;font-family:Helvetica}
        .r{display:flex;align-items:center;gap:26px;margin-bottom:16px}.r h2{width:200px;font-size:20px}
        .c{display:flex;align-items:flex-end;gap:14px;background:#fff;padding:12px}.c:nth-child(3){background:#1c1c1e;color:#fff}
        .big svg{width:180px;height:180px;border-radius:40px;display:block}.m svg{width:60px;height:60px;border-radius:13.5px;display:block}
        .s svg{width:29px;height:29px;border-radius:6.5px;display:block}p{margin:0;font-size:13px}</style></head><body>""" + "".join(reihen) + "</body></html>"
        pg.set_viewport_size({"width": 1100, "height": 900})
        pg.set_content(html)
        pg.screenshot(path=os.path.join(OUT, "uebersicht.png"), full_page=True)
        ph = br.new_page(viewport={"width": 390, "height": 844}, device_scale_factor=3)
        for k in ENTWUERFE:
            for v in ("hell", "dunkel"):
                ph.set_content(startbild(svgs[f"claude-{k}-{v}"], v == "dunkel"))
                ph.screenshot(path=os.path.join(OUT, f"start-{k}-{v}.png"))
        # Probebild der vorläufigen Wahl (D): hell und dunkel nebeneinander
        WAHL = "D"
        ph2 = br.new_page(viewport={"width": 800, "height": 844}, device_scale_factor=2)
        teile = "".join(f'<iframe srcdoc="{startbild(svgs[f"claude-{WAHL}-{v}"], v == "dunkel").replace(chr(34), "&quot;")}" '
                        'style="width:390px;height:844px;border:0;margin-right:10px"></iframe>' for v in ("hell", "dunkel"))
        ph2.set_content(f'<html><body style="margin:0;background:#000;display:flex">{teile}</body></html>')
        ph2.wait_for_timeout(500)
        ph2.screenshot(path=os.path.join(HERE, "startbildschirm-probe.png"))
        br.close()


if __name__ == "__main__":
    main()
