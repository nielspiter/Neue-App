#!/usr/bin/env python3
"""Satz A der Zyklusbuch-Entwürfe (dieser Chat). Erzeugt quellen/a/*.html (390x844, nur Inline-CSS/SVG).

A1 = hell, Leinen + Granat (Periode) + Salbei (fruchtbar, geschätzt), Zyklus als Tages-Ring aus Punkten.
A2 = dunkel, Nachtblau + Kupfer + Minze, Zyklus als waagrechtes Band statt Ring.
Beide weit weg vom Rosa/Pink und vom gefüllten Kreis des Leitbilds.
"""
import math
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "quellen", "a")
os.makedirs(OUT, exist_ok=True)

PAL = {
    1: dict(bg="#F7F3EE", card="#FFFFFF", ink="#2B2233", sub="#6B6170", line="#E6DED6", per="#A33A4A", perL="#F4E1E3",
            fer="#3E8A80", ferL="#DDEFEC", acc="#A33A4A", soft="#EFE8E1", warn="#7A5A12", warnL="#F8EED4", bar="#2B2233",
            barT="#FFFFFF", barS="#B9AFC0"),
    2: dict(bg="#14182B", card="#1E2440", ink="#EEF0F7", sub="#A3A9C2", line="#2E3557", per="#E08A5C", perL="#3A2C33",
            fer="#6FD3B6", ferL="#1F3A3E", acc="#E08A5C", soft="#262D4D", warn="#F2C66D", warnL="#3A3426", bar="#EEF0F7",
            barT="#14182B", barS="#6E7594"),
}

I = {
    "today": '<circle cx="12" cy="12" r="8"/><path d="M12 4v3M12 17v3"/>',
    "cal": '<rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M9 3v4M15 3v4"/>',
    "hist": '<path d="M4 19V9M10 19V5M16 19v-7M22 19H2"/>',
    "me": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "bell": '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 21h4"/>',
    "drop": '<path d="M12 3s6 7 6 11a6 6 0 0 1-12 0c0-4 6-11 6-11z"/>',
    "leaf": '<path d="M5 19c0-9 6-14 15-14 0 9-5 15-14 15"/><path d="M5 19l7-7"/>',
    "moon": '<path d="M20 14A8 8 0 1 1 10 4a6 6 0 0 0 10 10z"/>',
    "doc": '<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/>',
    "lock": '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    "chev": '<path d="M9 6l6 6-6 6"/>',
    "check": '<path d="M5 12l5 5 9-10"/>',
    "info": '<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.5"/>',
    "globe": '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
    "trash": '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/>',
    "share": '<path d="M12 3v12"/><path d="M8 7l4-4 4 4"/><path d="M5 13v7h14v-7"/>',
    "x": '<path d="M6 6l12 12M18 6L6 18"/>',
    "target": '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/>',
}


def svg(name, size=22, col="currentColor", sw=2):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{col}" stroke-width="{sw}" '
            f'stroke-linecap="round" stroke-linejoin="round">{I[name]}</svg>')


def css(P):
    return f"""
body{{margin:0;background:#888}}
.ph{{width:390px;height:844px;overflow:hidden;position:relative;font-family:ui-rounded,'SF Pro Rounded',system-ui,sans-serif;
color:{P['ink']};background:{P['bg']};display:flex;flex-direction:column}}
.ph *{{box-sizing:border-box}}
.sb{{height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 26px;font-weight:600;font-size:15px;flex:none}}
.hd{{padding:2px 20px 10px;flex:none;text-align:center}}
.hd h1{{margin:0;font-size:22px;font-weight:700}}
.hd .s{{color:{P['sub']};font-size:14px}}
.sc{{flex:1;overflow:hidden;padding:0 16px 110px;display:flex;flex-direction:column;gap:12px}}
.sc>*{{flex:none}}
.cd{{background:{P['card']};border-radius:18px;padding:14px 16px;border:1px solid {P['line']}}}
.lb{{font-size:12px;font-weight:700;color:{P['sub']};letter-spacing:.06em;text-transform:uppercase;margin:0 0 8px}}
.t{{font-size:16px;font-weight:600;margin:0}}
.m{{font-size:13px;color:{P['sub']};margin:2px 0 0}}
.btn{{display:flex;align-items:center;justify-content:center;gap:8px;height:52px;border-radius:26px;border:0;color:#fff;
font:700 17px ui-rounded,system-ui;background:{P['acc']};width:100%}}
.btn.o{{background:transparent;color:{P['acc']};border:2px solid {P['acc']}}}
.chip{{display:inline-flex;align-items:center;gap:6px;height:36px;padding:0 13px;border-radius:18px;background:{P['card']};
border:1.5px solid {P['line']};font-size:14px;white-space:nowrap;font-weight:500}}
.chip.on{{background:{P['acc']};color:#fff;border-color:{P['acc']}}}
.chip.f{{background:{P['ferL']};border-color:{P['fer']};color:{P['ink']}}}
.chips{{display:flex;flex-wrap:wrap;gap:7px}}
.row{{display:flex;align-items:center;gap:12px;min-height:50px}}
.row+.row{{border-top:1px solid {P['line']}}}
.f1{{flex:1;min-width:0}}
.tiles{{display:grid;grid-template-columns:1fr 1fr;gap:10px}}
.tile{{background:{P['card']};border:1px solid {P['line']};border-radius:18px;padding:12px 14px;min-height:96px;display:flex;flex-direction:column;gap:6px}}
.ic{{width:34px;height:34px;border-radius:12px;display:flex;align-items:center;justify-content:center}}
.note{{font-size:12px;color:{P['sub']};text-align:center}}
.fl{{position:absolute;left:16px;right:16px;bottom:26px;height:66px;border-radius:33px;background:{P['bar']};
display:flex;align-items:center;justify-content:space-around;padding:0 8px;box-shadow:0 10px 30px rgba(20,10,30,.25)}}
.ti{{display:flex;flex-direction:column;align-items:center;gap:2px;font-size:10.5px;font-weight:700;color:{P['barS']};width:58px}}
.ti.on{{color:{P['barT']}}}
.pl{{width:50px;height:50px;border-radius:25px;background:{P['acc']};display:flex;align-items:center;justify-content:center}}
.wk{{display:flex;justify-content:space-between;padding:0 4px}}
.wd{{width:42px;text-align:center;font-size:12px;color:{P['sub']}}}
.wd b{{display:flex;margin:4px auto 0;width:34px;height:34px;border-radius:17px;align-items:center;justify-content:center;font-size:15px;color:{P['ink']}}}
"""


def status():
    return '<div class="sb"><span>9:41</span><span>●●● ▮</span></div>'


def bar(P, active="today", labels=True):
    items = [("today", "Heute"), ("cal", "Kalender"), None, ("hist", "Verlauf"), ("me", "Ich")]
    out = []
    for it in items:
        if it is None:
            out.append(f'<div class="pl">{svg("plus", 26, "#fff", 2.8)}</div>')
            continue
        k, t = it
        on = k == active
        out.append(f'<div class="ti {"on" if on else ""}">{svg(k, 22)}{t if labels else ""}</div>')
    return f'<div class="fl">{"".join(out)}</div>'


def page(name, P, body, title):
    html = (f'<!doctype html>\n<html lang="de"><head><meta charset="utf-8"><title>{title}</title><style>{css(P)}</style></head>\n'
            f'<body><div class="ph">{body}</div></body></html>\n')
    with open(os.path.join(OUT, name + ".html"), "w") as f:
        f.write(html)


def week(P, today_idx=0):
    days = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
    nums = [14, 15, 16, 17, 18, 19, 20]
    cells = []
    for i, (d, n) in enumerate(zip(days, nums)):
        st = ""
        if i == today_idx:
            st = f'background:{P["ink"]};color:{P["bg"]}'
        elif i >= 5:
            st = f'border:1.5px dashed {P["per"]}'
        cells.append(f'<div class="wd">{d}<b style="{st}">{n}</b></div>')
    return f'<div class="wk">{"".join(cells)}</div>'


def ring(P, day=24, length=29, per=5, fer=(10, 15), size=226):
    """Tages-Ring aus Punkten: jeder Tag ein Punkt, Periode Granat, fruchtbar Salbei, heute groß."""
    cx = cy = size / 2
    r = size / 2 - 16
    dots = []
    for d in range(1, length + 1):
        a = -math.pi / 2 + 2 * math.pi * (d - 1) / length
        x, y = cx + r * math.cos(a), cy + r * math.sin(a)
        col, rad, extra = P["line"], 5, ""
        if d <= per:
            col = P["per"]
        elif fer[0] <= d <= fer[1]:
            col = P["fer"]
        if d == day:
            extra = f'<circle cx="{x:.1f}" cy="{y:.1f}" r="13" fill="none" stroke="{P["ink"]}" stroke-width="2.5"/>'
            rad = 8
            col = P["ink"]
        dots.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{rad}" fill="{col}"/>{extra}')
    return f'<svg width="{size}" height="{size}" viewBox="0 0 {size} {size}">{"".join(dots)}</svg>'


def band(P, day=24, length=29, per=5, fer=(10, 15), w=358):
    """Waagrechtes Zyklus-Band (A2): Tage als Segmente, heute markiert."""
    seg = (w - 4) / length
    parts = []
    for d in range(1, length + 1):
        col = P["soft"]
        if d <= per:
            col = P["per"]
        elif fer[0] <= d <= fer[1]:
            col = P["fer"]
        x = 2 + (d - 1) * seg
        parts.append(f'<rect x="{x:.1f}" y="30" width="{seg - 2:.1f}" height="26" rx="4" fill="{col}"/>')
    tx = 2 + (day - 1) * seg + seg / 2
    parts.append(f'<path d="M{tx - 7:.1f},14 L{tx + 7:.1f},14 L{tx:.1f},24 z" fill="{P["ink"]}"/>')
    parts.append(f'<text x="{tx:.1f}" y="10" font-size="11" text-anchor="middle" fill="{P["ink"]}" font-weight="700">heute</text>')
    for d, lab in ((1, "Tag 1"), (13, "Eisprung ca."), (length, f"Tag {length}")):
        x = 2 + (d - 1) * seg + seg / 2
        anchor = "start" if d == 1 else ("end" if d == length else "middle")
        parts.append(f'<text x="{x:.1f}" y="74" font-size="11" text-anchor="{anchor}" fill="{P["sub"]}">{lab}</text>')
    return f'<svg width="{w}" height="80" viewBox="0 0 {w} 80">{"".join(parts)}</svg>'


# ---------------------------------------------------------------- Start
def start(v):
    P = PAL[v]
    if v == 1:
        hero = f'''<div style="position:relative;display:flex;justify-content:center;margin-top:4px">{ring(P)}
<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center">
<div style="font-size:14px;color:{P['sub']};font-weight:600">Zyklustag 24</div>
<div style="font-size:25px;font-weight:800;line-height:1.1;margin:4px 0">Periode in<br>ca. 5 Tagen</div>
<div style="font-size:13px;color:{P['sub']}">geschätzt · Sa, 19. Dez.</div></div></div>
<div class="btn">{svg("drop", 20, "#fff")} Periode beginnt heute</div>'''
        tiles = f'''<div class="tiles">
<div class="tile"><div class="ic" style="background:{P['perL']}">{svg("plus", 20, P['per'], 2.6)}</div><p class="t">Symptome eintragen</p><p class="m">Heute noch nichts</p></div>
<div class="tile"><div class="ic" style="background:{P['ferL']}">{svg("leaf", 20, P['fer'])}</div><p class="t">Phase heute</p><p class="m">Späte Lutealphase: oft müder, mehr Hunger</p></div>
<div class="tile"><div class="ic" style="background:{P['soft']}">{svg("bell", 20, P['ink'])}</div><p class="t">Erinnerung</p><p class="m">Periode in 2 Tagen · 9:00</p></div>
<div class="tile"><div class="ic" style="background:{P['soft']}">{svg("lock", 20, P['ink'])}</div><p class="t">Nur auf diesem iPhone</p><p class="m">Kein Konto, keine Cloud</p></div></div>'''
        body = (f'{status()}<div class="hd"><div class="s">Montag, 14. Dezember</div><h1>Heute</h1></div>'
                f'<div class="sc">{week(P)}{hero}{tiles}</div>{bar(P)}')
    else:
        hero = f'''<div class="cd" style="padding:18px 16px">
<div style="font-size:13px;color:{P['sub']};font-weight:700">ZYKLUSTAG 24 VON CA. 29</div>
<div style="font-size:34px;font-weight:800;line-height:1.1;margin:8px 0 2px">Periode in ca. 5 Tagen</div>
<div style="font-size:14px;color:{P['sub']};margin-bottom:10px">geschätzt · Samstag, 19. Dezember</div>{band(P)}
<div style="display:flex;gap:14px;font-size:12px;color:{P['sub']};margin-top:6px">
<span><b style="color:{P['per']}">■</b> Periode</span><span><b style="color:{P['fer']}">■</b> fruchtbar, geschätzt</span></div></div>
<div style="display:flex;gap:10px"><div class="btn" style="flex:1">Periode beginnt heute</div>
<div class="btn o" style="width:120px">Symptome</div></div>'''
        lst = f'''<div class="cd" style="padding:4px 16px">
<div class="row">{svg("leaf", 22, P['fer'])}<div class="f1"><p class="t">Phase heute</p><p class="m">Späte Lutealphase: oft müder, mehr Hunger</p></div>{svg("chev", 18, P['sub'])}</div>
<div class="row">{svg("bell", 22, P['warn'])}<div class="f1"><p class="t">Nächste Erinnerung</p><p class="m">Periode in 2 Tagen · Donnerstag 9:00</p></div>{svg("chev", 18, P['sub'])}</div>
<div class="row">{svg("doc", 22, P['ink'])}<div class="f1"><p class="t">Letzte 3 Zyklen</p><p class="m">28 · 30 · 29 Tage – recht gleichmäßig</p></div>{svg("chev", 18, P['sub'])}</div></div>'''
        body = (f'{status()}<div class="hd" style="text-align:left"><div class="s">Montag, 14. Dezember</div><h1 style="font-size:30px">Guten Morgen</h1></div>'
                f'<div class="sc">{hero}{lst}<div class="note">Geschätzt nach Ihren Einträgen · nicht zur Verhütung</div></div>{bar(P)}')
    page(f"Start-A{v}", P, body, "Start")


# ---------------------------------------------------------------- Eintragen
GROUPS = [
    ("Blutung", ["leicht", "mittel", "stark", "Schmierblutung"], {"mittel"}),
    ("Stimmung", ["ruhig", "fröhlich", "gereizt", "traurig", "ängstlich", "Stimmungsschwankungen"], {"gereizt"}),
    ("Körper & Schmerzen", ["Krämpfe", "Kopfschmerz", "Rücken", "Brust empfindlich", "Pickel", "Blähbauch"], {"Krämpfe", "Blähbauch"}),
    ("Ausfluss", ["keiner", "klebrig", "cremig", "wässrig", "wie Eiweiß"], set()),
    ("Schlaf & Energie", ["gut geschlafen", "schlecht geschlafen", "müde", "voller Energie"], {"müde"}),
    ("Kinderwunsch", ["LH-Test +", "LH-Test –", "Schwangerschaftstest", "Temperatur …"], set()),
]


def entry(v):
    P = PAL[v]
    if v == 1:
        blocks = []
        for name, chips, on in GROUPS:
            cs = "".join(f'<span class="chip {"on" if c in on else ""}">{c}</span>' for c in chips)
            blocks.append(f'<div><p class="lb">{name}</p><div class="chips">{cs}</div></div>')
        body = f'''{status()}<div style="display:flex;justify-content:center;padding:4px 0"><div style="width:40px;height:5px;border-radius:3px;background:{P['line']}"></div></div>
<div style="display:flex;align-items:center;justify-content:space-between;padding:4px 18px 10px">{svg("x", 22, P['sub'])}
<div style="text-align:center"><div style="font-weight:800;font-size:18px">Heute, 14. Dez.</div><div style="font-size:12px;color:{P['sub']}">Zyklustag 24 · Tag ändern</div></div>
<div style="font-weight:700;color:{P['acc']}">4</div></div>
<div class="sc" style="padding-bottom:90px;gap:14px">{"".join(blocks)}<div><p class="lb">Notiz</p><div class="cd" style="color:{P['sub']};font-size:14px;padding:12px 14px">Etwas aufschreiben …</div></div></div>
<div style="position:absolute;left:16px;right:16px;bottom:26px"><div class="btn">{svg("check", 20, "#fff", 2.6)} Speichern (4)</div></div>'''
    else:
        tabs = "".join(
            f'<div style="padding:8px 12px;border-radius:16px;font-size:13px;font-weight:700;white-space:nowrap;{("background:" + P["acc"] + ";color:#fff") if i == 2 else ("background:" + P["soft"] + ";color:" + P["sub"])}">{n}</div>'
            for i, (n, _, _) in enumerate(GROUPS))
        name, chips, on = GROUPS[2]
        big = "".join(
            f'<div style="height:64px;border-radius:16px;display:flex;align-items:center;justify-content:center;gap:8px;font-weight:600;font-size:15px;'
            f'{("background:" + P["acc"] + ";color:#fff") if c in on else ("background:" + P["card"] + ";border:1px solid " + P["line"])}">{c}</div>'
            for c in chips)
        body = f'''{status()}<div style="display:flex;align-items:center;justify-content:space-between;padding:6px 18px 12px">{svg("x", 22, P['sub'])}
<div style="font-weight:800;font-size:18px">Eintragen</div><div style="font-size:14px;color:{P['sub']}">Mo 14.12.</div></div>
<div style="display:flex;gap:8px;overflow:hidden;padding:0 16px 14px">{tabs}</div>
<div class="sc" style="gap:14px"><p class="lb" style="margin:0">Körper & Schmerzen · Mehrfachwahl</p>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{big}</div>
<div class="cd"><p class="lb">Schon gewählt</p><div class="chips"><span class="chip on">Blutung: mittel</span><span class="chip on">gereizt</span><span class="chip on">Krämpfe</span><span class="chip on">Blähbauch</span><span class="chip on">müde</span></div></div>
<div class="note">Wischen Sie weg: Ihre Auswahl bleibt als Entwurf erhalten.</div></div>
<div style="position:absolute;left:16px;right:16px;bottom:26px"><div class="btn">Speichern · 5 Einträge</div></div>'''
    page(f"Eintragen-A{v}", P, body, "Eintragen")


# ---------------------------------------------------------------- Leiste
def leiste(v):
    P = PAL[v]
    filler = "".join(
        f'<div class="cd" style="height:{h}px;opacity:.55"></div>' for h in (150, 90, 120, 90))
    if v == 1:
        head = (f'<div style="display:flex;align-items:center;justify-content:space-between;padding:4px 18px 12px">'
                f'<div style="width:38px;height:38px;border-radius:19px;background:{P["soft"]};display:flex;align-items:center;justify-content:center">{svg("me", 20, P["ink"])}</div>'
                f'<div style="text-align:center"><div style="font-weight:800;font-size:18px">Heute</div><div style="font-size:12px;color:{P["sub"]}">Zyklustag 24</div></div>'
                f'<div style="width:38px;height:38px;border-radius:19px;background:{P["soft"]};display:flex;align-items:center;justify-content:center">{svg("cal", 20, P["ink"])}</div></div>')
        body = f'{status()}{head}<div class="sc">{filler}</div>{bar(P)}'
    else:
        head = (f'<div style="padding:4px 20px 12px;display:flex;align-items:flex-end;justify-content:space-between">'
                f'<div><div style="font-size:13px;color:{P["sub"]}">Mo 14. Dez. · Tag 24</div><div style="font-weight:800;font-size:30px">Heute</div></div>'
                f'<div style="font-size:13px;font-weight:700;padding:6px 12px;border-radius:14px;background:{P["perL"]};color:{P["per"]}">in ca. 5 Tagen</div></div>')
        items = [("today", "Heute"), ("cal", "Kalender"), ("hist", "Verlauf"), ("me", "Ich")]
        cells = "".join(
            f'<div style="display:flex;align-items:center;gap:6px;padding:0 {14 if k == "today" else 8}px;height:44px;border-radius:22px;'
            f'{("background:" + P["bg"] + ";color:" + P["ink"]) if k == "today" else ("color:" + P["barS"])};font-weight:700;font-size:13px">'
            f'{svg(k, 20)}{t if k == "today" else ""}</div>' for k, t in items)
        fl = (f'<div style="position:absolute;left:16px;right:16px;bottom:26px;display:flex;gap:10px;align-items:center">'
              f'<div style="flex:1;height:60px;border-radius:30px;background:{P["bar"]};display:flex;align-items:center;justify-content:space-around;padding:0 8px">{cells}</div>'
              f'<div style="width:60px;height:60px;border-radius:30px;background:{P["acc"]};display:flex;align-items:center;justify-content:center;box-shadow:0 8px 20px rgba(0,0,0,.3)">{svg("plus", 28, "#fff", 2.8)}</div></div>')
        body = f'{status()}{head}<div class="sc">{filler}</div>{fl}'
    page(f"Leiste-A{v}", P, body, "Leiste")


# ---------------------------------------------------------------- Kalender
def kalender(v):
    P = PAL[v]
    # Dezember 2026 beginnt am Dienstag
    first = 1
    per = set(range(21, 26)) if v else set()
    past_per = set(range(20 - 28 + 28, 0))
    real_per = {1: set(), 2: set()}
    cells = []
    for _ in range(first):
        cells.append('<div></div>')
    for d in range(1, 32):
        kind = ""
        if d in (1, 2, 3, 4) and False:
            kind = "per"
        if d in range(19, 24):
            kind = "pre"
        if d in range(26, 32):
            kind = "fer0"
        if d in (1, 2, 3, 4, 5) and v:
            pass
        st = ""
        inner = str(d)
        if d <= 0:
            pass
        if d in range(19, 24):
            st = f'border:2px dashed {P["per"]};color:{P["per"]}'
        if d in (25, 26, 27, 28, 29, 30, 31) and False:
            st = ""
        if d == 14:
            st = f'background:{P["ink"]};color:{P["bg"]}'
        dot = ""
        if d in (3, 7, 12, 14):
            dot = f'<span style="position:absolute;bottom:3px;left:50%;margin-left:-2.5px;width:5px;height:5px;border-radius:3px;background:{P["sub"]}"></span>'
        cells.append(f'<div style="position:relative;height:44px;display:flex;align-items:center;justify-content:center">'
                     f'<div style="width:38px;height:38px;border-radius:19px;display:flex;align-items:center;justify-content:center;font-size:15px;font-weight:600;{st}">{inner}</div>{dot}</div>')
    # November-Periode und fruchtbar im Dezember (geschätzt, hinter Schalter) als eigene Markierung oben
    grid_dec = "".join(cells)
    nov = []
    for d in range(1, 31):
        st = ""
        if d in range(21, 26):
            st = f'background:{P["per"]};color:#fff'
        if d in range(30, 31):
            st = f'background:{P["ferL"]};color:{P["ink"]};border:2px dashed {P["fer"]}'
        nov.append((d, st))
    wd = "".join(f'<div style="text-align:center;font-size:12px;color:{P["sub"]};font-weight:700">{x}</div>' for x in "MDMDFSS")
    # Dezember: echte Periode 23.11 -> nächste ca 19.12; fruchtbar ca 1.-6.12, Eisprung ca 5.12 (geschätzt)
    cells = ['<div></div>']
    for d in range(1, 32):
        st, extra = "", ""
        if 1 <= d <= 6:
            st = f'background:{P["ferL"]};color:{P["ink"]}'
        if d == 5:
            st = f'background:{P["ferL"]};color:{P["ink"]};box-shadow:inset 0 0 0 2px {P["fer"]}'
        if 19 <= d <= 23:
            st = f'border:2px dashed {P["per"]};color:{P["per"]}'
        if d == 14:
            st = f'background:{P["ink"]};color:{P["bg"]}'
        if d in (3, 7, 12, 14):
            extra = f'<span style="position:absolute;bottom:2px;left:50%;margin-left:-2.5px;width:5px;height:5px;border-radius:3px;background:{P["acc"]}"></span>'
        cells.append(f'<div style="position:relative;height:46px;display:flex;align-items:center;justify-content:center">'
                     f'<div style="width:38px;height:38px;border-radius:{12 if v == 2 else 19}px;display:flex;align-items:center;justify-content:center;font-size:15px;font-weight:600;{st}">{d}</div>{extra}</div>')
    grid = f'<div style="display:grid;grid-template-columns:repeat(7,1fr);gap:2px 0">{wd}{"".join(cells)}</div>'
    legend_items = [(f'background:{P["per"]}', "Periode"), (f'border:2px dashed {P["per"]}', "Periode, geschätzt"),
                    (f'background:{P["ferL"]};border:1px solid {P["fer"]}', "fruchtbar, geschätzt"),
                    (f'box-shadow:inset 0 0 0 2px {P["fer"]}', "Eisprung, geschätzt"), (f'background:{P["acc"]};width:7px;height:7px', "Eintrag")]
    legend = "".join(f'<div style="display:flex;align-items:center;gap:6px;font-size:12px;color:{P["sub"]}"><span style="display:inline-block;width:14px;height:14px;border-radius:7px;{s}"></span>{t}</div>'
                     for s, t in legend_items)
    if v == 1:
        head = (f'<div style="display:flex;align-items:center;justify-content:space-between;padding:4px 20px 8px">'
                f'<div style="transform:rotate(180deg)">{svg("chev", 22, P["sub"])}</div><div style="font-weight:800;font-size:20px">Dezember 2026</div>{svg("chev", 22, P["sub"])}</div>')
        body = (f'{status()}{head}<div class="sc"><div class="cd">{grid}</div>'
                f'<div style="display:flex;flex-wrap:wrap;gap:8px 14px;padding:0 4px">{legend}</div>'
                f'<div class="btn o">Periodentage bearbeiten</div>'
                f'<div class="note">Vorausschau und fruchtbare Tage sind nur geschätzt und nicht zur Verhütung geeignet.</div></div>{bar(P, "cal")}')
    else:
        head = (f'<div style="padding:4px 20px 10px"><div style="font-size:13px;color:{P["sub"]}">Kalender</div>'
                f'<div style="display:flex;justify-content:space-between;align-items:center"><div style="font-weight:800;font-size:30px">Dezember</div>'
                f'<div style="display:flex;background:{P["soft"]};border-radius:14px;padding:3px;font-size:13px;font-weight:700"><span style="padding:6px 12px;border-radius:11px;background:{P["card"]}">Monat</span><span style="padding:6px 12px;color:{P["sub"]}">Jahr</span></div></div></div>')
        day = (f'<div class="cd"><p class="lb">Montag, 14. Dezember · Tag 24</p><div class="chips"><span class="chip">gereizt</span><span class="chip">Krämpfe</span><span class="chip">müde</span></div></div>')
        body = (f'{status()}{head}<div class="sc">{grid}<div style="display:flex;flex-wrap:wrap;gap:8px 14px">{legend}</div>{day}'
                f'<div style="display:flex;gap:10px"><div class="btn" style="flex:1;font-size:15px">Periodentage bearbeiten</div></div>'
                f'<div class="note">Geschätzt · nicht zur Verhütung</div></div>{bar(P, "cal")}')
    page(f"Kalender-A{v}", P, body, "Kalender")


# ---------------------------------------------------------------- Verlauf
CYC = [("23. Nov.", 29, 5, "Krämpfe, müde"), ("25. Okt.", 29, 5, "Krämpfe, Kopfschmerz"), ("25. Sep.", 30, 6, "Krämpfe, Blähbauch"),
       ("27. Aug.", 28, 4, "Blähbauch, gereizt"), ("30. Juli", 28, 5, "Krämpfe"), ("2. Juli", 28, 5, "müde")]


def verlauf(v):
    P = PAL[v]
    stats = (f'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px">'
             + "".join(f'<div class="cd" style="padding:12px;text-align:center"><div style="font-size:26px;font-weight:800">{a}</div><div class="m">{b}</div></div>'
                       for a, b in (("28,7", "Ø Zyklus"), ("5,0", "Ø Periode"), ("± 1", "Schwankung"))) + '</div>')
    if v == 1:
        rows = "".join(
            f'<div class="row"><div style="width:74px"><p class="t" style="font-size:15px">{d}</p><p class="m">{L} Tage</p></div>'
            f'<div class="f1"><svg width="100%" height="14" viewBox="0 0 200 14" preserveAspectRatio="none"><rect x="0" y="3" width="{L / 32 * 200:.0f}" height="8" rx="4" fill="{P["soft"]}"/>'
            f'<rect x="0" y="3" width="{p / 32 * 200:.0f}" height="8" rx="4" fill="{P["per"]}"/><rect x="{(L - 19) / 32 * 200:.0f}" y="3" width="{6 / 32 * 200:.0f}" height="8" rx="4" fill="{P["fer"]}" opacity=".6"/></svg>'
            f'<p class="m">{s}</p></div></div>' for d, L, p, s in CYC[:5])
        body = (f'{status()}<div class="hd"><h1>Verlauf</h1><div class="s">letzte 6 Zyklen</div></div>'
                f'<div class="sc">{stats}<div class="cd" style="padding:2px 16px">{rows}</div>'
                f'<div class="btn">{svg("doc", 20, "#fff")} Bericht für die Frauenärztin</div></div>{bar(P, "hist")}')
    else:
        pts = [29, 29, 30, 28, 28, 28, 31, 27, 29, 28, 30, 29]
        w, h = 330, 120
        xs = [15 + i * (w - 30) / 11 for i in range(12)]
        ys = [h - 15 - (p - 24) / 10 * (h - 30) for p in pts]
        path = " ".join(f'{"M" if i == 0 else "L"}{x:.0f},{y:.0f}' for i, (x, y) in enumerate(zip(xs, ys)))
        dots = "".join(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="4" fill="{P["acc"]}"/>' for x, y in zip(xs, ys))
        bandy1, bandy2 = h - 15 - (30 - 24) / 10 * (h - 30), h - 15 - (27 - 24) / 10 * (h - 30)
        chart = (f'<div class="cd"><p class="lb">Zykluslänge · 12 Monate</p><svg width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
                 f'<rect x="0" y="{bandy1:.0f}" width="{w}" height="{bandy2 - bandy1:.0f}" fill="{P["ferL"]}"/>'
                 f'<path d="{path}" fill="none" stroke="{P["acc"]}" stroke-width="2.5"/>{dots}</svg>'
                 f'<p class="m">Ihr üblicher Bereich: 27–30 Tage</p></div>')
        sym = "".join(f'<div class="row"><div class="f1"><p class="t">{n}</p></div><div style="width:120px;height:8px;border-radius:4px;background:{P["soft"]}"><div style="width:{p}%;height:8px;border-radius:4px;background:{P["per"]}"></div></div><div class="m" style="width:44px;text-align:right">{p} %</div></div>'
                      for n, p in (("Krämpfe", 80), ("müde", 60), ("Blähbauch", 40)))
        body = (f'{status()}<div class="hd" style="text-align:left"><h1 style="font-size:30px">Verlauf</h1></div>'
                f'<div class="sc">{chart}{stats}<div class="cd" style="padding:4px 16px"><p class="lb" style="margin-top:10px">Häufig in der Periode</p>{sym}</div>'
                f'<div class="btn o">{svg("share", 20, P["acc"])} Bericht teilen (PDF/CSV)</div></div>{bar(P, "hist")}')
    page(f"Verlauf-A{v}", P, body, "Verlauf")


# ---------------------------------------------------------------- Profil
def profil(v):
    P = PAL[v]

    def grp(title, rows):
        rr = "".join(f'<div class="row">{svg(ic, 20, P["sub"])}<div class="f1"><p class="t" style="font-size:15px">{t}</p></div>'
                     f'<span class="m" style="margin:0">{val}</span>{svg("chev", 16, P["sub"])}</div>' for ic, t, val in rows)
        return f'<p class="lb" style="margin:6px 4px 0">{title}</p><div class="cd" style="padding:0 14px">{rr}</div>'
    if v == 1:
        goal = (f'<div class="cd"><p class="lb">Mein Ziel</p><div style="display:flex;background:{P["soft"]};border-radius:14px;padding:3px">'
                f'<div style="flex:1;text-align:center;padding:9px;border-radius:12px;background:{P["card"]};font-weight:700">Zyklus verfolgen</div>'
                f'<div style="flex:1;text-align:center;padding:9px;color:{P["sub"]};font-weight:600">Kinderwunsch</div></div></div>')
        body = (f'{status()}<div class="hd"><h1>Ich</h1></div><div class="sc" style="gap:8px">{goal}'
                + grp("Zyklus", [("drop", "Übliche Periode", "5 Tage"), ("cal", "Üblicher Zyklus", "29 Tage"), ("bell", "Erinnerungen", "2 an")])
                + grp("Daten", [("share", "Bericht und Export", ""), ("trash", "Alle Daten löschen", "")])
                + grp("App", [("globe", "Sprache", "Wie das iPhone"), ("info", "Hinweise", ""), ("lock", "Abo verwalten", "")])
                + f'</div>{bar(P, "me")}')
    else:
        tiles = "".join(f'<div class="tile" style="min-height:84px"><div class="ic" style="background:{bgc}">{svg(ic, 20, col)}</div><p class="t" style="font-size:15px">{t}</p><p class="m">{m}</p></div>'
                        for ic, t, m, bgc, col in (("target", "Ziel", "Zyklus verfolgen", P["ferL"], P["fer"]), ("bell", "Erinnerungen", "Periode · Pille", P["warnL"], P["warn"]),
                                                   ("drop", "Übliche Längen", "5 / 29 Tage", P["perL"], P["per"]), ("globe", "Sprache", "Deutsch", P["soft"], P["ink"])))
        priv = (f'<div class="cd" style="display:flex;gap:12px;align-items:center">{svg("lock", 26, P["fer"])}<div class="f1"><p class="t">Alles bleibt auf diesem iPhone</p>'
                f'<p class="m">142 Einträge · kein Konto · keine Cloud</p></div></div>')
        body = (f'{status()}<div class="hd" style="text-align:left"><h1 style="font-size:30px">Ich</h1></div><div class="sc">{priv}<div class="tiles">{tiles}</div>'
                + grp("Daten und Abo", [("share", "Bericht und Export", ""), ("trash", "Alle Daten löschen", ""), ("lock", "Abo verwalten", "")])
                + f'</div>{bar(P, "me")}')
    page(f"Profil-A{v}", P, body, "Profil")


# ---------------------------------------------------------------- Gesamtbild
def gesamt(v):
    P = PAL[v]
    prom = [("lock", "Bleibt auf Ihrem iPhone", "Kein Konto, keine Cloud, keine Werbung."), ("drop", "Periode in einem Tipp", "Symptome in Sekunden eintragen."),
            ("doc", "Bericht für die Ärztin", "Als PDF, wann Sie wollen.")]
    pr = "".join(f'<div class="row" style="align-items:flex-start;padding:8px 0">'
                 f'<div class="ic" style="background:{P["perL"] if i == 1 else P["ferL"] if i == 0 else P["soft"]}">{svg(ic, 20, P["per"] if i == 1 else P["fer"] if i == 0 else P["ink"])}</div>'
                 f'<div class="f1"><p class="t">{t}</p><p class="m">{m}</p></div></div>' for i, (ic, t, m) in enumerate(prom))
    if v == 1:
        art = f'<div style="display:flex;justify-content:center;margin:10px 0 0">{ring(P, day=1, size=210)}</div>'
    else:
        art = f'<div style="margin:30px 0 10px">{band(P, day=8)}</div>'
    body = (f'{status()}<div class="sc" style="padding:20px 24px 30px;gap:10px">{art}'
            f'<div style="font-size:34px;font-weight:800;line-height:1.1;text-align:center;margin-top:6px">Zyklusbuch</div>'
            f'<div style="text-align:center;color:{P["sub"]};font-size:16px;margin-bottom:6px">Ihr Zyklus. Nur bei Ihnen.</div>{pr}'
            f'<div style="flex:1"></div><div class="btn">Los geht’s</div>'
            f'<div class="note">Keine Diagnose · nicht zur Verhütung geeignet</div></div>')
    page(f"Gesamtbild-A{v}", P, body, "Gesamtbild")


if __name__ == "__main__":
    for v in (1, 2):
        start(v); entry(v); leiste(v); kalender(v); verlauf(v); profil(v); gesamt(v)
    print("ok", sorted(os.listdir(OUT)))
