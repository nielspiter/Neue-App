#!/usr/bin/env python3
"""Satz A der Paketlotse-Entwürfe. Erzeugt quellen/a/*.html (390x844, nur Inline-CSS/SVG, keine externen Dateien).

A1 = hell: Sandpapier + Petrol (Hauptfarbe) + Bernstein (Fristen), Karten mit Rand, Kacheln, ruhig.
A2 = dunkel: Graphit-Blau + Koralle (Hauptfarbe) + Mint (zugestellt/Geld zurück), dichte Zeilen, Segmente, kräftige Zahlen.
Beide weit weg von Gelb/Rot (DHL), Blau (Hermes) und den Farben des Leitbilds. Paketdienste nur als neutrale Text-Marken.
Grundsätze: keine Werbung, keine Live-Ortung, Termine heißen „erwartet“, Stand stammt vom Dienst oder vom Nutzer.
"""
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "quellen", "a")
os.makedirs(OUT, exist_ok=True)

PAL = {
    1: dict(bg="#F5F1EA", card="#FFFFFF", ink="#1F2A30", sub="#5E6B70", line="#E2DBD0", acc="#0F6A6E", accL="#DCEFEF",
            warn="#9A5B00", warnL="#FBEBCF", ok="#2F7D4A", okL="#DFF0E4", soft="#ECE6DC", bar="#FFFFFF", barT="#0F6A6E",
            barS="#7D888C", barB="#E2DBD0", plus="#0F6A6E", badge="#ECE6DC", badgeT="#1F2A30", cam="#0E1417"),
    2: dict(bg="#11161F", card="#1A2130", ink="#EEF1F6", sub="#9AA4B5", line="#2A3345", acc="#FF7A59", accL="#3A2620",
            warn="#FFC46B", warnL="#3A3022", ok="#5FD4A6", okL="#1C3A31", soft="#232B3C", bar="#232B3C", barT="#FF7A59",
            barS="#8892A6", barB="#323C52", plus="#FF7A59", badge="#2A3345", badgeT="#EEF1F6", cam="#05070A"),
}

I = {
    "box": '<path d="M3 7.5 12 3l9 4.5v9L12 21l-9-4.5z"/><path d="M3 7.5 12 12l9-4.5M12 12v9"/>',
    "pin": '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>',
    "ret": '<path d="M9 14 4 9l5-5"/><path d="M4 9h10.5a5.5 5.5 0 0 1 0 11H11"/>',
    "me": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "bell": '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 21h4"/>',
    "scan": '<path d="M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3"/><path d="M8 9v6M11 9v6M14 9v6M17 9v6"/>',
    "paste": '<rect x="6" y="4" width="12" height="17" rx="2"/><path d="M9 4V3h6v1"/><path d="M9 10h6M9 14h6"/>',
    "chev": '<path d="M9 6l6 6-6 6"/>',
    "back": '<path d="M15 6l-6 6 6 6"/>',
    "check": '<path d="M5 12l5 5 9-10"/>',
    "info": '<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.5"/>',
    "globe": '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
    "trash": '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/>',
    "export": '<path d="M12 15V3"/><path d="M8 7l4-4 4 4"/><path d="M5 13v7h14v-7"/>',
    "x": '<path d="M6 6l12 12M18 6L6 18"/>',
    "lock": '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    "phone": '<rect x="7" y="2.5" width="10" height="19" rx="2.5"/><path d="M11 18.5h2"/>',
    "noad": '<rect x="3" y="6" width="18" height="12" rx="2"/><path d="M4 4l16 16"/>',
    "nouser": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1.5-4 4.5-6 8-6 1.4 0 2.7.3 3.9.9"/><path d="M17 16l4 4M21 16l-4 4"/>',
    "clock": '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    "ext": '<path d="M14 4h6v6"/><path d="M20 4 11 13"/><path d="M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>',
    "edit": '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13 7l4 4"/>',
    "truck": '<path d="M2 6h11v10H2zM13 9h4l4 4v3h-8"/><circle cx="6" cy="17.5" r="2"/><circle cx="17" cy="17.5" r="2"/>',
    "home": '<path d="M4 11 12 4l8 7v9H4z"/><path d="M10 20v-5h4v5"/>',
    "euro": '<path d="M17 6.5A6.5 6.5 0 1 0 17 17.5"/><path d="M4 10h9M4 14h9"/>',
    "star": '<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/>',
    "lang": '<path d="M4 5h9M8.5 3v2M6 5c1 4 4 7 7 8M11 5c-1 4-4 7-7 8"/><path d="M13 21l4-9 4 9M14.5 18h5"/>',
    "search": '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>',
    "store": '<path d="M4 9h16l-1-5H5z"/><path d="M5 9v11h14V9"/><path d="M10 20v-6h4v6"/>',
    "qr": '<rect x="4" y="4" width="6" height="6"/><rect x="14" y="4" width="6" height="6"/><rect x="4" y="14" width="6" height="6"/><path d="M14 14h2v2h-2zM18 18h2v2h-2zM14 18h2M18 14h2"/>',
}


def svg(name, size=22, col="currentColor", sw=2):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{col}" stroke-width="{sw}" '
            f'stroke-linecap="round" stroke-linejoin="round">{I[name]}</svg>')


def css(P, v):
    rad = 18 if v == 1 else 14
    return f"""
body{{margin:0;background:#888}}
.ph{{width:390px;height:844px;overflow:hidden;position:relative;font-family:-apple-system,'SF Pro Text',system-ui,'Segoe UI',Roboto,sans-serif;
color:{P['ink']};background:{P['bg']};display:flex;flex-direction:column}}
.ph *{{box-sizing:border-box}}
.ph svg{{flex:none}}
.sb{{height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 26px;font-weight:600;font-size:15px;flex:none}}
.hd{{padding:2px 20px 10px;flex:none}}
.hd h1{{margin:0;font-size:{30 if v == 1 else 32}px;font-weight:{700 if v == 1 else 800};letter-spacing:-.01em}}
.hd .s{{color:{P['sub']};font-size:14px}}
.sc{{flex:1;overflow:hidden;padding:0 16px 110px;display:flex;flex-direction:column;gap:12px}}
.sc>*{{flex:none}}
.cd{{background:{P['card']};border-radius:{rad}px;padding:14px 16px;border:1px solid {P['line']}}}
.lb{{font-size:12px;font-weight:700;color:{P['sub']};letter-spacing:.06em;text-transform:uppercase;margin:4px 2px 0;display:flex;justify-content:space-between}}
.t{{font-size:16px;font-weight:600;margin:0}}
.m{{font-size:13px;color:{P['sub']};margin:2px 0 0}}
.btn{{display:flex;align-items:center;justify-content:center;gap:8px;height:52px;border-radius:{26 if v == 1 else 14}px;border:0;color:#fff;
font:700 17px -apple-system,system-ui,sans-serif;background:{P['acc']};width:100%}}
.btn.o{{background:transparent;color:{P['acc']};border:2px solid {P['acc']}}}
.chip{{display:inline-flex;align-items:center;gap:6px;height:32px;padding:0 12px;border-radius:16px;background:{P['card']};
border:1.5px solid {P['line']};font-size:13px;white-space:nowrap;font-weight:600}}
.chip.on{{background:{P['acc']};color:#fff;border-color:{P['acc']}}}
.row{{display:flex;align-items:center;gap:12px;min-height:52px}}
.row+.row{{border-top:1px solid {P['line']}}}
.f1{{flex:1;min-width:0}}
.bd{{display:inline-flex;align-items:center;justify-content:center;height:22px;padding:0 7px;border-radius:6px;background:{P['badge']};
color:{P['badgeT']};font-size:11px;font-weight:800;letter-spacing:.03em}}
.pill{{display:inline-flex;align-items:center;gap:5px;height:24px;padding:0 9px;border-radius:12px;font-size:12px;font-weight:700}}
.note{{font-size:12px;color:{P['sub']};text-align:center;line-height:1.4}}
.ell{{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}}
.fl{{position:absolute;left:16px;right:16px;bottom:26px;height:68px;border-radius:34px;background:{P['bar']};border:1px solid {P['barB']};
display:flex;align-items:center;justify-content:space-around;padding:0 6px;box-shadow:0 12px 30px rgba(10,20,30,{.16 if v == 1 else .5})}}
.ti{{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10px;font-weight:700;color:{P['barS']};width:64px}}
.ti.on{{color:{P['barT']}}}
.pl{{width:54px;height:54px;border-radius:{27 if v == 1 else 17}px;background:{P['plus']};display:flex;align-items:center;justify-content:center;
box-shadow:0 6px 16px rgba(0,0,0,.25);margin-top:-14px}}
.seg{{display:flex;background:{P['soft']};border-radius:12px;padding:3px;gap:3px}}
.seg span{{flex:1;text-align:center;font-size:13px;font-weight:700;padding:8px 0;border-radius:9px;color:{P['sub']}}}
.seg span.on{{background:{P['card']};color:{P['ink']};box-shadow:0 1px 3px rgba(0,0,0,.15)}}
.sheet{{position:absolute;left:0;right:0;bottom:0;background:{P['card']};border-radius:24px 24px 0 0;padding:10px 18px 30px;
box-shadow:0 -10px 30px rgba(0,0,0,.3)}}
.grab{{width:40px;height:5px;border-radius:3px;background:{P['line']};margin:0 auto 12px}}
.step{{display:flex;align-items:center;gap:8px;font-size:12px;color:{P['sub']};font-weight:700}}
.step b{{display:inline-flex;width:22px;height:22px;border-radius:11px;align-items:center;justify-content:center;background:{P['soft']};color:{P['ink']};font-size:12px}}
.step b.on{{background:{P['acc']};color:#fff}}
.tog{{width:51px;height:31px;border-radius:16px;background:{P['ok']};position:relative;flex:none}}
.tog::after{{content:"";position:absolute;right:2px;top:2px;width:27px;height:27px;border-radius:14px;background:#fff}}
.tog.off{{background:{P['line']}}}
.tog.off::after{{right:auto;left:2px}}
"""


def status(dark=False):
    return '<div class="sb"><span>9:41</span><span style="letter-spacing:2px">▂▄▆ ◉ ▭</span></div>'


TABS = [("box", "Sendungen"), ("pin", "Abholen"), None, ("ret", "Rücksendungen"), ("me", "Ich")]


def bar(P, active="box"):
    out = []
    for it in TABS:
        if it is None:
            out.append(f'<div class="pl">{svg("plus", 28, "#fff", 2.8)}</div>')
            continue
        k, t = it
        out.append(f'<div class="ti {"on" if k == active else ""}">{svg(k, 23)}{t}</div>')
    return f'<div class="fl">{"".join(out)}</div>'


def page(name, P, v, body, title):
    html = (f'<!doctype html>\n<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=390">'
            f'<title>Paketlotse · {title}</title><style>{css(P, v)}</style></head>\n'
            f'<body><div class="ph">{body}</div></body></html>\n')
    with open(os.path.join(OUT, name + ".html"), "w", encoding="utf-8") as f:
        f.write(html)


def badge(text):
    return f'<span class="bd">{text}</span>'


# Beispieldaten (Montag, 14. Dezember 2026)
SHIP = {
    "heute": [
        ("Winterstiefel", "Zalando", "DHL", "In Zustellung", "heute 9:12, Zustellbasis Köln-Ost", "erwartet heute"),
        ("Kaffeebohnen 1 kg", "Röstwerk Hansen", "DPD", "Unterwegs", "So 22:40, Depot Hürth", "erwartet heute 11–14 Uhr"),
    ],
    "unterwegs": [
        ("USB-C-Ladegerät", "Amazon", "Amazon", "Verschickt", "Sa 18:05, Versandzentrum", "erwartet Mi, 16. Dez."),
        ("Geschenk Oma", "Thalia", "Hermes", "Unterwegs", "So 06:31, Verteilzentrum Haldensleben", "erwartet Di–Mi"),
        ("Laufjacke", "OTTO", "GLS", "Angekündigt", "Fr 14:20, Daten übermittelt", "noch kein Termin"),
    ],
    "zugestellt": [
        ("Druckerpatronen", "Amazon", "DHL", "Zugestellt", "Sa 12:48, Nachbar (Nr. 14)", ""),
    ],
}


# ---------------------------------------------------------------- 1 Start
def start(v):
    P = PAL[v]
    stcol = {"In Zustellung": (P["acc"], P["accL"]), "Unterwegs": (P["sub"], P["soft"]), "Verschickt": (P["sub"], P["soft"]),
             "Angekündigt": (P["warn"], P["warnL"]), "Zugestellt": (P["ok"], P["okL"])}
    if v == 1:
        def tile(s, big=False):
            name, shop, svc, st, last, exp = s
            c, bgc = stcol[st]
            exp_html = (f'<div style="display:flex;align-items:center;gap:6px;margin-top:8px;font-size:13px;font-weight:700;color:{P["acc"]}">'
                        f'{svg("clock", 15, P["acc"])}{exp}</div>') if exp else ""
            return f'''<div class="cd" style="padding:12px 14px{';border-left:4px solid ' + P['acc'] if big else ''}">
<div style="display:flex;align-items:center;gap:8px">{badge(svc)}<span class="m ell" style="margin:0;flex:1">{shop}</span>
<span class="pill" style="background:{bgc};color:{c}">{st}</span></div>
<p class="t" style="margin-top:8px;font-size:17px">{name}</p><p class="m ell">{last}</p>{exp_html}</div>'''
        sec = lambda t, n: f'<div class="lb"><span>{t}</span><span>{n}</span></div>'
        body = (f'{status()}<div class="hd"><div class="s">Montag, 14. Dezember</div><h1>Sendungen</h1></div>'
                f'<div class="sc">'
                f'<div style="display:flex;gap:8px"><span class="chip on">Alle 6</span><span class="chip">Abholen 1</span><span class="chip">Rücksendungen 2</span></div>'
                f'{sec("Heute erwartet", "2")}{"".join(tile(s, True) for s in SHIP["heute"])}'
                f'{sec("Unterwegs", "3")}{"".join(tile(s) for s in SHIP["unterwegs"][:2])}'
                f'{sec("Zugestellt", "1")}{tile(SHIP["zugestellt"][0])}'
                f'</div>{bar(P)}')
    else:
        def row(s):
            name, shop, svc, st, last, exp = s
            c, _ = stcol[st]
            right = exp.replace("erwartet ", "") if exp else "zugestellt"
            return f'''<div class="row" style="min-height:64px">
<div style="width:44px;height:44px;border-radius:12px;background:{P['soft']};display:flex;align-items:center;justify-content:center;font-size:10px;font-weight:800">{svc}</div>
<div class="f1"><p class="t ell">{name}</p><p class="m ell"><b style="color:{c}">● {st}</b> · {last.split(", ")[0]}</p></div>
<div style="text-align:right;font-size:12px;color:{P['sub']};width:78px;line-height:1.25">{'erwartet<br>' if exp and exp != 'noch kein Termin' else ''}<b style="color:{P['ink']}">{right}</b></div></div>'''
        def grp(t, items, col):
            return (f'<div class="lb"><span><b style="color:{col}">■</b> {t}</span><span>{len(items)}</span></div>'
                    f'<div class="cd" style="padding:0 14px">{"".join(row(s) for s in items)}</div>')
        hero = f'''<div style="display:flex;gap:8px">
<div class="cd" style="flex:1;padding:12px"><div style="font-size:30px;font-weight:800;color:{P['acc']}">2</div><div class="m" style="margin:0">heute erwartet</div></div>
<div class="cd" style="flex:1;padding:12px"><div style="font-size:30px;font-weight:800">1</div><div class="m" style="margin:0">abholen bis Fr</div></div>
<div class="cd" style="flex:1;padding:12px"><div style="font-size:30px;font-weight:800;color:{P['ok']}">84,90</div><div class="m" style="margin:0">€ noch offen</div></div></div>'''
        body = (f'{status()}<div class="hd"><div class="s">Mo, 14. Dez. · 6 Sendungen</div><h1>Sendungen</h1></div>'
                f'<div class="sc" style="gap:10px">{hero}'
                f'{grp("Heute erwartet", SHIP["heute"], P["acc"])}'
                f'{grp("Unterwegs", SHIP["unterwegs"], P["warn"])}'
                f'{grp("Zugestellt", SHIP["zugestellt"], P["ok"])}'
                f'</div>{bar(P)}')
    page(f"Start-A{v}", P, v, body, "Sendungen")


# ---------------------------------------------------------------- 2 Hinzufügen
def frame_cam(P, h=330):
    c = P["acc"]
    lines = "".join(f'<rect x="{x}" y="0" width="{w}" height="58" fill="#111"/>'
                    for x, w in [(0, 3), (5, 1), (8, 2), (12, 4), (18, 1), (21, 3), (26, 1), (29, 2), (33, 4), (39, 1), (42, 2),
                                 (46, 3), (51, 1), (54, 4), (60, 2), (64, 1), (67, 3), (72, 1), (75, 2), (79, 4), (85, 1), (88, 3),
                                 (93, 2), (97, 1), (100, 4), (106, 2), (110, 1), (113, 3), (118, 2), (122, 1), (125, 3), (130, 2)])
    label = f'''<svg width="210" height="120" viewBox="0 0 210 120" style="transform:rotate(-3deg)">
<rect width="210" height="120" rx="6" fill="#F4F1EA"/><rect x="10" y="10" width="80" height="8" fill="#BBB"/><rect x="10" y="24" width="120" height="6" fill="#CCC"/>
<g transform="translate(38,38)">{lines}</g><text x="105" y="112" font-size="10" text-anchor="middle" fill="#333" font-family="monospace">00340434 1612 3456 7890</text></svg>'''
    corner = lambda tr: f'<path d="M0 26V6a6 6 0 0 1 6-6h20" transform="{tr}" fill="none" stroke="{c}" stroke-width="5" stroke-linecap="round"/>'
    return f'''<div style="position:relative;height:{h}px;border-radius:22px;overflow:hidden;background:radial-gradient(circle at 50% 45%,#3A3F44,{P['cam']})">
<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center">{label}</div>
<svg width="270" height="150" viewBox="0 0 270 150" style="position:absolute;left:calc(50% - 135px);top:calc(50% - 75px)">
{corner("translate(3,3)")}{corner("translate(267,3) scale(-1,1)")}{corner("translate(3,147) scale(1,-1)")}{corner("translate(267,147) scale(-1,-1)")}
<line x1="20" y1="75" x2="250" y2="75" stroke="{c}" stroke-width="2" opacity=".8"/></svg>
<div style="position:absolute;left:0;right:0;bottom:14px;text-align:center;color:#fff;font-size:12px;font-weight:600">Strichcode in den Rahmen · Bild bleibt auf dem iPhone</div></div>'''


def add(v):
    P = PAL[v]
    steps = f'''<div style="display:flex;gap:14px;justify-content:center"><span class="step"><b class="on">1</b>Nummer</span>
<span class="step"><b class="on">2</b>Dienst</span><span class="step"><b>3</b>Speichern</span></div>'''
    detect = f'''<div class="cd" style="display:flex;align-items:center;gap:12px;border:2px solid {P['ok']};background:{P['okL']}">
<div style="width:36px;height:36px;border-radius:18px;background:{P['ok']};display:flex;align-items:center;justify-content:center">{svg("check", 20, "#fff", 3)}</div>
<div class="f1"><p class="t">DHL erkannt</p><p class="m" style="font-family:ui-monospace,Menlo,monospace">00340434 1612 3456 7890</p></div>
<span style="color:{P['acc']};font-weight:700;font-size:15px">Ändern</span></div>'''
    name = f'''<div class="cd" style="padding:10px 14px"><div class="m" style="margin:0 0 4px">Name (freiwillig)</div>
<div style="font-size:17px;font-weight:600">Winterstiefel<span style="display:inline-block;width:2px;height:19px;background:{P['acc']};vertical-align:-3px;margin-left:1px"></span></div>
<div style="display:flex;gap:6px;margin-top:10px"><span class="chip">Zalando</span><span class="chip">Amazon</span><span class="chip">Geschenk</span></div></div>'''
    if v == 1:
        body = f'''{status()}<div style="display:flex;align-items:center;justify-content:space-between;padding:4px 18px 10px">{svg("x", 24, P['sub'])}
<div style="font-weight:700;font-size:17px">Sendung hinzufügen</div><span style="width:24px"></span></div>
<div class="sc" style="padding-bottom:20px">{steps}{frame_cam(P, 300)}
<div style="display:flex;gap:10px"><div class="btn o" style="flex:1;height:46px;font-size:15px">{svg("paste", 19, P['acc'])} Einfügen</div>
<div class="btn o" style="flex:1;height:46px;font-size:15px">{svg("edit", 19, P['acc'])} Eintippen</div></div>
{detect}{name}<div class="btn">{svg("check", 20, "#fff", 2.6)} Speichern</div>
<div class="note">höchstens 3 Tipps: Scannen oder Einfügen · Dienst prüfen · Speichern</div></div>'''
    else:
        sheet = f'''<div class="sheet"><div class="grab"></div>
<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px">{steps}<span class="m" style="margin:0">2 von 3</span></div>
<div style="display:flex;flex-direction:column;gap:10px">{detect}{name}
<div style="display:flex;gap:6px;flex-wrap:wrap;font-size:12px;color:{P['sub']}">Nicht DHL? {"".join(f'<span class="chip" style="height:26px;font-size:12px">{d}</span>' for d in ["Deutsche Post", "DPD", "Hermes", "Weitere …"])}</div>
<div class="btn">Speichern</div></div></div>'''
        clip = f'''<div style="position:absolute;top:56px;left:16px;right:16px;background:rgba(26,33,48,.92);border:1px solid {P['line']};border-radius:14px;padding:10px 12px;display:flex;align-items:center;gap:10px;color:{P['ink']}">
{svg("paste", 22, P['acc'])}<div class="f1"><div style="font-size:13px;font-weight:700">Nummer in der Zwischenablage</div><div class="m" style="margin:0;font-size:12px">1 Sendungsnummer gefunden · statt Scannen</div></div>
<span style="color:{P['acc']};font-weight:700;font-size:14px">Einfügen</span></div>'''
        body = f'''<div style="position:absolute;inset:0;background:{P['cam']}"></div>
<div style="position:relative;color:#fff">{status()}</div>
<div style="position:absolute;top:120px;left:16px;right:16px">{frame_cam(P, 280)}</div>{clip}
<div style="position:absolute;top:44px;right:18px"></div>{sheet}'''
    page(f"Hinzufuegen-A{v}", P, v, body, "Sendung hinzufügen")


# ---------------------------------------------------------------- 3 Leiste
def leiste(v):
    P = PAL[v]
    def big_bar(active, y):
        return f'<div style="position:relative;height:96px;margin:0 -16px">{bar(P, active).replace("bottom:26px", "bottom:14px")}</div>'
    if v == 1:
        expl = "".join(f'''<div class="row">{svg(k, 22, P['acc'])}<div class="f1"><p class="t">{t}</p><p class="m">{d}</p></div></div>'''
                       for k, t, d in [("box", "Sendungen", "Was heute kommt, was unterwegs ist, was da ist"),
                                       ("pin", "Abholen", "Abholcode, Packstation oder Filiale, Frist"),
                                       ("plus", "＋ in der Mitte", "Scannen oder einfügen, immer mit einem Tipp erreichbar"),
                                       ("ret", "Rücksendungen", "Fristen und Geld, das noch zurückkommt"),
                                       ("me", "Ich", "Plus, Erinnerungen, Datenblatt, Sichern")])
        body = (f'{status()}<div class="hd"><div class="s">Aufbau</div><h1>Menüleiste</h1></div>'
                f'<div class="sc"><div class="cd" style="padding:2px 16px">{expl}</div>'
                f'<div class="lb"><span>Zustand: Sendungen aktiv</span></div>{big_bar("box", 0)}'
                f'<div class="lb"><span>Zustand: Abholen aktiv</span></div>{big_bar("pin", 0)}'
                f'</div>{bar(P, "box")}')
    else:
        # Inhalt im Hintergrund unscharf, Leiste schwebt darüber
        rows = "".join(f'<div class="cd" style="height:72px;opacity:.55"></div>' for _ in range(6))
        callouts = f'''<div style="position:absolute;left:16px;right:16px;bottom:120px;display:flex;flex-direction:column;gap:8px">
<div class="cd" style="background:{P['soft']}"><p class="t">Schwebende Leiste</p><p class="m">Fünf Plätze, das ＋ in der Mitte hebt sich ab. Zähler zeigen, was ansteht – nie Werbung.</p></div>
<div style="display:flex;justify-content:space-around;font-size:11px;color:{P['sub']};font-weight:700;text-align:center">
<span style="width:64px">6 Pakete</span><span style="width:64px;color:{P['warn']}">1 · bis Fr</span><span style="width:54px;color:{P['acc']}">neu</span><span style="width:64px;color:{P['ok']}">2 offen</span><span style="width:64px">&nbsp;</span></div>
<div style="display:flex;justify-content:space-around">{"".join(f'<svg width="64" height="14"><path d="M32 0v14" stroke="{P["line"]}" stroke-width="2"/></svg>' for _ in range(5))}</div></div>'''
        dot = lambda x, n, c: f'<div style="position:absolute;bottom:72px;left:{x}px;min-width:18px;height:18px;border-radius:9px;background:{c};color:#11161F;font-size:11px;font-weight:800;display:flex;align-items:center;justify-content:center;padding:0 5px;z-index:3">{n}</div>'
        body = (f'{status()}<div class="hd"><div class="s">Aufbau</div><h1>Menüleiste</h1></div>'
                f'<div class="sc" style="filter:blur(1.5px)">{rows}</div>{callouts}'
                f'{dot(122, "1", P["warn"])}{dot(282, "2", P["ok"])}{bar(P, "pin")}')
    page(f"Leiste-A{v}", P, v, body, "Menüleiste")


# ---------------------------------------------------------------- 4 Detail
EVENTS = [
    ("Heute, 9:12", "In Zustellung", "Zustellbasis Köln-Ost", "Dienst"),
    ("So, 13. Dez., 23:58", "Im Zielpaketzentrum bearbeitet", "Paketzentrum Köln", "Dienst"),
    ("Sa, 12. Dez., 16:20", "Unterwegs", "eingetragen von dir", "Du"),
    ("Fr, 11. Dez., 19:03", "Vom Versender übergeben", "Paketzentrum Erfurt", "Dienst"),
    ("Fr, 11. Dez., 08:41", "Daten übermittelt", "Zalando", "Dienst"),
]


def detail(v):
    P = PAL[v]
    def timeline():
        out = []
        for i, (when, what, where, src) in enumerate(EVENTS):
            first = i == 0
            last = i == len(EVENTS) - 1
            col = P["acc"] if first else P["line"]
            dotc = P["acc"] if first else (P["sub"] if src == "Dienst" else P["warn"])
            line = "" if last else f'<div style="position:absolute;left:10px;top:22px;bottom:-4px;width:2px;background:{P["line"]}"></div>'
            src_tag = (f'<span class="pill" style="background:{P["warnL"]};color:{P["warn"]};height:20px;font-size:11px">von dir</span>'
                       if src == "Du" else "")
            out.append(f'''<div style="position:relative;display:flex;gap:14px;padding-bottom:14px">{line}
<div style="width:22px;flex:none;display:flex;justify-content:center;padding-top:3px"><div style="width:{16 if first else 12}px;height:{16 if first else 12}px;border-radius:50%;background:{dotc};{'box-shadow:0 0 0 5px ' + P['accL'] if first else ''}"></div></div>
<div class="f1"><p class="t" style="font-size:{16 if first else 15}px;{'color:' + P['acc'] if first else ''}">{what} {src_tag}</p><p class="m">{when} · {where}</p></div></div>''')
        return "".join(out)
    src_note = f'''<div style="display:flex;gap:10px;align-items:flex-start;font-size:12px;color:{P['sub']};line-height:1.4">{svg("info", 18, P['sub'])}
<span>Stand vom Paketdienst DHL, zuletzt abgefragt heute 9:20. Ein Eintrag stammt von dir. Keine Live-Ortung – der Ort ist die letzte Meldung des Dienstes.</span></div>'''
    quick = "".join(f'<span class="chip{" on" if s == "In Zustellung" else ""}">{s}</span>' for s in
                    ["Unterwegs", "In Zustellung", "Abholbereit", "Zugestellt", "Problem"])
    if v == 1:
        head = f'''<div class="cd" style="background:{P['acc']};color:#fff;border:0;padding:18px">
<div style="display:flex;gap:8px;align-items:center"><span class="bd" style="background:rgba(255,255,255,.2);color:#fff">DHL</span><span style="opacity:.85;font-size:13px">Zalando · 00340434 1612 3456 7890</span></div>
<div style="font-size:26px;font-weight:800;margin:10px 0 2px">In Zustellung</div>
<div style="font-size:15px;opacity:.9">erwartet heute · laut DHL</div></div>'''
        body = f'''{status()}<div style="display:flex;align-items:center;justify-content:space-between;padding:0 16px 8px">
<span style="display:flex;align-items:center;color:{P['acc']};font-weight:600">{svg("back", 24, P['acc'])}Sendungen</span>{svg("bell", 22, P['acc'])}</div>
<div class="hd" style="padding-top:0"><h1 style="font-size:28px">Winterstiefel</h1></div>
<div class="sc" style="padding-bottom:24px">{head}
<div class="cd" style="padding:16px 14px 2px">{timeline()}</div>
<div class="cd" style="padding:12px 14px"><p class="t" style="font-size:14px">Stand eintragen</p><div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:8px">{quick}</div></div>
<div class="btn">{svg("ext", 19, "#fff")} Beim Paketdienst ansehen</div>{src_note}</div>'''
    else:
        head = f'''<div style="display:flex;align-items:flex-end;justify-content:space-between">
<div><div class="m" style="margin:0">Winterstiefel · Zalando</div><div style="font-size:30px;font-weight:800;color:{P['acc']};line-height:1.15">In Zustellung</div>
<div style="font-size:14px;color:{P['ink']}">erwartet <b>heute</b> · laut DHL</div></div>
<div style="width:52px;height:52px;border-radius:14px;background:{P['soft']};display:flex;align-items:center;justify-content:center;font-weight:800;font-size:12px">DHL</div></div>
<div style="display:flex;gap:4px">{"".join(f'<div style="flex:1;height:6px;border-radius:3px;background:{P["acc"] if i < 3 else P["soft"]}"></div>' for i in range(4))}</div>
<div style="display:flex;justify-content:space-between;font-size:11px;color:{P['sub']};margin-top:-6px"><span>Angekündigt</span><span>Unterwegs</span><span>Zustellung</span><span>Da</span></div>'''
        body = f'''{status()}<div style="display:flex;align-items:center;justify-content:space-between;padding:0 16px 10px">
{svg("back", 26, P['ink'])}<span class="m" style="margin:0;font-family:ui-monospace,Menlo,monospace">0034 0434 1612 3456 7890</span>{svg("edit", 20, P['ink'])}</div>
<div class="sc" style="padding-bottom:24px;gap:14px">{head}
<div style="display:flex;gap:8px"><div class="btn" style="flex:2.2;height:48px;font-size:14px;white-space:nowrap">{svg("ext", 18, "#fff")} Beim Paketdienst ansehen</div>
<div class="btn o" style="flex:1;height:48px;font-size:14px">{svg("edit", 18, P['acc'])} Stand</div></div>
<div class="lb"><span>Verlauf</span><span>5 Meldungen</span></div><div style="padding:0 4px">{timeline()}</div>
<div class="cd" style="background:{P['soft']};border:0">{src_note}</div></div>'''
    page(f"Detail-A{v}", P, v, body, "Sendung")


# ---------------------------------------------------------------- 5 Abholen
def fake_qr(size, col, bg):
    import random
    rnd = random.Random(7)
    n = 21
    c = size / n
    cells = []
    for y in range(n):
        for x in range(n):
            finder = (x < 7 and y < 7) or (x > 13 and y < 7) or (x < 7 and y > 13)
            if finder:
                continue
            if rnd.random() < .48:
                cells.append(f'<rect x="{x * c:.1f}" y="{y * c:.1f}" width="{c:.1f}" height="{c:.1f}"/>')
    def fnd(x, y):
        return (f'<rect x="{x * c + c / 2:.1f}" y="{y * c + c / 2:.1f}" width="{6 * c:.1f}" height="{6 * c:.1f}" fill="none" stroke="{col}" stroke-width="{c:.1f}"/>'
                f'<rect x="{(x + 2) * c:.1f}" y="{(y + 2) * c:.1f}" width="{3 * c:.1f}" height="{3 * c:.1f}"/>')
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 {size} {size}" style="background:{bg}"><g fill="{col}">'
            f'{"".join(cells)}{fnd(0, 0)}{fnd(14, 0)}{fnd(0, 14)}</g></svg>')


def pickup(v):
    P = PAL[v]
    if v == 1:
        code = f'''<div class="cd" style="text-align:center;padding:20px 16px">
<div style="display:flex;justify-content:center;gap:8px;align-items:center">{badge("DHL")}<span class="m" style="margin:0">Handyhülle · eBay</span></div>
<div class="m" style="margin-top:14px">Abholcode zum Vorzeigen</div>
<div style="font-size:54px;font-weight:800;letter-spacing:.12em;font-family:ui-monospace,Menlo,monospace;margin:4px 0;color:{P['ink']}">483 921</div>
<div style="display:flex;justify-content:center;margin:8px 0 4px">{fake_qr(132, P['ink'], '#fff')}</div>
<div class="note">Bildschirm wird beim Öffnen heller</div></div>'''
        place = f'''<div class="cd" style="padding:2px 16px">
<div class="row">{svg("store", 22, P['acc'])}<div class="f1"><p class="t">Packstation 157</p><p class="m">Venloer Str. 389, 50825 Köln · rund um die Uhr</p></div>{svg("chev", 18, P['sub'])}</div>
<div class="row">{svg("clock", 22, P['warn'])}<div class="f1"><p class="t">Abholen bis Fr, 18. Dez.</p><p class="m">noch 4 Tage · danach geht es zurück</p></div></div>
<div class="row">{svg("bell", 22, P['acc'])}<div class="f1"><p class="t">Erinnerung</p><p class="m">Do, 17. Dez., 18:00</p></div><div class="tog"></div></div></div>'''
        more = f'''<div class="lb"><span>Auch abholbereit</span></div><div class="cd" style="display:flex;align-items:center;gap:12px;padding:12px 14px">
{badge("Hermes")}<div class="f1"><p class="t">Bücher</p><p class="m">Paketshop Kiosk am Ring · bis Mi, 23. Dez.</p></div>{svg("chev", 18, P['sub'])}</div>'''
        body = (f'{status()}<div class="hd"><div class="s">1 Paket wartet</div><h1>Abholen</h1></div>'
                f'<div class="sc">{code}{place}{more}</div>{bar(P, "pin")}')
    else:
        seg = '<div class="seg"><span class="on">Handyhülle</span><span>Bücher</span></div>'
        code = f'''<div style="background:#FFFFFF;color:#11161F;border-radius:20px;padding:18px 16px;text-align:center">
<div style="font-size:12px;font-weight:800;letter-spacing:.1em;color:#555">ABHOLCODE · DHL PACKSTATION</div>
<div style="display:flex;justify-content:center;gap:6px;margin:12px 0">{"".join(f'<div style="width:44px;height:62px;border-radius:10px;background:#F0F2F6;display:flex;align-items:center;justify-content:center;font-size:36px;font-weight:800;font-family:ui-monospace,Menlo,monospace">{d}</div>' for d in "483921")}</div>
<div style="display:flex;justify-content:center">{fake_qr(110, '#11161F', '#fff')}</div></div>'''
        dl = f'''<div class="cd" style="border:2px solid {P['warn']};display:flex;align-items:center;gap:14px">
<div style="text-align:center;width:58px"><div style="font-size:34px;font-weight:800;color:{P['warn']};line-height:1">4</div><div class="m" style="margin:0">Tage</div></div>
<div class="f1"><p class="t">bis Fr, 18. Dez.</p><p class="m">Erinnerung Do 18:00 · danach Rücksendung an den Verkäufer</p></div>{svg("bell", 22, P['warn'])}</div>'''
        place = f'''<div class="cd" style="display:flex;gap:12px;align-items:center">
<div style="width:44px;height:44px;border-radius:12px;background:{P['soft']};display:flex;align-items:center;justify-content:center">{svg("store", 22, P['acc'])}</div>
<div class="f1"><p class="t">Packstation 157</p><p class="m">Venloer Str. 389, Köln · 24 Std.</p></div><span style="color:{P['acc']};font-weight:700;font-size:14px">Karte</span></div>'''
        body = (f'{status()}<div class="hd"><h1>Abholen</h1></div>'
                f'<div class="sc">{seg}{code}{dl}{place}'
                f'<div class="btn o" style="height:46px">{svg("check", 19, P["acc"], 2.6)} Abgeholt</div></div>{bar(P, "pin")}')
    page(f"Abholen-A{v}", P, v, body, "Abholen")


# ---------------------------------------------------------------- 6 Rücksendungen
RET = [
    ("Sneaker Gr. 43", "Zalando", "DHL", "abgeschickt Mo, 7. Dez.", "Erstattung erwartet bis Mo, 21. Dez.", "59,95 €", "sent", 0.55),
    ("Bluetooth-Box", "Amazon", "Hermes", "abgeschickt Fr, 11. Dez.", "Erstattung erwartet bis Fr, 25. Dez.", "24,95 €", "sent", 0.25),
    ("Pullover", "H&M", "—", "noch nicht abgeschickt", "Rücksendefrist bis Sa, 19. Dez.", "29,99 €", "due", 0.0),
    ("Kopfhörer", "MediaMarkt", "DPD", "abgeschickt Di, 24. Nov.", "erstattet am Do, 3. Dez.", "79,00 €", "done", 1.0),
]


def returns(v):
    P = PAL[v]
    def item(r):
        name, shop, svc, sent, exp, amt, st, prog = r
        col = {"sent": P["acc"], "due": P["warn"], "done": P["ok"]}[st]
        lab = {"sent": "Geld unterwegs", "due": "Frist läuft", "done": "Erstattet"}[st]
        lbg = {"sent": P["accL"], "due": P["warnL"], "done": P["okL"]}[st]
        if v == 1:
            return f'''<div class="cd" style="padding:12px 14px{';opacity:.7' if st == 'done' else ''}">
<div style="display:flex;align-items:center;gap:8px"><p class="t f1 ell">{name}</p><span style="font-size:17px;font-weight:800">{amt}</span></div>
<div style="display:flex;align-items:center;gap:6px;margin-top:4px"><span class="m" style="margin:0">{shop}</span>{badge(svc) if svc != '—' else ''}<span style="flex:1"></span><span class="pill" style="background:{lbg};color:{col}">{lab}</span></div>
<div style="height:6px;border-radius:3px;background:{P['soft']};margin:10px 0 8px"><div style="width:{max(prog, .04) * 100:.0f}%;height:6px;border-radius:3px;background:{col}"></div></div>
<div style="display:flex;justify-content:space-between;font-size:12px;color:{P['sub']}"><span>{sent}</span><span>{exp.split(' bis ')[0] if ' bis ' in exp else exp.split(' am ')[0]}</span></div>
<div style="text-align:right;font-size:13px;color:{col};font-weight:700">{'bis ' + exp.split(' bis ')[-1] if ' bis ' in exp else 'am ' + exp.split(' am ')[-1]}</div></div>'''
        steps = ["Frist", "Abgeschickt", "Angekommen", "Geld da"]
        k = {"due": 0, "sent": 1, "done": 3}[st]
        track = "".join(f'<div style="flex:1;display:flex;flex-direction:column;gap:4px"><div style="height:5px;border-radius:3px;background:{col if i <= k else P["soft"]}"></div>'
                        f'<span style="font-size:10px;color:{P["ink"] if i <= k else P["sub"]};font-weight:700">{s}</span></div>' for i, s in enumerate(steps))
        return f'''<div class="row" style="flex-direction:column;align-items:stretch;gap:8px;padding:12px 0">
<div style="display:flex;align-items:baseline;gap:8px"><p class="t f1 ell">{name} <span class="m" style="font-weight:400">· {shop}</span></p><span style="font-size:18px;font-weight:800;color:{col}">{amt}</span></div>
<div style="display:flex;gap:4px">{track}</div>
<div style="display:flex;flex-direction:column;gap:2px;font-size:12px;color:{P['sub']}"><span>{sent}</span><span style="color:{P['ink']};font-weight:600">{exp}</span></div></div>'''
    if v == 1:
        sumc = f'''<div class="cd" style="background:{P['acc']};color:#fff;border:0;padding:18px">
<div style="font-size:14px;opacity:.85">Noch offen</div><div style="font-size:40px;font-weight:800;line-height:1.1">84,90 €</div>
<div style="font-size:13px;opacity:.85;margin-top:4px">aus 2 Rücksendungen · 1 Frist läuft (29,99 €)</div></div>'''
        body = (f'{status()}<div class="hd"><div class="s">Rücksende-Wächter</div><h1>Rücksendungen</h1></div>'
                f'<div class="sc" style="gap:10px">{sumc}<div class="lb"><span>Offen</span><span>3</span></div>'
                f'{"".join(item(r) for r in RET[:3])}<div class="lb"><span>Erledigt</span></div>{item(RET[3])}</div>{bar(P, "ret")}')
    else:
        sumc = f'''<div style="display:flex;align-items:flex-end;justify-content:space-between">
<div><div class="m" style="margin:0">Noch offen</div><div style="font-size:46px;font-weight:800;color:{P['ok']};line-height:1">84,90 €</div></div>
<div style="text-align:right;font-size:12px;color:{P['sub']};line-height:1.5">2 Erstattungen<br><b style="color:{P['warn']}">1 Frist · Sa, 19. Dez.</b></div></div>'''
        seg = '<div class="seg"><span class="on">Offen 3</span><span>Erledigt 7</span></div>'
        body = (f'{status()}<div class="hd"><h1>Rücksendungen</h1></div>'
                f'<div class="sc">{sumc}{seg}<div class="cd" style="padding:0 14px">{"".join(item(r) for r in RET[:3])}</div>'
                f'<div class="note">Erinnerung, wenn die Erstattung bis zum erwarteten Tag nicht eingetragen ist.</div></div>{bar(P, "ret")}')
    page(f"Ruecksendungen-A{v}", P, v, body, "Rücksendungen")


# ---------------------------------------------------------------- 7 Profil
def profile(v):
    P = PAL[v]
    plus = f'''<div class="cd" style="{'background:' + P['accL'] + ';border-color:' + P['acc'] if v == 1 else 'border:1.5px solid ' + P['acc']}">
<div style="display:flex;align-items:center;gap:10px">{svg("star", 22, P['acc'])}<p class="t f1">Paketlotse Plus</p><span class="pill" style="background:{P['acc']};color:#fff">aktiv</span></div>
<p class="m" style="margin-top:6px">Jahresabo 9,99 € · verlängert sich am 14. Dez. 2027 · kündbar in den iPhone-Einstellungen</p></div>'''
    def r(icon, t, sub, right=None, col=None):
        right = right if right is not None else svg("chev", 18, P["sub"])
        return f'<div class="row">{svg(icon, 22, col or P["acc"])}<div class="f1"><p class="t">{t}</p>{f"<p class=m>{sub}</p>" if sub else ""}</div>{right}</div>'
    general = (r("lang", "Sprache", "Deutsch", None) +
               r("bell", "Liefertag", "Morgens 8:00", '<div class="tog"></div>') +
               r("clock", "Abhol- und Rücksendefristen", "1 Tag vorher, 18:00", '<div class="tog"></div>') +
               r("euro", "Erstattung prüfen", "am erwarteten Tag", '<div class="tog"></div>'))
    data = f'''<div class="cd" style="padding:14px 16px">
<div style="display:flex;align-items:center;gap:10px">{svg("lock", 22, P['ok'])}<p class="t">Datenblatt</p></div>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px;font-size:12px;line-height:1.45">
<div style="background:{P['okL']};border-radius:12px;padding:10px"><b style="color:{P['ok']}">Bleibt auf dem iPhone</b><br>Namen, Beträge, Notizen, Abholcodes, Kamerabild</div>
<div style="background:{P['soft']};border-radius:12px;padding:10px"><b>Geht zur Abfrage</b><br>nur Nummer + Dienst, wird dort nicht gespeichert</div></div>
<p class="m" style="margin-top:8px">Kein Konto · keine Werbung · kein Postfach-Zugriff</p></div>'''
    safe = (r("export", "Sichern", "Alle Sendungen als Datei exportieren") +
            r("trash", "Alles löschen", "Entfernt alle Daten von diesem iPhone", "", "#D0483C"))
    if v == 1:
        body = (f'{status()}<div class="hd"><h1>Ich</h1></div><div class="sc" style="gap:10px">{plus}'
                f'<div class="lb"><span>Allgemein</span></div><div class="cd" style="padding:0 16px">{general}</div>'
                f'{data}<div class="cd" style="padding:0 16px">{safe}</div></div>{bar(P, "me")}')
    else:
        body = (f'{status()}<div class="hd"><h1>Ich</h1></div><div class="sc" style="gap:10px">{data}{plus}'
                f'<div class="cd" style="padding:0 14px">{general}</div><div class="cd" style="padding:0 14px">{safe}</div>'
                f'</div>{bar(P, "me")}')
    page(f"Profil-A{v}", P, v, body, "Ich")


# ---------------------------------------------------------------- 8 Gesamtbild / Begrüßung
def logo(P, size=96, v=1):
    a = P["acc"]
    return f'''<svg width="{size}" height="{size}" viewBox="0 0 96 96">
<rect width="96" height="96" rx="24" fill="{a}"/>
<circle cx="48" cy="48" r="26" fill="none" stroke="#fff" stroke-width="4"/>
<path d="M48 18v8M48 70v8M18 48h8M70 48h8" stroke="#fff" stroke-width="4" stroke-linecap="round"/>
<path d="M48 34l9 20-9-5-9 5z" fill="#fff"/></svg>'''


def welcome(v):
    P = PAL[v]
    prom = [("nouser", "Kein Konto", "Sofort loslegen, ohne Anmeldung."),
            ("noad", "Keine Werbung", "Auch nicht in der Gratis-Fassung."),
            ("phone", "Daten auf dem iPhone", "Zur Abfrage gehen nur Nummer und Dienst.")]
    if v == 1:
        items = "".join(f'''<div class="row">{f'<div style="width:42px;height:42px;border-radius:14px;background:{P["accL"]};display:flex;align-items:center;justify-content:center">{svg(k, 22, P["acc"])}</div>'}
<div class="f1"><p class="t">{t}</p><p class="m">{d}</p></div></div>''' for k, t, d in prom)
        body = f'''{status()}<div class="sc" style="padding:30px 24px 30px;gap:18px;align-items:stretch">
<div style="display:flex;justify-content:center;margin-top:20px">{logo(P)}</div>
<div style="text-align:center"><div class="m" style="font-size:15px">Willkommen bei</div><div style="font-size:34px;font-weight:800">Paketlotse</div>
<p class="m" style="font-size:15px;margin-top:8px;line-height:1.4">Alle Pakete in einer Liste: was heute kommt, was du abholen musst und welches Geld aus Rücksendungen noch aussteht.</p></div>
<div class="cd" style="padding:2px 16px">{items}</div>
<div class="cd" style="padding:12px 16px"><div class="m" style="margin:0 0 4px">Wie dürfen wir dich nennen? (freiwillig)</div><div style="font-size:17px;font-weight:600">Niels</div></div>
<div style="flex:1"></div><div class="btn">Los geht’s</div><div class="note">Gratis bis 5 offene Sendungen · Plus 9,99 € im Jahr oder 1,99 € im Monat</div></div>'''
    else:
        items = "".join(f'''<div style="display:flex;gap:14px;align-items:flex-start"><div style="font-size:30px;font-weight:800;color:{P['acc']};width:26px;line-height:1">{i + 1}</div>
<div class="f1"><p class="t" style="font-size:18px">{t}</p><p class="m" style="font-size:14px">{d}</p></div>{svg(k, 24, P['sub'])}</div>''' for i, (k, t, d) in enumerate(prom))
        demo = f'''<div style="display:flex;gap:6px;transform:rotate(-4deg);margin:10px -10px 0">
{"".join(f'<div class="cd" style="flex:1;padding:10px;background:{P["soft"]}"><span class="bd">{s}</span><div style="font-weight:700;font-size:13px;margin-top:6px">{n}</div><div style="font-size:11px;color:{c};font-weight:700">{t}</div></div>' for s, n, t, c in [("DHL", "Winterstiefel", "erwartet heute", P["acc"]), ("DPD", "Kaffee", "erwartet heute", P["acc"]), ("DHL", "Handyhülle", "abholen bis Fr", P["warn"])])}</div>'''
        body = f'''{status()}<div class="sc" style="padding:16px 24px 30px;gap:20px">{demo}
<div style="margin-top:8px"><div style="font-size:36px;font-weight:800;line-height:1.1">Hallo Niels,<br>deine Pakete,<br><span style="color:{P['acc']}">ruhig im Blick.</span></div></div>
<div style="display:flex;flex-direction:column;gap:16px">{items}</div><div style="flex:1"></div>
<div class="btn">Los geht’s</div><div class="note">Gratis bis 5 offene Sendungen · Name ändern</div></div>'''
    page(f"Gesamtbild-A{v}", P, v, body, "Willkommen")


if __name__ == "__main__":
    for v in (1, 2):
        start(v)
        add(v)
        leiste(v)
        detail(v)
        pickup(v)
        returns(v)
        profile(v)
        welcome(v)
    print("\n".join(sorted(os.listdir(OUT))))
