#!/usr/bin/env python3
"""Erzeugt Satz A der Jagd-Karte-Entwürfe (A1 hell Rost/Dämmerblau, A2 dunkel Nachtansitz)."""
import os, sys
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

PAL = {
 "1": dict(bg="#F4F1EC", card="#FFFFFF", line="#DDD6CC", fg="#1F2326", mu="#5D5852", ac="#9A3B1E", ac2="#3D5A80",
           acfg="#FFFFFF", tab="#FFFFFF", tabmu="#6B655E", ok="#2F7D4A", okbg="#E1F1E6", warn="#8A5A00", warnbg="#FBEBC7",
           no="#A3271B", nobg="#F7DEDA", font="'Source Sans 3'", fontq="Source+Sans+3:wght@400;600;700",
           map_wood="#B9C9A8", map_field="#E9E2C8", map_bg="#DCE4CF", map_way="#FFFFFF", map_water="#9EC3DA", plusr="14px", r="12px"),
 "2": dict(bg="#15181B", card="#1F2428", line="#323A40", fg="#ECE8E1", mu="#A9A39A", ac="#E3B04B", ac2="#7FA7C9",
           acfg="#15181B", tab="#101315", tabmu="#8E887F", ok="#6FCF8E", okbg="#173A25", warn="#F0C35A", warnbg="#3A2F12",
           no="#F08A7E", nobg="#3E1D19", font="'IBM Plex Sans'", fontq="IBM+Plex+Sans:wght@400;600;700",
           map_wood="#2B3A2E", map_field="#3A3A2C", map_bg="#24302A", map_way="#59605A", map_water="#2E4C63", plusr="50%", r="16px"),
}

ICON = {
 "map": '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2-6-2zM9 4v14M15 6v14"/>',
 "list": '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
 "plus": '<path d="M12 5v14M5 12h14"/>',
 "sit": '<path d="M7 21 9 9h6l2 12M8 15h8M9 9V5h6v4"/>',
 "me": '<circle cx="12" cy="8" r="4"/><path d="M4 20c1-4 4-6 8-6s7 2 8 6"/>',
 "layers": '<path d="m12 3 9 5-9 5-9-5 9-5zM3 13l9 5 9-5"/>',
 "loc": '<path d="M12 2v3M12 19v3M2 12h3M19 12h3"/><circle cx="12" cy="12" r="6"/>',
 "compass": '<circle cx="12" cy="12" r="9"/><path d="m15 9-2 5-4 1 2-5 4-1z"/>',
 "wind": '<path d="M3 8h11a3 3 0 1 0-3-3M3 12h15a3 3 0 1 1-3 3M3 16h7"/>',
 "sun": '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4 12H2M22 12h-2M5 5l1.5 1.5M17.5 17.5 19 19M5 19l1.5-1.5M17.5 6.5 19 5"/>',
 "moon": '<path d="M20 14A8 8 0 1 1 10 4a6 6 0 0 0 10 10z"/>',
 "share": '<path d="M12 3v12M7 8l5-5 5 5M5 13v7h14v-7"/>',
 "chev": '<path d="m9 6 6 6-6 6"/>',
 "eye": '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
 "target": '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
 "pen": '<path d="M4 20h4L20 8l-4-4L4 16v4z"/>',
 "cam": '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="4"/>',
 "shield": '<path d="M12 3 4 6v6c0 5 4 8 8 9 4-1 8-4 8-9V6l-8-3z"/>',
 "save": '<path d="M5 3h11l3 3v15H5zM8 3v6h8M8 21v-7h8v7"/>',
 "calendar": '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M9 3v4M15 3v4"/>',
 "x": '<path d="M6 6l12 12M18 6 6 18"/>',
 "check": '<path d="m5 12 5 5 9-10"/>',
}

def ic(name, size=24, color="currentColor", sw=2):
    return (f'<svg aria-hidden="true" width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{color}" '
            f'stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round">{ICON[name]}</svg>')

def css(p):
    return f"""
body{{margin:0;background:{p['bg']}}}
.ph{{width:390px;height:844px;overflow:hidden;position:relative;font-family:{p['font']},system-ui,sans-serif;color:{p['fg']};background:{p['bg']};display:flex;flex-direction:column}}
.ph *{{box-sizing:border-box}}
.sb{{height:44px;display:flex;align-items:center;justify-content:space-between;padding:0 24px;font-size:15px;font-weight:600;flex:none}}
.hd{{display:flex;align-items:center;justify-content:space-between;padding:4px 16px 10px;min-height:52px;flex:none}}
.hd h1{{margin:0;font-size:22px;font-weight:700;flex:1;text-align:center}}
.ib{{width:44px;height:44px;border-radius:{p['r']};display:flex;align-items:center;justify-content:center;color:{p['ac']};background:transparent;border:0}}
.sc{{flex:1;overflow:hidden;padding:0 16px 12px;display:flex;flex-direction:column;gap:12px}}
.cd{{background:{p['card']};border:1px solid {p['line']};border-radius:{p['r']};padding:14px}}
.lb{{font-size:12px;font-weight:700;letter-spacing:.06em;text-transform:uppercase;color:{p['mu']};margin:0}}
.t{{font-size:16px;font-weight:600;margin:0}}
.s{{font-size:13px;color:{p['mu']};margin:2px 0 0}}
.mu{{color:{p['mu']}}}
.row{{display:flex;align-items:center;gap:12px;min-height:54px}}
.row+.row{{border-top:1px solid {p['line']}}}
.f1{{flex:1;min-width:0}}
.pill{{display:inline-flex;align-items:center;gap:5px;font-size:12px;font-weight:700;padding:4px 9px;border-radius:6px;white-space:nowrap}}
.ok{{background:{p['okbg']};color:{p['ok']}}} .warn{{background:{p['warnbg']};color:{p['warn']}}} .no{{background:{p['nobg']};color:{p['no']}}}
.chip{{display:inline-flex;align-items:center;gap:6px;height:38px;padding:0 13px;border:1px solid {p['line']};border-radius:8px;font-size:14px;font-weight:600;background:{p['card']};white-space:nowrap;color:{p['fg']}}}
.chip.on{{background:{p['ac']};color:{p['acfg']};border-color:{p['ac']}}}
.btn{{display:flex;align-items:center;justify-content:center;gap:8px;height:54px;border:0;border-radius:8px;font:700 17px {p['font']},sans-serif;color:{p['acfg']};background:linear-gradient(180deg,{p['ac']},{p['ac']}DD);width:100%}}
.seg{{display:flex;border:1px solid {p['line']};border-radius:8px;overflow:hidden;background:{p['card']}}}
.seg span{{flex:1;text-align:center;padding:10px 0;font-size:14px;font-weight:600}}
.seg .on{{background:{p['ac']};color:{p['acfg']}}}
.tb{{display:flex;align-items:flex-end;justify-content:space-around;height:84px;padding:0 6px 22px;background:{p['tab']};border-top:1px solid {p['line']};flex:none;position:relative;z-index:5}}
.ti{{display:flex;flex-direction:column;align-items:center;gap:3px;width:64px;font-size:11px;font-weight:600;color:{p['tabmu']}}}
.ti.on{{color:{p['ac']}}}
.plus{{width:58px;height:58px;margin-bottom:4px;border-radius:{p['plusr']};display:flex;align-items:center;justify-content:center;color:{p['acfg']};background:linear-gradient(180deg,{p['ac']},{p['ac']}CC);border:3px solid {p['tab']};box-shadow:0 2px 8px rgba(0,0,0,.25)}}
.fab{{position:absolute;width:46px;height:46px;border-radius:{p['r']};background:{p['card']};border:1px solid {p['line']};display:flex;align-items:center;justify-content:center;color:{p['fg']};box-shadow:0 2px 6px rgba(0,0,0,.15)}}
.field{{display:flex;align-items:center;justify-content:space-between;min-height:50px;font-size:15px}}
.field+.field{{border-top:1px solid {p['line']}}}
.field b{{font-weight:600}}
"""

def tabbar(p, active):
    items = [("map", "Karte"), ("list", "Strecke"), None, ("sit", "Ansitz"), ("me", "Ich")]
    out = []
    for it in items:
        if it is None:
            out.append(f'<div class="plus" aria-label="Eintragen">{ic("plus",30)}</div>')
        else:
            k, n = it
            out.append(f'<div class="ti{" on" if n == active else ""}">{ic(k)}<span>{n}</span></div>')
    return f'<nav class="tb">{"".join(out)}</nav>'

def statusbar():
    return '<div class="sb"><span>16:42</span><span>●●● ▮</span></div>'

def mapsvg(p, w=390, h=640, extra=""):
    """Stilisierte Revierkarte: Wald, Felder, Bach, Wege, Reviergrenze, Punkte."""
    return f'''<svg width="{w}" height="{h}" viewBox="0 0 390 640" preserveAspectRatio="xMidYMid slice" style="display:block">
<rect width="390" height="640" fill="{p['map_bg']}"/>
<path d="M0 0h170l40 90-30 120L0 260z" fill="{p['map_wood']}"/>
<path d="M260 330l130-40v220l-150 40z" fill="{p['map_wood']}"/>
<path d="M200 40h190v200l-120 30-60-110z" fill="{p['map_field']}"/>
<path d="M20 330l170-30 40 150-180 60z" fill="{p['map_field']}"/>
<path d="M-10 420c80-20 120 30 200 10s120-70 210-40" stroke="{p['map_water']}" stroke-width="9" fill="none"/>
<path d="M120 640 180 380 230 260 330 0" stroke="{p['map_way']}" stroke-width="6" fill="none" opacity=".9"/>
<path d="M0 300c90 10 160 0 230-40" stroke="{p['map_way']}" stroke-width="4" fill="none" opacity=".8"/>
<path d="M40 70 300 40 350 300 300 560 60 590 20 330z" fill="{p['ac']}" fill-opacity=".07" stroke="{p['ac']}" stroke-width="3" stroke-dasharray="10 6"/>
{extra}
</svg>'''

def seat(p, x, y, state, label=None, wind_deg=200):
    col = {"ok": p['ok'], "warn": p['warn'], "no": p['no']}[state]
    lab = f'<text x="{x}" y="{y+34}" text-anchor="middle" font-size="11" font-weight="700" fill="{p["fg"]}" stroke="{p["bg"]}" stroke-width="3" paint-order="stroke">{label}</text>' if label else ""
    # Witterungspfeil: Richtung, in die der Wind die Witterung trägt
    return f'''<g><g transform="rotate({wind_deg} {x} {y})"><path d="M{x} {y-18} l0 -26" stroke="{col}" stroke-width="3"/><path d="M{x-6} {y-40} l6 -8 6 8" fill="{col}"/></g>
<rect x="{x-14}" y="{y-14}" width="28" height="28" rx="7" fill="{p['card']}" stroke="{col}" stroke-width="3"/>
<path d="M{x-6} {y+8} l2 -11 h8 l2 11 M{x-5} {y+2} h10 M{x-4} {y-3} v-4 h8 v4" stroke="{col}" stroke-width="2" fill="none"/>{lab}</g>'''

def kill(p, x, y):
    return f'<g><circle cx="{x}" cy="{y}" r="11" fill="{p["ac"]}" stroke="{p["card"]}" stroke-width="2"/><path d="M{x-5} {y} h10 M{x} {y-5} v10" stroke="{p["acfg"]}" stroke-width="2"/></g>'

def sight(p, x, y):
    return f'<g><circle cx="{x}" cy="{y}" r="10" fill="{p["ac2"]}" stroke="{p["card"]}" stroke-width="2"/><circle cx="{x}" cy="{y}" r="3" fill="{p["card"]}"/></g>'

def page(title, p, body, w=390):
    fq = p['fontq']
    return f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><title>{title}</title>
<link href="https://fonts.googleapis.com/css2?family={fq}&display=swap" rel="stylesheet"><style>{css(p)}</style></head>
<body style="width:{w}px">{body}</body></html>'''

def scr(p, inner):
    return f'<div class="ph">{inner}</div>'

# ---------- Bildschirme ----------
def karte(v):
    p = PAL[v]
    pts = (seat(p, 120, 170, "ok", "Eichenkanzel") + seat(p, 270, 150, "no", "Wiesenleiter", 200) +
           seat(p, 210, 380, "warn", "Bachsitz") + seat(p, 90, 470, "ok", "Dickungsrand") +
           kill(p, 160, 260) + kill(p, 250, 420) + sight(p, 300, 250) + sight(p, 70, 380) + sight(p, 180, 520) +
           f'<circle cx="190" cy="300" r="9" fill="#2A7BE4" stroke="#fff" stroke-width="3"/><circle cx="190" cy="300" r="26" fill="#2A7BE4" opacity=".15"/>')
    if v == "1":
        top = f'''<div style="position:absolute;top:44px;left:12px;right:12px;display:flex;gap:8px;z-index:3">
<div class="chip" style="flex:1;height:46px;justify-content:space-between;box-shadow:0 2px 6px rgba(0,0,0,.12)"><span>Revier Hirschberg</span>{ic("chev",18)}</div>
<div class="chip" style="height:46px;width:46px;justify-content:center;padding:0">{ic("layers",22)}</div></div>
<div style="position:absolute;top:100px;left:12px;display:flex;gap:6px;z-index:3"><span class="pill ok" style="box-shadow:0 1px 4px rgba(0,0,0,.15)">{ic("wind",14)} SW 3 · 2 Sitze passen</span></div>
<div class="fab" style="right:12px;bottom:250px">{ic("compass",22)}</div><div class="fab" style="right:12px;bottom:196px">{ic("loc",22)}</div>'''
        card = f'''<div style="position:absolute;left:12px;right:12px;bottom:96px;z-index:3" class="cd"><div style="display:flex;align-items:center;gap:10px">
<div class="f1"><p class="t">Eichenkanzel · Kanzel</p><p class="s">Wind SW passt · Witterung zieht nach NO · zuletzt: Rehbock 2. Dez.</p></div><span class="pill ok">passt</span></div></div>'''
    else:
        top = f'''<div style="position:absolute;top:44px;left:12px;right:12px;display:flex;align-items:center;gap:8px;z-index:3">
<div style="flex:1"><p class="lb" style="color:{p['ac']}">Revier</p><p class="t" style="font-size:20px">Hirschberg ▾</p></div>
<div class="fab" style="position:static">{ic("layers",22)}</div></div>
<div style="position:absolute;top:104px;left:12px;right:12px;display:flex;gap:8px;z-index:3"><span class="chip on">Sitze</span><span class="chip">Strecke</span><span class="chip">Sichtungen</span></div>
<div class="fab" style="right:12px;bottom:110px">{ic("loc",22)}</div><div class="fab" style="right:12px;bottom:164px">{ic("compass",22)}</div>
<div style="position:absolute;left:12px;bottom:110px;z-index:3" class="cd"><p class="lb">Büchsenlicht bis</p><p class="t" style="font-size:22px;color:{p['ac']}">16:58</p><p class="s">Wind SW 3 · Mond 62 %</p></div>'''
        card = ""
    mp = f'<div style="position:absolute;top:0;left:0;right:0;bottom:84px">{mapsvg(p, 390, 760, pts)}</div>'
    body = f'<div style="position:absolute;inset:0">{mp}</div><div style="position:relative;z-index:4">{statusbar()}</div>{top}{card}<div style="flex:1"></div>{tabbar(p,"Karte")}'
    return scr(p, body)

def abschuss(v):
    p = PAL[v]
    if v == "1":
        inner = f'''{statusbar()}<header class="hd"><span class="ib" style="width:auto;font-size:16px;font-weight:600">Abbrechen</span><h1>Abschuss</h1><span class="ib" style="width:auto;font-size:16px;font-weight:700">Sichern</span></header>
<div class="sc"><div><p class="lb" style="margin-bottom:8px">Wildart</p><div style="display:flex;flex-wrap:wrap;gap:8px"><span class="chip on">Reh</span><span class="chip">Schwarzwild</span><span class="chip">Fuchs</span><span class="chip">Rotwild</span><span class="chip">Mehr …</span></div></div>
<div><p class="lb" style="margin-bottom:8px">Geschlecht</p><div class="seg"><span class="on">männlich</span><span>weiblich</span></div></div>
<div><p class="lb" style="margin-bottom:8px">Altersklasse</p><div class="seg"><span>Kitz</span><span class="on">Jährling</span><span>mehrjährig</span></div></div>
<div class="cd" style="padding:2px 14px"><div class="field"><span>Gewicht aufgebrochen</span><b>14 kg</b></div><div class="field"><span>Datum, Uhrzeit</span><b>14.12. · 16:31</b></div><div class="field"><span>Sitz</span><b style="color:{p['ac']}">Eichenkanzel ›</b></div><div class="field"><span>Jagdart</span><b>Ansitz ›</b></div></div>
<div class="cd" style="padding:0;overflow:hidden;display:flex;height:92px">{mapsvg(p,150,92, kill(p,195,320))}<div style="padding:10px 12px" class="f1"><p class="t" style="font-size:14px">Ort aus GPS</p><p class="s">50,412° N · 9,871° O</p><p class="s" style="color:{p['ac']};font-weight:600">Auf der Karte ändern</p></div></div>
<div class="chip" style="justify-content:center;height:48px">{ic("cam",20)} Foto hinzufügen (bleibt auf dem iPhone)</div></div>'''
        return scr(p, inner)
    # A2: Schritt-für-Schritt mit großer Auswahl
    tiles = "".join(f'<div class="cd" style="padding:12px;display:flex;flex-direction:column;gap:6px;{"border-color:"+p["ac"]+";border-width:2px" if n=="Reh" else ""}"><span style="font-size:17px;font-weight:700">{n}</span><span class="s">{d}</span></div>'
                    for n, d in [("Reh", "zuletzt"), ("Schwarzwild", "zuletzt"), ("Fuchs", ""), ("Rotwild", ""), ("Damwild", ""), ("Dachs", "")])
    inner = f'''{statusbar()}<header class="hd"><span class="ib">{ic("x")}</span><h1>Abschuss eintragen</h1><span style="width:44px"></span></header>
<div style="padding:0 16px 12px"><div style="display:flex;gap:6px">{''.join(f'<span style="flex:1;height:5px;border-radius:3px;background:{p["ac"] if i<1 else p["line"]}"></span>' for i in range(4))}</div><p class="s" style="margin-top:8px">Schritt 1 von 4 · Wildart</p></div>
<div class="sc"><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{tiles}</div>
<div class="cd" style="display:flex;align-items:center;gap:12px">{ic("target",22,p['ac'])}<div class="f1"><p class="t" style="font-size:15px">Eichenkanzel · 16:31</p><p class="s">Ort, Zeit und Sitz schon übernommen</p></div></div>
<div class="cd" style="display:flex;align-items:center;gap:12px">{ic("wind",22,p['ac2'])}<div class="f1"><p class="t" style="font-size:15px">Wind SW 3 · bedeckt, 2 °C</p><p class="s">wird mitgespeichert</p></div></div>
<div style="flex:1"></div><button class="btn">Weiter: Geschlecht und Alter</button></div>'''
    return scr(p, inner)

def leiste(v):
    p = PAL[v]
    mp = f'<div style="position:absolute;inset:0">{mapsvg(p,390,844, seat(p,120,200,"ok")+seat(p,260,180,"no"))}</div>'
    shade = '<div style="position:absolute;inset:0;background:rgba(0,0,0,.35);z-index:2"></div>'
    if v == "1":
        menu = "".join(f'<div class="row" style="padding:0 6px">{ic(k,24,p["ac"])}<div class="f1"><p class="t">{n}</p><p class="s">{d}</p></div>{ic("chev",18,p["mu"])}</div>'
                       for k, n, d in [("target", "Abschuss", "Ort, Zeit und Sitz werden übernommen"), ("eye", "Sichtung", "Wild gesehen, Anzahl und Uhrzeit"),
                                       ("sit", "Einrichtung", "Hochsitz, Kirrung, Wildkamera …"), ("pen", "Revier zeichnen", "Grenze Punkt für Punkt")])
        sheet = f'<div style="position:absolute;left:0;right:0;bottom:84px;z-index:3;background:{p["card"]};border-radius:16px 16px 0 0;padding:10px 16px 8px"><div style="width:40px;height:5px;border-radius:3px;background:{p["line"]};margin:0 auto 8px"></div><p class="lb" style="margin:4px 6px 4px">Eintragen</p>{menu}</div>'
    else:
        btn = lambda k, n, x, y: f'<div style="position:absolute;left:{x}px;top:{y}px;width:96px;display:flex;flex-direction:column;align-items:center;gap:6px;z-index:3"><div style="width:62px;height:62px;border-radius:50%;background:{p["card"]};border:2px solid {p["ac"]};display:flex;align-items:center;justify-content:center;color:{p["ac"]}">{ic(k,28)}</div><span style="font-size:13px;font-weight:700;color:#fff">{n}</span></div>'
        sheet = btn("target", "Abschuss", 50, 560) + btn("eye", "Sichtung", 147, 520) + btn("sit", "Einrichtung", 244, 560) + btn("pen", "Revier", 147, 640)
    head = f'<div style="position:relative;z-index:3">{statusbar()}</div>'
    tb = tabbar(p, "Karte").replace(f'<div class="plus" aria-label="Eintragen">{ic("plus",30)}</div>',
                                   f'<div class="plus" aria-label="Schließen" style="transform:rotate(45deg)">{ic("plus",30)}</div>')
    return scr(p, mp + shade + head + sheet + '<div style="flex:1"></div>' + tb)

def strecke(v):
    p = PAL[v]
    rows_k = [("Rehbock", "Jährling · 14 kg · Eichenkanzel", "14. Dez."), ("Überläufer", "Keiler · 38 kg · Bachsitz", "28. Nov."),
              ("Fuchs", "Rüde · Dickungsrand", "21. Nov."), ("Ricke", "mehrjährig · 16 kg · Wiesenleiter", "9. Nov."), ("Kitz", "weiblich · 9 kg · Wiesenleiter", "9. Nov.")]
    rows = "".join(f'<div class="row"><div style="width:40px;height:40px;border-radius:10px;background:{p["ac"]}22;display:flex;align-items:center;justify-content:center;color:{p["ac"]}">{ic("target",20)}</div><div class="f1"><p class="t">{a}</p><p class="s">{b}</p></div><span class="s">{c}</span></div>' for a, b, c in rows_k)
    if v == "1":
        inner = f'''{statusbar()}<header class="hd"><span style="width:44px"></span><h1>Strecke</h1><span class="ib">{ic("share")}</span></header>
<div class="sc"><div class="seg"><span class="on">Abschüsse</span><span>Sichtungen</span></div>
<div style="display:flex;gap:8px"><span class="chip on">Jagdjahr 2026/27</span><span class="chip">Alle Wildarten</span><span class="chip">Hirschberg</span></div>
<div class="cd" style="display:flex;gap:0;padding:12px 6px">{''.join(f'<div style="flex:1;text-align:center"><p style="font-size:26px;font-weight:700;margin:0;color:{p["ac"]}">{n}</p><p class="s">{l}</p></div>' for n,l in [("11","Stück"),("4","Wildarten"),("7","Reh")])}</div>
<div class="cd" style="padding:2px 14px">{rows}</div></div>'''
    else:
        groups = f'''<p class="lb">Dezember</p><div class="cd" style="padding:2px 14px">{rows.split('</div><div class="row">')[0]}</div></div>
<p class="lb">November</p><div class="cd" style="padding:2px 14px"><div class="row">{'</div><div class="row">'.join(rows.split('</div><div class="row">')[1:])}</div>'''
        inner = f'''{statusbar()}<header class="hd" style="justify-content:flex-start;gap:8px"><h1 style="text-align:left">Strecke 2026/27</h1><span class="ib">{ic("calendar")}</span></header>
<div class="sc"><div style="display:flex;gap:8px;overflow:hidden"><span class="chip on">Alle 11</span><span class="chip">Reh 7</span><span class="chip">Schwarzwild 2</span><span class="chip">Fuchs 2</span></div>
{groups}
<div style="flex:1"></div><button class="btn">{ic("share",20)} Streckenliste teilen</button></div>'''
    return scr(p, inner + tabbar(p, "Strecke"))

def ansitz(v):
    p = PAL[v]
    sits = [("Eichenkanzel", "ok", "passt", "Witterung zieht ins Feld"), ("Dickungsrand", "ok", "passt", "Wind von vorn"),
            ("Bachsitz", "warn", "knapp", "Wind dreht am Abend auf W"), ("Wiesenleiter", "no", "heute nicht", "Witterung zieht in die Dickung")]
    srows = "".join(f'<div class="row"><div class="f1"><p class="t">{n}</p><p class="s">{d}</p></div><span class="pill {c}">{l}</span></div>' for n, c, l, d in sits)
    if v == "1":
        inner = f'''{statusbar()}<header class="hd"><span style="width:44px"></span><h1>Ansitz heute</h1><span class="ib">{ic("calendar")}</span></header>
<div class="sc"><div class="cd" style="display:flex;gap:0;padding:12px 4px">{''.join(f'<div style="flex:1;text-align:center">{ic(k,22,p["ac2"])}<p style="font-size:18px;font-weight:700;margin:4px 0 0">{a}</p><p class="s">{b}</p></div>' for k,a,b in [("sun","16:21","Untergang"),("target","16:58","Büchsenlicht"),("moon","62 %","Mond, auf 13:10")])}</div>
<div class="cd" style="display:flex;align-items:center;gap:14px"><div style="width:64px;height:64px;border-radius:50%;border:2px solid {p['line']};display:flex;align-items:center;justify-content:center;position:relative"><div style="transform:rotate(225deg)">{ic("chev",30,p['ac'],3)}</div><span style="position:absolute;top:-2px;font-size:10px;font-weight:700">N</span></div><div class="f1"><p class="t">Wind Südwest, 3 Bft</p><p class="s">bis 20 Uhr stabil · Vorhersage Apple Wetter</p></div></div>
<p class="lb">Welcher Sitz heute?</p><div class="cd" style="padding:2px 14px">{srows}</div>
<div class="cd" style="display:flex;align-items:center;gap:10px;padding:10px 14px">{ic("calendar",20,p['ac'])}<p class="s f1" style="margin:0">Heute offen in Hessen: Schwarzwild, Fuchs, Rehwild weiblich und Kitze · ohne Gewähr</p></div></div>'''
    else:
        inner = f'''{statusbar()}<div class="sc" style="padding-top:8px"><p class="lb" style="color:{p['ac']}">Montag, 14. Dezember</p><p style="font-size:30px;font-weight:700;margin:0;line-height:1.15">Abendansitz<br>Büchsenlicht bis 16:58</p>
<div style="height:10px;border-radius:5px;background:linear-gradient(90deg,{p['ac']} 0 70%,{p['ac2']} 70% 85%,{p['line']} 85%)"></div><div style="display:flex;justify-content:space-between" class="s"><span>jetzt 16:42</span><span>Untergang 16:21</span><span>dunkel 17:35</span></div>
<div style="display:flex;gap:10px"><div class="cd f1">{ic("wind",22,p['ac2'])}<p class="t" style="margin-top:6px">SW 3</p><p class="s">stabil bis 20 Uhr</p></div><div class="cd f1">{ic("moon",22,p['ac2'])}<p class="t" style="margin-top:6px">62 %</p><p class="s">zunehmend</p></div></div>
<p class="lb">Sitze nach Wind</p><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{''.join(f'<div class="cd" style="padding:12px;border-left:5px solid {p[c]}"><p class="t" style="font-size:15px">{n}</p><p class="s">{l}</p></div>' for n,c,l,d in sits)}</div></div>'''
    return scr(p, inner + tabbar(p, "Ansitz"))

def ich(v):
    p = PAL[v]
    def grp(title, items):
        rr = "".join(f'<div class="row">{ic(k,22,p["ac"])}<div class="f1"><p class="t" style="font-size:15px">{n}</p>{f"<p class=s>{d}</p>" if d else ""}</div>{ic("chev",18,p["mu"])}</div>' for k, n, d in items)
        return f'<p class="lb">{title}</p><div class="cd" style="padding:2px 14px">{rr}</div>'
    head = (f'<div class="cd" style="display:flex;gap:0;padding:12px 4px">' + ''.join(f'<div style="flex:1;text-align:center"><p style="font-size:22px;font-weight:700;margin:0;color:{p["ac"]}">{n}</p><p class="s">{l}</p></div>' for n, l in [("2", "Reviere"), ("14", "Einrichtungen"), ("11", "Strecke")]) + '</div>') if v == "1" else \
           f'<div style="display:flex;align-items:center;gap:14px"><div style="width:60px;height:60px;border-radius:50%;background:{p["ac"]};color:{p["acfg"]};display:flex;align-items:center;justify-content:center;font-size:22px;font-weight:700">MW</div><div><p class="t" style="font-size:20px">Mein Revierbuch</p><p class="s">Hessen · 2 Reviere · Premium bis 3.1.2027</p></div></div>'
    inner = f'''{statusbar()}<header class="hd"><span style="width:44px"></span><h1>Ich</h1><span style="width:44px"></span></header><div class="sc">{head}
{grp("Revier", [("map","Reviere verwalten","Hirschberg, Am Mühlbach"),("sit","Einrichtungsarten",""),("calendar","Bundesland für Jagdzeiten","Hessen · Stand 1.12.2026")])}
{grp("Daten", [("save","Sichern und wiederherstellen","Datei auf dem iPhone oder in Dateien"),("shield","Datenschutz","Alles bleibt auf diesem iPhone")])}
{grp("Abo", [("check","Premium · Jahr","Verwalten oder kündigen")])}</div>'''
    return scr(p, inner + tabbar(p, "Ich"))

def gesamt(v):
    p = PAL[v]
    def mini(html):
        return f'<div style="width:359px;height:777px;border-radius:28px;overflow:hidden;border:1px solid {p["line"]};flex:none"><div style="width:390px;height:844px;transform:scale(.92);transform-origin:top left">{html}</div></div>'
    return f'<div style="display:flex;gap:40px;padding:33px 42px;background:{p["bg"]};width:1200px;height:844px;box-sizing:border-box">{mini(karte(v))}{mini(ansitz(v))}{mini(strecke(v))}</div>'

SCREENS = {"Karte": karte, "Abschuss": abschuss, "Leiste": leiste, "Strecke": strecke, "Ansitz": ansitz, "Ich": ich}
for name, fn in SCREENS.items():
    for v in ("1", "2"):
        open(f"{OUT}/{name}-A{v}.html", "w").write(page(f"{name} A{v}", PAL[v], fn(v)))
for v in ("1", "2"):
    open(f"{OUT}/Gesamtbild-A{v}.html", "w").write(page(f"Gesamtbild A{v}", PAL[v], gesamt(v), 1200))
print("ok")
