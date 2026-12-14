#!/usr/bin/env python3
"""Entwürfe Preiswacht: 5 Grundstile (CSS-Variablen) × 6 Bildschirme × 5 Varianten (M = so macht es idealo, V1–V4 eigene).
Erzeugt screens/<bildschirm>-<variante>.html und auswahl.html (Klick auf Grundstil färbt alle Bildschirme um)."""
import pathlib, html
OUT = pathlib.Path(__file__).parent
STILE = {
 "pegel": dict(name="Pegellatte", why="Wasserstands-Latte: Preis sinkt wie ein Pegel, Gelb nur für den Wunschpreis.",
   bg="#FFFFFF", fg="#0D1B1E", mute="#4A5B5F", ac="#007C89", card="#EEF5F6", line="#0D1B1E", mark="#FFCC00", onmark="#0D1B1E",
   ok="#00744F", bad="#B3261E", radius="2px", font="'Pathway Extreme'", head="'Hubot Sans'", mono="'Victor Mono'", fonts="Pathway+Extreme:wght@400;600;800&family=Hubot+Sans:wdth,wght@75,800&family=Victor+Mono:wght@400;700"),
 "leucht": dict(name="Leuchtschrift", why="Schaufenster bei Nacht: eine rote Leuchtschrift-Linie markiert den Wunschpreis, sonst dunkel und ruhig.",
   bg="#121016", fg="#F4EFEA", mute="#A39CA8", ac="#FF3B5C", card="#1D1A22", line="#3B3542", mark="#FF3B5C", onmark="#121016",
   ok="#5FE3B0", bad="#FF8A7A", radius="4px", font="'Urbanist'", head="'Urbanist'", mono="'Xanh Mono'", fonts="Urbanist:wght@400;600;900&family=Xanh+Mono"),
 "waechter": dict(name="Wächteruhr", why="Kontrolluhr des Nachtwächters: jede Prüfung ein Stempel, Magenta als Stempelfarbe.",
   bg="#F4F4F6", fg="#2B2D42", mute="#6C6F85", ac="#E4007C", card="#FFFFFF", line="#2B2D42", mark="#E4007C", onmark="#FFFFFF",
   ok="#1F7A4D", bad="#C0392B", radius="0px", font="'Plus Jakarta Sans'", head="'Plus Jakarta Sans'", mono="'Sono'", fonts="Plus+Jakarta+Sans:wght@400;600;800&family=Sono:wght@400;700"),
 "tiefe": dict(name="Tiefenmesser", why="Tauchcomputer: der Preis taucht ab, Koralle markiert die Zieltiefe.",
   bg="#062C43", fg="#E6F4F1", mute="#8FB3C0", ac="#FF7A59", card="#0B3A55", line="#1E5A78", mark="#FF7A59", onmark="#062C43",
   ok="#7BE0C3", bad="#FF9E9E", radius="10px", font="'Host Grotesk'", head="'Krona One'", mono="'Host Grotesk'", fonts="Host+Grotesk:wght@400;600;800&family=Krona+One"),
 "coupon": dict(name="Coupon-Schere", why="Ausgeschnittener Gutschein: Strichlinien zum Ausschneiden, Kobalt und Bernstein.",
   bg="#F7F8FF", fg="#101433", mute="#565C80", ac="#1A3CFF", card="#FFFFFF", line="#101433", mark="#FFB000", onmark="#101433",
   ok="#0B7A55", bad="#C2263A", radius="0px", font="'Radio Canada Big'", head="'Bebas Neue'", mono="'Radio Canada Big'", fonts="Radio+Canada+Big:wght@400;600;700&family=Bebas+Neue"),
}
EMPF = "pegel"

def css(s):
    return (f"--bg:{s['bg']};--fg:{s['fg']};--mute:{s['mute']};--ac:{s['ac']};--card:{s['card']};--line:{s['line']};--mark:{s['mark']};"
            f"--onmark:{s['onmark']};--ok:{s['ok']};--bad:{s['bad']};--radius:{s['radius']};--font:{s['font']};--head:{s['head']};--mono:{s['mono']}")

BASE = """*{box-sizing:border-box;margin:0;padding:0}.vf{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font);font-size:15px}
.h{font-family:var(--head);font-weight:800;letter-spacing:-.01em}.m{font-family:var(--mono);font-variant-numeric:tabular-nums}.lab{font-size:11px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:var(--mute)}
.mark{background:var(--mark);color:var(--onmark);padding:1px 6px;font-size:11px;font-weight:800;letter-spacing:.06em;text-transform:uppercase}
.mute{color:var(--mute)}.ok{color:var(--ok)}.bad{color:var(--bad)}.pad{padding:0 20px}.rule{border-top:2px solid var(--line)}.hair{border-top:1px solid color-mix(in srgb,var(--line) 20%,transparent)}
.btn{display:flex;align-items:center;justify-content:center;height:50px;background:var(--ac);color:var(--bg);font-weight:800;border-radius:var(--radius)}
.btn2{display:flex;align-items:center;justify-content:center;height:50px;border:2px solid var(--line);font-weight:800;border-radius:var(--radius)}
.ticks{height:8px;background:repeating-linear-gradient(90deg,var(--line) 0 1px,transparent 1px 8px);border-top:1px solid var(--line)}
.bar{position:absolute;bottom:0;left:0;right:0;height:84px;border-top:2px solid var(--line);display:flex;padding:8px 6px 0;background:var(--bg)}
.bar div{flex:1;text-align:center;font-size:10.5px;font-weight:700;letter-spacing:.06em;color:var(--mute)}.bar .on{color:var(--fg)}.bar .on:after{content:'';display:block;width:26px;height:2px;background:var(--fg);margin:3px auto 0}
.plus{flex:0 0 64px!important;height:46px;background:var(--ac);color:var(--bg)!important;font-size:28px!important;line-height:44px;border-radius:var(--radius)}
.pegel{display:flex;height:10px;border:1px solid var(--line);position:relative}.pegel i{flex:1}.pegel i:nth-child(odd){background:var(--fg)}.pegel b{position:absolute;right:-3px;top:-5px;width:5px;height:18px;background:var(--mark)}
.dash{border:2px dashed var(--line)}"""

def pegel(fill):
    n = 12
    return '<div class="pegel">' + "".join(f'<i style="opacity:{1 if k < fill*n else .15}"></i>' for k in range(n)) + "<b></b></div>"

def bar(on="watch"):
    t = [("watch", "WACHE"), ("plus", "+"), ("bought", "GEKAUFT"), ("me", "ICH")]
    return '<div class="bar">' + "".join(f'<div class="plus">+</div>' if k == "plus" else f'<div class="{"on" if k == on else ""}">◻<br>{l}</div>' for k, l in t) + "</div>"

ITEMS = [("ELEKTROMARKT MITTE", "Sony WH-1000XM5", "299,00 €", "269,00 €", "noch 30,00 €", .55, "↘"),
         ("SHOP-BEISPIEL.DE", "Kaffeevollautomat EQ.6", "649,00 €", "599,00 €", "noch 50,00 €", .7, "→"),
         ("BABYHAUS", "Kinderwagen Joolz Aer+", "339,00 €", "340,00 €", "AM ZIEL", 1, "↘")]

def stairs(w=350, h=150, pts=(349, 329, 319, 299), target=269):
    lo, hi = min(min(pts), target) - 10, max(pts) + 10
    y = lambda v: h - (v - lo) / (hi - lo) * h
    step = w / len(pts)
    d = f"M0 {y(pts[0]):.0f}"
    for i, v in enumerate(pts):
        d += f" H{(i)*step:.0f} V{y(v):.0f} H{(i+1)*step:.0f}"
    return (f'<svg width="{w}" height="{h}" style="display:block"><rect x="0" y="{y(target)-3:.0f}" width="{w}" height="6" fill="var(--mark)"/>'
            f'<path d="{d}" fill="none" stroke="var(--fg)" stroke-width="2.5"/><rect x="{w-step/2-5:.0f}" y="{y(min(pts))-5:.0f}" width="10" height="10" fill="var(--ok)"/></svg>')

S = {}
# ---------- 1 Wache (Start)
S["wache"] = ("Wache (Start)", {
 "M": ("So macht es der Marktführer (idealo)", "Suchfeld oben, Deals-Karussell, Merkzettel mit Produktbildern und Glocke.", f"""
<div class="pad" style="padding-top:56px"><div style="height:44px;border-radius:22px;background:var(--card);display:flex;align-items:center;padding:0 16px" class="mute">Wonach suchen Sie? ⌕ ▥</div>
<div class="lab" style="margin:22px 0 10px">Top-Deals</div><div style="display:flex;gap:10px">{''.join(f'<div style="flex:0 0 140px;height:150px;border-radius:12px;background:var(--card);padding:10px"><div style="height:80px;background:color-mix(in srgb,var(--fg) 8%,transparent);border-radius:8px"></div><div class="m" style="margin-top:8px;font-weight:700">{p}</div><div class="ok" style="font-size:12px">−18 %</div></div>' for p in ('89,99 €','249,00 €','12,95 €'))}</div>
<div class="lab" style="margin:22px 0 6px">Merkzettel</div>{''.join(f'<div style="display:flex;gap:12px;padding:12px 0" class="hair"><div style="width:56px;height:56px;border-radius:8px;background:var(--card)"></div><div style="flex:1"><div style="font-weight:600">{t}</div><div class="mute" style="font-size:12px">ab {p} · 34 Angebote</div></div><div>🔔</div></div>' for _,t,p,*_ in ITEMS)}</div>{bar()}"""),
 "V1": ("Pegel-Liste", "Liste ohne Bilder; Preis groß rechts, Pegellatte zum Wunschpreis unter jeder Zeile.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:44px">Wache</div><div class="mute">3 bewacht · 1 am Ziel</div><div class="ticks" style="margin:12px 0 4px"></div>
{''.join(f'<div style="padding:16px 0" class="hair"><div style="display:flex;justify-content:space-between"><div><div class="lab">{s}</div><div style="font-weight:600;font-size:17px">{t}</div></div><div style="text-align:right"><div class="m" style="font-size:24px;font-weight:700">{p}</div>{"<span class=mark>AM ZIEL</span>" if f==1 else f"<div class=mute style=font-size:12px>{g} bis {z}</div>"}</div></div><div style="margin-top:10px">{pegel(f)}</div></div>' for s,t,p,z,g,f,_ in ITEMS)}</div>{bar()}"""),
 "V2": ("Abstandstafel", "Tabelle sortiert nach Abstand; die Euro bis zum Ziel stehen links groß, nicht der Preis.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:34px">Noch so viel bis zu Ihrem Preis</div><div class="rule" style="margin:14px 0 0"></div>
{''.join(f'<div style="display:grid;grid-template-columns:120px 1fr;gap:10px;padding:14px 0;border-bottom:1px solid var(--line)"><div class="m" style="font-size:{30 if f==1 else 26}px;font-weight:700">{"0 €" if f==1 else g.replace("noch ","−")}</div><div><div style="font-weight:600">{t}</div><div class="mute" style="font-size:12px">{s} · heute {p} · Ziel {z}</div></div></div>' for s,t,p,z,g,f,_ in sorted(ITEMS,key=lambda x:-x[5]))}</div>{bar()}"""),
 "V3": ("Nächster Treffer", "Ein Produkt (das nächste am Ziel) riesig mit Treppe, die übrigen als schmale Zeilen – bewusste Ungleichheit.", f"""
<div class="pad" style="padding-top:56px"><div class="lab">Am nächsten dran</div><div style="font-weight:600;font-size:18px;margin-top:4px">Kinderwagen Joolz Aer+</div>
<div style="display:flex;align-items:baseline;gap:10px;margin-top:6px"><div class="m" style="font-size:64px;font-weight:700;letter-spacing:-.03em">339,00</div><span class="mark">AM ZIEL</span></div>
<div class="mute">Ihr Preis 340,00 € · Babyhaus · seit heute</div><div style="margin:16px 0">{stairs(350,120,(389,379,359,339),340)}</div><div class="ticks"></div>
{''.join(f'<div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0" class="hair"><div><div style="font-weight:600">{t}</div><div class="lab">{s}</div></div><div style="text-align:right"><div class="m" style="font-size:18px;font-weight:700">{p}</div><div class="mute" style="font-size:12px">{g}</div></div></div>' for s,t,p,z,g,f,_ in ITEMS[:2])}</div>{bar()}"""),
 "V4": ("Senkrechte Latte", "Eine große Pegellatte links; jedes Produkt ist eine Marke auf seiner Höhe zum Ziel.", f"""
<div style="padding:56px 20px 0"><div class="h" style="font-size:40px">Wache</div></div>
<div style="position:absolute;left:20px;top:130px;width:36px;height:580px;border:2px solid var(--line);background:repeating-linear-gradient(180deg,var(--fg) 0 48px,var(--bg) 48px 96px)"></div>
<div style="position:absolute;left:12px;top:126px;width:52px;height:8px;background:var(--mark)"></div><div class="lab" style="position:absolute;left:70px;top:120px;color:var(--fg)">IHR PREIS</div>
{''.join(f'<div style="position:absolute;left:70px;right:20px;top:{150+(1-f)*480:.0f}px;border-top:2px solid var(--line);padding-top:6px"><div style="display:flex;justify-content:space-between"><div style="font-weight:600">{t}</div><div class="m" style="font-weight:700;font-size:18px">{p}</div></div><div class="mute" style="font-size:12px">{s} · {g}</div></div>' for s,t,p,z,g,f,_ in ITEMS)}{bar()}"""),
})
# ---------- 2 Hinzufügen
FORM = """<div class="lab" style="margin-top:14px">Produkt</div><div style="border-bottom:1.5px solid var(--line);padding:6px 0;font-size:17px">Sony WH-1000XM5</div>
<div class="lab" style="margin-top:12px">Laden oder Shop</div><div style="border-bottom:1.5px solid var(--line);padding:6px 0;font-size:17px">Elektromarkt Mitte</div>
<div style="display:flex;gap:14px;margin-top:12px"><div style="flex:1"><div class="lab">Preis heute</div><div class="m" style="border-bottom:1.5px solid var(--line);padding:6px 0;font-size:20px">299,00</div></div><div style="flex:1"><span class="mark">Wunschpreis</span><div class="m" style="border-bottom:1.5px solid var(--line);padding:6px 0;font-size:20px">269,00</div></div></div>"""
S["add"] = ("Hinzufügen", {
 "M": ("So macht es der Marktführer (idealo)", "Suchfeld mit Barcode, Vorschlagsliste aus dem Katalog; kein Ladenpreis, kein beliebiger Link.", f"""
<div class="pad" style="padding-top:56px"><div style="height:44px;border-radius:22px;background:var(--card);display:flex;align-items:center;padding:0 16px">sony wh-1000 <span style="margin-left:auto">▥</span></div>
{''.join(f'<div style="padding:14px 0" class="hair">⌕ {s}</div>' for s in ('sony wh-1000xm5','sony wh-1000xm4','sony wh-1000xm5 schwarz','sony wh-ch720n'))}
<div class="lab" style="margin-top:20px">Zuletzt gesucht</div><div style="padding:12px 0" class="mute">kaffeevollautomat · kinderwagen</div></div>{bar()}"""),
 "V1": ("Drei Wege + Formular", "Schalter Foto · Link · Hand, darunter dasselbe Formular mit Wunschpreis-Vorschlag.", f"""
<div class="pad" style="padding-top:56px"><div class="h" style="font-size:34px">Preis bewachen</div>
<div style="display:flex;margin-top:14px">{''.join(f'<div style="flex:1;text-align:center" class="lab"><span style="color:var({"--fg" if i==0 else "--mute"})">{w}</span><div style="height:{3 if i==0 else 1}px;background:var(--line);margin-top:6px"></div></div>' for i,w in enumerate(('FOTO','LINK','VON HAND')))}</div>
<div class="mute" style="margin-top:14px">Preisschild im Laden oder Bildschirmfoto: Produkt, Preis und Laden werden ausgelesen.</div>
<div style="display:flex;gap:10px;margin-top:12px"><div class="btn" style="flex:1">Kamera</div><div class="btn2" style="flex:1">Bilder</div></div><div class="ticks" style="margin-top:18px"></div>{FORM}
<div class="btn" style="margin-top:22px">Auf Wache setzen</div></div>"""),
 "V2": ("Sucher zuerst", "Kamera füllt den Bildschirm wie ein Sucher mit Latte am Rand; Link und Hand als Textknöpfe unten.", f"""
<div style="position:absolute;inset:0;background:#202426"></div><div style="position:absolute;left:40px;right:40px;top:200px;height:260px;border:3px solid var(--mark)"></div>
<div style="position:absolute;left:0;top:0;bottom:0;width:18px;background:repeating-linear-gradient(180deg,#fff 0 40px,#111 40px 80px)"></div>
<div style="position:absolute;top:500px;left:40px;right:40px;text-align:center;color:#fff">Preisschild in den Rahmen</div>
<div style="position:absolute;bottom:150px;left:0;right:0;display:flex;justify-content:center"><div style="width:76px;height:76px;border:5px solid #fff;border-radius:50%"></div></div>
<div style="position:absolute;bottom:60px;left:20px;right:20px;display:flex;justify-content:space-between;color:#fff;font-weight:700"><span>Link einfügen</span><span>Von Hand</span></div>"""),
 "V3": ("Formular als Preisschild", "Das Formular ist selbst ein großes Hängeetikett mit Lochung; Foto-Knopf sitzt auf dem Etikett.", f"""
<div class="pad" style="padding-top:56px"><div class="h" style="font-size:30px">Neues Preisschild</div>
<div style="margin-top:18px;border:2px solid var(--line);padding:30px 18px 18px;position:relative;background:var(--card)"><div style="position:absolute;top:10px;left:50%;width:16px;height:16px;border:2px solid var(--line);border-radius:50%;background:var(--bg);margin-left:-8px"></div>
{FORM}<div style="display:flex;gap:10px;margin-top:18px"><div class="btn2" style="flex:1">Foto auslesen</div><div class="btn2" style="flex:1">Link</div></div></div>
<div class="btn" style="margin-top:20px">Auf Wache setzen</div></div>"""),
 "V4": ("Zwischenablage zuerst", "Erkennt einen kopierten Link sofort und zeigt ihn als großen Vorschlag; Foto darunter.", f"""
<div class="pad" style="padding-top:56px"><div class="h" style="font-size:34px">Preis bewachen</div>
<div style="margin-top:16px;padding:16px;border:2px solid var(--line)"><div class="lab">Kopierter Link erkannt</div><div style="font-weight:600;margin-top:6px">shop-beispiel.de/kaffeevollautomat-eq6</div><div class="m" style="font-size:28px;font-weight:700;margin-top:8px">649,00 €</div><div class="btn" style="margin-top:12px">Diesen Preis bewachen</div></div>
<div class="lab" style="margin-top:22px">Oder</div><div style="display:flex;gap:10px;margin-top:8px"><div class="btn2" style="flex:1">Preisschild fotografieren</div></div><div class="btn2" style="margin-top:10px">Von Hand eintragen</div></div>"""),
})
# ---------- 3 Detail
S["detail"] = ("Produkt-Detail", {
 "M": ("So macht es der Marktführer (idealo)", "Produktbild, Angebotsliste mit Shop-Knöpfen, Preisverlauf als Linie, Glocke für den Preiswecker.", f"""
<div style="height:200px;background:var(--card)"></div><div class="pad" style="padding-top:12px"><div style="font-weight:700;font-size:18px">Sony WH-1000XM5</div><div class="mute">ab 299,00 € · 41 Angebote</div>
<svg width="350" height="90" style="margin-top:10px"><polyline points="0,20 80,30 160,45 240,50 350,70" fill="none" stroke="var(--ac)" stroke-width="2"/></svg>
{''.join(f'<div style="display:flex;justify-content:space-between;padding:12px 0" class="hair"><span>{s}</span><b class="m">{p}</b><span style="background:var(--ac);color:var(--bg);padding:2px 10px;border-radius:12px">Zum Shop</span></div>' for s,p in (('Shop A','299,00 €'),('Shop B','309,99 €'),('Shop C','314,00 €')))}
<div class="btn" style="margin-top:14px;border-radius:24px">🔔 Preiswecker stellen</div></div>{bar()}"""),
 "V1": ("Preis groß + Treppe", "Preis riesig, Wunschpreis mit Pegellatte, darunter die Preistreppe und Messpunkte.", f"""
<div class="pad" style="padding-top:56px"><div class="lab">Elektromarkt Mitte</div><div class="h" style="font-size:26px">Sony WH-1000XM5</div>
<div style="display:flex;align-items:baseline;gap:10px;margin-top:10px"><div class="m" style="font-size:52px;font-weight:700">299,00 €</div><span class="ok">↘</span></div>
<div style="display:flex;justify-content:space-between;margin-top:10px"><span class="mark">Wunschpreis</span><span class="m" style="font-size:22px;font-weight:700">269,00</span></div><div style="margin:8px 0">{pegel(.55)}</div><div class="mute">Noch 30,00 € bis zu Ihrem Preis.</div>
<div style="margin-top:16px">{stairs()}</div><div class="btn" style="margin-top:14px">Jetzt prüfen</div><div style="display:flex;gap:10px;margin-top:10px"><div class="btn2" style="flex:1">Preis eintragen</div><div class="btn2" style="flex:1">Gekauft</div></div></div>{bar()}"""),
 "V2": ("Treppe zuerst", "Die Preistreppe füllt die obere Hälfte als Hauptelement, Zahlen und Knöpfe stehen darunter.", f"""
<div style="padding:56px 20px 0"><div style="font-weight:600">Sony WH-1000XM5 · <span class="mute">Elektromarkt Mitte</span></div><div style="margin-top:14px">{stairs(350,300)}</div>
<div style="display:flex;justify-content:space-between;margin-top:8px" class="lab"><span>17. Nov</span><span>heute</span></div><div class="rule" style="margin:14px 0"></div>
<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px"><div><div class="lab">Heute</div><div class="m" style="font-size:22px;font-weight:700">299,00</div></div><div><div class="lab">Tiefster</div><div class="m ok" style="font-size:22px;font-weight:700">299,00</div></div><div><span class="mark">Ziel</span><div class="m" style="font-size:22px;font-weight:700">269,00</div></div></div>
<div class="btn" style="margin-top:18px">Jetzt prüfen</div></div>{bar()}"""),
 "V3": ("Messprotokoll", "Tabelle der Messungen mit Δ als Hauptelement, wie ein Prüfprotokoll; kleine Treppe am Rand.", f"""
<div class="pad" style="padding-top:56px"><div class="h" style="font-size:26px">Sony WH-1000XM5</div><div class="mute">Elektromarkt Mitte · Ziel 269,00 €</div><div class="rule" style="margin-top:14px"></div>
<div style="display:grid;grid-template-columns:1.2fr 1fr .8fr;padding:8px 0" class="lab"><span>Datum</span><span>Preis</span><span>Δ</span></div>
{''.join(f'<div style="display:grid;grid-template-columns:1.2fr 1fr .8fr;padding:12px 0;border-top:1px solid var(--line)"><span>{d}</span><b class="m">{p}</b><span class="m {c}">{x}</span></div>' for d,p,x,c in (('heute 08:10','299,00','−20,00','ok'),('09. Dez','319,00','−10,00','ok'),('01. Dez','329,00','−20,00','ok'),('17. Nov','349,00','–','mute')))}
<div style="margin-top:18px">{stairs(350,90)}</div><div class="btn" style="margin-top:14px">Jetzt prüfen</div></div>{bar()}"""),
 "V4": ("Latte rechts", "Senkrechte Pegellatte rechts mit Marken für heute und Ziel; links Preis und Knöpfe.", f"""
<div style="padding:56px 110px 0 20px"><div class="lab">Elektromarkt Mitte</div><div class="h" style="font-size:24px">Sony WH-1000XM5</div><div class="m" style="font-size:46px;font-weight:700;margin-top:20px">299,00</div><div class="mute">heute</div>
<div class="m" style="font-size:24px;font-weight:700;margin-top:30px">269,00</div><span class="mark">Ihr Preis</span><div class="btn" style="margin-top:40px">Prüfen</div><div class="btn2" style="margin-top:10px">Gekauft</div></div>
<div style="position:absolute;right:30px;top:80px;width:40px;height:600px;border:2px solid var(--line);background:repeating-linear-gradient(180deg,var(--fg) 0 50px,var(--bg) 50px 100px)"></div>
<div style="position:absolute;right:20px;top:380px;width:60px;height:8px;background:var(--mark)"></div><div style="position:absolute;right:20px;top:250px;width:60px;height:4px;background:var(--ac)"></div>{bar()}"""),
})
# ---------- 4 Gekauft
BON = lambda: '<div style="background:var(--card);padding:14px;position:relative"><div style="display:flex;justify-content:space-between" class="lab"><span>Elektro Nord</span><span class="bad">noch 5 Tage</span></div><div style="font-weight:600;font-size:17px;margin:4px 0">Akku-Staubsauger V12</div><div style="display:flex" class="m"><span class="mute">Bezahlt</span><span style="flex:1;border-bottom:1px dotted var(--mute);margin:0 6px 4px"></span>449,00 €</div><div style="display:flex" class="m"><span class="mute">Heute</span><span style="flex:1;border-bottom:1px dotted var(--mute);margin:0 6px 4px"></span>399,00 €</div><div style="display:flex;justify-content:space-between;margin-top:8px"><span class="mark">Zurückholen</span><b class="m ok" style="font-size:22px">50,00 €</b></div></div><div style="height:6px;background:linear-gradient(135deg,var(--card) 25%,transparent 25%) 0 0/8px 8px,linear-gradient(225deg,var(--card) 25%,transparent 25%) 0 0/8px 8px"></div>'
S["gekauft"] = ("Gekauft (Nachkauf-Wache)", {
 "M": ("So macht es der Marktführer (idealo)", "idealo hat keine Nachkauf-Wache; nachgezeichnet im Stil seines Merkzettels: Produktkarte mit Bild und Glocke.", f"""
<div class="pad" style="padding-top:56px"><div style="font-weight:800;font-size:22px">Merkzettel</div>
<div style="display:flex;gap:12px;padding:14px;margin-top:14px;border-radius:12px;background:var(--card)"><div style="width:64px;height:64px;border-radius:8px;background:color-mix(in srgb,var(--fg) 8%,transparent)"></div><div><div style="font-weight:600">Akku-Staubsauger V12</div><div class="mute">ab 399,00 € · 🔔 aktiv</div></div></div></div>{bar("bought")}"""),
 "V1": ("Kassenbons", "Jeder Kauf als Kassenbon mit Zackenkante: bezahlt, heute, zurückholen.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:44px">Gekauft</div><div class="mute">Nach dem Kauf wird weiter bewacht.</div><div class="ticks" style="margin:12px 0 16px"></div>{BON()}</div>{bar("bought")}"""),
 "V2": ("Frist-Lineal", "Zeitachse der Frist als Lineal mit Tagen; der Kauf ist ein Abschnitt, heute eine Marke.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:40px">Gekauft</div><div style="margin-top:18px;font-weight:600">Akku-Staubsauger V12</div>
<div style="position:relative;height:60px;margin-top:12px;border-bottom:2px solid var(--line);background:repeating-linear-gradient(90deg,var(--line) 0 1px,transparent 1px 25px)"><div style="position:absolute;left:0;width:225px;bottom:0;height:18px;background:var(--ac)"></div><div style="position:absolute;left:225px;bottom:-6px;width:4px;height:70px;background:var(--mark)"></div></div>
<div style="display:flex;justify-content:space-between" class="lab"><span>5. Dez gekauft</span><span>heute</span><span>19. Dez Frist</span></div>
<div style="display:flex;justify-content:space-between;margin-top:18px"><span class="mute">449,00 → 399,00 €</span><b class="m ok" style="font-size:24px">+50,00 €</b></div></div>{bar("bought")}"""),
 "V3": ("Summe zuerst", "Die Summe zum Zurückholen steht riesig oben; darunter die Bons.", f"""
<div class="pad" style="padding-top:56px"><div class="lab">Jetzt zurückholbar</div><div class="m" style="font-size:72px;font-weight:700;letter-spacing:-.03em">50,00 €</div><div class="mute">aus 1 Kauf · Frist endet in 5 Tagen</div><div class="rule" style="margin:16px 0"></div>{BON()}</div>{bar("bought")}"""),
 "V4": ("Tabelle", "Nüchterne Tabelle Bezahlt / Heute / Differenz / Tage, wie ein Haushaltsbuch.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:40px">Gekauft</div><div class="rule" style="margin-top:14px"></div>
<div style="display:grid;grid-template-columns:1.6fr 1fr 1fr .6fr;padding:8px 0" class="lab"><span>Produkt</span><span>Bezahlt</span><span>Heute</span><span>Tage</span></div>
<div style="display:grid;grid-template-columns:1.6fr 1fr 1fr .6fr;padding:12px 0;border-top:1px solid var(--line)" class="m"><span style="font-family:var(--font)">Staubsauger V12</span><span>449,00</span><b class="ok">399,00</b><span class="bad">5</span></div>
<div style="display:grid;grid-template-columns:1.6fr 1fr 1fr .6fr;padding:12px 0;border-top:1px solid var(--line)" class="m"><span style="font-family:var(--font)">Mixer Pro</span><span>89,00</span><span>89,00</span><span>11</span></div></div>{bar("bought")}"""),
})
# ---------- 5 Ich
SET = '<div style="padding:13px 0" class="hair">Sprache <span class="mute" style="float:right">Wie das iPhone</span></div><div style="padding:13px 0" class="hair">Preis-Mitteilungen <span style="float:right">●</span></div><div style="padding:13px 0" class="hair">Aussehen <span class="mute" style="float:right">Hell</span></div><div style="padding:13px 0" class="hair">Datenblatt ›</div><div style="padding:13px 0" class="hair">Abo · Datenschutz · Hilfe ›</div>'
S["ich"] = ("Ich (Profil)", {
 "M": ("So macht es der Marktführer (idealo)", "Anmelde-Banner für das Konto oben, darunter Menüliste.", f"""
<div class="pad" style="padding-top:56px"><div style="padding:18px;border-radius:12px;background:var(--card)"><div style="font-weight:700">Jetzt anmelden</div><div class="mute">Merkzettel und Preiswecker überall</div><div class="btn" style="margin-top:10px;border-radius:24px">Anmelden</div></div>{SET}</div>{bar("me")}"""),
 "V1": ("Zahlenzeile + Liste", "Drei Zahlen nebeneinander (bewacht, gekauft, gespart), darunter Einstellungen.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:40px">Ich</div><div style="display:flex;margin-top:14px">{''.join(f'<div style="flex:1"><div class="m" style="font-size:22px;font-weight:700">{v}</div><div class="lab">{l}</div></div>' for v,l in (('3','Auf Wache'),('1','Gekauft'),('50,00 €','Gespart')))}</div><div class="ticks" style="margin:14px 0 0"></div>{SET}</div>{bar("me")}"""),
 "V2": ("Gespart groß", "Die gesparte Summe als Hauptelement, Einstellungen klein darunter.", f"""
<div class="pad" style="padding-top:56px"><div class="lab">Gespart mit Preiswacht</div><div class="m" style="font-size:64px;font-weight:700">50,00 €</div><div class="mute">3 bewacht · 1 gekauft</div><div class="rule" style="margin:16px 0 0"></div>{SET}</div>{bar("me")}"""),
 "V3": ("Einstellungsbogen", "Einstellungen als ausgefüllter Bogen mit Feldkästen statt Liste.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:40px">Ich</div>{''.join(f'<div style="border:1.5px solid var(--line);margin-top:10px;padding:8px 10px"><div class="lab">{l}</div><div style="font-size:17px">{v}</div></div>' for l,v in (('Sprache','Wie das iPhone'),('Preis-Mitteilungen','An'),('Aussehen','Hell'),('Gespart','50,00 €')))}<div class="btn2" style="margin-top:14px">Datenblatt ansehen</div></div>{bar("me")}"""),
 "V4": ("Datenblatt zuerst", "Oben in drei Zeilen, was auf dem iPhone bleibt und was hinausgeht; Einstellungen danach.", f"""
<div class="pad" style="padding-top:60px"><div class="h" style="font-size:40px">Ich</div><div style="margin-top:12px;border-left:4px solid var(--mark);padding-left:12px"><div><b>Auf diesem iPhone:</b> Liste, Preise, Käufe</div><div><b>Geht hinaus:</b> Foto zum Auslesen, Abruf Ihrer Shop-Seiten</div><div><b>Nie:</b> Konto, Werbung, Tracking</div></div>{SET}</div>{bar("me")}"""),
})
# ---------- 6 Willkommen
S["willkommen"] = ("Willkommen", {
 "M": ("So macht es der Marktführer (idealo)", "Bild oben, „Willkommen“, Anmelden mit Apple/Google oder „Später“.", f"""
<div style="height:380px;background:var(--card)"></div><div class="pad" style="padding-top:24px;text-align:center"><div style="font-weight:800;font-size:26px">Willkommen</div><div class="mute">Preise vergleichen und sparen</div><div class="btn" style="margin-top:24px;border-radius:24px">Mit Apple anmelden</div><div class="btn2" style="margin-top:10px;border-radius:24px">Später</div></div>"""),
 "V1": ("Drei Schritte", "Nummerierte Anleitung 01–03 links ausgerichtet, kein Bild.", f"""
<div class="pad" style="padding-top:90px"><div class="h" style="font-size:48px;line-height:1">Preis&shy;wacht</div><div class="mute" style="margin-top:8px">Für jeden Laden und jeden Shop, ohne Konto.</div><div class="ticks" style="margin:20px 0"></div>
{''.join(f'<div style="display:flex;gap:14px;margin-top:18px"><div class="m ac" style="font-size:22px;font-weight:700;color:var(--ac)">0{i+1}</div><div style="font-size:17px">{t}</div></div>' for i,t in enumerate(('Preisschild fotografieren oder Link einfügen','Wunschpreis setzen, Mitteilung bekommen','Nach dem Kauf weiter wachen – Geld zurück bei Preissenkung')))}
<div class="btn" style="position:absolute;left:20px;right:20px;bottom:50px">Los geht's</div></div>"""),
 "V2": ("Beispiel-Preisschild", "Ein großes Beispiel-Etikett mit gelber Wunschpreis-Marke erklärt die App ohne Worte.", f"""
<div class="pad" style="padding-top:90px"><div style="border:2px solid var(--line);padding:24px;transform:rotate(-3deg);background:var(--card)"><div class="lab">Elektromarkt Mitte</div><div style="font-weight:600;font-size:18px">Sony WH-1000XM5</div><div class="m" style="font-size:54px;font-weight:700;text-decoration:line-through;text-decoration-thickness:3px">299,00</div><span class="mark" style="font-size:16px">269,00 ← Ihr Preis</span></div>
<div class="h" style="font-size:34px;margin-top:40px">Jeder Preis, bewacht.</div><div class="mute">Im Laden, im Netz und nach dem Kauf.</div><div class="btn" style="position:absolute;left:20px;right:20px;bottom:50px">Los geht's</div></div>"""),
 "V3": ("Treppe im Kopf", "Eine fallende Preistreppe als Titelbild, darunter ein Satz.", f"""
<div class="pad" style="padding-top:100px">{stairs(350,240)}<div class="h" style="font-size:40px;margin-top:30px">Warten Sie auf Ihren Preis.</div><div class="mute" style="margin-top:6px">Preiswacht meldet sich, wenn er da ist.</div><div class="btn" style="position:absolute;left:20px;right:20px;bottom:50px">Los geht's</div></div>"""),
 "V4": ("Gleich fragen", "Startet direkt mit der Frage „Worauf warten Sie?“ und großen Antwort-Zeilen.", f"""
<div class="pad" style="padding-top:90px"><div class="lab">1 / 2</div><div class="h" style="font-size:38px;margin-top:6px">Worauf warten Sie gerade?</div>
{''.join(f'<div style="border-bottom:2px solid var(--line);padding:18px 0;font-size:19px;font-weight:600">{t}</div>' for t in ('Technik','Haushalt und Wohnen','Kinder und Familie','Alles Mögliche'))}</div>"""),
})
REC = {"wache": "V3", "add": "V1", "detail": "V1", "gekauft": "V3", "ich": "V4", "willkommen": "V2"}

def page(inner, stil):
    s = STILE[stil]
    return (f'<!doctype html><html><head><meta charset="utf-8"><link href="https://fonts.googleapis.com/css2?family={s["fonts"]}&display=block" rel="stylesheet">'
            f'<style>{BASE}</style></head><body style="margin:0"><div class="vf" style="{css(s)}">{inner}</div></body></html>')

if __name__ == "__main__":
    (OUT / "screens").mkdir(exist_ok=True)
    for key, (title, vs) in S.items():
        for v, (name, why, inner) in vs.items():
            (OUT / "screens" / f"{key}-{v}.html").write_text(page(inner, EMPF), encoding="utf-8")
    # Auswahlseite: alle Bildschirme in einem Dokument, Grundstil per Klick (CSS-Variablen).
    fontlinks = "".join(f'<link href="https://fonts.googleapis.com/css2?family={s["fonts"]}&display=swap" rel="stylesheet">' for s in STILE.values())
    st = "".join(f'<button onclick="setS(\'{k}\')" data-k="{k}" style="margin:4px;padding:10px 14px;border:2px solid #111;background:{s["ac"]};color:{s["bg"]};font-weight:700">{s["name"]}{" · Empfehlung" if k==EMPF else ""}</button>' for k, s in STILE.items())
    why = "".join(f'<li><b>{s["name"]}</b>: {s["why"]}</li>' for s in STILE.values())
    body = ""
    for key, (title, vs) in S.items():
        body += f'<h2>{title}</h2><div style="display:flex;gap:18px;overflow-x:auto;padding-bottom:10px">'
        for v, (name, why_v, inner) in vs.items():
            tag = "So macht es der Marktführer (idealo)" if v == "M" else f"Eigene Variante {v[1]}" + (" · Empfehlung" if REC[key] == v else "")
            body += (f'<figure style="margin:0;flex:0 0 auto;width:300px"><div style="width:300px;height:650px;overflow:hidden"><div style="transform:scale(.769);transform-origin:0 0">'
                     f'<div class="vf sv">{inner}</div></div></div><figcaption style="font:13px system-ui;margin-top:6px"><b>{tag}</b><br>{html.escape(name)}: {html.escape(why_v)}</figcaption></figure>')
        body += "</div>"
    vars_js = "{" + ",".join(f'"{k}":"{css(s)}"' for k, s in STILE.items()) + "}"
    (OUT / "auswahl.html").write_text(f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Preiswacht – Entwürfe</title>{fontlinks}
<style>{BASE} body{{font-family:system-ui;margin:16px;background:#fafafa;color:#111}} h2{{margin-top:28px}}</style></head><body>
<h1>Preiswacht – Entwürfe (Runde 1)</h1><p>Oben Grunddesign wählen: ein Klick färbt alle Bildschirme um. Je Bildschirm links die Nachzeichnung des Marktführers (wird nie gebaut), rechts 4 eigene Varianten, eine davon „Empfehlung“.</p>
<div>{st}</div><ul>{why}</ul>{body}
<script>const V={vars_js};function setS(k){{document.querySelectorAll('.sv').forEach(e=>e.setAttribute('style',V[k]))}};setS('{EMPF}')</script></body></html>""", encoding="utf-8")
    print("ok", sum(len(v) for _, v in S.values()), "Bildschirme")
