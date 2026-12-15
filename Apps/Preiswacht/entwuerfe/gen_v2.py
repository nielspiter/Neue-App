#!/usr/bin/env python3
"""LimitBell (Preisalarme) – Entwürfe Runde 2 „leicht und modern“ (SOLL.md 22:55/23:00/23:05).
3 Claude-Grundstile (hell, kühl, moderne Grotesk, leichte große Zahlen, feine Linien) × 6 Bildschirme × (M + 3 eigene).
Markenzeichen: die Kerbe (Wunschpreis-Marke) und die Preistreppe. Erzeugt screens/<bs>-<v>.html, auswahl.html."""
import pathlib, html, colorsys
OUT = pathlib.Path(__file__).parent
STILE = {
 "klar": dict(name="Klarwasser", why="Ruhiges Weiß, Lagunen-Türkis als einziger Akzent, Zitronengelb nur für die Kerbe; Zahlen groß und leicht (Onest 300).",
   bg="#FFFFFF", card="#F4F8FA", fg="#0F1B24", mute="#66788A", ac="#0898A8", soft="#E3F4F6", mark="#FFCF1F", ok="#10A36B", bad="#E5484D",
   r="22px", font="'Onest'", fonts="Onest:wght@300;400;500;600"),
 "minze": dict(name="Mintkante", why="Kühles Hellgrau mit weißen, schwebenden Karten; Frischgrün für fallende Preise, Lila-Kerbe als Wunschpreis.",
   bg="#F5F7FA", card="#FFFFFF", fg="#121826", mute="#6B7385", ac="#14B87A", soft="#E4F7EF", mark="#7C5CFF", ok="#14B87A", bad="#F04438",
   r="18px", font="'Rethink Sans'", fonts="Rethink+Sans:wght@400;500;600"),
 "indigo": dict(name="Abendindigo", why="Weiß mit hauchzartem Indigo-Schleier, Indigo als Akzent, warmes Gelb als Kerbe; weiche runde Formen (Hubot Sans).",
   bg="#FFFFFF", card="#F5F5FF", fg="#14142B", mute="#6E6E8F", ac="#5150E8", soft="#ECECFF", mark="#FFC53D", ok="#12A150", bad="#E5484D",
   r="26px", font="'Hubot Sans'", fonts="Hubot+Sans:wght@300;400;500;600"),
}
EMPF = "klar"

def beige(hexv):  # Prüfung SOLL 23:00 Nr. 3: warmer Ton, Sättigung 5–35 %, hell -> verboten
    r, g, b = (int(hexv[i:i+2], 16) / 255 for i in (1, 3, 5))
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    return 20 / 360 <= h <= 60 / 360 and .05 <= s <= .35 and l > .85
assert not any(beige(s["bg"]) or beige(s["card"]) for s in STILE.values()), "Beige-Hintergrund"

def css(s):
    return ";".join(f"--{k}:{s[k]}" for k in ("bg", "card", "fg", "mute", "ac", "soft", "mark", "ok", "bad", "r")) + f";--font:{s['font']}"

BASE = """*{box-sizing:border-box;margin:0;padding:0}.vf{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font),system-ui;font-size:15px;font-weight:400}
.t{font-size:30px;font-weight:500;letter-spacing:-.02em}.n{font-weight:300;letter-spacing:-.035em;font-variant-numeric:tabular-nums}.s{font-variant-numeric:tabular-nums;font-weight:500}
.lab{font-size:13px;color:var(--mute)}.mute{color:var(--mute)}.ok{color:var(--ok)}.bad{color:var(--bad)}.ac{color:var(--ac)}.pad{padding:0 22px}
.card{background:var(--card);border-radius:var(--r);box-shadow:0 1px 2px rgba(16,24,40,.04),0 8px 24px rgba(16,24,40,.05)}.line{border-top:1px solid color-mix(in srgb,var(--fg) 8%,transparent)}
.btn{display:flex;align-items:center;justify-content:center;height:54px;border-radius:999px;background:var(--fg);color:var(--bg);font-weight:500;font-size:16px}
.btn2{display:flex;align-items:center;justify-content:center;height:48px;border-radius:999px;background:var(--soft);color:var(--fg);font-weight:500}
.kerbe{display:inline-flex;align-items:center;gap:6px;font-size:13px;font-weight:500}.kerbe:before{content:'';width:10px;height:10px;background:var(--mark);clip-path:polygon(0 0,100% 50%,0 100%)}
.pill{display:inline-block;padding:3px 10px;border-radius:999px;background:var(--soft);color:var(--ac);font-size:12px;font-weight:500}
.track{height:6px;border-radius:3px;background:color-mix(in srgb,var(--fg) 7%,transparent);position:relative}.track i{position:absolute;left:0;top:0;bottom:0;border-radius:3px;background:var(--ac)}
.track b{position:absolute;right:-1px;top:-5px;width:3px;height:16px;border-radius:2px;background:var(--mark)}
.bar{position:absolute;bottom:22px;left:22px;right:22px;height:64px;border-radius:32px;background:color-mix(in srgb,var(--bg) 88%,transparent);backdrop-filter:blur(12px);
box-shadow:0 1px 2px rgba(16,24,40,.06),0 10px 30px rgba(16,24,40,.10);display:flex;align-items:center;padding:0 8px}
.bar div{flex:1;text-align:center;font-size:11px;color:var(--mute)}.bar .on{color:var(--fg);font-weight:500}.bar svg{display:block;margin:0 auto 2px}
.plus{flex:0 0 48px!important;height:48px;border-radius:24px;background:var(--ac);color:#fff!important;font-size:26px!important;line-height:46px;font-weight:300}"""

ICON = {"watch": '<path d="M4 9l6-5h8v8l-6 6-8-8z" fill="none" stroke="currentColor" stroke-width="1.6"/><circle cx="14" cy="8" r="1.4" fill="currentColor"/>',
        "bought": '<path d="M5 7h14l-1.5 11h-11z M9 7a3 3 0 0 1 6 0" fill="none" stroke="currentColor" stroke-width="1.6"/>',
        "me": '<circle cx="12" cy="9" r="3.5" fill="none" stroke="currentColor" stroke-width="1.6"/><path d="M5 19c1.5-3.5 12.5-3.5 14 0" fill="none" stroke="currentColor" stroke-width="1.6"/>'}

def bar(on="watch"):
    t = [("watch", "Wache"), ("plus", ""), ("bought", "Gekauft"), ("me", "Ich")]
    return '<div class="bar">' + "".join('<div class="plus">+</div>' if k == "plus" else
        f'<div class="{"on" if k == on else ""}"><svg width="22" height="22" viewBox="0 0 24 24">{ICON[k]}</svg>{l}</div>' for k, l in t) + "</div>"

def track(f):
    return f'<div class="track"><i style="width:{f*100:.0f}%"></i><b></b></div>'

def treppe(w=346, h=150, pts=(349, 329, 319, 299), target=269, labels=False):
    lo, hi = min(min(pts), target) - 12, max(pts) + 12
    y = lambda v: h - (v - lo) / (hi - lo) * h
    st = w / len(pts)
    d = f"M0 {y(pts[0]):.1f}" + "".join(f" H{i*st:.1f} V{y(v):.1f} H{(i+1)*st:.1f}" for i, v in enumerate(pts))
    area = d + f" V{h} H0 Z"
    yt = y(target)
    lab = f'<text x="{w-4}" y="{yt-8:.0f}" text-anchor="end" font-size="12" fill="var(--mute)">Ihr Preis {target},00</text>' if labels else ""
    return (f'<svg width="{w}" height="{h+2}" style="display:block;overflow:visible"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="var(--ac)" stop-opacity=".16"/>'
            f'<stop offset="1" stop-color="var(--ac)" stop-opacity="0"/></linearGradient></defs><path d="{area}" fill="url(#g)"/>'
            f'<line x1="0" x2="{w}" y1="{yt:.1f}" y2="{yt:.1f}" stroke="var(--mark)" stroke-width="1.5" stroke-dasharray="4 4"/>'
            f'<path d="M{w-2} {yt-6:.1f} l-9 6 l9 6z" fill="var(--mark)"/>{lab}'
            f'<path d="{d}" fill="none" stroke="var(--ac)" stroke-width="1.75" stroke-linejoin="round"/><circle cx="{w-st/2:.1f}" cy="{y(pts[-1]):.1f}" r="4" fill="var(--bg)" stroke="var(--ac)" stroke-width="1.75"/></svg>')

ITEMS = [("Elektromarkt Mitte", "Sony WH-1000XM5", "299,00", "269,00", "noch 30,00 €", .55),
         ("shop-beispiel.de", "Kaffeevollautomat EQ.6", "649,00", "599,00", "noch 50,00 €", .7),
         ("Babyhaus", "Kinderwagen Joolz Aer+", "339,00", "340,00", "am Ziel", 1)]
TOP = '<div style="height:54px"></div>'
S = {}
S["wache"] = ("Wache (Start)", {
 "M": ("So macht es der Marktführer (idealo)", "Suchfeld oben, Deals-Karussell mit Bildern, Merkzettel mit Produktbildern und Glocke.", f"""{TOP}
<div class="pad"><div class="card" style="height:46px;border-radius:23px;display:flex;align-items:center;padding:0 16px;color:var(--mute)">Wonach suchen Sie?</div>
<div class="lab" style="margin:22px 0 10px">Top-Deals</div><div style="display:flex;gap:10px">{''.join(f'<div class="card" style="flex:0 0 140px;height:150px;padding:10px"><div style="height:80px;border-radius:12px;background:var(--soft)"></div><div class="s" style="margin-top:8px">{p}</div><div class="ok" style="font-size:12px">−18 %</div></div>' for p in ('89,99 €','249,00 €','12,95 €'))}</div>
<div class="lab" style="margin:22px 0 6px">Merkzettel</div>{''.join(f'<div class="line" style="display:flex;gap:12px;padding:12px 0"><div style="width:52px;height:52px;border-radius:12px;background:var(--card)"></div><div style="flex:1"><div>{t}</div><div class="lab">ab {p} € · 34 Angebote</div></div><div class="mute">🔔</div></div>' for _,t,p,*_ in ITEMS)}</div>{bar()}"""),
 "V1": ("Nächster Treffer", "Das Produkt, das dem Wunschpreis am nächsten ist, groß mit Preistreppe; die übrigen als leichte Zeilen mit Kerben-Leiste.", f"""{TOP}
<div class="pad"><div style="display:flex;justify-content:space-between;align-items:center"><div class="t">Wache</div><div class="pill">3 bewacht</div></div>
<div class="card" style="margin-top:18px;padding:20px"><div class="lab">Am nächsten dran · Babyhaus</div><div style="font-size:17px;font-weight:500;margin-top:2px">Kinderwagen Joolz Aer+</div>
<div style="display:flex;align-items:baseline;gap:10px;margin-top:8px"><div class="n" style="font-size:60px">339,00 €</div></div><div class="kerbe">Ihr Preis 340,00 € · erreicht</div>
<div style="margin-top:16px">{treppe(306,96,(389,379,359,339),340)}</div></div>
{''.join(f'<div class="line" style="padding:16px 0"><div style="display:flex;justify-content:space-between"><div><div style="font-weight:500">{t}</div><div class="lab">{s}</div></div><div style="text-align:right"><div class="n" style="font-size:24px">{p} €</div><div class="lab">{g}</div></div></div><div style="margin-top:10px">{track(f)}</div></div>' for s,t,p,z,g,f in ITEMS[:2])}</div>{bar()}"""),
 "V2": ("Abstand zuerst", "Statt Preisen stehen die Euro bis zum Wunschpreis groß; sortiert nach Abstand, Kerbe als Ziellinie rechts.", f"""{TOP}
<div class="pad"><div class="t">Noch so viel bis<br>zu Ihren Preisen</div>
{''.join(f'<div class="card" style="margin-top:14px;padding:18px;display:flex;align-items:center;gap:16px"><div class="n {"ok" if f==1 else ""}" style="font-size:34px;width:150px;white-space:nowrap">{"0 €" if f==1 else "−"+g[5:]}</div><div style="flex:1"><div style="font-weight:500">{t}</div><div class="lab">heute {p} € · <span class="kerbe" style="font-size:12px">{z} €</span></div></div></div>' for s,t,p,z,g,f in sorted(ITEMS,key=lambda x:-x[5]))}</div>{bar()}"""),
 "V3": ("Pegel-Spalte", "Eine feine senkrechte Skala links; jedes Produkt schwebt auf seiner Höhe über dem Wunschpreis (Kerbe unten).", f"""{TOP}
<div class="pad"><div class="t">Wache</div><div class="lab">Je tiefer, desto näher an Ihrem Preis</div></div>
<div style="position:absolute;left:34px;top:150px;height:520px;width:2px;background:color-mix(in srgb,var(--fg) 10%,transparent)"></div>
<div style="position:absolute;left:28px;top:668px;width:14px;height:14px;background:var(--mark);clip-path:polygon(0 0,100% 50%,0 100%)"></div><div class="lab" style="position:absolute;left:52px;top:666px">Ihr Preis</div>
{''.join(f'<div style="position:absolute;left:30px;top:{150+f*470:.0f}px;width:10px;height:10px;border-radius:5px;background:var(--ac)"></div><div class="card" style="position:absolute;left:56px;right:22px;top:{128+f*470:.0f}px;padding:12px 16px;display:flex;justify-content:space-between"><div><div style="font-weight:500">{t}</div><div class="lab">{g}</div></div><div class="n" style="font-size:22px">{p}</div></div>' for s,t,p,z,g,f in [ITEMS[1],ITEMS[0]] )}
<div class="card" style="position:absolute;left:56px;right:22px;top:600px;padding:12px 16px;display:flex;justify-content:space-between;box-shadow:0 0 0 1.5px var(--mark)"><div><div style="font-weight:500">Kinderwagen Joolz Aer+</div><div class="lab">am Ziel</div></div><div class="n" style="font-size:22px">339,00</div></div>{bar()}"""),
})
FORM = """<div class="card" style="padding:4px 18px;margin-top:16px">
<div style="padding:12px 0"><div class="lab">Produkt</div><div style="font-size:17px">Sony WH-1000XM5</div></div>
<div class="line" style="padding:12px 0"><div class="lab">Laden oder Shop</div><div style="font-size:17px">Elektromarkt Mitte</div></div>
<div class="line" style="padding:12px 0;display:flex"><div style="flex:1"><div class="lab">Preis heute</div><div class="n" style="font-size:26px">299,00</div></div><div style="flex:1"><div class="kerbe">Wunschpreis</div><div class="n" style="font-size:26px">269,00</div></div></div></div>
<div style="display:flex;gap:8px;margin-top:10px">""" + "".join(f'<div class="pill" style="background:var(--card)">−{p} %</div>' for p in (5, 10, 15)) + "</div>"
S["add"] = ("Hinzufügen", {
 "M": ("So macht es der Marktführer (idealo)", "Suchfeld mit Barcode und Vorschlagsliste aus dem Katalog; kein Ladenpreis, kein beliebiger Link.", f"""{TOP}
<div class="pad"><div class="card" style="height:46px;border-radius:23px;display:flex;align-items:center;padding:0 16px">sony wh-1000</div>
{''.join(f'<div class="line" style="padding:14px 0">⌕ {s}</div>' for s in ('sony wh-1000xm5','sony wh-1000xm4','sony wh-1000xm5 schwarz','sony wh-ch720n'))}</div>{bar()}"""),
 "V1": ("Drei Wege + Formular", "Weicher Umschalter Foto · Link · Hand, darunter ein leichtes Formular mit Schnellknöpfen −5/−10/−15 %.", f"""{TOP}
<div class="pad"><div class="t">Preis bewachen</div>
<div style="display:flex;background:var(--card);border-radius:999px;padding:4px;margin-top:16px">{''.join(f'<div style="flex:1;text-align:center;padding:9px 0;border-radius:999px;{"background:var(--bg);box-shadow:0 1px 4px rgba(16,24,40,.08);font-weight:500" if i==0 else "color:var(--mute)"}">{w}</div>' for i,w in enumerate(('Foto','Link','Von Hand')))}</div>
<div class="lab" style="margin-top:14px">Preisschild oder Bildschirmfoto: Produkt, Preis und Laden werden ausgelesen.</div>{FORM}
<div class="btn" style="margin-top:22px">Auf Wache setzen</div></div>"""),
 "V2": ("Link erkannt", "Ein kopierter Link wird sofort als Vorschlag-Karte gezeigt; Foto und Hand darunter als leise Knöpfe.", f"""{TOP}
<div class="pad"><div class="t">Preis bewachen</div>
<div class="card" style="margin-top:18px;padding:20px"><div class="pill">Kopierter Link erkannt</div><div style="font-weight:500;margin-top:10px">Kaffeevollautomat EQ.6</div><div class="lab">shop-beispiel.de</div>
<div class="n" style="font-size:48px;margin-top:6px">649,00 €</div><div class="btn" style="margin-top:14px">Diesen Preis bewachen</div></div>
<div class="lab" style="margin:24px 0 10px">Oder</div><div class="btn2">Preisschild fotografieren</div><div class="btn2" style="margin-top:10px">Von Hand eintragen</div></div>"""),
 "V3": ("Sucher hell", "Kamera mit hellem, abgerundetem Rahmen; der erkannte Preis schwebt sofort als Karte darüber.", f"""
<div style="position:absolute;inset:0;background:linear-gradient(#D9E2E8,#C5D0D8)"></div><div style="position:absolute;left:46px;right:46px;top:170px;height:280px;border-radius:28px;box-shadow:0 0 0 2px #fff,0 0 0 2000px rgba(255,255,255,.35)"></div>
<div class="card" style="position:absolute;left:22px;right:22px;top:480px;padding:16px 18px;background:var(--bg)"><div class="lab">Erkannt</div><div style="display:flex;justify-content:space-between;align-items:baseline"><div style="font-weight:500">Sony WH-1000XM5</div><div class="n" style="font-size:30px">299,00 €</div></div></div>
<div style="position:absolute;bottom:120px;left:0;right:0;display:flex;justify-content:center"><div style="width:74px;height:74px;border-radius:50%;background:#fff;box-shadow:0 0 0 6px rgba(255,255,255,.5)"></div></div>
<div style="position:absolute;bottom:56px;left:40px;right:40px;display:flex;justify-content:space-between;color:var(--fg);font-weight:500"><span>Link einfügen</span><span>Von Hand</span></div>"""),
})
S["detail"] = ("Produkt-Detail", {
 "M": ("So macht es der Marktführer (idealo)", "Produktbild, Angebotsliste mit Shop-Knöpfen, Preisverlauf als Linie, Glocke für den Preiswecker.", f"""
<div style="height:210px;background:var(--card)"></div><div class="pad" style="padding-top:14px"><div style="font-weight:600;font-size:18px">Sony WH-1000XM5</div><div class="lab">ab 299,00 € · 41 Angebote</div>
{''.join(f'<div class="line" style="display:flex;justify-content:space-between;padding:12px 0"><span>{s}</span><span class="s">{p}</span><span class="pill">Zum Shop</span></div>' for s,p in (('Shop A','299,00 €'),('Shop B','309,99 €'),('Shop C','314,00 €')))}
<div class="btn" style="margin-top:14px">🔔 Preiswecker stellen</div></div>{bar()}"""),
 "V1": ("Preis leicht + Treppe", "Preis groß und leicht, darunter die Preistreppe mit gestrichelter Kerben-Linie; Kennzahlen Ø/Tief/Hoch in einer Zeile.", f"""{TOP}
<div class="pad"><div class="lab">Elektromarkt Mitte</div><div style="font-size:22px;font-weight:500">Sony WH-1000XM5</div>
<div class="n" style="font-size:64px;margin-top:8px">299,00 €</div><div style="display:flex;gap:10px;align-items:center"><span class="pill" style="color:var(--ok)">−20,00 € seit 9. Dez</span><span class="kerbe">269,00 €</span></div>
<div style="display:flex;gap:6px;margin:22px 0 10px">{''.join(f'<span class="pill" style="{"" if i==0 else "background:none;color:var(--mute)"}">{x}</span>' for i,x in enumerate(('1M','3M','Alles')))}</div>{treppe(346,150,labels=True)}
<div style="display:flex;margin-top:18px">{''.join(f'<div style="flex:1"><div class="lab">{l}</div><div class="n" style="font-size:22px">{v}</div></div>' for l,v in (('Ø','324,00'),('Tiefster','299,00'),('Höchster','349,00')))}</div>
<div class="btn" style="margin-top:20px">Jetzt prüfen</div></div>{bar()}"""),
 "V2": ("Treppe zuerst", "Die Treppe füllt die obere Hälfte randlos; Zahlen und Knöpfe darunter auf einer weißen Karte.", f"""
<div style="background:var(--soft);height:430px;padding:62px 0 0"><div class="pad"><div style="font-weight:500">Sony WH-1000XM5</div><div class="lab">Elektromarkt Mitte</div></div><div style="margin-top:30px">{treppe(390,260,labels=True)}</div></div>
<div class="card" style="position:absolute;left:14px;right:14px;top:400px;padding:20px;background:var(--bg)"><div style="display:flex">{''.join(f'<div style="flex:1"><div class="lab">{l}</div><div class="n" style="font-size:28px">{v}</div></div>' for l,v in (('Heute','299,00'),('Ihr Preis','269,00')))}</div>
<div class="lab" style="margin-top:8px">Noch 30,00 € · geprüft vor 12 Min.</div><div class="btn" style="margin-top:16px">Jetzt prüfen</div></div>{bar()}"""),
 "V3": ("Messungen", "Liste der Messungen mit Veränderung als Hauptelement, Mini-Treppe oben rechts.", f"""{TOP}
<div class="pad"><div style="display:flex;justify-content:space-between"><div><div style="font-size:22px;font-weight:500">Sony WH-1000XM5</div><div class="lab">Ziel 269,00 €</div></div>{treppe(110,44)}</div>
{''.join(f'<div class="line" style="display:flex;justify-content:space-between;padding:16px 0;margin-top:{18 if i==0 else 0}px"><span class="mute">{d}</span><span class="n" style="font-size:24px">{p}</span><span class="s {c}" style="width:70px;text-align:right">{x}</span></div>' for i,(d,p,x,c) in enumerate((('heute 08:10','299,00','−20,00','ok'),('9. Dez','319,00','−10,00','ok'),('1. Dez','329,00','−20,00','ok'),('17. Nov','349,00','–','mute'))))}
<div class="btn" style="margin-top:20px">Jetzt prüfen</div></div>{bar()}"""),
})
BON = """<div class="card" style="padding:18px"><div style="display:flex;justify-content:space-between"><span class="lab">Elektro Nord</span><span class="pill" style="color:var(--bad);background:color-mix(in srgb,var(--bad) 10%,transparent)">noch 5 Tage</span></div>
<div style="font-size:17px;font-weight:500;margin:4px 0 10px">Akku-Staubsauger V12</div><div style="display:flex;justify-content:space-between"><span class="mute">Bezahlt 449,00 €</span><span class="mute">heute 399,00 €</span></div>
<div class="btn" style="margin-top:14px;background:var(--ac)">So holen Sie 50 € zurück</div></div>"""
S["gekauft"] = ("Gekauft (Nachkauf-Wache)", {
 "M": ("So macht es der Marktführer (idealo)", "idealo hat keine Nachkauf-Wache; nachgezeichnet im Stil seines Merkzettels.", f"""{TOP}
<div class="pad"><div class="t">Merkzettel</div><div class="card" style="display:flex;gap:12px;padding:14px;margin-top:14px"><div style="width:60px;height:60px;border-radius:12px;background:var(--soft)"></div><div><div>Akku-Staubsauger V12</div><div class="lab">ab 399,00 € · 🔔 aktiv</div></div></div></div>{bar("bought")}"""),
 "V1": ("Summe zuerst", "Die Summe zum Zurückholen groß und leicht oben, darunter je Kauf eine Karte mit Frist und Knopf.", f"""{TOP}
<div class="pad"><div class="lab">Jetzt zurückholbar</div><div class="n ok" style="font-size:72px">50,00 €</div><div class="lab">aus 1 Kauf · Frist endet in 5 Tagen</div><div style="height:22px"></div>{BON}</div>{bar("bought")}"""),
 "V2": ("Frist-Zeitstrahl", "Feiner Zeitstrahl vom Kauf bis Fristende, heute als Punkt; Ersparnis rechts.", f"""{TOP}
<div class="pad"><div class="t">Gekauft</div><div class="card" style="margin-top:18px;padding:20px"><div style="font-weight:500">Akku-Staubsauger V12</div>
<div style="position:relative;margin:22px 0 8px">{track(.64)}<div style="position:absolute;left:64%;top:-5px;width:16px;height:16px;margin-left:-8px;border-radius:8px;background:var(--bg);box-shadow:0 0 0 2px var(--ac)"></div></div>
<div style="display:flex;justify-content:space-between" class="lab"><span>5. Dez</span><span>heute</span><span>19. Dez</span></div>
<div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:16px"><span class="mute">449,00 → 399,00 €</span><span class="n ok" style="font-size:32px">+50,00 €</span></div></div></div>{bar("bought")}"""),
 "V3": ("Leise Liste", "Käufe als ruhige Zeilen; nur der Kauf mit Geld zurück bekommt Farbe und Knopf.", f"""{TOP}
<div class="pad"><div class="t">Gekauft</div>
<div class="line" style="margin-top:16px;padding:16px 0"><div style="display:flex;justify-content:space-between"><span style="font-weight:500">Akku-Staubsauger V12</span><span class="n ok" style="font-size:24px">+50,00 €</span></div><div class="lab">noch 5 Tage · Elektro Nord</div><div class="btn2" style="margin-top:10px;color:var(--ac)">Zurückholen</div></div>
<div class="line" style="padding:16px 0"><div style="display:flex;justify-content:space-between"><span style="font-weight:500">Mixer Pro</span><span class="n mute" style="font-size:24px">±0</span></div><div class="lab">noch 11 Tage · gleicher Preis</div></div></div>{bar("bought")}"""),
})
SET = "".join(f'<div class="line" style="padding:15px 0;display:flex;justify-content:space-between"><span>{a}</span><span class="mute">{b}</span></div>' for a, b in
              (("Sprache", "Wie das iPhone"), ("Preis-Mitteilungen", "An"), ("Aussehen", "Hell"), ("Datenblatt", "›"), ("Abo", "›")))
S["ich"] = ("Ich (Profil)", {
 "M": ("So macht es der Marktführer (idealo)", "Anmelde-Banner für das Konto oben, darunter Menüliste.", f"""{TOP}
<div class="pad"><div class="card" style="padding:18px"><div style="font-weight:600">Jetzt anmelden</div><div class="lab">Merkzettel und Preiswecker überall</div><div class="btn" style="margin-top:12px">Anmelden</div></div>{SET}</div>{bar("me")}"""),
 "V1": ("Gespart groß", "Die gesparte Summe als leichte große Zahl, Einstellungen als ruhige Liste darunter.", f"""{TOP}
<div class="pad"><div class="lab">Gespart mit LimitBell</div><div class="n ok" style="font-size:64px">50,00 €</div><div class="lab">3 bewacht · 1 gekauft</div><div style="height:18px"></div>{SET}</div>{bar("me")}"""),
 "V2": ("Datenblatt zuerst", "Oben in drei Zeilen, was auf dem iPhone bleibt und was hinausgeht; Einstellungen danach.", f"""{TOP}
<div class="pad"><div class="t">Ich</div><div class="card" style="margin-top:16px;padding:18px;line-height:1.6"><div><span class="ok">●</span> Auf diesem iPhone: Liste, Preise, Käufe</div><div><span class="ac">●</span> Geht hinaus: Foto zum Auslesen, Abruf Ihrer Shop-Seiten</div><div><span class="mute">●</span> Nie: Konto, Werbung, Tracking</div></div>{SET}</div>{bar("me")}"""),
 "V3": ("Kacheln leicht", "Zwei weiche Kacheln (gespart, bewacht), Einstellungen in Gruppen-Karte.", f"""{TOP}
<div class="pad"><div class="t">Ich</div><div style="display:flex;gap:12px;margin-top:16px">{''.join(f'<div class="card" style="flex:1;padding:16px"><div class="lab">{l}</div><div class="n" style="font-size:34px">{v}</div></div>' for l,v in (('Gespart','50 €'),('Bewacht','3')))}</div>
<div class="card" style="margin-top:14px;padding:0 18px">{SET}</div></div>{bar("me")}"""),
})
S["willkommen"] = ("Willkommen", {
 "M": ("So macht es der Marktführer (idealo)", "Bild oben, „Willkommen“, Anmelden mit Apple/Google oder „Später“.", f"""
<div style="height:380px;background:var(--card)"></div><div class="pad" style="padding-top:24px;text-align:center"><div class="t">Willkommen</div><div class="lab">Preise vergleichen und sparen</div><div class="btn" style="margin-top:24px">Mit Apple anmelden</div><div class="btn2" style="margin-top:10px">Später</div></div>"""),
 "V1": ("Schwebendes Preisschild", "Ein leichtes Beispiel-Schild mit gelber Kerbe schwebt über der Treppe und erklärt die App ohne Worte.", f"""
<div style="position:absolute;left:0;right:0;top:120px">{treppe(390,260,(389,359,339,299),269)}</div>
<div class="card" style="position:absolute;left:70px;right:70px;top:150px;padding:18px;background:var(--bg);transform:rotate(-4deg)"><div class="lab">Elektromarkt Mitte</div><div style="font-weight:500">Sony WH-1000XM5</div><div class="n" style="font-size:44px">299,00</div><div class="kerbe">Ihr Preis 269,00</div></div>
<div class="pad" style="position:absolute;top:470px"><div style="font-size:36px;font-weight:500;letter-spacing:-.02em;line-height:1.1">Jeder Preis,<br>bewacht.</div><div class="lab" style="margin-top:10px;font-size:16px">Im Laden, im Netz und nach dem Kauf.</div></div>
<div class="btn" style="position:absolute;left:22px;right:22px;bottom:50px">Los geht’s</div>"""),
 "V2": ("Drei Schritte", "Leichte Schrittzeilen mit kleinen Akzent-Ziffern, kein Bild.", f"""
<div class="pad" style="padding-top:110px"><div style="font-size:44px;font-weight:500;letter-spacing:-.03em">LimitBell</div><div class="lab" style="font-size:16px">Für jeden Laden und jeden Shop, ohne Konto.</div>
{''.join(f'<div style="display:flex;gap:16px;margin-top:28px"><div class="n ac" style="font-size:28px;width:28px">{i+1}</div><div style="font-size:17px">{t}</div></div>' for i,t in enumerate(('Preisschild fotografieren oder Link einfügen','Wunschpreis setzen, Mitteilung bekommen','Nach dem Kauf weiter wachen – Geld zurück bei Preissenkung')))}
<div class="btn" style="position:absolute;left:22px;right:22px;bottom:50px">Los geht’s</div></div>"""),
 "V3": ("Gleich fragen", "Startet mit „Worauf warten Sie?“ und weichen Antwort-Karten.", f"""
<div class="pad" style="padding-top:100px"><div class="lab">1 von 2</div><div class="t" style="margin-top:6px">Worauf warten Sie gerade?</div>
{''.join(f'<div class="card" style="padding:18px;margin-top:12px;font-size:17px">{t}</div>' for t in ('Technik','Haushalt und Wohnen','Kinder und Familie','Alles Mögliche'))}</div>"""),
})
REC = {"wache": "V1", "add": "V1", "detail": "V1", "gekauft": "V1", "ich": "V2", "willkommen": "V1"}

def page(inner, stil):
    s = STILE[stil]
    return (f'<!doctype html><html><head><meta charset="utf-8"><link href="https://fonts.googleapis.com/css2?family={s["fonts"]}&display=block" rel="stylesheet">'
            f'<style>{BASE}</style></head><body style="margin:0"><div class="vf" style="{css(s)}">{inner}</div></body></html>')

if __name__ == "__main__":
    (OUT / "screens").mkdir(exist_ok=True)
    for key, (title, vs) in S.items():
        for v, (name, why, inner) in vs.items():
            (OUT / "screens" / f"{key}-{v}.html").write_text(page(inner, EMPF), encoding="utf-8")
        for k in STILE:  # Grundstil-Proben: Start + Detail je Stil
            if key in ("wache", "detail"):
                (OUT / "screens" / f"stil-{k}-{key}.html").write_text(page(vs[REC[key]][2], k), encoding="utf-8")
    fontlinks = "".join(f'<link href="https://fonts.googleapis.com/css2?family={s["fonts"]}&display=swap" rel="stylesheet">' for s in STILE.values())
    st = "".join(f'<button onclick="setS(\'{k}\')" style="margin:4px;padding:10px 16px;border:0;border-radius:999px;background:{s["ac"]};color:#fff;font-weight:600">{s["name"]}{" · Empfehlung" if k==EMPF else ""}</button>' for k, s in STILE.items())
    why = "".join(f'<li><b>{s["name"]}</b>: {s["why"]}</li>' for s in STILE.values())
    body = ""
    for key, (title, vs) in S.items():
        body += f'<h2>{title}</h2><div style="display:flex;gap:18px;overflow-x:auto;padding-bottom:10px">'
        for v, (name, why_v, inner) in vs.items():
            tag = "So macht es der Marktführer (idealo)" if v == "M" else f"Eigene Variante {v[1]}" + (" · Empfehlung" if REC[key] == v else "")
            body += (f'<figure style="margin:0;flex:0 0 auto;width:300px"><div style="width:300px;height:650px;overflow:hidden;border-radius:24px;box-shadow:0 4px 20px rgba(0,0,0,.08)"><div style="transform:scale(.769);transform-origin:0 0">'
                     f'<div class="vf sv">{inner}</div></div></div><figcaption style="font:13px system-ui;margin-top:8px"><b>{tag}</b><br>{html.escape(name)}: {html.escape(why_v)}</figcaption></figure>')
        body += "</div>"
    vars_js = "{" + ",".join(f'"{k}":"{css(s)}"' for k, s in STILE.items()) + "}"
    (OUT / "auswahl.html").write_text(f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>LimitBell – Entwürfe</title>{fontlinks}
<style>{BASE} body{{font-family:system-ui;margin:16px;background:#F7F8FA;color:#111}} h2{{margin-top:28px;font-weight:600}}</style></head><body>
<h1 style="font-weight:600">LimitBell – Entwürfe Runde 2 (leicht und modern)</h1><p>Oben Grunddesign wählen: ein Klick färbt alle Bildschirme um. Je Bildschirm links die Nachzeichnung des Marktführers (wird nie gebaut), rechts eigene Varianten, eine davon „Empfehlung“. Alte Runde: alt/auswahl.html.</p>
<div>{st}</div><ul>{why}</ul>{body}
<script>const V={vars_js};function setS(k){{document.querySelectorAll('.sv').forEach(e=>e.setAttribute('style',V[k]))}};setS('{EMPF}')</script></body></html>""", encoding="utf-8")
    print("ok", sum(len(v) for _, v in S.values()), "Bildschirme")
