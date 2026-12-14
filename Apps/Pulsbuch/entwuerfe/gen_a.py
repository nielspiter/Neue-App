#!/usr/bin/env python3
"""Satz A der Pulsbuch-Entwürfe (dieser Chat). Erzeugt quellen/a/*.html (390x844, nur Inline-CSS/SVG)."""
import os

OUT = os.path.join(os.path.dirname(__file__), "quellen", "a")
os.makedirs(OUT, exist_ok=True)

# Farbwelt A: Petrol-Grün (ruhig, nicht Blau/Rot des Leitbilds) + Aprikose für den Hauptknopf.
P = dict(bg="#F1F3F2", card="#FFFFFF", ink="#17302D", sub="#5A6E6B", line="#DCE3E1",
         acc="#2F6F68", acc2="#24585252", accD="#245852", apr="#E58B4E", aprL="#FCE9DC",
         ok="#DDEFE9", okT="#1F5C50", warn="#FFF1D6", warnT="#7A5200", soft="#E4EEEC")

CSS = f"""
body{{margin:0;background:#888}}
.ph{{width:390px;height:844px;overflow:hidden;position:relative;font-family:ui-rounded,'SF Pro Rounded',system-ui,sans-serif;
color:{P['ink']};background:{P['bg']};display:flex;flex-direction:column}}
.ph *{{box-sizing:border-box}}
.sb{{height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 26px;font-weight:600;font-size:15px;flex:none}}
.hd{{padding:4px 18px 10px;display:flex;align-items:flex-end;justify-content:space-between;flex:none}}
.hd h1{{margin:0;font-size:30px;font-weight:600}}
.hd .s{{color:{P['sub']};font-size:15px}}
.sc{{flex:1;overflow:hidden;padding:0 16px 12px;display:flex;flex-direction:column;gap:12px}}
.cd{{background:{P['card']};border-radius:14px;padding:14px 16px}}
.lb{{font-size:13px;font-weight:600;color:{P['sub']};letter-spacing:.02em;margin:0 0 6px}}
.big{{font-size:52px;font-weight:600;line-height:1;letter-spacing:-.5px}}
.u{{font-size:16px;color:{P['sub']};font-weight:500}}
.btn{{display:flex;align-items:center;justify-content:center;gap:8px;height:54px;border-radius:12px;border:0;color:#fff;
font:600 18px ui-rounded,system-ui;background:linear-gradient(180deg,#3A8077,{P['accD']});width:100%}}
.btn.apr{{background:linear-gradient(180deg,#EE9A60,#D97A3A)}}
.btn.gh{{background:{P['soft']};color:{P['acc']}}}
.row{{display:flex;align-items:center;gap:12px;min-height:52px}}
.row+.row{{border-top:1px solid {P['line']}}}
.f1{{flex:1;min-width:0}}
.t{{font-size:17px;font-weight:600;margin:0}}
.m{{font-size:14px;color:{P['sub']};margin:2px 0 0}}
.pill{{display:inline-flex;align-items:center;gap:6px;font-size:13px;font-weight:600;padding:4px 10px;border-radius:8px}}
.ok{{background:{P['ok']};color:{P['okT']}}}
.wa{{background:{P['warn']};color:{P['warnT']}}}
.chip{{display:inline-flex;align-items:center;height:36px;padding:0 13px;border-radius:10px;background:{P['card']};
border:1px solid {P['line']};font-size:15px;white-space:nowrap}}
.chip.on{{background:{P['acc']};color:#fff;border-color:{P['acc']}}}
.seg{{display:flex;background:{P['soft']};border-radius:10px;padding:3px}}
.seg div{{flex:1;text-align:center;padding:7px 0;font-size:15px;font-weight:600;color:{P['sub']};border-radius:8px}}
.seg .on{{background:#fff;color:{P['ink']}}}
.tb{{height:86px;background:{P['card']};border-top:1px solid {P['line']};display:flex;justify-content:space-around;
align-items:flex-start;padding:8px 6px 0;flex:none;position:relative}}
.ti{{width:62px;display:flex;flex-direction:column;align-items:center;gap:3px;font-size:11px;font-weight:600;color:{P['sub']}}}
.ti.on{{color:{P['acc']}}}
.plus{{width:60px;height:60px;border-radius:16px;margin-top:-26px;background:linear-gradient(180deg,#EE9A60,#D97A3A);
display:flex;align-items:center;justify-content:center;box-shadow:0 4px 12px rgba(217,122,58,.35)}}
.note{{font-size:13px;color:{P['sub']};text-align:center}}
"""

def svg(path, size=24, col="currentColor", sw=2):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{col}" stroke-width="{sw}" '
            f'stroke-linecap="round" stroke-linejoin="round">{path}</svg>')

I = {
    "home": '<path d="M3 11l9-7 9 7"/><path d="M5 10v10h14V10"/>',
    "list": '<path d="M8 6h13M8 12h13M8 18h13"/><circle cx="3.5" cy="6" r="1"/><circle cx="3.5" cy="12" r="1"/><circle cx="3.5" cy="18" r="1"/>',
    "chart": '<path d="M3 20h18"/><path d="M6 16l4-5 4 3 5-7"/>',
    "me": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "bell": '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 21h4"/>',
    "heart": '<path d="M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"/>',
    "share": '<path d="M12 3v12"/><path d="M8 7l4-4 4 4"/><path d="M5 13v7h14v-7"/>',
    "doc": '<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/>',
    "lock": '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    "chev": '<path d="M9 6l6 6-6 6"/>',
    "sun": '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.5 1.5M17.5 17.5L19 19M5 19l1.5-1.5M17.5 6.5L19 5"/>',
    "moon": '<path d="M20 14A8 8 0 1 1 10 4a6 6 0 0 0 10 10z"/>',
    "filter": '<path d="M4 5h16l-6 8v6l-4-2v-4z"/>',
    "target": '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/>',
    "info": '<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.5"/>',
    "check": '<path d="M5 12l5 5 9-10"/>',
}

def status():
    return '<div class="sb"><span>9:41</span><span>●●● ▮</span></div>'

def tabbar(active="today", style=1):
    items = [("today", "Heute", "home"), ("hist", "Verlauf", "list"), None, ("rep", "Bericht", "chart"), ("me", "Ich", "me")]
    cells = []
    for it in items:
        if it is None:
            if style == 2:
                cells.append(f'<div class="ti" style="color:{P["apr"]}"><div style="width:46px;height:32px;border-radius:10px;background:{P["aprL"]};display:flex;align-items:center;justify-content:center">{svg(I["plus"],24,P["apr"],2.6)}</div>Eintragen</div>')
            else:
                cells.append(f'<div class="ti"><div class="plus">{svg(I["plus"],30,"#fff",2.8)}</div></div>')
            continue
        k, t, ic = it
        on = k == active
        if style == 2:
            bar = f'<div style="width:22px;height:3px;border-radius:2px;background:{P["acc"] if on else "transparent"};margin-bottom:4px"></div>'
            cells.append(f'<div class="ti {"on" if on else ""}">{bar}{svg(I[ic],24)}{t}</div>')
        else:
            cells.append(f'<div class="ti {"on" if on else ""}">{svg(I[ic],24)}{t}</div>')
    return f'<div class="tb">{"".join(cells)}</div>'

def page(name, title, body):
    html = f'''<!doctype html>
<html lang="de"><head><meta charset="utf-8"><title>{title}</title><style>{CSS}</style></head>
<body><div class="ph">{body}</div></body></html>
'''
    open(os.path.join(OUT, name + ".html"), "w").write(html)

def spark(vals, w=330, h=120, lo=60, hi=160, col=P["acc"], dots=True):
    n = len(vals)
    pts = [(10 + i * (w - 20) / (n - 1), h - 10 - (v - lo) / (hi - lo) * (h - 20)) for i, v in enumerate(vals)]
    d = " ".join(f"{'M' if i == 0 else 'L'}{x:.1f},{y:.1f}" for i, (x, y) in enumerate(pts))
    c = "".join(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="3" fill="{col}"/>' for x, y in pts) if dots else ""
    return f'<path d="{d}" fill="none" stroke="{col}" stroke-width="2.5"/>{c}'

SYS = [128, 134, 131, 138, 129, 133, 127, 136, 130, 132, 126, 133, 129, 131]
DIA = [82, 86, 84, 88, 81, 85, 80, 87, 83, 84, 79, 85, 82, 83]

def zone(w=330, h=120, lo=60, hi=160, top=135):
    y = h - 10 - (top - lo) / (hi - lo) * (h - 20)
    return (f'<rect x="0" y="{y:.1f}" width="{w}" height="{h - y:.1f}" fill="{P["ok"]}" opacity=".55"/>'
            f'<line x1="0" x2="{w}" y1="{y:.1f}" y2="{y:.1f}" stroke="{P["okT"]}" stroke-dasharray="4 4"/>')

# ---------- 1 Start ----------
page("Start-A1", "Start A1: letzter Wert groß, Knopf oben", status() + f'''
<div class="hd"><div><div class="s">Sonntag, 14. Dezember</div><h1>Heute</h1></div>{svg(I["bell"],26,P["acc"])}</div>
<div class="sc">
 <button class="btn apr" style="height:60px;font-size:19px">{svg(I["plus"],24,"#fff",2.8)} Wert eintragen</button>
 <div class="cd"><p class="lb">LETZTER WERT · HEUTE 07:42</p>
  <div style="display:flex;align-items:baseline;gap:8px"><span class="big">132/84</span><span class="u">mmHg</span></div>
  <div style="display:flex;gap:16px;margin-top:10px;align-items:center"><span style="font-size:17px">{svg(I["heart"],18,P["apr"])} Puls <b>68</b></span>
  <span class="pill ok">{svg(I["check"],14,P["okT"],3)} im Zielbereich</span></div>
  <p class="m" style="margin-top:8px">Ihr Zielbereich (vom Arzt): unter 135/85</p></div>
 <div style="display:flex;gap:12px">
  <div class="cd" style="flex:1"><p class="lb">{svg(I["sun"],14,P["sub"])} MORGENS · 7 TAGE</p><div style="font-size:26px;font-weight:600">131/84</div><p class="m">7 Messungen</p></div>
  <div class="cd" style="flex:1"><p class="lb">{svg(I["moon"],14,P["sub"])} ABENDS · 7 TAGE</p><div style="font-size:26px;font-weight:600">127/81</div><p class="m">6 Messungen</p></div>
 </div>
 <div class="cd row" style="padding:10px 16px">{svg(I["bell"],22,P["acc"])}<div class="f1"><p class="t">Nächste Erinnerung</p><p class="m">Heute 19:30 · abends messen</p></div>{svg(I["chev"],20,P["sub"])}</div>
</div>''' + tabbar("today"))

page("Start-A2", "Start A2: Wochenstreifen und Liste", status() + f'''
<div class="hd"><h1>Pulsbuch</h1><span class="pill" style="background:{P['soft']};color:{P['acc']}">Mama ▾</span></div>
<div class="sc">
 <div class="cd" style="background:linear-gradient(160deg,#2F6F68,#245852);color:#fff">
  <p class="lb" style="color:#CFE3DF">DIESE WOCHE · MITTEL</p>
  <div style="display:flex;align-items:baseline;gap:8px"><span class="big">129/83</span><span style="color:#CFE3DF">mmHg · Puls 69</span></div>
  <svg width="326" height="70" style="margin-top:8px">{''.join(f'<rect x="{8+i*46}" y="{70-(s-100)*1.4:.0f}" width="26" height="{(s-100)*1.4-(d-60)*0.6:.0f}" rx="6" fill="#fff" opacity=".85"/>' for i,(s,d) in enumerate(zip(SYS[:7],DIA[:7])))}</svg>
  <div style="display:flex;justify-content:space-between;font-size:12px;color:#CFE3DF;padding:0 10px"><span>Mo</span><span>Di</span><span>Mi</span><span>Do</span><span>Fr</span><span>Sa</span><span>So</span></div>
 </div>
 <p class="lb" style="margin:4px 4px 0">HEUTE</p>
 <div class="cd" style="padding:4px 16px">
  <div class="row"><div class="f1"><p class="t">132/84 · Puls 68</p><p class="m">07:42 · sitzend, linker Arm</p></div><span class="pill ok">Ziel</span></div>
  <div class="row"><div class="f1"><p class="t">Abends noch offen</p><p class="m">Erinnerung um 19:30</p></div>{svg(I["bell"],20,P["sub"])}</div>
 </div>
 <button class="btn">{svg(I["plus"],22,"#fff",2.8)} Messung eintragen</button>
</div>''' + tabbar("today", 2))

# ---------- 2 Eintragen ----------
def numfield(label, val, unit, on=False, ph=False):
    bd = f'2px solid {P["acc"]}' if on else f'1px solid {P["line"]}'
    col = P["sub"] if ph else P["ink"]
    return (f'<div style="flex:1;background:#fff;border:{bd};border-radius:14px;padding:10px 12px;text-align:center">'
            f'<div style="font-size:13px;font-weight:600;color:{P["sub"]}">{label}</div>'
            f'<div style="font-size:40px;font-weight:600;color:{col}">{val}</div><div style="font-size:13px;color:{P["sub"]}">{unit}</div></div>')

KEYS = '<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px;padding:8px;background:#D5DAD9;flex:none">' + "".join(
    f'<div style="height:46px;background:#fff;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:24px;font-weight:500">{k}</div>'
    for k in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "⌫"]) + '</div>'

page("Eintragen-A1", "Eintragen A1: drei Felder, springt weiter", status() + f'''
<div class="hd" style="align-items:center"><span style="color:{P['acc']};font-size:17px">Abbrechen</span><b style="font-size:17px">Neuer Wert</b><span style="color:{P['acc']};font-size:17px;font-weight:600">Sichern</span></div>
<div class="sc" style="gap:10px">
 <div style="display:flex;gap:8px">{numfield("Oben","132","mmHg")}{numfield("Unten","84","mmHg")}{numfield("Puls","6","/min",on=True)}</div>
 <p class="note" style="margin:0">Springt nach jeder Zahl selbst weiter</p>
 <div style="display:flex;gap:8px;flex-wrap:wrap"><span class="chip on">Linker Arm</span><span class="chip">Rechter Arm</span><span class="chip on">Sitzend</span><span class="chip">Liegend</span><span class="chip">Medikament genommen</span></div>
 <div class="cd row" style="padding:6px 14px"><div class="f1"><p class="t" style="font-size:16px">Heute, 07:42</p><p class="m">Morgens · änderbar</p></div><span class="m">Gewicht +</span><span class="m">Notiz +</span></div>
 <button class="btn apr">{svg(I["check"],22,"#fff",3)} Speichern</button>
</div>''' + KEYS)

page("Eintragen-A2", "Eintragen A2: ein Wert nach dem anderen", status() + f'''
<div class="hd" style="align-items:center"><span style="color:{P['acc']};font-size:17px">✕</span>
<div class="seg" style="width:220px"><div style="background:{P['acc']};color:#fff">Oben</div><div style="background:{P['acc']};color:#fff;margin-left:3px">Unten</div><div class="on" style="margin-left:3px">Puls</div></div><span style="width:20px"></span></div>
<div class="sc" style="align-items:center;justify-content:center;gap:6px">
 <p class="m" style="font-size:16px">132/84 mmHg · weiter mit</p>
 <p style="font-size:22px;font-weight:600;margin:0">Puls</p>
 <div style="font-size:96px;font-weight:600;color:{P['acc']};line-height:1">68<span style="display:inline-block;width:3px;height:70px;background:{P['apr']};margin-left:4px"></span></div>
 <p class="m">Schläge pro Minute</p>
 <div style="display:flex;gap:8px;margin-top:14px"><span class="chip on">Linker Arm</span><span class="chip on">Sitzend</span><span class="chip">+ Stichwort</span></div>
</div>
<div style="padding:0 16px 10px"><button class="btn apr">Speichern · 3 von 3</button></div>''' + KEYS)

# ---------- 3 Leiste ----------
def simple_body(title):
    return f'''<div class="hd"><h1>{title}</h1></div><div class="sc"><div class="cd" style="height:140px"></div><div class="cd" style="height:200px"></div><div class="cd" style="height:120px"></div></div>'''

page("Leiste-A1", "Leiste A1: Plus als Aprikose-Knopf", status() + simple_body("Heute") + tabbar("today", 1))
page("Leiste-A2", "Leiste A2: flache Leiste mit beschriftetem Eintragen", status() + simple_body("Verlauf") + tabbar("hist", 2))

# ---------- 4 Verlauf ----------
def dayblock(day, rows):
    r = "".join(f'<div class="row"><div style="width:52px;color:{P["sub"]};font-size:15px">{t}</div><div class="f1"><p class="t">{v} <span style="font-weight:400;color:{P["sub"]};font-size:15px">· {p}</span></p><p class="m">{tags}</p></div>{"<span class=\"pill wa\">über Ziel</span>" if warn else ""}</div>' for t, v, p, tags, warn in rows)
    return f'<p class="lb" style="margin:6px 4px 0">{day}</p><div class="cd" style="padding:2px 16px">{r}</div>'

page("Verlauf-A1", "Verlauf A1: Liste nach Tagen mit Mittel", status() + f'''
<div class="hd"><h1>Verlauf</h1>{svg(I["share"],24,P["acc"])}</div>
<div class="sc" style="gap:8px">
 <div class="seg"><div>7 T</div><div class="on">30 T</div><div>90 T</div><div>Alles</div></div>
 <div style="display:flex;gap:8px;overflow:hidden"><span class="chip on">Alle</span><span class="chip">Morgens</span><span class="chip">Abends</span><span class="chip">Medikament</span></div>
 <div class="cd" style="background:{P['soft']};display:flex;justify-content:space-between;align-items:center"><div><p class="lb" style="margin:0">MITTEL DER AUSWAHL · 41 WERTE</p><div style="font-size:24px;font-weight:600">130/83 <span class="u">Puls 69</span></div></div>{svg(I["chart"],26,P["acc"])}</div>
 {dayblock("HEUTE", [("07:42","132/84","68","Sitzend · linker Arm",False)])}
 {dayblock("GESTERN", [("19:35","127/80","72","Abends",False),("07:30","141/89","70","Morgens · Medikament",True)])}
 {dayblock("FREITAG, 12.12.", [("19:10","126/79","66","Abends",False)])}
</div>''' + tabbar("hist"))

page("Verlauf-A2", "Verlauf A2: Tabelle Morgen/Abend", status() + f'''
<div class="hd"><h1>Verlauf</h1><span class="pill" style="background:{P['soft']};color:{P['acc']}">{svg(I["filter"],14,P["acc"])} Filter</span></div>
<div class="sc" style="gap:8px">
 <div class="cd" style="padding:0 0 4px">
  <div style="display:grid;grid-template-columns:90px 1fr 1fr;padding:12px 16px 8px;font-size:13px;font-weight:600;color:{P['sub']}"><span>TAG</span><span>{svg(I["sun"],13,P["sub"])} MORGENS</span><span>{svg(I["moon"],13,P["sub"])} ABENDS</span></div>
  {''.join(f'<div style="display:grid;grid-template-columns:90px 1fr 1fr;padding:11px 16px;border-top:1px solid {P["line"]};font-size:17px"><span style="color:{P["sub"]};font-size:15px">{d}</span><span style="font-weight:600;{"color:"+P["warnT"] if m.startswith("14") else ""}">{m}</span><span style="font-weight:600">{a}</span></div>' for d,m,a in [("So 14.","132/84","–"),("Sa 13.","141/89","127/80"),("Fr 12.","129/83","126/79"),("Do 11.","133/85","128/81"),("Mi 10.","130/82","124/78"),("Di 9.","136/86","129/82"),("Mo 8.","131/84","127/80"),("So 7.","128/82","125/79")])}
 </div>
 <p class="note">Antippen zum Bearbeiten · Werte über Ihrem Zielbereich in Braun</p>
</div>''' + tabbar("hist"))

# ---------- 5 Bericht ----------
page("Bericht-A1", "Bericht A1: Diagramm und Arzt-Bericht", status() + f'''
<div class="hd"><h1>Bericht</h1></div>
<div class="sc" style="gap:10px">
 <div class="seg"><div>7 Tage</div><div class="on">30 Tage</div><div>90 Tage</div></div>
 <div class="cd"><p class="lb">OBERER UND UNTERER WERT · mmHg</p>
  <svg width="326" height="150">{zone(326,150,60,160,135)}<g>{spark(SYS,326,150,60,160,P["acc"])}{spark(DIA,326,150,60,160,P["apr"])}</g></svg>
  <div style="display:flex;gap:14px;font-size:13px;color:{P['sub']}"><span style="color:{P['acc']}">● oben</span><span style="color:{P['apr']}">● unten</span><span>▭ Ihr Zielbereich</span></div></div>
 <div style="display:flex;gap:10px">
  <div class="cd" style="flex:1;padding:10px 12px"><p class="lb">MORGENS</p><b style="font-size:20px">131/84</b></div>
  <div class="cd" style="flex:1;padding:10px 12px"><p class="lb">ABENDS</p><b style="font-size:20px">127/81</b></div>
  <div class="cd" style="flex:1;padding:10px 12px"><p class="lb">PULS</p><b style="font-size:20px">69</b></div></div>
 <button class="btn">{svg(I["doc"],22,"#fff")} PDF für den Arzt</button>
 <button class="btn gh">{svg(I["share"],20,P["acc"])} Tabelle (CSV) teilen</button>
 <p class="note">Pulsbuch misst nicht und ersetzt keinen Arzt.</p>
</div>''' + tabbar("rep"))

page("Bericht-A2", "Bericht A2: PDF-Vorschau zuerst", status() + f'''
<div class="hd"><h1>Bericht</h1><span class="pill" style="background:{P['soft']};color:{P['acc']}">30 Tage ▾</span></div>
<div class="sc" style="gap:10px">
 <div class="cd" style="padding:16px;border:1px solid {P['line']};box-shadow:0 2px 10px rgba(0,0,0,.06)">
  <div style="display:flex;justify-content:space-between"><b style="font-size:16px">Blutdruck-Tagebuch</b><span class="m" style="margin:0">14.11.–14.12.2026</span></div>
  <p class="m">Name: Erika M. · Zielbereich (Arzt): unter 135/85</p>
  <svg width="320" height="90">{zone(320,90,60,160,135)}{spark(SYS,320,90,60,160,P["acc"],False)}{spark(DIA,320,90,60,160,P["apr"],False)}</svg>
  <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:4px;font-size:13px;margin-top:6px"><span class="m">Mittel 130/83</span><span class="m">Morgens 131/84</span><span class="m">Abends 127/81</span></div>
  {''.join(f'<div style="height:8px;background:{P["line"]};border-radius:4px;margin-top:8px;width:{w}%"></div>' for w in (100,92,96,80))}
  <p class="m" style="font-size:11px;margin-top:10px">Selbst gemessene Werte. Keine Diagnose.</p>
 </div>
 <button class="btn apr">{svg(I["share"],22,"#fff")} Bericht senden</button>
 <div class="cd row" style="padding:6px 16px">{svg(I["chart"],22,P["acc"])}<div class="f1"><p class="t">Morgen/Abend-Muster</p><p class="m">Zeiträume vergleichen</p></div>{svg(I["lock"],18,P["sub"])}</div>
</div>''' + tabbar("rep"))

# ---------- 6 Profil ----------
def setrow(ic, t, v="", lock=False):
    return f'<div class="row">{svg(I[ic],22,P["acc"])}<div class="f1"><p class="t" style="font-weight:500">{t}</p></div><span class="m" style="margin:0">{v}</span>{svg(I["lock"],16,P["sub"]) if lock else ""}{svg(I["chev"],18,P["sub"])}</div>'

page("Profil-A1", "Profil A1: Gruppen Messen, Daten, Konto", status() + f'''
<div class="hd"><h1>Ich</h1></div>
<div class="sc" style="gap:6px">
 <p class="lb" style="margin:4px 4px 0">MESSEN</p>
 <div class="cd" style="padding:2px 16px">{setrow("bell","Erinnerungen","07:30 · 19:30")}{setrow("target","Mein Zielbereich","unter 135/85")}{setrow("info","Einheiten","mmHg · kg")}</div>
 <p class="lb" style="margin:8px 4px 0">DATEN</p>
 <div class="cd" style="padding:2px 16px">{setrow("heart","Apple Health","an")}{setrow("share","Alle Werte exportieren")}{setrow("me","Personen","1",True)}</div>
 <p class="lb" style="margin:8px 4px 0">KONTO</p>
 <div class="cd" style="padding:2px 16px">{setrow("lock","Abo verwalten oder kündigen")}{setrow("info","Datenschutz: alles bleibt auf dem iPhone")}</div>
 <p class="note" style="margin-top:6px">Pulsbuch misst nicht und ersetzt keinen Arzt.</p>
</div>''' + tabbar("me"))

page("Profil-A2", "Profil A2: Zielbereich-Karte oben", status() + f'''
<div class="hd"><h1>Ich</h1></div>
<div class="sc" style="gap:10px">
 <div class="cd" style="background:{P['soft']}"><p class="lb">MEIN ZIELBEREICH · VOM ARZT</p>
  <div style="display:flex;gap:10px;align-items:baseline"><span style="font-size:34px;font-weight:600">unter 135/85</span></div>
  <p class="m">Werte darüber werden im Verlauf markiert. Ändern Sie ihn nur nach Rücksprache.</p></div>
 <div class="cd" style="padding:2px 16px">{setrow("bell","Erinnerungen","2 am Tag")}{setrow("heart","Apple Health","an")}{setrow("info","Einheiten","mmHg")}{setrow("share","Export (PDF, CSV)")}{setrow("lock","Abo verwalten oder kündigen")}</div>
 <div class="cd row" style="background:{P['aprL']};padding:10px 16px">{svg(I["info"],22,P["apr"])}<p class="m" style="margin:0;color:{P['ink']}">Pulsbuch misst nicht und ersetzt keinen Arzt. Alles bleibt auf Ihrem iPhone.</p></div>
</div>''' + tabbar("me"))

# ---------- 7 Gesamtbild (Begrüßung) ----------
page("Gesamtbild-A1", "Gesamtbild A1: hell, Petrol und Aprikose", status() + f'''
<div class="sc" style="padding:20px 24px;gap:16px;justify-content:center">
 <div style="width:84px;height:84px;border-radius:22px;background:linear-gradient(160deg,#3A8077,#245852);display:flex;align-items:center;justify-content:center">{svg(I["heart"],46,"#fff",2.2)}</div>
 <h1 style="font-size:32px;margin:0;font-weight:600">Ihr Blutdruck-Tagebuch</h1>
 <p style="font-size:18px;color:{P['sub']};margin:0">Werte in Sekunden eintragen, Verlauf sehen, Bericht für den Arzt mitnehmen.</p>
 <div class="cd" style="padding:4px 16px">
  <div class="row">{svg(I["plus"],22,P["apr"],2.6)}<p class="t" style="font-weight:500">3 Zahlen, 1 Tipp – fertig</p></div>
  <div class="row">{svg(I["doc"],22,P["acc"])}<p class="t" style="font-weight:500">PDF für den Arzt, gratis</p></div>
  <div class="row">{svg(I["lock"],22,P["acc"])}<p class="t" style="font-weight:500">Alles bleibt auf Ihrem iPhone</p></div>
 </div>
 <p class="m" style="font-size:14px">Pulsbuch misst nicht und ersetzt keinen Arzt.</p>
</div>
<div style="padding:0 24px 34px"><button class="btn apr">Los geht’s</button></div>''')

PL = dict(bg="#2B2233", card="#3A2F45", ink="#F3EEF6", sub="#BFB3C9", acc="#9ED9C5")
page("Gesamtbild-A2", "Gesamtbild A2: dunkel, Pflaume und Minze", status().replace('class="sb"', f'class="sb" style="color:{PL["ink"]}"') + f'''
<div class="sc" style="padding:20px 24px;gap:16px;justify-content:center;background:{PL['bg']};color:{PL['ink']}">
 <div style="font-size:64px;font-weight:600;color:{PL['acc']};line-height:1">132<span style="color:{PL['sub']}">/</span>84</div>
 <h1 style="font-size:30px;margin:0;font-weight:600">Werte festhalten.<br>Ruhig bleiben.</h1>
 <p style="font-size:17px;color:{PL['sub']};margin:0">Ihr Tagebuch für Blutdruck und Puls – ohne Konto, ohne Werbung.</p>
 <div style="background:{PL['card']};border-radius:14px;padding:12px 16px;font-size:16px;line-height:1.7">✓ Eintragen in Sekunden<br>✓ Bericht für den Arzt<br>✓ Alles bleibt auf Ihrem iPhone</div>
 <p style="font-size:14px;color:{PL['sub']}">Pulsbuch misst nicht und ersetzt keinen Arzt.</p>
</div>
<div style="padding:0 24px 34px;background:{PL['bg']}"><button class="btn" style="background:{PL['acc']};color:#1E1826">Los geht’s</button></div>''')

print("ok", sorted(os.listdir(OUT)))
