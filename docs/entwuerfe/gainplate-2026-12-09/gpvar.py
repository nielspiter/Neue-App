# Generates the GainPlate variant canvas (static mockups).
import os, json, datetime
ROOT = "/tmp/claude-0/s/077261698456/scratchpad/gpvar/project"
G = "#1E5E3B"; BG = "#F2F5F0"; LINE = "#DDE3DA"; TX = "#18201B"; MU = "#56615A"
PRO = "#B4532A"; KH = "#2F64B0"; FAT = "#8A6A12"; OK = "#1E7A45"; OVER = "#B45309"; UNDER = "#2B5DA8"

def icon(kind, c=MU, s=18):
    p = {
     "home": '<path d="M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z"/>',
     "list": '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
     "cam": '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>',
     "chart": '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>',
     "user": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/>',
     "walk": '<circle cx="13" cy="4" r="2"/><path d="M10 21l2-6 3 3v4M9 11l3-3 3 3 3 1M12 8l-1 5"/>',
     "fire": '<path d="M12 3c3 4 6 6 6 11a6 6 0 0 1-12 0c0-3 2-5 3-7 1 2 2 3 3 3 0-3-1-5 0-7z"/>',
     "bike": '<circle cx="6" cy="16" r="4"/><circle cx="18" cy="16" r="4"/><path d="M6 16l4-8h5l3 8M10 8h-2"/>',
     "search": '<circle cx="11" cy="11" r="7"/><path d="M21 21l-5-5"/>',
     "star": '<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/>',
     "plus": '<path d="M12 5v14M5 12h14"/>',
     "cal": '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/>',
     "chev": '<path d="M9 6l6 6-6 6"/>',
     "leaf": '<path d="M5 19c0-9 6-14 15-14 0 9-5 15-14 15M5 19l7-7"/>',
     "gear": '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>',
     "help": '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 0 1 5 0c0 2-2.5 2-2.5 4M12 17h.01"/>',
     "lock": '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
     "data": '<ellipse cx="12" cy="5" rx="8" ry="3"/><path d="M4 5v14c0 1.7 3.6 3 8 3s8-1.3 8-3V5M4 12c0 1.7 3.6 3 8 3s8-1.3 8-3"/>',
     "target": '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1"/>',
     "drop": '<path d="M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z"/>',
    }[kind]
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{p}</svg>'

def logo(c=G, name=True, size=13):
    mark = f'<svg width="{size+5}" height="{size+5}" viewBox="0 0 24 24" aria-hidden="true"><rect x="2" y="2" width="20" height="20" rx="6" fill="{c}"/><path d="M7 13c0-3 2-5 5-5 2 0 3 1 4 2M17 12h-4v3h3" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/></svg>'
    txt = f'<span style="font-weight: 700; font-size: {size}px; color: {c}; letter-spacing: -0.2px">GainPlate</span>' if name else ''
    return f'<div style="display: flex; align-items: center; gap: 5px">{txt}{mark}</div>'

def bar(pct, color, h=6, track="#E6EBE4", r=3):
    pct = max(0, min(100, pct))
    return f'<div style="height: {h}px; background: {track}; border-radius: {r}px; overflow: hidden"><div style="width: {pct}%; height: 100%; background: {color}; border-radius: {r}px"></div></div>'

def card(inner, pad=12, r=14, bg="#FFFFFF", border=LINE, extra=""):
    b = f"border: 1px solid {border}; " if border else ""
    return f'<div style="background: {bg}; {b}border-radius: {r}px; padding: {pad}px; display: flex; flex-direction: column; gap: 8px; {extra}">{inner}</div>'

def small(t, c=MU, s=11, w=500):
    return f'<div style="font-size: {s}px; color: {c}; font-weight: {w}; line-height: 1.3">{t}</div>'

def row(*items, gap=8, align="center", just="space-between", extra=""):
    return f'<div style="display: flex; align-items: {align}; justify-content: {just}; gap: {gap}px; {extra}">{"".join(items)}</div>'

def tabbar(active="home", style="std", bg="#FFFFFF", acc=G):
    items = [("home","Heute"),("list","Mahlzeiten"),("cam",""),("chart","Fortschritt"),("user","Profil")]
    out = []
    for k,l in items:
        if k == "cam":
            if style == "pill":
                out.append(f'<div style="width: 44px; height: 44px; border-radius: 22px; background: {acc}; display: flex; align-items: center; justify-content: center">{icon("cam","#fff",20)}</div>')
            elif style == "square":
                out.append(f'<div style="width: 46px; height: 40px; border-radius: 12px; background: {acc}; display: flex; align-items: center; justify-content: center">{icon("cam","#fff",20)}</div>')
            elif style == "label":
                out.append(f'<div style="height: 36px; padding: 0 12px; border-radius: 18px; background: {acc}; display: flex; align-items: center; gap: 4px; color: #fff; font-size: 11px; font-weight: 700">{icon("cam","#fff",15)}Foto</div>')
            else:
                out.append(f'<div style="width: 50px; height: 50px; margin-top: -22px; border-radius: 25px; background: {acc}; border: 4px solid {BG}; display: flex; align-items: center; justify-content: center">{icon("cam","#fff",20)}</div>')
            continue
        c = acc if k == active else MU
        lab = "" if style == "icons" else f'<div style="font-size: 9px; color: {c}; font-weight: {700 if k==active else 500}">{l}</div>'
        out.append(f'<div style="display: flex; flex-direction: column; align-items: center; gap: 2px; width: 44px">{icon(k,c,18)}{lab}</div>')
    if style == "float":
        return f'<div style="position: absolute; left: 12px; right: 12px; bottom: 12px; height: 54px; background: {bg}; border: 1px solid {LINE}; border-radius: 27px; display: flex; align-items: center; justify-content: space-around; padding: 0 6px">{"".join(out)}</div>'
    return f'<div style="position: absolute; left: 0; right: 0; bottom: 0; height: 62px; background: {bg}; border-top: 1px solid {LINE}; display: flex; align-items: center; justify-content: space-around; padding: 0 6px 6px">{"".join(out)}</div>'

def header(title="Heute", sub="Mittwoch, 9. Dezember", acc=G):
    return row(f'<div><div style="font-size: 18px; font-weight: 800; color: {TX}">{title}</div>{small(sub)}</div>', logo(acc))

PH = 560
ACTIVE = "home"
def phone(content, rank, name, desc, bg=BG, tab=None, scroll_pad=True):
    tb = tab if tab is not None else tabbar(ACTIVE)
    top = "#B8DCC6" if rank == 1 else "#FFFFFF"
    badge_bg = G if rank == 1 else "#FFFFFF"
    badge_c = "#FFFFFF" if rank == 1 else TX
    return f'''<div style="width: 272px; display: flex; flex-direction: column; gap: 8px">
<div style="display: flex; align-items: center; gap: 8px; min-height: 36px"><div style="flex-shrink: 0; padding: 3px 9px; border-radius: 10px; background: {badge_bg}; border: 1px solid {G}; color: {badge_c}; font-size: 12px; font-weight: 800">Platz {rank}</div><div style="font-size: 14px; font-weight: 700; color: {TX}">{name}</div></div>
<div style="position: relative; width: 272px; height: {PH}px; border-radius: 34px; border: 6px solid #1B1F1C; background: {bg}; overflow: hidden; box-sizing: border-box">
<div style="padding: 22px 14px {78 if scroll_pad else 14}px; display: flex; flex-direction: column; gap: 10px">{content}</div>
{tb}
</div>
<div style="font-size: 12px; color: {MU}; line-height: 1.4; min-height: 50px">{desc}</div>
</div>'''

def board(fname, title, intro, phones, h=1420):
    w = 1520
    h = HS0.get(fname, h)
    body = "".join(phones)
    html = f'''<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap">
<style>
body{{margin:0}}
a{{color:{G}}}a:hover{{color:#123D26}}
</style>
</helmet>
<div style="width: {w}px; min-height: {h}px; box-sizing: border-box; padding: 40px 44px; background: #FFFFFF; font-family: Inter, system-ui, sans-serif; color: {TX}; display: flex; flex-direction: column; gap: 26px">
<div style="display: flex; flex-direction: column; gap: 6px; max-width: 1100px">
<h1 style="margin: 0; font-size: 34px; font-weight: 800; letter-spacing: -0.5px">{title}</h1>
<p style="margin: 0; font-size: 15px; color: {MU}; line-height: 1.5">{intro}</p>
</div>
<div style="display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); column-gap: 20px; row-gap: 34px">{body}</div>
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":{w},"height":{h}}}}}'>
class Component extends DCLogic {{
renderVals() {{
return {{}};
}}
}}
</script>
</body>
</html>'''
    open(os.path.join(ROOT, fname), "w").write(html)

HS0 = json.load(open('/tmp/claude-0/s/077261698456/scratchpad/gpvar-prev/h.json')) if os.path.exists('/tmp/claude-0/s/077261698456/scratchpad/gpvar-prev/h.json') else {}
# ---------- shared bits ----------
def macros3(style="bars"):
    m = [("Eiweiß",15,122,PRO),("Kohlenhydrate",81,397,KH),("Fett",56,85,FAT)]
    if style == "bars":
        return "".join(f'<div style="display: flex; flex-direction: column; gap: 3px">{row(small(n,TX,11,600), small(f"{a} / {b} g",MU,11))}{bar(a*100/b,c)}</div>' for n,a,b,c in m)
    if style == "cols":
        return row(*[f'<div style="flex: 1; display: flex; flex-direction: column; gap: 4px">{small(n.replace("Kohlenhydrate","Kohlenh."),MU,10)}<div style="font-size: 13px; font-weight: 700">{a}<span style="color: {MU}; font-weight: 500"> / {b} g</span></div>{bar(a*100/b,c,5)}</div>' for n,a,b,c in m], gap=8, align="stretch")
    return ""

def move_row():
    return row(row(icon("walk",G,16), small("8.008 Schritte",TX,11,600), gap=4, just="flex-start"), row(icon("bike",G,16), small("Radfahren 20 Min.",TX,11,600), gap=4, just="flex-start"), gap=6)

def delta_chip(text="Noch 1.940 kcal", c=UNDER, bg="#E7EEF8"):
    return f'<div style="align-self: flex-start; flex-shrink: 0; white-space: nowrap; padding: 4px 9px; border-radius: 8px; background: {bg}; color: {c}; font-size: 11px; font-weight: 700">{text}</div>'

def meals_list(n=2):
    items = [("Haferflocken mit Beeren","Frühstück · 420 kcal"),("Linsensalat","Mittag · 480 kcal")][:n]
    out = "".join(f'<div style="display: flex; align-items: center; gap: 8px"><div style="width: 30px; height: 30px; border-radius: 8px; background: #E3EADF"></div><div>{small(a,TX,11,600)}{small(b,MU,10)}</div></div>' for a,b in items)
    return f'<div style="display: flex; flex-direction: column; gap: 8px">{row(small("Heute eingetragen",TX,12,700), small("+ Mahlzeit eintragen",G,11,700))}{out}</div>'

# ================= 1. HEUTE =================
H = []
H.append(phone(header()+card(
    row(f'<div><div style="font-size: 30px; font-weight: 800; letter-spacing: -1px">1.940</div>{small("kcal übrig von 2.840")}</div>', delta_chip("Im Plan",OK,"#E3F1E8"), align="flex-start")
    + f'<div style="display: flex; flex-direction: column; gap: 3px">{row(small("Gegessen 900",TX,11,600), small("Ziel 2.840",MU,11))}{bar(32,G,10)}</div>'
    + macros3("bars"))
    + card(row(small("Verbraucht",TX,12,700), small("361 kcal",G,12,700)) + move_row())
    + meals_list(1),
    1, "Alles auf einen Blick", "Ziel, gegessen, Makros, Bewegung und Rest auf einer Seite, ohne Wischen. Rest farbig. Passt am genauesten zu Ihrer Beschreibung (Video 06:52)."))

H.append(phone(header()+card(
    small("Bilanz heute",TX,12,700)
    + f'<div style="position: relative; height: 92px"><div style="position: absolute; left: 10px; right: 10px; top: 54px; height: 4px; background: {TX}; border-radius: 2px; transform: rotate(-6deg)"></div><div style="position: absolute; left: 50%; top: 58px; margin-left: -10px; width: 0; height: 0; border-left: 10px solid transparent; border-right: 10px solid transparent; border-bottom: 22px solid {G}"></div><div style="position: absolute; left: 6px; top: 6px; padding: 6px 8px; border-radius: 10px; background: #E7EEF8; text-align: center">{small("Gegessen",MU,10)}<div style="font-size: 15px; font-weight: 800">900</div></div><div style="position: absolute; right: 6px; top: 22px; padding: 6px 8px; border-radius: 10px; background: #E3F1E8; text-align: center">{small("Verbraucht",MU,10)}<div style="font-size: 15px; font-weight: 800">361</div></div></div>'
    + row(small("Ziel 2.840 kcal",MU,11), delta_chip("Noch 1.940 kcal")))
    + card(macros3("cols")) + meals_list(2),
    2, "Waage", "Eine Waage stellt Gegessenes und Verbrauchtes gegenüber. Sehr eigenständig und gut zu merken. Der Rest steht darunter als farbige Zahl."))

seg = f'<div style="display: flex; height: 22px; border-radius: 8px; overflow: hidden; background: #E6EBE4"><div style="width: 2%; background: {PRO}"></div><div style="width: 11%; background: {KH}"></div><div style="width: 18%; background: {FAT}"></div></div>'
H.append(phone(header()+card(
    row(f'<div style="font-size: 26px; font-weight: 800">900<span style="font-size: 13px; color: {MU}; font-weight: 500"> von 2.840 kcal</span></div>')
    + seg + row(*[row(f'<div style="width: 8px; height: 8px; border-radius: 2px; background: {c}"></div>', small(f"{n} {a} g",TX,10,600), gap=4, just="flex-start") for n,a,c in [("Eiweiß",15,PRO),("Kohlenh.",81,KH),("Fett",56,FAT)]])
    + delta_chip("Noch 1.940 kcal"))
    + card(row(small("Bewegung",TX,12,700), small("+361 kcal verbrannt",G,11,700)) + move_row()) + meals_list(2),
    3, "Eine Tagesleiste", "Eine einzige Leiste bis zum Ziel, eingefärbt nach Eiweiß, Kohlenhydraten und Fett. Man sieht sofort, woraus die Kalorien kommen."))

rech = "".join(row(small(a,TX,12,500), small(b,TX,12,700)) for a,b in [("Ziel","2.840 kcal"),("− Gegessen","900 kcal")])
H.append(phone(header()+card(
    small("Tagesrechnung",TX,12,700) + rech + f'<div style="height: 1px; background: {LINE}"></div>' + row(small("= Noch frei",TX,13,700), f'<div style="font-size: 18px; font-weight: 800; color: {UNDER}">1.940 kcal</div>')
    + small("Bewegung heute: 361 kcal verbrannt (8.008 Schritte). Wird nicht auf das Ziel aufgeschlagen.",MU,10))
    + card(macros3("bars")) + meals_list(1),
    4, "Tagesrechnung", "Wie ein Kassenbon: Ziel minus Gegessen ist gleich Rest. Sehr klar und ehrlich, aber weniger grafisch."))

def tile(t,v,s,c=TX):
    return f'<div style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 14px; padding: 10px; display: flex; flex-direction: column; gap: 2px">{small(t)}<div style="font-size: 18px; font-weight: 800; color: {c}">{v}</div>{small(s,MU,10)}</div>'
H.append(phone(header()+f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px">{tile("Ziel","2.840","kcal heute")}{tile("Gegessen","900","kcal, 3 Mahlzeiten")}{tile("Verbraucht","361","kcal, 8.008 Schritte",G)}{tile("Noch frei","1.940","kcal",UNDER)}</div>'
    + card(macros3("cols")) + meals_list(2),
    5, "Vier Kacheln", "Vier gleich große Felder: Ziel, Gegessen, Verbraucht, Rest. Schnell erfassbar, wirkt aufgeräumt, aber eher gewöhnlich."))

tacho = f'<div style="position: relative; height: 92px; display: flex; justify-content: center"><svg width="180" height="96" viewBox="0 0 180 96" aria-hidden="true"><path d="M14 90a76 76 0 0 1 152 0" fill="none" stroke="#E6EBE4" stroke-width="14" stroke-linecap="round"/><path d="M14 90a76 76 0 0 1 40-67" fill="none" stroke="{G}" stroke-width="14" stroke-linecap="round"/></svg><div style="position: absolute; bottom: 0; text-align: center"><div style="font-size: 24px; font-weight: 800">1.940</div>{small("kcal übrig")}</div></div>'
H.append(phone(header()+card(tacho + macros3("cols")) + card(row(small("Verbraucht",TX,12,700), small("361 kcal",G,12,700)) + move_row()) + meals_list(1),
    6, "Halbkreis", "Ein halber Bogen statt eines vollen Rings. Bekannte Form, darum etwas näher an anderen Apps."))

dots = f'<div style="display: flex; justify-content: center; gap: 5px">' + "".join(f'<div style="width: 6px; height: 6px; border-radius: 3px; background: {G if i==0 else "#C9D2C6"}"></div>' for i in range(2)) + '</div>'
H.append(phone(header()+card(row(small("Seite 1 von 2: Zugeführt",TX,12,700)) + f'<div style="font-size: 28px; font-weight: 800">900<span style="font-size: 13px; color: {MU}; font-weight: 500"> / 2.840 kcal</span></div>' + bar(32,G,10) + macros3("bars") + dots) + meals_list(2),
    7, "Zwei Seiten", "Seite 1 Zugeführt, Seite 2 Verbraucht, zum Wischen. Übersichtlich, aber Sie wollten kein Hin und Her (Video 06:54)."))

pie = f'<div style="display: flex; align-items: center; gap: 12px"><svg width="92" height="92" viewBox="0 0 32 32" aria-hidden="true"><circle r="16" cx="16" cy="16" fill="#E6EBE4"/><circle r="8" cx="16" cy="16" fill="none" stroke="{FAT}" stroke-width="16" stroke-dasharray="15.8 50.3" transform="rotate(-90 16 16)"/><circle r="8" cx="16" cy="16" fill="none" stroke="{KH}" stroke-width="16" stroke-dasharray="0 15.8 11.3 50.3" transform="rotate(-90 16 16)"/><circle r="8" cx="16" cy="16" fill="none" stroke="{PRO}" stroke-width="16" stroke-dasharray="0 27.1 3.2 50.3" transform="rotate(-90 16 16)"/></svg><div style="display: flex; flex-direction: column; gap: 4px"><div style="font-size: 22px; font-weight: 800">900 kcal</div>{small("auf dem Teller von 2.840")}{delta_chip("Noch 1.940")}</div></div>'
H.append(phone(header()+card(pie + macros3("cols")) + card(row(small("Verbraucht",TX,12,700), small("361 kcal",G,12,700))) + meals_list(2),
    8, "Teller", "Der Tag als Teller, aufgeteilt nach Eiweiß, Kohlenhydraten und Fett. Passt zum Namen GainPlate, zeigt aber den Verbrauch nur klein."))

tl = f'<div style="position: relative; height: 70px"><div style="position: absolute; left: 0; right: 0; top: 34px; height: 2px; background: {LINE}"></div>' + "".join(f'<div style="position: absolute; left: {x}%; top: {28 - s//2}px; width: {s}px; height: {s}px; border-radius: 50%; background: {c}; margin-left: -{s//2}px"></div><div style="position: absolute; left: {x}%; top: 48px; margin-left: -20px; width: 40px; text-align: center; font-size: 9px; color: {MU}">{l}</div>' for x,s,c,l in [(10,18,G,"Früh"),(45,22,G,"Mittag"),(80,12,"#C9D2C6","Abend")]) + '</div>'
H.append(phone(header()+card(small("Dein Tag",TX,12,700) + tl + row(small("900 von 2.840 kcal",TX,12,700), delta_chip("Noch 1.940"))) + card(macros3("bars")) + card(move_row()),
    9, "Tageslauf", "Die Mahlzeiten als Punkte entlang des Tages, Größe nach Kalorien. Schön, aber zeigt die Bilanz weniger direkt."))

H.append(phone(header()+f'<div style="padding: 30px 6px; display: flex; flex-direction: column; gap: 8px; align-items: flex-start"><div style="font-size: 54px; font-weight: 800; letter-spacing: -2px; color: {UNDER}">1.940</div>{small("kcal kannst du heute noch essen.",TX,14,600)}{small("900 gegessen · 361 verbraucht · Ziel 2.840",MU,12)}<div style="margin-top: 8px; padding: 8px 12px; border-radius: 10px; border: 1px solid {LINE}; background: #fff; font-size: 12px; font-weight: 700; color: {G}">Details ansehen</div></div>' + meals_list(2),
    10, "Nur eine Zahl", "Ganz ruhig: nur der Rest groß, Details auf Antippen. Sehr eigen, aber Makros und Bewegung sind versteckt."))

board("Heute.dc.html", "1 · Startseite „Heute“: 10 Varianten", "Alle zeigen dieselben Beispielzahlen aus Ihrem Video (Ziel 2.840 kcal, gegessen 900, 8.008 Schritte, 361 kcal verbrannt). Wasser, Ballaststoffe, Zucker und Salz sind ausgeblendet. Platz 1 passt nach Ihren Angaben am besten.", H)

# ================= 2. KALENDER =================
WD = ["Mo","Di","Mi","Do","Fr","Sa","So"]
def weekstrip(sel=2, marks=(0,1,2), mini=False, start=7):
    cells = []
    for i,d in enumerate(WD):
        num = start+i
        on = i == sel
        mk = f'<div style="width: 4px; height: 4px; border-radius: 2px; background: {G if i in marks else "transparent"}"></div>'
        extra = ""
        if mini:
            hgt = [60,85,32,0,0,0,0][i]
            extra = f'<div style="width: 6px; height: 24px; background: #E6EBE4; border-radius: 3px; display: flex; align-items: flex-end"><div style="width: 6px; height: {hgt}%; background: {OK if hgt<90 else OVER}; border-radius: 3px"></div></div>'
        cells.append(f'<div style="display: flex; flex-direction: column; align-items: center; gap: 3px; width: 30px">{small(d,MU,9)}<div style="width: 26px; height: 26px; border-radius: 8px; background: {G if on else "transparent"}; color: {"#fff" if on else TX}; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700">{num}</div>{extra or mk}</div>')
    return f'<div style="display: flex; justify-content: space-between">{"".join(cells)}</div>'

def month(sel=9, colored=False, heat=False, nums=True):
    cells = ['<div></div>']  # Dec 2026 starts Tuesday
    import random
    random.seed(4)
    for d in range(1,32):
        on = d == sel
        logged = d <= 9 or False
        bgc = "#EEF1EC" if (heat and not nums) else "transparent"
        col = TX
        if heat and d <= 9:
            bgc = ["#CFE6D7","#9CCCAE","#5FA77E"][d%3]
        if on:
            bgc = G; col = "#fff"
        dot = ""
        if colored and d <= 9 and not on:
            dot = f'<div style="width: 4px; height: 4px; border-radius: 2px; background: {[OK,OK,OVER,UNDER][d%4]}"></div>'
        elif not heat and d <= 9 and not on:
            dot = f'<div style="width: 4px; height: 4px; border-radius: 2px; background: {G}"></div>'
        label = str(d) if nums else ""
        cells.append(f'<div style="height: 28px; border-radius: 7px; background: {bgc}; color: {col}; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 1px; font-size: 11px; font-weight: 600">{label}{dot}</div>')
    head = "".join(f'<div style="text-align: center; font-size: 9px; color: {MU}">{d}</div>' for d in WD)
    return f'<div style="display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); gap: 2px">{head}{"".join(cells)}</div>'

def seg3(active="Monat"):
    return f'<div style="display: flex; background: #E6EBE4; border-radius: 9px; padding: 2px">' + "".join(f'<div style="flex: 1; text-align: center; padding: 5px 0; border-radius: 7px; font-size: 11px; font-weight: 700; background: {"#fff" if t==active else "transparent"}; color: {TX if t==active else MU}">{t}</div>' for t in ["Woche","Monat","Jahr"]) + '</div>'

def year(style="fields"):
    out = []
    names = ["Jan","Feb","Mär","Apr","Mai","Jun","Jul","Aug","Sep","Okt","Nov","Dez"]
    counts = [0,0,0,0,0,0,0,0,0,0,12,9]
    for i,n in enumerate(names):
        if style == "fields":
            cells = "".join(f'<div style="height: 5px; border-radius: 1px; background: {G if (i==11 and d<9) or (i==10 and d%3!=0) else "#E3E8E1"}"></div>' for d in range(30))
            out.append(f'<div style="padding: 5px; border-radius: 8px; background: {"#E3F1E8" if i==11 else "transparent"}; display: flex; flex-direction: column; gap: 3px">{row(small(n,TX,10,700), small(str(counts[i]) if counts[i] else "–",MU,9))}<div style="display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); gap: 1px">{cells}</div></div>')
        else:
            out.append(f'<div style="display: flex; align-items: center; gap: 6px">{small(n,TX,10,700)}<div style="flex: 1">{bar(counts[i]*100/31,G,7)}</div>{small(f"{counts[i]} Tage" if counts[i] else "–",MU,9)}</div>')
    if style == "fields":
        return f'<div style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 4px">{"".join(out)}</div>'
    return f'<div style="display: flex; flex-direction: column; gap: 6px">{"".join(out)}</div>'

def calhead(btn="Monat"):
    return row(f'<div><div style="font-size: 16px; font-weight: 800; white-space: nowrap">Dezember 2026</div>{small("Tippen zum Aufklappen")}</div>', logo())

stub = card(row(small("1.940 kcal übrig",TX,12,700), delta_chip("Im Plan",OK,"#E3F1E8")) + bar(32,G,8))
C = []
C.append(phone(calhead() + seg3("Monat") + card(month()) + small("Darunter rutscht die Startseite nach unten.",MU,10) + stub, 1, "Klappt auf, mit Umschalter",
    "Wochenleiste antippen: Der Monat klappt an Ort und Stelle auf, die Seite rutscht nach unten. Umschalter Woche | Monat | Jahr. Genau wie im Video beschrieben (02:35, 03:37)."))
C.append(phone(calhead() + seg3("Monat") + card(month(colored=True)) + row(*[row(f'<div style="width: 7px; height: 7px; border-radius: 4px; background: {c}"></div>', small(t,MU,9), gap=3, just="flex-start") for t,c in [("im Ziel",OK),("zu viel",OVER),("zu wenig",UNDER)]], just="flex-start", gap=10) + stub, 2, "Aufklappen mit Ziel-Farben",
    "Wie Platz 1, aber jeder Tag zeigt mit einem Farbpunkt, ob er im Ziel war. Mehr Nutzen, etwas mehr Farbe."))
C.append(phone(calhead() + seg3("Jahr") + card(year("fields")) + stub, 3, "Jahr als Felder",
    "Lesbares Jahr: 12 kleine Monate mit gefüllten Feldern für Tage mit Einträgen und der Zahl der Tage. Löst „hässlich, man sieht nichts“ (02:59)."))
C.append(phone(calhead() + seg3("Woche") + card(weekstrip(mini=True)) + small("Leiste unter jedem Tag: Anteil vom Ziel",MU,10) + stub, 4, "Woche mit Tagesleisten",
    "Die Wochenleiste zeigt unter jedem Tag eine kleine Leiste mit dem gegessenen Anteil. Auf einen Blick sieht man die Woche."))
C.append(phone(calhead() + card(weekstrip() + f'<div style="display: flex; justify-content: center"><div style="width: 36px; height: 5px; border-radius: 3px; background: #B9C3B6"></div></div>') + small("Griff nach unten ziehen: Monat, weiter ziehen: Jahr",MU,10) + stub, 5, "Ziehgriff",
    "Kein Knopf: Man zieht den Griff unter der Woche nach unten, und der Kalender wächst. Elegant, aber schwerer zu entdecken."))
C.append(phone(calhead() + seg3("Jahr") + card(year("list")) + stub, 6, "Jahr als Liste",
    "Jeder Monat ist eine Zeile mit Leiste: „12 Tage eingetragen“. Sehr gut lesbar, aber man sieht die einzelnen Tage nicht."))
C.append(phone(calhead() + seg3("Monat") + card(month(heat=True, nums=False)) + small("Dunkler = näher am Ziel",MU,10) + stub, 7, "Monat als Farbfelder",
    "Felder ohne Zahlen, dunkler je näher am Ziel. Sieht modern aus, die Zahl erscheint erst beim Antippen."))
two = f'<div style="display: flex; flex-direction: column; gap: 6px">{weekstrip(sel=9)}{weekstrip(sel=2, marks=(0,1,2))}</div>'
C.append(phone(calhead() + seg3("Woche") + card(weekstrip(sel=2) + weekstrip(sel=9, marks=(), start=14)) + small("Zwei Wochen statt einer",MU,10) + stub, 8, "Zwei Wochen",
    "Diese und nächste Woche zugleich. Etwas mehr Überblick ohne viel Platz."))
strip = f'<div style="display: flex; gap: 6px; overflow: hidden">' + "".join(f'<div style="flex-shrink: 0; width: 34px; padding: 6px 0; border-radius: 10px; background: {G if d==9 else "#fff"}; border: 1px solid {LINE}; text-align: center; color: {"#fff" if d==9 else TX}"><div style="font-size: 9px">{WD[(d+0)%7]}</div><div style="font-size: 13px; font-weight: 700">{d}</div></div>' for d in range(5,14)) + '</div>'
C.append(phone(calhead() + strip + small("Endlos wischen, nach links und rechts",MU,10) + stub, 9, "Endlos-Streifen",
    "Ein waagerechter Streifen aller Tage zum Wischen. Schnell für gestern und morgen, aber kein Monat und kein Jahr."))
C.append(phone(row(f'<div style="display: flex; align-items: center; gap: 10px">{icon("chev",MU,16).replace("M9 6l6 6-6 6","M15 6l-6 6 6 6")}<div style="font-size: 16px; font-weight: 800">Mi, 9. Dez.</div>{icon("chev",MU,16)}</div>', logo()) + small("Datum antippen öffnet den Monat",MU,10) + stub + card(macros3("bars")), 10, "Nur Pfeile",
    "Ganz knapp: Pfeile für den Vortag und den nächsten Tag, das Datum öffnet den Monat. Spart Platz, zeigt aber nichts vom Verlauf."))
board("Kalender.dc.html", "2 · Kalender: 10 Varianten", "Ohne Uhrzeiten, ohne Extra-Fenster: Der Kalender wächst an Ort und Stelle (Woche, Monat, Jahr). Tage mit Einträgen sind markiert.", C)

# ================= 3. KOPFZEILE + MENÜLEISTE =================
M = []
filler = card(row(small("1.940 kcal übrig",TX,12,700), delta_chip("Im Plan",OK,"#E3F1E8")) + bar(32,G,8) + macros3("bars")) + meals_list(2)
M.append(phone(header() + filler, 1, "Erhöhter Foto-Knopf in der Mitte",
    "Runder grüner Foto-Knopf in der Mitte, leicht über der Leiste. Logo rechts oben. Die Mitte ist sofort klar, und Cal AI hat ihn an Stelle 2."))
M.append(phone(header() + filler, 2, "Schwebende Leiste", "Die Leiste schwebt als runde Kapsel über dem Inhalt, Foto-Knopf mittig. Sehr modern und deutlich anders.", tab=tabbar(style="float").replace('<div style="width: 50px; height: 50px; margin-top: -22px;','<div style="width: 50px; height: 50px; margin-top: 0;')))
M.append(phone(header() + filler, 3, "Foto-Knopf mit Wort", "In der Mitte steht „Foto“ mit Symbol. Am verständlichsten für neue Nutzer.", tab=tabbar(style="label")))
M.append(phone(row(f'<div><div style="font-size: 13px; color: {MU}">Guten Abend</div><div style="font-size: 18px; font-weight: 800">Heute</div></div>', logo()) + filler, 4, "Kopfzeile mit Gruß",
    "Oben links ein kurzer Gruß je Tageszeit, rechts das Logo. Freundlich und persönlich."))
M.append(phone(row(f'<div style="font-size: 22px; font-weight: 800; letter-spacing: -0.5px">Mi, 9.12.</div>', logo(name=False, size=18)) + filler, 5, "Datum groß, Zeichen klein",
    "Datum als große Überschrift, rechts nur das GainPlate-Zeichen ohne Namen. Ruhig, viel Platz."))
M.append(phone(header() + filler, 6, "Eckiger Foto-Knopf", "Foto-Knopf als abgerundetes Viereck, gleiche Höhe wie die Leiste. Eigene Form, weniger auffällig.", tab=tabbar(style="square")))
M.append(phone(row(row(icon("fire",OVER,16), small("5 Tage am Stück",TX,11,700), gap=4, just="flex-start"), logo()) + f'<div style="font-size: 18px; font-weight: 800">Heute</div>' + filler, 7, "Kopfzeile mit Serie",
    "Links die Serie („5 Tage am Stück“), rechts das Logo. Motiviert, braucht aber etwas Platz."))
M.append(phone(header() + filler, 8, "Nur Symbole", "Leiste ohne Wörter, nur Symbole, Foto grün in der Mitte. Sehr aufgeräumt, aber schwerer zu verstehen.", tab=tabbar(style="icons")))
notch = f'<div style="position: absolute; left: 0; right: 0; bottom: 0; height: 62px; background: #fff; border-top: 1px solid {LINE}; display: flex; align-items: center; justify-content: space-around; padding: 0 6px 6px">' + "".join(f'<div style="display: flex; flex-direction: column; align-items: center; gap: 2px; width: 44px">{icon(k,G if k=="home" else MU,18)}<div style="font-size: 9px; color: {G if k=="home" else MU}">{l}</div></div>' if k!="cam" else f'<div style="width: 60px; height: 60px; margin-top: -40px; border-radius: 30px; background: {BG}; display: flex; align-items: center; justify-content: center"><div style="width: 46px; height: 46px; border-radius: 23px; background: {TX}; display: flex; align-items: center; justify-content: center">{icon("cam","#fff",20)}</div></div>' for k,l in [("home","Heute"),("list","Mahlzeiten"),("cam",""),("chart","Fortschritt"),("user","Profil")]) + '</div>'
M.append(phone(header() + filler, 9, "Ausschnitt in der Leiste", "Der Foto-Knopf sitzt in einer runden Aussparung der Leiste, dunkel statt grün. Auffällig, aber schwerer Look.", tab=notch))
fab = tabbar().replace(f'<div style="width: 50px; height: 50px; margin-top: -22px; border-radius: 25px; background: {G}; border: 4px solid {BG}; display: flex; align-items: center; justify-content: center">{icon("cam","#fff",20)}</div>', "") + f'<div style="position: absolute; right: 14px; bottom: 76px; width: 52px; height: 52px; border-radius: 26px; background: {G}; display: flex; align-items: center; justify-content: center">{icon("cam","#fff",22)}</div>'
M.append(phone(header() + filler, 10, "Foto-Knopf schwebt rechts", "Der Knopf schwebt rechts unten über dem Inhalt, die Leiste hat nur vier Bereiche. Bekannt aus anderen Apps, aber nicht in der Mitte.", tab=fab))
board("Leiste.dc.html", "3 · Kopfzeile und Menüleiste: 10 Varianten", "Logo rechts oben, Foto-Knopf in der Mitte (Video 01:39 und 09:15). Unten: Heute · Mahlzeiten · Foto · Fortschritt · Profil. Das Logo ist ein Platzhalter, das endgültige bestimmen Sie.", M)

# ================= 4. MAHLZEITEN =================
MEALS = [("Haferflocken mit Beeren","420 kcal","3 ×"),("Linsensalat","480 kcal","2 ×"),("Vollkornbrot mit Käse","350 kcal","5 ×"),("Hähnchen mit Reis","640 kcal","4 ×"),("Joghurt mit Nüssen","260 kcal","6 ×")]
def mhead():
    return row(f'<div style="font-size: 18px; font-weight: 800">Mahlzeiten</div>', logo())
def searchbox(t="Frühere Mahlzeiten suchen"):
    return f'<div style="display: flex; align-items: center; gap: 6px; padding: 9px 10px; border-radius: 12px; background: #fff; border: 1px solid {LINE}">{icon("search",MU,15)}{small(t,MU,11)}</div>'
def addbtn(t="Mahlzeit eintragen"):
    return f'<div style="display: flex; align-items: center; justify-content: center; gap: 6px; height: 40px; border-radius: 12px; background: {G}; color: #fff; font-size: 12px; font-weight: 700">{icon("plus","#fff",15)}{t}</div>'
def mrow(n,k,c,plus=True,thumb=True,extra=""):
    th = f'<div style="width: 30px; height: 30px; border-radius: 8px; background: #E3EADF; flex-shrink: 0"></div>' if thumb else ""
    pl = f'<div style="width: 28px; height: 28px; border-radius: 9px; border: 1px solid {LINE}; display: flex; align-items: center; justify-content: center; flex-shrink: 0">{icon("plus",G,14)}</div>' if plus else ""
    return f'<div style="display: flex; align-items: center; gap: 8px">{th}<div style="flex: 1; min-width: 0">{small(n,TX,11,600)}{small(k+" · "+c,MU,10)}{extra}</div>{pl}</div>'
def chips(items, act=0):
    return f'<div style="display: flex; gap: 6px; flex-wrap: wrap">' + "".join(f'<div style="padding: 5px 9px; border-radius: 9px; font-size: 10px; font-weight: 700; background: {G if i==act else "#fff"}; color: {"#fff" if i==act else TX}; border: 1px solid {G if i==act else LINE}">{t}</div>' for i,t in enumerate(items)) + '</div>'
ACTIVE = "list"
ML = []
ML.append(phone(mhead() + addbtn() + searchbox() + small("Gemerkt",TX,12,700) + chips(["Haferflocken","Linsensalat","Joghurt"],-1) + small("Zuletzt gegessen",TX,12,700) + card("".join(mrow(*m) for m in MEALS[:4])), 1, "Eintragen, Suche, Gemerkt, Zuletzt",
    "Oben „Mahlzeit eintragen“, dann Suche, gemerkte Gerichte als Chips und die Liste „Zuletzt gegessen“ mit Plus zum Wiedereintragen. So ist es gebaut (GP-0294)."))
ML.append(phone(mhead() + searchbox() + chips(["Häufig","Zuletzt","Gemerkt"]) + card("".join(mrow(*m) for m in sorted(MEALS, key=lambda x: -int(x[2][0])))), 2, "Umschalter Häufig | Zuletzt | Gemerkt",
    "Ein Umschalter wechselt zwischen häufig, zuletzt und gemerkt. Eine Liste statt drei, sehr aufgeräumt."))
sugg = card(small("Passt noch in deinen Tag (1.940 kcal frei)",TX,12,700) + "".join(mrow(*m) for m in MEALS[1:4]))
ML.append(phone(mhead() + addbtn() + sugg + small("Zuletzt gegessen",TX,12,700) + card("".join(mrow(*m) for m in MEALS[:2])), 3, "Vorschläge für den Rest",
    "Oben Gerichte, die noch in Ihr heutiges Budget passen. Eigener Nutzen, den Cal AI so nicht hat."))
grid = f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px">' + "".join(f'<div style="background: #fff; border: 1px solid {LINE}; border-radius: 14px; overflow: hidden"><div style="height: 58px; background: {c}"></div><div style="padding: 7px">{small(n,TX,10,600)}{small(k,MU,9)}</div></div>' for (n,k,_),c in zip(MEALS[:4],["#E3EADF","#EDE3D6","#DCE6EE","#E8E1EC"])) + '</div>'
ML.append(phone(mhead() + searchbox() + grid, 4, "Foto-Raster",
    "Gerichte als Kacheln mit dem eigenen Foto. Sehr anschaulich, wenn Fotos da sind; ohne Fotos eher leer."))
groups = "".join(card(small(g,TX,12,700) + mrow(*m)) for g,m in [("Frühstück",MEALS[0]),("Mittag",MEALS[1]),("Abend",MEALS[3]),("Zwischendurch",MEALS[4])])
ML.append(phone(mhead() + addbtn() + groups, 5, "Nach Tageszeit",
    "Gruppiert nach Frühstück, Mittag, Abend und Zwischendurch. Hilft beim schnellen Finden zur passenden Zeit."))
ML.append(phone(mhead() + f'<div style="padding: 14px 0 4px; font-size: 20px; font-weight: 800; line-height: 1.2">Was hast du gegessen?</div>' + searchbox("Gericht eingeben oder suchen") + chips(["Haferflocken","Linsensalat","Brot mit Käse","Joghurt"],-1) + small("Oder per Foto: Knopf in der Mitte",MU,10), 6, "Suche zuerst",
    "Die Seite ist eine große Frage mit Suchfeld, darunter Schnellwahl. Sehr schnell für Wiederholer."))
def mbar(): return f'<div style="margin-top: 3px; display: flex; height: 4px; border-radius: 2px; overflow: hidden; width: 90px"><div style="width: 25%; background: {PRO}"></div><div style="width: 55%; background: {KH}"></div><div style="width: 20%; background: {FAT}"></div></div>'
ML.append(phone(mhead() + searchbox() + card("".join(mrow(*m, extra=mbar()) for m in MEALS)), 7, "Mit Nährwert-Leiste",
    "Jede Zeile zeigt eine kleine Leiste aus Eiweiß, Kohlenhydraten und Fett. Mehr Information, etwas dichter."))
fav = f'<div style="display: flex; gap: 8px; overflow: hidden">' + "".join(f'<div style="flex-shrink: 0; width: 110px; background: #fff; border: 1px solid {LINE}; border-radius: 14px; padding: 8px; display: flex; flex-direction: column; gap: 4px"><div style="height: 50px; border-radius: 9px; background: #E3EADF"></div>{small(n,TX,10,600)}{small(k,MU,9)}</div>' for n,k,_ in MEALS[:3]) + '</div>'
ML.append(phone(mhead() + small("Gemerkt",TX,12,700) + fav + small("Zuletzt gegessen",TX,12,700) + card("".join(mrow(*m) for m in MEALS[:3])), 8, "Gemerkt als Karussell",
    "Gemerkte Gerichte groß zum Wischen, darunter die letzten. Schön, braucht aber viel Platz."))
days = "".join(card(small(d,TX,12,700) + "".join(mrow(*m, plus=False) for m in ms)) for d,ms in [("Heute",MEALS[:1]),("Gestern",MEALS[1:3]),("Montag",MEALS[3:4])])
ML.append(phone(mhead() + days, 9, "Nach Tagen",
    "Wie ein Tagebuch: Heute, Gestern, Montag. Vertraut, aber doppelt sich mit dem Kalender auf Heute."))
ML.append(phone(mhead() + searchbox() + card("".join(f'<div style="display: flex; justify-content: space-between; padding: 3px 0; border-bottom: 1px solid {LINE}">{small(n,TX,11,600)}{small(k,MU,11)}</div>' for n,k,_ in MEALS)), 10, "Schlichte Liste",
    "Nur Namen und Kalorien. Sehr schnell, aber ohne Bilder und ohne Merken."))
board("Mahlzeiten.dc.html", "4 · Mahlzeiten: 10 Varianten", "Neuer Bereich neben dem Foto-Knopf: frühere Mahlzeiten wiederfinden und mit einem Tipp für heute eintragen.", ML, )

# ================= 5. FORTSCHRITT =================
def fhead(): return row(f'<div style="font-size: 18px; font-weight: 800">Fortschritt</div>', logo())
def goalpath():
    return card(row(small("Weg zum Zielgewicht",TX,12,700), small("20 %",G,12,700)) + f'<div style="position: relative; height: 26px"><div style="position: absolute; left: 0; right: 0; top: 11px; height: 4px; background: #E6EBE4; border-radius: 2px"></div><div style="position: absolute; left: 0; width: 20%; top: 11px; height: 4px; background: {G}; border-radius: 2px"></div><div style="position: absolute; left: 20%; top: 5px; width: 16px; height: 16px; margin-left: -8px; border-radius: 8px; background: #fff; border: 3px solid {G}; box-sizing: border-box"></div></div>' + row(small("Start 78,3 kg",MU,10), small("Jetzt 79,3 kg",TX,10,700), small("Ziel 83,3 kg",MU,10)))
def bmiscale():
    return card(row(small("BMI",TX,12,700), small("23,4 · Normalgewicht",OK,11,700)) + f'<div style="position: relative; height: 22px"><div style="display: flex; height: 8px; border-radius: 4px; overflow: hidden; margin-top: 10px"><div style="width: 17.5%; background: #A9C3E6"></div><div style="width: 32.5%; background: #9CCCAE"></div><div style="width: 25%; background: #F0CB8E"></div><div style="width: 25%; background: #E9A788"></div></div><div style="position: absolute; left: 42%; top: 2px; width: 3px; height: 22px; background: {TX}; border-radius: 2px"></div></div>' + row(*[small(t,MU,9) for t in ["15","18,5","25","30","35"]]))
def daycal():
    vals = [(2900,"So"),(2600,"Mo"),(3300,"Di"),(900,"Mi"),(0,"Do"),(0,"Fr"),(0,"Sa")]
    bars = "".join(f'<div style="flex: 1; display: flex; flex-direction: column; align-items: center; gap: 3px"><div style="position: relative; width: 14px; height: 70px; background: #EEF1EC; border-radius: 4px; display: flex; align-items: flex-end"><div style="width: 14px; height: {min(100,v*100/3400)}%; background: {OK if 2700<=v<=3250 else (OVER if v>3250 else UNDER)}; border-radius: 4px"></div><div style="position: absolute; left: -2px; right: -2px; top: 16%; height: 2px; background: {TX}"></div></div>{small(d,MU,9)}</div>' for v,d in vals)
    return card(row(small("Tageskalorien: Ziel und tatsächlich",TX,12,700)) + f'<div style="display: flex">{bars}</div>' + small("Ø 2.430 kcal · 1 von 3 Tagen im Ziel · Strich = Ziel",MU,10))
def energy():
    return card(row(small("Energiebilanz diese Woche",TX,12,700)) + row(small("Ø gegessen 2.430",TX,11,600), small("Ø verbraucht 2.650",TX,11,600)) + bar(92,UNDER,8) + small("Rund 220 kcal Defizit pro Tag (geschätzt)",UNDER,11,700))
PH = 680
ACTIVE = "chart"
F = []
F.append(phone(fhead() + goalpath() + bmiscale() + daycal() + energy(), 1, "Vier Karten aus Leisten und Skalen",
    "Weg zum Zielgewicht, BMI-Skala, Tageskalorien mit Ziel-Strich, Energiebilanz. Keine Ringe, deckt alles aus dem Video ab (10:53). So ist es gebaut (GP-0295)."))
kp = f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px">{tile("Gewicht","79,3 kg","+1,0 seit Start",G)}{tile("BMI","23,4","Normalgewicht",OK)}{tile("Ø Tageskalorien","2.430","Ziel 2.840")}{tile("Bilanz","−220","kcal pro Tag",UNDER)}</div>'
F.append(phone(fhead() + kp + goalpath() + daycal(), 2, "Kennzahlen oben, Diagramme darunter",
    "Vier Zahlenkacheln als Übersicht, darunter die Details. Schnell zu lesen, Diagramme erst beim Weiterscrollen."))
pm = "".join(f'<div style="flex: 1; display: flex; flex-direction: column; align-items: center; gap: 2px"><div style="height: 40px; width: 14px; display: flex; align-items: flex-end">{"" if v<0 else f"<div style=\"width: 14px; height: {v}%; background: {OVER}; border-radius: 3px 3px 0 0\"></div>"}</div><div style="height: 2px; width: 18px; background: {TX}"></div><div style="height: 40px; width: 14px">{"" if v>=0 else f"<div style=\"width: 14px; height: {-v}%; background: {UNDER}; border-radius: 0 0 3px 3px\"></div>"}</div>{small(d,MU,9)}</div>' for v,d in [(30,"So"),(-20,"Mo"),(60,"Di"),(-70,"Mi"),(-10,"Do"),(20,"Fr"),(-40,"Sa")])
F.append(phone(fhead() + card(small("Plus und Minus je Tag",TX,12,700) + f'<div style="display: flex">{pm}</div>' + row(small("oben: zu viel",OVER,10,600), small("unten: Defizit",UNDER,10,600))) + goalpath() + bmiscale(), 3, "Plus-Minus-Säulen",
    "Jeder Tag als Säule über oder unter der Null-Linie. Zeigt die Bilanz sehr direkt und sieht eigenständig aus."))
steps = f'<div style="display: flex; align-items: flex-end; gap: 3px; height: 70px">' + "".join(f'<div style="flex: 1; height: {h}%; background: {"#9CCCAE" if i<6 else G}; border-radius: 3px 3px 0 0"></div>' for i,h in enumerate([40,44,43,50,55,58,62])) + '</div>'
F.append(phone(fhead() + card(row(small("Gewicht, Woche für Woche",TX,12,700), small("+1,0 kg",G,11,700)) + steps + small("Jede Stufe = Wochenmittel",MU,10)) + goalpath() + bmiscale(), 4, "Gewicht als Treppe",
    "Statt einer Linie steigt das Gewicht als Treppe aus Wochen-Stufen. Ruhiger als tägliche Schwankungen, gut für Muskelaufbau."))
heat = f'<div style="display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); gap: 3px">' + "".join(f'<div style="height: 18px; border-radius: 4px; background: {["#E6EBE4","#CFE6D7","#9CCCAE","#5FA77E","#F0CB8E"][(i*7)%5] if i<30 else "#F4F6F3"}"></div>' for i in range(35)) + '</div>'
F.append(phone(fhead() + card(small("Kalorien im Monat",TX,12,700) + heat + small("Grün = im Ziel, gelb = darüber",MU,10)) + goalpath() + energy(), 5, "Monat als Farbfelder",
    "Jeder Tag des Monats als Feld, eingefärbt nach Ziel. Man sieht Muster wie schwache Wochenenden."))
thermo = f'<div style="display: flex; gap: 14px; align-items: center"><div style="position: relative; width: 16px; height: 110px; border-radius: 8px; background: linear-gradient(#E9A788, #F0CB8E 30%, #9CCCAE 55%, #A9C3E6)"><div style="position: absolute; left: -6px; right: -6px; top: 54%; height: 3px; background: {TX}"></div></div><div><div style="font-size: 26px; font-weight: 800">23,4</div>{small("BMI · Normalgewicht",OK,11,700)}{small("18,5 bis 25 ist Normalgewicht",MU,10)}</div></div>'
F.append(phone(fhead() + card(thermo) + goalpath() + daycal(), 6, "BMI als Thermometer",
    "Der BMI als senkrechte Skala. Auffällig, aber nur eine Kennzahl im Mittelpunkt."))
F.append(phone(fhead() + card(f'<div style="font-size: 13px; font-weight: 700; line-height: 1.4">Diese Woche: Du hast an 3 von 7 Tagen eingetragen und im Schnitt 2.430 kcal gegessen. Dein Gewicht stieg um 0,3 kg.</div>' + small("Wochenbericht · Mo 7. bis So 13. Dez.",MU,10)) + goalpath() + energy(), 7, "Wochenbericht in Worten",
    "Oben ein kurzer Satz über die Woche, dann die Karten. Sehr verständlich, gut für Einsteiger."))
F.append(phone(fhead() + f'<div style="padding: 20px 4px; display: flex; flex-direction: column; gap: 6px">{small("Gewicht",MU,12)}<div style="font-size: 44px; font-weight: 800; letter-spacing: -1px">79,3 kg</div>{small("+1,0 kg seit Start · noch 4,0 kg bis zum Ziel",G,12,700)}</div>' + goalpath() + f'<div style="display: flex; justify-content: center; gap: 5px">' + "".join(f'<div style="width: 6px; height: 6px; border-radius: 3px; background: {G if i==0 else "#C9D2C6"}"></div>' for i in range(4)) + '</div>', 8, "Eine Zahl je Seite",
    "Je Seite eine große Kennzahl (Gewicht, BMI, Kalorien, Bilanz) zum Wischen. Klar, aber mit Hin und Her."))
F.append(phone(fhead() + card(small("Wenn es so weitergeht",TX,12,700) + f'<div style="font-size: 20px; font-weight: 800">Ziel in etwa 16 Wochen</div>' + small("Bei +0,25 kg pro Woche. Nur eine Schätzung.",MU,10)) + goalpath() + daycal(), 9, "Prognose",
    "Zeigt, wann das Ziel beim jetzigen Tempo erreicht wäre. Motivierend, aber nur eine Schätzung."))
tab = card("".join(f'<div style="display: flex; justify-content: space-between; padding: 4px 0; border-bottom: 1px solid {LINE}">{small(a,TX,11,500)}{small(b,TX,11,700)}</div>' for a,b in [("Gewicht","79,3 kg"),("Änderung seit Start","+1,0 kg"),("BMI","23,4"),("Ø Tageskalorien","2.430 kcal"),("Ø Verbrauch","2.650 kcal"),("Tage im Ziel","1 von 3")]))
F.append(phone(fhead() + tab, 10, "Nur Zahlen",
    "Eine schlichte Tabelle ohne Grafik. Sehr genau, aber nicht das „interessante Dashboard“ aus dem Video."))
board("Fortschritt.dc.html", "5 · Fortschritt: 10 Varianten", "BMI, Gewichtsverlauf und Weg zum Ziel, Tageskalorien Ziel gegen tatsächlich, Energiebilanz. Andere Formen als bei Cal AI: Leisten, Skalen, Strecken statt Linien und Ringen.", F)

# ================= 6. PROFIL =================
def phead(): return row(f'<div style="font-size: 18px; font-weight: 800">Profil</div>', logo())
def prow(ic, t, last=False, iconbg=None):
    ib = f'<div style="width: 26px; height: 26px; border-radius: 8px; background: {iconbg}; display: flex; align-items: center; justify-content: center">{icon(ic,"#fff",14)}</div>' if iconbg else icon(ic,G,16)
    return f'<div style="display: flex; align-items: center; gap: 9px; padding: 6px 0; {"" if last else "border-bottom: 1px solid " + LINE}">{ib}<div style="flex: 1; font-size: 11px; font-weight: 600">{t}</div>{icon("chev",MU,14)}</div>'
GROUPS = [("Dein Plan",[("target","Ziel und Tagesmengen"),("user","Meine Angaben")]),("Du und die App",[("gear","Darstellung und Einheiten"),("cal","Erinnerungen")]),("Deine Daten",[("data","Export und Sicherung"),("lock","Alles löschen")]),("Hilfe und Rechtliches",[("help","Hilfe und Fragen"),("lock","Datenschutz und Rechtliches")])]
def groups(iconbg=None, title=True):
    return "".join((small(g,MU,10,700) if title else "") + card("".join(prow(i,t,k==len(rs)-1,iconbg) for k,(i,t) in enumerate(rs)), pad=8) for g,rs in GROUPS)
PH = 700
ACTIVE = "user"
P = []
P.append(phone(phead() + groups(), 1, "Vier Gruppen, neue Reihenfolge",
    "Dein Plan, Du und die App, Deine Daten, Hilfe und Rechtliches. Wichtiges zuerst, Namen leicht geändert, ohne Instagram und TikTok. So ist es gebaut (GP-0296)."))
pcard = card(row(f'<div style="display: flex; align-items: center; gap: 10px"><div style="width: 40px; height: 40px; border-radius: 12px; background: #E3F1E8; display: flex; align-items: center; justify-content: center">{icon("user",G,20)}</div><div>{small("Dein Plan",MU,10)}<div style="font-size: 14px; font-weight: 800">Muskeln aufbauen</div>{small("2.840 kcal · 122 g Eiweiß",MU,10)}</div></div>', small("Ändern",G,11,700)))
P.append(phone(phead() + pcard + groups(title=False)[:], 2, "Plan-Karte oben",
    "Oben eine Karte mit Ziel und Tagesmengen zum Ändern, darunter die Liste. Das Wichtigste ist sofort sichtbar."))
P.append(phone(phead() + groups(iconbg=G), 3, "Farbige Symbole",
    "Wie Platz 1, aber jedes Symbol in einem grünen Feld. Lebendiger, leicht verspielter."))
numbers = f'<div style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 6px">{tile("Größe","182","cm")}{tile("Gewicht","79,3","kg")}{tile("Alter","34","Jahre")}</div>'
P.append(phone(phead() + numbers + groups(title=False), 4, "Deine Zahlen oben",
    "Größe, Gewicht und Alter als Kacheln oben, darunter die Liste. Praktisch, wenn man oft nachsieht."))
P.append(phone(phead() + chips(["Plan","Einstellungen","Hilfe"]) + card("".join(prow(i,t,k==1) for k,(i,t) in enumerate(GROUPS[0][1]))) + pcard, 5, "Drei Reiter oben",
    "Plan, Einstellungen, Hilfe als Umschalter. Kurze Seiten, aber man sieht nicht alles auf einmal."))
tiles6 = f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px">' + "".join(f'<div style="background: #fff; border: 1px solid {LINE}; border-radius: 14px; padding: 10px; display: flex; flex-direction: column; gap: 6px">{icon(i,G,18)}{small(t,TX,10,600)}</div>' for i,t in [("target","Ziel und Tagesmengen"),("user","Meine Angaben"),("gear","Darstellung"),("cal","Erinnerungen"),("data","Export und Sicherung"),("help","Hilfe und Fragen")]) + '</div>'
P.append(phone(phead() + tiles6 + small("Datenschutz und Rechtliches · Alles löschen",MU,10), 6, "Kacheln",
    "Die Punkte als Kacheln im Raster. Modern, aber lange Namen werden eng."))
acc = "".join(card(row(small(g,TX,12,700), icon("chev",MU,14)), pad=10) for g,_ in GROUPS)
P.append(phone(phead() + acc, 7, "Zum Aufklappen",
    "Nur vier Gruppen-Überschriften, die man aufklappt. Sehr kurz, aber ein Tipp mehr."))
P.append(phone(phead() + searchbox("Einstellung suchen") + groups(), 8, "Mit Suche",
    "Wie Platz 1 mit einem Suchfeld oben. Hilft erst, wenn es viele Punkte gibt."))
P.append(phone(phead() + "".join(f'<div style="font-size: 13px; font-weight: 600; padding: 7px 0; border-bottom: 1px solid {LINE}">{t}</div>' for _,rs in GROUPS for _,t in rs), 9, "Nur Text",
    "Eine schlichte Liste ohne Symbole und Gruppen. Sehr ruhig, aber schwerer zu überblicken."))
P.append(phone(phead() + card(row(small("Diese Woche",TX,12,700), small("3 Tage eingetragen",G,11,700)) + bar(43,G,6)) + groups(), 10, "Mit Wochenstand",
    "Oben ein kleiner Wochenstand, dann die Liste. Etwas Motivation, doppelt sich aber mit Fortschritt."))
board("Profil.dc.html", "6 · Profil: 10 Varianten", "Die wichtigen Punkte bleiben, Reihenfolge und Namen leicht anders, ohne Instagram, TikTok und Gruppe (Video 11:23).", P)

# ================= 7. GESAMTBILD =================
def style_phone(rank, name, desc, acc, bg, cardbg, border, r, txt=TX, mu=MU, dark=False, shadow=False, macro=(PRO,KH,FAT)):
    cb = f"border: 1px solid {border}; " if border else ""
    sh = "box-shadow: 0 4px 14px rgba(0,0,0,0.08); " if shadow else ""
    def cc(inner): return f'<div style="background: {cardbg}; {cb}{sh}border-radius: {r}px; padding: 12px; display: flex; flex-direction: column; gap: 8px">{inner}</div>'
    def sm(t,c=None,s=11,w=500): return small(t, c or mu, s, w)
    tr = "#2A332D" if dark else "#E6EBE4"
    mac = "".join(f'<div style="display: flex; flex-direction: column; gap: 3px">{row(sm(n,txt,11,600), sm(v,mu,11))}{bar(p,c,6,tr,min(3,r//4))}</div>' for (n,v,p),c in zip([("Eiweiß","15 / 122 g",12),("Kohlenhydrate","81 / 397 g",20),("Fett","56 / 85 g",66)], macro))
    content = (row(f'<div><div style="font-size: 18px; font-weight: 800; color: {txt}">Heute</div>{sm("Mittwoch, 9. Dezember")}</div>', logo(acc))
      + cc(row(f'<div><div style="font-size: 28px; font-weight: 800; color: {txt}">1.940</div>{sm("kcal übrig von 2.840")}</div>') + bar(32,acc,10,tr,min(5,r//3)) + mac)
      + cc(row(sm("Verbraucht",txt,12,700), sm("361 kcal",acc,12,700)))
      + f'<div style="display: flex; align-items: center; justify-content: center; height: 44px; border-radius: {min(r,22)}px; background: {acc}; color: {"#0B0D0C" if dark else "#fff"}; font-size: 12px; font-weight: 700">Mahlzeit eintragen</div>')
    tb = tabbar(bg=cardbg, acc=acc).replace(f"border: 4px solid {BG}", f"border: 4px solid {bg}")
    if dark:
        tb = tb.replace(f"border-top: 1px solid {LINE}", "border-top: 1px solid #2A332D").replace(MU, "#A9B4AD")
    return phone(content, rank, name, desc, bg=bg, tab=tb)
PH = 560
ACTIVE = "home"
S = []
S.append(style_phone(1, "Tiefgrün und Salbei", "Tiefgrüne Knöpfe, leicht grünlicher Grund, Karten mit feinem Rand statt Schatten, Ecken 14. Leicht, modern, klar anders als Schwarz-Weiß. So ist es gebaut (GP-0297).", G, BG, "#FFFFFF", LINE, 14))
S.append(style_phone(2, "Warmes Creme und Oliv", "Cremefarbener Grund mit Olivgrün. Wärmer und gemütlicher, passt zu Essen.", "#4F5D1E", "#F7F4EC", "#FFFFFF", "#E5E0D2", 14))
S.append(style_phone(3, "Petrol", "Petrolblau als Hauptfarbe auf kühlem Grund. Frisch und sachlich, eher Gesundheits-Look.", "#145E6E", "#EFF4F5", "#FFFFFF", "#D7E2E4", 14))
S.append(style_phone(4, "Kantiger Stil", "Kleine Ecken (6), kräftige Ränder. Wirkt technisch und präzise, ganz anders als runde Apps.", G, "#F4F5F2", "#FFFFFF", "#C9D0C6", 6))
S.append(style_phone(5, "Sehr weich", "Große Ecken (24) und sanfte Schatten statt Rändern. Freundlich, aber näher am üblichen App-Stil.", G, "#F3F6F1", "#FFFFFF", None, 24, shadow=True))
S.append(style_phone(6, "Terrakotta", "Ziegelrot als Akzent auf hellem Grund. Sehr warm und auffällig; Rot kann aber nach Warnung aussehen.", "#A4492A", "#FAF6F2", "#FFFFFF", "#EADFD6", 14))
S.append(style_phone(7, "Pastell-Flächen", "Jede Karte in einer zarten eigenen Farbe. Verspielt und eigenständig, aber unruhiger.", G, "#FFFFFF", "#EEF5EA", None, 16))
S.append(style_phone(8, "Grau mit grünen Zahlen", "Fast ohne Farbe, nur die wichtigen Zahlen grün. Sehr ruhig und edel, aber wenig Charakter.", "#2E6B45", "#F5F5F4", "#FFFFFF", "#E2E2E0", 12))
S.append(style_phone(9, "Kräftiges Hellgrün", "Leuchtendes Grün auf Weiß. Sportlich und frisch, aber lauter als Platz 1.", "#237A2E", "#FFFFFF", "#F6F8F5", "#E3E8E1", 14))
S.append(style_phone(10, "Dunkel", "Dunkler Grund mit hellgrünem Akzent. Elegant, aber Cal AI ist ebenfalls dunkel; darum zuletzt.", "#5DD27A", "#0B0D0C", "#171B19", "#2A332D", 14, txt="#F1F4F2", mu="#A9B4AD", dark=True))
board("Gesamtbild.dc.html", "7 · Gesamtbild: 10 Stile", "Gleicher Bildschirm in zehn Stilen: Farbe, Grund, Kartenform, Ecken. Ziel aus dem Video (11:55): leicht und modern, aber erkennbar anders als Cal AI.", S)

# ================= MAIN =================
links = [("Heute.dc.html","1 · Startseite „Heute“","Platz 1: Alles auf einen Blick"),("Kalender.dc.html","2 · Kalender","Platz 1: Klappt auf, mit Umschalter"),("Leiste.dc.html","3 · Kopfzeile und Menüleiste","Platz 1: Erhöhter Foto-Knopf in der Mitte"),("Mahlzeiten.dc.html","4 · Mahlzeiten","Platz 1: Eintragen, Suche, Gemerkt, Zuletzt"),("Fortschritt.dc.html","5 · Fortschritt","Platz 1: Vier Karten aus Leisten und Skalen"),("Profil.dc.html","6 · Profil","Platz 1: Vier Gruppen, neue Reihenfolge"),("Gesamtbild.dc.html","7 · Gesamtbild","Platz 1: Tiefgrün und Salbei")]
items = "".join(f'<a href="{f}" style="text-decoration: none; display: flex; flex-direction: column; gap: 6px; padding: 18px; border: 1px solid {LINE}; border-radius: 14px; background: #FFFFFF"><span style="font-size: 17px; font-weight: 800; color: {TX}">{t}</span><span style="font-size: 14px; color: {G}; font-weight: 600">{s}</span></a>' for f,t,s in links)
main = f'''<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>GainPlate Varianten Übersicht</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap">
<style>
body{{margin:0}}
a{{color:{G}}}a:hover{{color:#123D26}}
</style>
</helmet>
<div style="width: 1520px; height: 640px; box-sizing: border-box; padding: 48px 56px; background: {BG}; font-family: Inter, system-ui, sans-serif; color: {TX}; display: flex; flex-direction: column; gap: 22px">
<div style="display: flex; align-items: center; gap: 14px">{logo(G, True, 22)}</div>
<h1 style="margin: 0; font-size: 44px; font-weight: 800; letter-spacing: -1px">Varianten zum Abstimmen</h1>
<p style="margin: 0; font-size: 17px; color: {MU}; line-height: 1.5; max-width: 1100px">Für jeden Bildschirm zehn Entwürfe, sortiert nach Ihrem Video vom 9. Dezember. Platz 1 ist meine Empfehlung und entspricht dem, was GainPlate schon gebaut hat. Wählen Sie je Bildschirm eine Nummer; Mischungen sind möglich (zum Beispiel „Heute 1, aber mit der Waage aus 2“).</p>
<div style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 14px">{items}</div>
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":1520,"height":640}}}}'>
class Component extends DCLogic {{
renderVals() {{
return {{}};
}}
}}
</script>
</body>
</html>'''
open(os.path.join(ROOT, "Main.dc.html"), "w").write(main)

# ---------- canvas.json ----------
HS = json.load(open("/tmp/claude-0/s/077261698456/scratchpad/gpvar-prev/h.json")) if os.path.exists("/tmp/claude-0/s/077261698456/scratchpad/gpvar-prev/h.json") else {}
order = ["Main.dc.html"] + [f for f,_,_ in links]
boards = {"Main.dc.html": {"x": 0, "y": 0, "w": 1520, "h": 640, "title": "Übersicht", "is_interactive": True}}
titles = {f:t for f,t,_ in links}
y = 640 + 120
for i,(f,t,_) in enumerate(links):
    col = i % 2; rowi = i // 2
    boards[f] = {"x": col*(1520+80), "y": 760 + rowi*(1800+120), "w": 1520, "h": HS.get(f,1560), "title": t}
canvas = {"v":3,"createdOnFiles":{"v":1,"at":datetime.datetime.now(datetime.UTC).strftime("%Y-%m-%dT%H:%M:%SZ")},"title":"GainPlate – Varianten je Bildschirm","launch":{"view":"canvas"},"pages":[],"boards":boards,"order":order,"notes":{},"designSystems":[]}
json.dump(canvas, open(os.path.join(ROOT, "canvas.json"), "w"), ensure_ascii=False, indent=1)
for f in order: print(f, os.path.getsize(os.path.join(ROOT,f)))

# ================= GROSSE ANSICHT (eine Seite, echte Größe) =================
SECTIONS = [("heute","1 · Startseite „Heute“",H),("kalender","2 · Kalender",C),("leiste","3 · Kopfzeile und Menüleiste",M),("mahlzeiten","4 · Mahlzeiten",ML),("fortschritt","5 · Fortschritt",F),("profil","6 · Profil",P),("gesamtbild","7 · Gesamtbild",S)]
nav = "".join(f'<a href="#{i}" style="text-decoration: none; padding: 12px 16px; border-radius: 12px; border: 1px solid {LINE}; background: #FFFFFF; font-size: 16px; font-weight: 700; color: {G}">{t}</a>' for i,t,_ in SECTIONS)
secs = ""
for i,t,lst in SECTIONS:
    items = "".join(f'<div style="zoom: {{{{z}}}}">{p}</div>' for p in lst)
    secs += f'<section id="{i}" style="display: flex; flex-direction: column; gap: 20px; padding-top: 12px"><h2 style="margin: 0; font-size: 26px; font-weight: 800; letter-spacing: -0.3px">{t}</h2><div style="display: flex; flex-wrap: wrap; gap: 36px 28px; justify-content: center">{items}</div><a href="#oben" style="align-self: center; font-size: 15px; font-weight: 700; padding: 12px 16px">Nach oben</a></section>'
gross = f'''<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>GainPlate Varianten in echter Größe</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap">
<style>
body{{margin:0;background:#FFFFFF}}
a{{color:{G}}}a:hover{{color:#123D26}}
</style>
</helmet>
<div id="oben" style="box-sizing: border-box; max-width: 1400px; margin: 0 auto; padding: 20px 12px 60px; background: #FFFFFF; font-family: Inter, system-ui, sans-serif; color: {TX}; display: flex; flex-direction: column; gap: 28px">
<div style="display: flex; flex-direction: column; gap: 10px">
<h1 style="margin: 0; font-size: 30px; font-weight: 800; letter-spacing: -0.5px">GainPlate: Varianten in echter Größe</h1>
<p style="margin: 0; font-size: 16px; color: {MU}; line-height: 1.5">Jede Variante ist so groß wie auf dem Handy. Tippen Sie auf einen Bildschirm, um dorthin zu springen. Platz 1 ist jeweils meine Empfehlung.</p>
<div style="display: flex; flex-wrap: wrap; gap: 8px">{nav}</div>
</div>
{secs}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":1280,"height":GROSS_H}}}}'>
class Component extends DCLogic {{
fit() {{
var w = (typeof window !== 'undefined' && window.innerWidth) ? window.innerWidth : 1280;
var z = Math.min(1.45, Math.max(1, (w - 28) / 272));
if (!this.state || this.state.z !== z) this.setState({{ z: z }});
}}
componentDidMount() {{
this.onResize = () => this.fit();
window.addEventListener('resize', this.onResize);
this.fit();
}}
componentWillUnmount() {{
window.removeEventListener('resize', this.onResize);
}}
renderVals() {{
return {{ z: (this.state && this.state.z) || 1.4 }};
}}
}}
</script>
</body>
</html>'''
GH = HS.get("Gross.dc.html", 12000)
open(os.path.join(ROOT, "Gross.dc.html"), "w").write(gross.replace("GROSS_H", str(GH)))
canvas["boards"]["Gross.dc.html"] = {"x": 3200, "y": 0, "w": 1280, "h": GH, "title": "Große Ansicht (alle 70)", "expand": "fill", "is_interactive": True}
canvas["order"].append("Gross.dc.html")
canvas["launch"] = {"view": "focused", "file": "Gross.dc.html"}
canvas["createdOnFiles"]["at"] = "2026-12-09T19:53:38Z"
for f,hh in [("Heute.dc.html",1580),("Kalender.dc.html",1560),("Leiste.dc.html",1560),("Mahlzeiten.dc.html",1560),("Fortschritt.dc.html",1820),("Profil.dc.html",1840),("Gesamtbild.dc.html",1560)]:
    canvas["boards"][f]["h"] = hh
json.dump(canvas, open(os.path.join(ROOT, "canvas.json"), "w"), ensure_ascii=False, indent=1)
print("Gross", os.path.getsize(os.path.join(ROOT,"Gross.dc.html")), GH)

# ================= RUNDE 2: nach Rückmeldung Niels (9.12. abends) =================
PH = 730; ACTIVE = "home"
def calbtn():
    return f'<div style="width: 30px; height: 30px; border-radius: 9px; border: 1px solid {LINE}; background: #fff; display: flex; align-items: center; justify-content: center">{icon("cal",G,16)}</div>'
def top2(month_open=False):
    wk = weekstrip()
    head = row(f'<div><div style="font-size: 18px; font-weight: 800">Heute</div><div style="font-size: 11px; color: {MU}; white-space: nowrap">Mi, 9. Dezember</div></div>', row(calbtn(), logo(), gap=8))
    return wk + head
def nut_field():
    m = [("Eiweiß",15,122,PRO),("Kohlenhydrate",81,397,KH),("Fett",56,85,FAT)]
    rows = "".join(f'<div style="display: flex; flex-direction: column; gap: 3px">{row(small(n,TX,11,600), small(f"{a} g · Richtwert {b} g",MU,10))}{bar(a*100/b,c,5)}</div>' for n,a,b,c in m)
    return card(row(small("Nährwerte",TX,12,700), small("nur zur Orientierung",MU,10)) + rows)
def today_list():
    items = [("Haferflocken mit Beeren","420 kcal"),("Linsensalat","480 kcal")]
    out = "".join(f'<div style="display: flex; align-items: center; gap: 8px"><div style="width: 34px; height: 34px; border-radius: 9px; background: #E3EADF; flex-shrink: 0"></div><div style="flex: 1">{small(a,TX,12,600)}</div>{small(b,MU,11)}</div>' for a,b in items)
    return f'<div style="display: flex; flex-direction: column; gap: 8px">{row(small("Heute eingetragen",TX,12,700), small("+ Mahlzeit eintragen",G,11,700))}{out}</div>'
SOLLTXT = small("Ziel: Zunehmen · 300 bis 800 kcal über deinem Tagesbedarf",MU,10) + small("Sollbereich ändern",G,11,700)
def band_bar():
    return f'''<div style="position: relative; height: 62px"><div style="position: absolute; right: 0; top: 0; font-size: 10px; color: {OK}; font-weight: 700">Sollbereich 2.840–3.340</div><div style="position: absolute; left: 0; right: 0; top: 22px; height: 16px; border-radius: 8px; background: #E6EBE4"></div><div style="position: absolute; left: 74.7%; width: 13.2%; top: 18px; height: 24px; border-radius: 6px; background: #BFE3CB; border: 2px solid {OK}; box-sizing: border-box"></div><div style="position: absolute; left: 0; width: 23.7%; top: 22px; height: 16px; border-radius: 8px; background: {G}"></div><div style="position: absolute; left: 66.8%; top: 16px; width: 2px; height: 28px; background: {TX}"></div><div style="position: absolute; left: 0; top: 48px; font-size: 9px; color: {MU}">0</div><div style="position: absolute; left: 66.8%; top: 48px; margin-left: -96px; width: 100px; text-align: right; white-space: nowrap; font-size: 9px; color: {MU}">Tagesbedarf 2.540</div></div>'''
R = []
R.append(phone(top2() + card(row(small("Kalorien heute",TX,12,700), delta_chip("Noch 1.940")) + f'<div style="font-size: 28px; font-weight: 800">900<span style="font-size: 13px; color: {MU}; font-weight: 500"> kcal gegessen</span></div>' + band_bar() + SOLLTXT) + nut_field() + today_list(),
    1, "Leiste mit Sollband", "Eine Leiste von 0 bis über das Ziel. Das grüne Band ist Ihr Sollbereich, der Strich Ihr Tagesbedarf. Man sieht sofort, wie weit es noch ist und ob man darüber liegt."))
zones = f'''<div style="position: relative; height: 62px"><div style="position: absolute; left: 0; right: 0; top: 16px; height: 16px; display: flex; border-radius: 8px; overflow: hidden"><div style="width: 10%; background: #D9DEE6"></div><div style="width: 25%; background: #A9C3E6"></div><div style="width: 30%; background: #D5DAD3"></div><div style="width: 25%; background: #9CCCAE"></div><div style="width: 10%; background: #F0CB8E"></div></div><div style="position: absolute; left: 65%; width: 25%; top: 12px; height: 24px; border: 2px solid {OK}; border-radius: 6px; box-sizing: border-box"></div><div style="position: absolute; left: 50%; top: 10px; width: 2px; height: 28px; background: {TX}"></div><div style="position: absolute; left: 0; top: 0; font-size: 9px; font-weight: 700; color: {UNDER}">◀ jetzt 1.640 darunter</div><div style="position: absolute; left: 10%; width: 25%; top: 40px; text-align: center; font-size: 9px; color: {MU}">Abnehmen</div><div style="position: absolute; left: 35%; width: 30%; top: 40px; text-align: center; font-size: 9px; color: {MU}">Halten</div><div style="position: absolute; left: 65%; width: 25%; top: 40px; text-align: center; font-size: 9px; color: {OK}; font-weight: 700">Dein Soll</div><div style="position: absolute; left: 50%; margin-left: 5px; top: 0; font-size: 9px; color: {MU}">Bedarf</div></div>'''.replace("◀ ","")
R.append(phone(top2() + card(row(small("Wo du heute stehst",TX,12,700), small("900 kcal gegessen",MU,11)) + zones + small("Mit weiteren 1.940 bis 2.440 kcal liegst du heute in deinem Sollbereich.",TX,11,600) + SOLLTXT) + nut_field() + today_list(),
    2, "Zonen um den Tagesbedarf", "Die Mitte ist Ihr Tagesbedarf. Links Abnehmen, Mitte Halten, rechts Zunehmen. Ihr eigener Sollbereich ist umrandet. Zeigt am klarsten, in welchem Bereich man landet."))
vert = f'''<div style="display: flex; gap: 14px; align-items: stretch"><div style="position: relative; width: 26px; height: 150px; border-radius: 9px; background: #E6EBE4"><div style="position: absolute; left: -3px; right: -3px; bottom: 74.7%; height: 13.2%; border: 2px solid {OK}; background: #BFE3CB; border-radius: 6px; box-sizing: border-box"></div><div style="position: absolute; left: 0; right: 0; bottom: 0; height: 23.7%; background: {G}; border-radius: 9px"></div><div style="position: absolute; left: -5px; right: -5px; bottom: 66.8%; height: 2px; background: {TX}"></div></div><div style="flex: 1; display: flex; flex-direction: column; justify-content: space-between"><div>{small("Sollbereich",OK,10,700)}<div style="font-size: 14px; font-weight: 800">2.840 bis 3.340 kcal</div></div><div>{small("Tagesbedarf",MU,10)}<div style="font-size: 12px; font-weight: 700">2.540 kcal</div></div><div>{small("Gegessen",MU,10)}<div style="font-size: 22px; font-weight: 800">900 kcal</div>{delta_chip("Noch 1.940")}</div></div></div>'''
R.append(phone(top2() + card(vert + SOLLTXT) + nut_field() + today_list(),
    3, "Säule mit Sollband", "Eine Säule, die sich füllt. Oben das grüne Band als Ziel. Anders als alles bei Cal AI, braucht aber mehr Höhe."))
arc = f'''<div style="position: relative; height: 104px; display: flex; justify-content: center"><svg width="200" height="106" viewBox="0 0 200 106" aria-hidden="true"><path d="M16 100a84 84 0 0 1 168 0" fill="none" stroke="#E6EBE4" stroke-width="14" stroke-linecap="round"/><path d="M148.6 31.5a84 84 0 0 1 21.6 22.3" fill="none" stroke="{OK}" stroke-width="20"/><path d="M16 100a84 84 0 0 1 10.6-40.9" fill="none" stroke="{G}" stroke-width="14" stroke-linecap="round"/></svg><div style="position: absolute; bottom: 0; text-align: center"><div style="font-size: 24px; font-weight: 800">900</div>{small("kcal gegessen")}</div></div>'''
R.append(phone(top2() + card(arc + row(small("Sollbereich 2.840–3.340 kcal",OK,11,700), delta_chip("Noch 1.940")) + SOLLTXT) + nut_field() + today_list(),
    4, "Bogen mit Sollband", "Ein halber Bogen, das Sollband ist als dickes grünes Stück eingezeichnet. Hübsch, aber näher an bekannten Apps."))

# Ziel-Bildschirm
def goalseg(active):
    return f'<div style="display: flex; background: #E6EBE4; border-radius: 9px; padding: 2px">' + "".join(f'<div style="flex: 1; text-align: center; padding: 7px 0; border-radius: 7px; font-size: 11px; font-weight: 700; background: {"#fff" if t==active else "transparent"}; color: {TX if t==active else MU}">{t}</div>' for t in ["Abnehmen","Halten","Zunehmen"]) + '</div>'
def slider(l, r, warn=False):
    # scale -1000..+1000 -> 0..100 %
    a = (l+1000)/20; b = (r+1000)/20
    col = OVER if warn else OK
    return f'''<div style="position: relative; height: 66px"><div style="position: absolute; left: 0; right: 0; top: 22px; height: 10px; display: flex; border-radius: 5px; overflow: hidden"><div style="width: 10%; background: #F0CB8E"></div><div style="width: 25%; background: #A9C3E6"></div><div style="width: 30%; background: #D5DAD3"></div><div style="width: 25%; background: #9CCCAE"></div><div style="width: 10%; background: #F0CB8E"></div></div><div style="position: absolute; left: {a}%; width: {b-a}%; top: 19px; height: 16px; background: {col}; opacity: 0.35; border-radius: 4px"></div><div style="position: absolute; left: {a}%; top: 14px; margin-left: -11px; width: 22px; height: 26px; border-radius: 8px; background: #fff; border: 3px solid {col}; box-sizing: border-box"></div><div style="position: absolute; left: {b}%; top: 14px; margin-left: -11px; width: 22px; height: 26px; border-radius: 8px; background: #fff; border: 3px solid {col}; box-sizing: border-box"></div><div style="position: absolute; left: 50%; top: 12px; width: 2px; height: 30px; background: {TX}"></div><div style="position: absolute; left: 0; top: 48px; font-size: 9px; color: {MU}">−1.000</div><div style="position: absolute; left: 50%; margin-left: -30px; width: 60px; text-align: center; top: 48px; font-size: 9px; color: {MU}">Tagesbedarf</div><div style="position: absolute; right: 0; top: 48px; font-size: 9px; color: {MU}">+1.000</div></div>'''
def goalhead():
    return row(f'<div style="font-size: 16px; font-weight: 800; white-space: nowrap">Dein Kalorien-Ziel</div>', logo())
def savebtn():
    return f'<div style="display: flex; align-items: center; justify-content: center; height: 44px; border-radius: 12px; background: {G}; color: #fff; font-size: 13px; font-weight: 700">Übernehmen</div>'
Z = []
Z.append(phone(goalhead() + small("Was möchtest du erreichen?",TX,12,700) + goalseg("Zunehmen")
    + card(row(small("Dein Tagesbedarf",TX,12,700), small("2.540 kcal",TX,12,800)) + small("Errechnet aus deinen Angaben (Größe, Gewicht, Alter, Bewegung).",MU,10))
    + card(row(small("Dein Sollbereich",TX,12,700), delta_chip("Empfohlen",OK,"#E3F1E8")) + slider(300,800) + f'<div style="font-size: 18px; font-weight: 800">2.840 bis 3.340 kcal</div>' + small("Das sind 300 bis 800 kcal über deinem Tagesbedarf. Du kannst beide Griffe verschieben.",MU,10))
    + savebtn(), 1, "Ziel einstellen: empfohlen", "Eigener Bildschirm für das Ziel. Oben Abnehmen, Halten oder Zunehmen. Darunter der Bereich mit zwei Griffen zum Verschieben. Die App schlägt den Bereich vor.", tab=""))
lockz = f'<div style="position: absolute; left: 0; width: 10%; top: 14px; height: 26px; border-radius: 6px; background: repeating-linear-gradient(135deg, #C9CFC7 0 4px, #EEF1EC 4px 8px); border: 1px solid #8A958D; box-sizing: border-box"></div>'
Z.append(phone(goalhead() + small("Was möchtest du erreichen?",TX,12,700) + goalseg("Abnehmen")
    + card(row(small("Dein Tagesbedarf",TX,12,700), small("2.540 kcal",TX,12,800)) + small("Errechnet aus deinen Angaben (Größe, Gewicht, Alter, Bewegung).",MU,10))
    + card(row(small("Dein Sollbereich",TX,12,700), delta_chip("An der Grenze",OVER,"#FBEBD9")) + slider(-800,-300,True).replace('<div style="position: absolute; left: 50%; top: 12px;', lockz + '<div style="position: absolute; left: 50%; top: 12px;') + f'<div style="font-size: 18px; font-weight: 800">1.740 bis 2.240 kcal</div>' + small("Das sind 300 bis 800 kcal unter deinem Tagesbedarf.",MU,10))
    + f'<div style="display: flex; gap: 8px; padding: 10px; border-radius: 12px; background: #FBEBD9; border: 1px solid #E9C89B; font-size: 11px; color: #6B3A05; line-height: 1.4; font-weight: 600"><div style="flex-shrink: 0">{icon("lock","#6B3A05",16)}</div><div>Weniger geht nicht. Zum Schutz deiner Gesundheit lässt die App kein größeres Minus zu. Der gestreifte Teil ist gesperrt.</div></div>'
    + savebtn(), 2, "Ziel einstellen: Schutzgrenze", "Zu wenig lässt sich nicht einstellen: Der Griff bleibt an der Schutzgrenze stehen, der gestreifte Teil ist gesperrt, und ein Hinweis erklärt es. Wo die Grenze genau liegt, wird noch mit Quellen festgelegt.", tab=""))

# Mahlzeiten Verbund
ACTIVE = "list"
def mr(n, k, fits=False):
    tag = f'<div style="margin-top: 2px"><span style="padding: 1px 6px; border-radius: 6px; background: #E3F1E8; color: {OK}; font-size: 9px; font-weight: 700; white-space: nowrap">passt noch</span></div>' if fits else ""
    return f'<div style="display: flex; align-items: center; gap: 8px"><div style="width: 34px; height: 34px; border-radius: 9px; background: #E3EADF; flex-shrink: 0"></div><div style="flex: 1; font-size: 12px; font-weight: 600">{n}{tag}</div><div style="font-size: 11px; color: {MU}; font-weight: 600; white-space: nowrap">{k}</div><div style="width: 28px; height: 28px; border-radius: 9px; border: 1px solid {LINE}; display: flex; align-items: center; justify-content: center; flex-shrink: 0">{icon("plus",G,14)}</div></div>'
MV = []
MV.append(phone(mhead() + addbtn() + card(row(small("Passt noch in deinen Tag",TX,12,700), f'<div style="font-size: 11px; color: {G}; font-weight: 700; white-space: nowrap">1.940 kcal frei</div>') + mr("Hähnchen mit Reis","640 kcal") + mr("Linsensalat","480 kcal"))
    + small("Frühstück",MU,10,700) + card(mr("Haferflocken mit Beeren","420 kcal") + mr("Joghurt mit Nüssen","260 kcal"), pad=10)
    + small("Mittag",MU,10,700) + card(mr("Linsensalat","480 kcal"), pad=10)
    + small("Abend",MU,10,700) + card(mr("Vollkornbrot mit Käse","350 kcal"), pad=10),
    1, "Verbund: Vorschläge oben, dann nach Tageszeit", "Oben „Mahlzeit eintragen“ und was noch in den Tag passt. Darunter alle früheren Mahlzeiten nach Tageszeit. Jede Zeile zeigt sofort die Kalorien; Plus trägt sie ein, und der Rest wird kleiner."))
MV.append(phone(mhead() + addbtn() + chips(["Früh","Mittag","Abend","Snack"], 2) + small("1.940 kcal frei bis zum Sollbereich",G,11,700)
    + card(mr("Hähnchen mit Reis","640 kcal",True) + mr("Vollkornbrot mit Käse","350 kcal",True) + mr("Linsensalat","480 kcal",True) + mr("Haferflocken mit Beeren","420 kcal",True)),
    2, "Verbund: Tageszeit als Reiter", "Die Tageszeit wählt man oben. In der Liste steht bei jedem Gericht ein kleines „passt noch“. Kürzer, aber man sieht nur eine Tageszeit auf einmal."))


# ---- Fortschritt neu (Rückmeldung Teil 3) ----
PH = 800; ACTIVE = "chart"
SC = ["#1E5E3B","#3F9A63","#A9D8B8","#E3E8E1","#F2D675","#EBA455","#D9772B","#C43D2E"]
SCT = ["#fff","#fff",TX,TX,TX,TX,"#fff","#fff"]
def goalcard():
    return card(row(small("Dein Ziel: Zunehmen",TX,12,700), small("ändern",G,11,700)) + f'<div style="font-size: 16px; font-weight: 800">Sollbereich 2.840 bis 3.340 kcal</div>' + small("Diese Woche an 1 von 3 Tagen im Sollbereich. Heute läuft noch.",MU,10))
def daycal2():
    vals = [(2900,"So",0,""),(2600,"Mo",4,"−"),(3500,"Di",5,"+"),(900,"Mi",3,""),(0,"Do",3,""),(0,"Fr",3,""),(0,"Sa",3,"")]
    bars = "".join(f'<div style="flex: 1; display: flex; flex-direction: column; align-items: center; gap: 3px; position: relative; z-index: 1"><div style="width: 16px; height: 90px; display: flex; align-items: flex-end"><div style="width: 16px; height: {v*100/3800}%; background: {SC[c] if v and d!="Mi" else "#8A958D"}; border-radius: 4px 4px 0 0"></div></div>{small(d,MU,9)}</div>' for v,d,c,s in vals)
    return card(small("Tageskalorien gegen Sollbereich",TX,12,700) + f'<div style="position: relative"><div style="position: absolute; left: 0; right: 0; top: {90-90*0.879:.0f}px; height: {90*0.132:.0f}px; background: #CFE8D7; border-top: 1px dashed {OK}; border-bottom: 1px dashed {OK}"></div><div style="display: flex">{bars}</div></div>' + small("Grünes Band = Sollbereich. So im Band, Mo knapp darunter, Di darüber. Grau = heute, läuft noch.",MU,10))
def monthheat():
    cats = [1,0,4,2,5,0,1,6,3]
    marks = ["","","−","","+","","","−",""]
    cells = ['<div></div>']
    for d in range(1,32):
        if d <= 9:
            c = cats[d-1]
            cells.append(f'<div style="height: 26px; border-radius: 6px; background: {SC[c]}; color: {SCT[c]}; display: flex; align-items: center; justify-content: center; font-size: 10px; font-weight: 700">{d}{marks[d-1]}</div>')
        else:
            cells.append(f'<div style="height: 26px; border-radius: 6px; border: 1px solid {LINE}; box-sizing: border-box; color: {MU}; display: flex; align-items: center; justify-content: center; font-size: 10px">{d}</div>')
    head = "".join(f'<div style="text-align: center; font-size: 9px; color: {MU}">{d}</div>' for d in WD)
    leg = [("genau im Soll",0),("im Soll",1),("fast",2),("läuft noch",3),("etwas daneben",4),("daneben",5),("weit daneben",6),("viel zu wenig / zu viel",7)]
    legend = "".join(f'<div style="display: flex; align-items: center; gap: 4px"><div style="width: 10px; height: 10px; border-radius: 3px; background: {SC[c]}"></div><div style="font-size: 9px; color: {MU}">{n}</div></div>' for n,c in leg)
    return card(row(small("Kalorien im Monat",TX,12,700), small("Dezember",MU,10)) + f'<div style="display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); gap: 3px">{head}{"".join(cells)}</div>' + f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 4px 8px">{legend}</div>' + small("− heißt darunter, + heißt darüber.",MU,10))
def energy2():
    return card(small("Energiebilanz diese Woche",TX,12,700) + row(small("Ø gegessen 3.000",TX,11,600), small("Tagesbedarf 2.540",TX,11,600)) + f'<div style="position: relative; height: 16px"><div style="position: absolute; left: 0; right: 0; top: 4px; height: 8px; border-radius: 4px; background: #E6EBE4"></div><div style="position: absolute; left: 65%; width: 25%; top: 0; height: 16px; border-radius: 5px; background: #CFE8D7; border: 1px solid {OK}; box-sizing: border-box"></div><div style="position: absolute; left: 50%; top: 0; width: 2px; height: 16px; background: {TX}"></div><div style="position: absolute; left: 73%; top: 1px; width: 14px; height: 14px; margin-left: -7px; border-radius: 7px; background: {G}"></div></div>' + small("Im Schnitt 460 kcal über dem Tagesbedarf: im Sollbereich.",OK,11,700))
def numbers():
    rows = [("Ziel","Zunehmen"),("Sollbereich","2.840–3.340 kcal"),("Tagesbedarf","2.540 kcal"),("Ø gegessen (3 Tage)","3.000 kcal"),("Ø Plus zum Bedarf","+460 kcal"),("Tage im Sollbereich","1 von 3"),("Gewicht","79,3 kg"),("Seit Start","+1,0 kg"),("Noch bis zum Ziel","4,0 kg"),("BMI","23,4")]
    return card(small("Alle Zahlen",TX,12,700) + "".join(f'<div style="display: flex; justify-content: space-between; padding: 3px 0; border-bottom: 1px solid {LINE}">{small(a,TX,11,500)}{small(b,TX,11,700)}</div>' for a,b in rows))
FN = []
FN.append(phone(fhead() + goalcard() + daycal2() + monthheat(), 1, "Fortschritt neu: oberer Teil", "Oben das Ziel mit Sollbereich. Die Tageskalorien zeigen das grüne Band, man sieht drüber und drunter. Der Monat in Ihrer Farbfolge von Dunkelgrün bis Rot."))
FN.append(phone(fhead() + energy2() + goalpath() + numbers(), 2, "Fortschritt neu: unterer Teil", "Weiter unten: Energiebilanz der Woche gegen den Sollbereich, der Weg zum Zielgewicht und am Ende alle Zahlen als Tabelle."))


# ---- Profil: Reihenfolgen (Rückmeldung Teil 4) ----
PH = 640; ACTIVE = "user"
IT = {"ziel":("target","Ziel und Sollbereich"),"ang":("user","Meine Angaben"),"dar":("gear","Darstellung und Einheiten"),"eri":("cal","Erinnerungen"),"exp":("data","Export und Sicherung"),"del":("lock","Alles löschen"),"hil":("help","Hilfe und Fragen"),"rec":("lock","Datenschutz und Rechtliches")}
def pgroups(gs):
    return "".join(small(g,MU,10,700) + card("".join(prow(IT[k][0],IT[k][1],i==len(ks)-1) for i,k in enumerate(ks)), pad=8) for g,ks in gs)
PR = []
PR.append(phone(phead() + pgroups([("Dein Plan",["ziel","ang"]),("Du und die App",["dar","eri"]),("Deine Daten",["exp","del"]),("Hilfe und Rechtliches",["hil","rec"])]), 1, "Plan zuerst", "Ziel und Sollbereich ganz oben, weil man das am häufigsten ändert. Dann die App, dann die Daten, Hilfe am Ende."))
PR.append(phone(phead() + pgroups([("Über dich",["ang","ziel"]),("Deine Daten",["exp","del"]),("Die App",["dar","eri"]),("Hilfe und Rechtliches",["hil","rec"])]), 2, "Person zuerst", "Erst Ihre Angaben, dann das Ziel, dann gleich Ihre Daten. Betont, dass alles Ihnen gehört."))
PR.append(phone(phead() + pgroups([("Oft gebraucht",["ziel","eri","dar"]),("Selten gebraucht",["ang","exp","hil"]),("Rechtliches und Löschen",["rec","del"])]), 3, "Häufiges zuerst", "Sortiert danach, wie oft man etwas braucht. „Alles löschen“ steht ganz unten, damit man es nicht aus Versehen trifft."))
PR.append(phone(phead() + pgroups([("Dein Plan",["ziel","ang"]),("Hilfe",["hil"]),("Du und die App",["eri","dar"]),("Deine Daten und Rechtliches",["exp","rec","del"])]), 4, "Hilfe weit oben", "Wie Platz 1, aber die Hilfe steht direkt unter dem Plan. Gut für neue Nutzer."))
PR.append(phone(phead() + pgroups([("Ich",["ziel","ang","exp"]),("App",["eri","dar","hil","rec","del"])]), 5, "Nur zwei Gruppen", "Alles in zwei Gruppen: was zu Ihnen gehört und was zur App gehört. Kurz, aber die zweite Gruppe wird lang."))

def make_page(fname, title, intro, sections):
    navh = "".join(f'<a href="#{i}" style="text-decoration: none; padding: 12px 16px; border-radius: 12px; border: 1px solid {LINE}; background: #FFFFFF; font-size: 16px; font-weight: 700; color: {G}">{t}</a>' for i,t,_,_ in sections)
    sh = ""
    for i,t,sub,lst in sections:
        items = "".join(f'<div style="zoom: {{{{z}}}}">{p}</div>' for p in lst)
        sh += f'<section id="{i}" style="display: flex; flex-direction: column; gap: 14px; padding-top: 12px"><h2 style="margin: 0; font-size: 26px; font-weight: 800; letter-spacing: -0.3px">{t}</h2><p style="margin: 0; font-size: 16px; color: {MU}; line-height: 1.5">{sub}</p><div style="display: flex; flex-wrap: wrap; gap: 36px 28px; justify-content: center">{items}</div><a href="#oben2" style="align-self: center; font-size: 15px; font-weight: 700; padding: 12px 16px">Nach oben</a></section>'
    h = HS.get(fname, 6000)
    html = f'''<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap">
<style>
body{{margin:0;background:#FFFFFF}}
a{{color:{G}}}a:hover{{color:#123D26}}
</style>
</helmet>
<div id="oben2" style="box-sizing: border-box; max-width: 1400px; margin: 0 auto; padding: 20px 12px 60px; background: #FFFFFF; font-family: Inter, system-ui, sans-serif; color: {TX}; display: flex; flex-direction: column; gap: 28px">
<div style="display: flex; flex-direction: column; gap: 10px">
<h1 style="margin: 0; font-size: 30px; font-weight: 800; letter-spacing: -0.5px">{title}</h1>
<p style="margin: 0; font-size: 16px; color: {MU}; line-height: 1.5">{intro}</p>
<div style="display: flex; flex-wrap: wrap; gap: 8px">{navh}</div>
</div>
{sh}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":1280,"height":{h}}}}}'>
class Component extends DCLogic {{
fit() {{
var w = (typeof window !== 'undefined' && window.innerWidth) ? window.innerWidth : 1280;
var z = Math.min(1.45, Math.max(1, (w - 28) / 272));
if (!this.state || this.state.z !== z) this.setState({{ z: z }});
}}
componentDidMount() {{
this.onResize = () => this.fit();
window.addEventListener('resize', this.onResize);
this.fit();
}}
componentWillUnmount() {{
window.removeEventListener('resize', this.onResize);
}}
renderVals() {{
return {{ z: (this.state && this.state.z) || 1.4 }};
}}
}}
</script>
</body>
</html>'''
    open(os.path.join(ROOT, fname), "w").write(html)
    return h

h2 = make_page("Runde2.dc.html", "GainPlate: Runde 2 nach Ihrer Rückmeldung",
    "Neu gezeichnet nach Ihren Hinweisen vom 9. Dezember abends. Beispielzahlen: Tagesbedarf 2.540 kcal, Ziel Zunehmen, Sollbereich 2.840 bis 3.340 kcal, bisher 900 kcal gegessen. Der Tagesbedarf ist hier nur ein Beispiel.",
    [("r-heute","A · Startseite mit Sollbereich","Ganz oben die Woche, daneben Kalender-Symbol und GainPlate. Feld 1 zeigt Kalorien und Sollbereich, Feld 2 getrennt die Nährwerte nur zur Orientierung. Darunter die heutigen Mahlzeiten mit Bild und Namen. Vier Arten, den Sollbereich zu zeigen.",R),
     ("r-ziel","B · Eigener Bildschirm für das Ziel","Hier legt man fest, was man erreichen will. Die App schlägt einen Bereich vor, man kann ihn verschieben. Zu wenig lässt sich nicht einstellen: Dort ist eine feste Schutzgrenze.",Z),
     ("r-mahl","C · Mahlzeiten als Verbund","Ihre zwei Favoriten zusammen: „Passt noch in den Tag“ und „Nach Tageszeit“.",MV),
     ("r-fort","D · Fortschritt mit Ziel und Sollbereich","Eine lange Seite zum Scrollen, hier in zwei Teilen gezeigt. Behalten: Tageskalorien, Kalorien im Monat, Energiebilanz. Neu: Ziel und Sollbereich überall sichtbar, Farbfolge von Dunkelgrün bis Rot, am Ende alle Zahlen. Die Werte sind Beispiele.",FN),
     ("r-profil","E · Profil: fünf Reihenfolgen","Dieselben acht Punkte, verschieden sortiert und gruppiert. Aus „Ziel und Tagesmengen“ wird „Ziel und Sollbereich“.",PR)])
canvas["boards"]["Runde2.dc.html"] = {"x": 4560, "y": 0, "w": 1280, "h": h2, "title": "Runde 2 nach Rückmeldung", "expand": "fill", "is_interactive": True}
canvas["order"].append("Runde2.dc.html")
canvas["launch"] = {"view": "focused", "file": "Runde2.dc.html"}
json.dump(canvas, open(os.path.join(ROOT, "canvas.json"), "w"), ensure_ascii=False, indent=1)
print("Runde2", os.path.getsize(os.path.join(ROOT,"Runde2.dc.html")), h2)
