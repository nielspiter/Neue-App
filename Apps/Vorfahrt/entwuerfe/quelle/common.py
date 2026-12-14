"""Gemeinsame Bausteine für die Etavo-Entwürfe v2 (hell und modern, nur Generator, kein Liefergegenstand).

Alle Farben kommen aus CSS-Variablen, damit jeder Entwurf in jedem Grundstil gezeigt werden kann:
--bg Grund, --fg Schrift, --mute Nebentext, --line Haarlinie, --card leichte Fläche, --btn/--onbtn Hauptknopf,
--mark heutige Etappe, --hl Leuchtstift, --ac Akzent, --ok/--warn/--bad Bedeutung, --radius/--radius-s Ecken, --font Schrift.
"""

ROOT = ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);'
        'font-family:var(--font);font-weight:400;-webkit-font-smoothing:antialiased">')

# Neutrale Graustufen-Werte für die Marktführer-Nachzeichnung (V1): bleibt in jedem Stil grau.
MF_VARS = ("--bg:#FFFFFF;--fg:#1A1A1A;--mute:#7A7A7A;--line:#D9D9D9;--card:#F2F2F2;--ac:#555555;--onac:#FFFFFF;"
           "--ok:#8C8C8C;--bad:#4A4A4A;--warn:#A6A6A6;--radius:10px;--font:system-ui,'Segoe UI',sans-serif;"
           "--sr:#555;--sw:#fff;--sy:#bbb;--sk:#111")


def wrap(inner):
    return ROOT + inner + "</div>"


def wrap_mf(inner):
    """Marktführer-Nachzeichnung: eigene neutrale Grauwerte und Graustufen-Filter."""
    return (f'<div style="{MF_VARS};width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);'
            f'font-family:var(--font);filter:grayscale(1)">' + inner + "</div>")


def sb():
    return ('<div style="height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 26px 0 32px;font-size:15px;font-weight:600">'
            '<span>9:41</span><svg width="62" height="12" viewBox="0 0 62 12" style="fill:currentColor"><path d="M0 9h3v3H0zM5 6h3v6H5zM10 3h3v9h-3zM15 0h3v12h-3z"/>'
            '<rect x="36" y="1" width="22" height="10" rx="2.5" style="fill:none;stroke:currentColor"/><rect x="38" y="3" width="15" height="6" rx="1"/></svg></div>')


# ---------- Eigene Menüleiste: feine Verkehrszeichen-Formen, Haarlinie ----------
SHAPES = {
    "raute": '<path d="M11 2L20 11L11 20L2 11Z"/>',
    "quadrat": '<rect x="3" y="3" width="16" height="16" rx="3"/>',
    "achteck": '<path d="M7.5 2h7l5 5v7l-5 5h-7l-5-5V7Z"/>',
    "dreieck": '<path d="M11 3L20 19H2Z"/>',
    "kreis": '<circle cx="11" cy="11" r="8.5"/>',
}
TABS = [("Heute", "raute"), ("Themen", "quadrat"), ("Prüfung", "achteck"), ("Schilder", "dreieck"), ("Ich", "kreis")]


def tabs(active):
    out = ['<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:1px solid var(--line);'
           'display:flex;padding:10px 6px 0;font-size:11px;color:var(--mute);text-align:center">']
    for name, sh in TABS:
        on = name == active
        st = "fill:var(--fg);stroke:var(--fg);stroke-width:1.4" if on else "fill:none;stroke:var(--mute);stroke-width:1.4"
        out.append(f'<p style="flex:1;margin:0{";color:var(--fg);font-weight:600" if on else ""}">'
                   f'<svg width="22" height="22" viewBox="0 0 22 22" style="{st};stroke-linejoin:round">{SHAPES[sh]}</svg><br>{name}</p>')
    out.append("</div>")
    return "".join(out)


MF_ICONS = {
    "Start": '<path d="M3 11L12 3l9 8v10h-6v-6H9v6H3Z"/>',
    "Lernen": '<path d="M3 5h7a2 2 0 012 2v13a2 2 0 00-2-2H3ZM21 5h-7a2 2 0 00-2 2v13a2 2 0 012-2h7Z"/>',
    "Prüfung": '<path d="M6 3h12v18H6ZM9 8h6M9 12h6M9 16h4"/>',
    "Statistik": '<path d="M4 20V11M10 20V5M16 20v-7M21 20H3"/>',
    "Mehr": '<path d="M5 12h.1M12 12h.1M19 12h.1"/>',
}


def tabs_mf(active):
    out = ['<div style="position:absolute;left:0;right:0;bottom:0;height:82px;background:var(--card);border-top:1px solid var(--line);display:flex">']
    for name, p in MF_ICONS.items():
        c = "var(--ac)" if name == active else "var(--mute)"
        sw = "3.5" if name == "Mehr" else "1.8"
        out.append(f'<div style="flex:1;text-align:center;padding-top:9px;color:{c}"><svg width="24" height="24" viewBox="0 0 24 24" '
                   f'style="fill:none;stroke:currentColor;stroke-width:{sw};stroke-linecap:round;stroke-linejoin:round">{p}</svg>'
                   f'<div style="font-size:10.5px">{name}</div></div>')
    out.append("</div>")
    return "".join(out)


# ---------- Typografie ----------
def big(txt, size=56, w=300, extra=""):
    """Große, leichte Zahl."""
    return (f'<div style="font-size:{size}px;font-weight:{w};line-height:1;letter-spacing:-.025em;'
            f'font-variant-numeric:tabular-nums;{extra}">{txt}</div>')


def hl(txt):
    """Leuchtstift-Strich (Markengelb) unter einer Schlüsselzahl – flache Fläche, kein Verlauf."""
    return (f'<span style="position:relative;display:inline-block"><span style="position:absolute;left:-3px;right:-3px;bottom:.06em;height:.3em;'
            f'background:var(--hl);border-radius:2px"></span><span style="position:relative">{txt}</span></span>')


def label(txt, extra=""):
    return f'<div style="font-size:13px;color:var(--mute);{extra}">{txt}</div>'


def hr(m="0"):
    return f'<div style="height:1px;background:var(--line);margin:{m}"></div>'


ARROW = '<svg width="18" height="14" viewBox="0 0 18 14" style="fill:none;stroke:currentColor;stroke-width:1.6;stroke-linecap:round;stroke-linejoin:round"><path d="M1 7h15M11 2l5 5-5 5"/></svg>'
CHEV = '<svg width="7" height="12" viewBox="0 0 7 12" style="fill:none;stroke:var(--mute);stroke-width:1.4;flex:none"><path d="M1 1l5 5-5 5"/></svg>'
CHECK = '<svg width="12" height="9" viewBox="0 0 12 9" style="fill:none;stroke:currentColor;stroke-width:1.8;stroke-linecap:round;stroke-linejoin:round"><path d="M1 4.5l3.5 3.5L11 1"/></svg>'


def btn(txt, extra="", arrow=False):
    a = f'<span style="margin-left:10px;display:flex">{ARROW}</span>' if arrow else ""
    return (f'<div style="display:flex;justify-content:center;align-items:center;height:54px;background:var(--btn);color:var(--onbtn);'
            f'border-radius:27px;font-weight:600;font-size:16px;{extra}">{txt}{a}</div>')


def btn_ghost(txt, extra=""):
    return (f'<div style="display:flex;justify-content:center;align-items:center;height:54px;border:1px solid var(--line);'
            f'border-radius:27px;font-weight:400;font-size:16px;{extra}">{txt}</div>')


def btn_round(size=56):
    return (f'<div style="width:{size}px;height:{size}px;flex:none;border-radius:50%;background:var(--btn);color:var(--onbtn);'
            f'display:flex;align-items:center;justify-content:center">{ARROW}</div>')


def check(on, size=24, round_=True):
    r = "50%" if round_ else "7px"
    if on:
        return (f'<div style="width:{size}px;height:{size}px;flex:none;border-radius:{r};background:var(--fg);color:var(--bg);'
                f'display:flex;align-items:center;justify-content:center">{CHECK}</div>')
    return f'<div style="width:{size}px;height:{size}px;flex:none;box-sizing:border-box;border-radius:{r};border:1.5px solid var(--line)"></div>'


# ---------- Markenzeichen ----------
def etappe(done=7, total=18, h=6, parts=(6, 6, 6), gap=8):
    """Tagesetappe als feiner Fahrstreifen mit 2 Lücken (Motiv aus dem Etappen-E). Gefahrenes in Markengelb."""
    segs, start = [], 0
    for p in parts:
        fill = max(0, min(p, done - start)) / p * 100
        segs.append(f'<div style="flex:{p};height:{h}px;border-radius:{h}px;background:var(--line);overflow:hidden">'
                    f'<div style="width:{fill:.1f}%;height:100%;background:var(--mark)"></div></div>')
        start += p
    return f'<div style="display:flex;gap:{gap}px">' + "".join(segs) + "</div>"


def spanne(lo=63, hi=78, sicher=85):
    """Ehrliche Spanne auf einer feinen Skala 0–100 – keine Ampel, kein Ring."""
    return (f'<div style="position:relative;height:18px;margin-top:4px">'
            f'<div style="position:absolute;left:0;right:0;top:8px;height:1px;background:var(--line)"></div>'
            f'<div style="position:absolute;left:{lo}%;width:{hi-lo}%;top:6px;height:5px;border-radius:3px;background:var(--fg)"></div>'
            f'<div style="position:absolute;left:{sicher}%;top:2px;height:13px;width:1px;background:var(--mute)"></div></div>'
            f'<div style="position:relative;height:14px;font-size:11px;color:var(--mute)">'
            f'<span style="position:absolute;left:0">0</span><span style="position:absolute;left:48%">50</span>'
            f'<span style="position:absolute;right:0">sicher ab {sicher}</span></div>')


FACH = [("neu", "var(--line)"), ("unsicher", "var(--bad)"), ("fast", "var(--warn)"), ("sicher", "var(--ok)")]
KASTEN = (412, 96, 188, 431)


def kasten_linie(vals=KASTEN, h=4, gap=3):
    return (f'<div style="display:flex;gap:{gap}px">' +
            "".join(f'<div style="flex:{v};height:{h}px;border-radius:{h}px;background:{c}"></div>' for v, (_, c) in zip(vals, FACH)) + "</div>")


def fp_sign(n, w=20):
    """Fehlerpunkte als feines Warndreieck mit Zahl."""
    return (f'<svg width="{w}" height="{round(w*0.9)}" viewBox="0 0 40 36" style="flex:none"><path d="M20 3L37 33H3Z" style="fill:none;stroke:var(--fg);stroke-width:2.6;stroke-linejoin:round"/>'
            f'<text x="20" y="29" text-anchor="middle" style="fill:var(--fg);font:600 17px var(--font)">{n}</text></svg>')


# ---------- Verkehrszeichen (echte Schildfarben über --sr/--sw/--sy/--sk) ----------
def vg(w=40):
    h = round(w * 0.9)
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 40 36"><path d="M3 3H37L20 33Z" style="fill:var(--sw);stroke:var(--sr);stroke-width:4.5;stroke-linejoin:round"/></svg>')


def stopp(w=40):
    return (f'<svg width="{w}" height="{w}" viewBox="0 0 40 40"><path d="M12 1h16l11 11v16L28 39H12L1 28V12Z" style="fill:var(--sr)"/>'
            f'<text x="20" y="24.5" text-anchor="middle" style="fill:var(--sw);font:700 11px system-ui,sans-serif">STOP</text></svg>')


def vstr(w=40):
    return (f'<svg width="{w}" height="{w}" viewBox="0 0 40 40"><path d="M20 1L39 20L20 39L1 20Z" style="fill:var(--sw);stroke:#C8CCD2;stroke-width:1"/>'
            f'<path d="M20 8L32 20L20 32L8 20Z" style="fill:var(--sy)"/></svg>')


def gefahr(w=40, txt="!"):
    h = round(w * 0.9)
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 40 36"><path d="M20 3L37 33H3Z" style="fill:var(--sw);stroke:var(--sr);stroke-width:4.5;stroke-linejoin:round"/>'
            f'<text x="20" y="29" text-anchor="middle" style="fill:var(--sk);font:700 15px system-ui,sans-serif">{txt}</text></svg>')


def szene(h=190):
    """Gezeichnete Verkehrsszene, hell: Wohnstraße, parkende Autos, Ball, Kind."""
    return (f'<svg width="100%" height="{h}" viewBox="0 0 360 200" preserveAspectRatio="xMidYMid slice" style="display:block">'
            '<rect width="360" height="200" style="fill:#EEF1F4"/>'
            '<path d="M128 0h104l80 200H48Z" style="fill:#D5DAE0"/>'
            '<path d="M180 0V200" style="stroke:#FFFFFF;stroke-width:4;stroke-dasharray:18 16"/>'
            '<rect x="218" y="28" width="30" height="50" rx="6" style="fill:#8A929C"/>'
            '<rect x="236" y="110" width="40" height="70" rx="8" style="fill:#6F7782"/>'
            '<rect x="223" y="38" width="20" height="12" rx="2" style="fill:#EEF1F4"/>'
            '<rect x="242" y="124" width="28" height="16" rx="3" style="fill:#EEF1F4"/>'
            '<circle cx="208" cy="97" r="8" style="fill:var(--sr)"/>'
            '<circle cx="262" cy="84" r="7" style="fill:#2A2F36"/><rect x="255" y="92" width="14" height="22" rx="5" style="fill:#2A2F36"/>'
            '<path d="M60 200q120-34 240 0Z" style="fill:#C3C9D0"/></svg>')


def foto_schild(h=300, rahmen="var(--mark)"):
    """Gezeichnetes Kamerafoto, hell: Mast mit Schild 'Vorfahrt gewähren', feiner Erkennungsrahmen."""
    return (f'<svg width="100%" height="{h}" viewBox="0 0 390 300" preserveAspectRatio="xMidYMid slice" style="display:block">'
            '<rect width="390" height="300" style="fill:#E7ECF1"/>'
            '<path d="M0 0h390v120H0Z" style="fill:#DCE5EE"/>'
            '<path d="M0 230h390v70H0Z" style="fill:#C9CFD6"/><path d="M0 224h390" style="stroke:#B4BBC4;stroke-width:3"/>'
            '<path d="M40 230V120M320 230V90" style="stroke:#AEB5BE;stroke-width:2"/>'
            '<rect x="191" y="140" width="8" height="90" style="fill:#9AA2AC"/>'
            '<path d="M150 62H240L195 142Z" style="fill:var(--sw);stroke:var(--sr);stroke-width:10;stroke-linejoin:round"/>'
            f'<path d="M128 44v-14h14M248 30h14v14M262 150v14h-14M142 164h-14v-14" style="fill:none;stroke:{rahmen};stroke-width:3;stroke-linecap:round"/>'
            '</svg>')


THEMEN = [
    # name, neu, unsicher, fast, sicher
    ("Gefahrenlehre", 38, 22, 41, 89),
    ("Verhalten im Verkehr", 70, 14, 40, 96),
    ("Vorfahrt", 21, 31, 24, 34),
    ("Verkehrszeichen", 52, 10, 30, 88),
    ("Umweltschutz", 30, 2, 8, 20),
    ("Betrieb der Fahrzeuge", 66, 6, 15, 23),
    ("Technik", 92, 8, 20, 40),
    ("Eignung", 43, 3, 10, 41),
]


def summe(t):
    return t[1] + t[2] + t[3] + t[4]
