# Erzeugt entwuerfe/auswahl.html (5 Grundstile, je Bildschirm Marktführer-Nachzeichnung + 3 eigene Varianten).
# Aufruf: python3 gen.py   (Beispieldaten, alles erfunden und als Beispiel gekennzeichnet)
import pathlib
H = pathlib.Path(__file__).parent

STILE = [
 ("bordkarte", "Bordkarte", "Empfehlung", "Altweißes Bordkarten-Papier, Marineblau, Signalrot nur für Verspätung und Geld. Perforation und Abriss als Formensprache. Passt, weil jede Reise mit einer Bordkarte beginnt.",
  dict(bg="#F6F3EC", card="#FFFDF8", ink="#0F2347", sub="#5B6478", line="#0F2347", hair="#DCD6C8", ac="#0F2347", onac="#F6F3EC", warn="#D7261E", ok="#1D7A4A", tint="#ECE6D8", radius="3px", rule="1.5px",
       font="'Geist',sans-serif", head="'Hepta Slab',serif", num="'Geist Mono',monospace")),
 ("klappanzeige", "Klappanzeige", "", "Fast-schwarze Abflugtafel mit Klappziffern in Bernstein. Zeiten wirken wie am Flughafen. Passt, weil die Abflugtafel das Bild ist, das jeder Reisende kennt.",
  dict(bg="#15161B", card="#202229", ink="#F2EFE6", sub="#9A9AA3", line="#3A3C45", hair="#2B2D35", ac="#FFB000", onac="#15161B", warn="#FF5A4E", ok="#58D68D", tint="#2A2C34", radius="2px", rule="1px",
       font="'Geologica',sans-serif", head="'Antonio',sans-serif", num="'Antonio',sans-serif")),
 ("flugschreiber", "Flugschreiber", "", "Hellgrau mit Flächen in internationalem Orange und schwarzer Schablonenschrift. Robust wie ein Flugschreiber. Passt für Daten, auf die man sich verlassen muss.",
  dict(bg="#EFEFEC", card="#FFFFFF", ink="#111111", sub="#55565A", line="#111111", hair="#CFCFCA", ac="#FF6A13", onac="#111111", warn="#C0170F", ok="#13693A", tint="#FFE3D2", radius="0px", rule="2px",
       font="'Inclusive Sans',sans-serif", head="'Tektur',sans-serif", num="'Tektur',sans-serif")),
 ("hoehenkarte", "Höhenkarte", "", "Blasses Kartengrün, Magenta-Kurslinien und Cyan wie auf Luftfahrtkarten. Haarlinien, Koordinaten. Passt, weil Strecken und Entfernungen im Mittelpunkt stehen.",
  dict(bg="#F3F6F1", card="#FFFFFF", ink="#1B2A2F", sub="#5D6B6E", line="#1B2A2F", hair="#D3DDD5", ac="#B0127A", onac="#FFFFFF", warn="#B0127A", ok="#1F7FA8", tint="#F7E3EF", radius="6px", rule="1px",
       font="'Reddit Sans',sans-serif", head="'Reddit Sans',sans-serif", num="'Reddit Mono',monospace")),
 ("nachtflug", "Nachtflug", "", "Tiefes Nachtblau, Anzeigen in Phosphor-Mint wie im Cockpit bei Nacht. Ruhig für frühe Abflüge. Passt, weil viele Flüge im Dunkeln beginnen.",
  dict(bg="#0A1020", card="#121A30", ink="#E6EEF7", sub="#8A97AD", line="#2A3652", hair="#1C2640", ac="#6BE3C1", onac="#0A1020", warn="#FF8A5B", ok="#6BE3C1", tint="#16223D", radius="10px", rule="1px",
       font="'Funnel Sans',sans-serif", head="'Funnel Display',sans-serif", num="'Kode Mono',monospace")),
]
FONTS = "https://fonts.googleapis.com/css2?family=Geist:wght@400;600;800&family=Geist+Mono:wght@400;600&family=Hepta+Slab:wght@500;800&family=Antonio:wght@400;700&family=Geologica:wght@400;600&family=Tektur:wght@500;800&family=Inclusive+Sans&family=Reddit+Sans:wght@400;700;900&family=Reddit+Mono:wght@400;700&family=Funnel+Sans:wght@400;700&family=Funnel+Display:wght@600;800&family=Kode+Mono:wght@400;700&display=swap"

CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{font-family:system-ui,sans-serif;background:#ddd;color:#111}
.ph{width:390px;height:844px;background:var(--bg);color:var(--ink);font-family:var(--font);position:relative;overflow:hidden;font-size:15px;line-height:1.3;flex:none}
.sb{display:flex;justify-content:space-between;padding:14px 26px 6px;font:600 14px var(--font)}
.pad{padding:0 18px}.num{font-family:var(--num)}.sub{color:var(--sub)}.warn{color:var(--warn)}.ok{color:var(--ok)}.acc{color:var(--ac)}
.h1{font:800 32px/1.02 var(--head);margin:6px 0 12px}
.h2{font:700 12px/1 var(--num);text-transform:uppercase;letter-spacing:.08em;margin:18px 0 8px;color:var(--sub);display:flex;justify-content:space-between}
.row{display:flex;align-items:center;gap:10px}.grow{flex:1;min-width:0}
.box{border:var(--rule) solid var(--line);border-radius:var(--radius);background:var(--card)}
.btn{display:flex;align-items:center;justify-content:center;height:52px;border-radius:var(--radius);font:800 15px var(--head);background:var(--ac);color:var(--onac)}
.btn.o{background:transparent;color:var(--ink);border:var(--rule) solid var(--line)}
/* Markenzeichen 1: Abflugtafel-Zeile mit Klappziffern */
.flap{display:inline-flex;gap:2px}.flap b{display:inline-block;min-width:19px;padding:5px 2px 4px;text-align:center;font:700 22px/1 var(--num);background:var(--ink);color:var(--bg);border-radius:2px;position:relative}
.flap b:after{content:"";position:absolute;left:0;right:0;top:50%;height:1px;background:var(--bg);opacity:.5}
.flap.s b{min-width:13px;font-size:14px;padding:3px 1px}.flap.s b:after{opacity:.15}
.flap.w b{background:var(--warn);color:#fff}
/* Markenzeichen 2: Bordkarte mit Perforation */
.pass{display:flex;border:var(--rule) solid var(--line);border-radius:var(--radius);background:var(--card);position:relative}
.pass .l{flex:1;padding:12px 14px}.pass .r{width:96px;border-left:2px dashed var(--line);padding:12px 8px;text-align:center;display:flex;flex-direction:column;justify-content:center;gap:4px}
.pass:before,.pass:after{content:"";position:absolute;right:87px;width:16px;height:16px;border-radius:50%;background:var(--bg);border:var(--rule) solid var(--line)}
.pass:before{top:-9px}.pass:after{bottom:-9px}
.iata{font:800 34px/1 var(--head);letter-spacing:.02em}
.lab{font:600 10.5px/1.1 var(--num);text-transform:uppercase;letter-spacing:.08em;color:var(--sub)}
.val{font:700 17px/1.2 var(--num)}
.tr{display:flex;gap:10px;align-items:center;padding:11px 0;border-top:1px solid var(--hair)}
.tr:first-child{border-top:var(--rule) solid var(--line)}
.tab{position:absolute;left:0;right:0;bottom:0;height:84px;border-top:var(--rule) solid var(--line);background:var(--bg);display:flex;padding:9px 4px 0}
.tab .t{flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;font:600 10.5px var(--font);color:var(--sub)}
.tab .t.on{color:var(--ink)}.tab .t .ln{width:24px;height:3px}.tab .t.on .ln{background:var(--ac)}
.ic{width:22px;height:22px;fill:none;stroke:currentColor;stroke-width:1.8}
.strip{display:flex;height:30px;border:var(--rule) solid var(--line);border-radius:var(--radius);overflow:hidden;font:700 11px var(--num)}
.strip i{font-style:normal;display:flex;align-items:center;justify-content:center;color:var(--onac)}
.inp{border:var(--rule) solid var(--line);border-radius:var(--radius);padding:12px;font:700 22px var(--num);letter-spacing:.05em;background:var(--card)}
.chip{font:700 11px var(--num);border:1.5px solid var(--line);padding:6px 8px;border-radius:var(--radius);text-transform:uppercase}
.chip.on{background:var(--ink);color:var(--bg)}
.tag{font:700 10px var(--num);text-transform:uppercase;letter-spacing:.06em;padding:3px 6px;border:1.5px solid currentColor;border-radius:var(--radius)}
.bar{height:10px;background:var(--hair);border-radius:var(--radius);overflow:hidden}.bar i{display:block;height:100%;background:var(--ac)}
.map{background:var(--tint);position:relative;overflow:hidden}
.money{font:800 56px/1 var(--head);letter-spacing:-.01em}
.stamp{display:inline-block;border:2.5px solid var(--warn);color:var(--warn);font:800 13px/1.1 var(--head);text-transform:uppercase;padding:5px 8px;transform:rotate(-5deg);border-radius:var(--radius)}
.bsp{position:absolute;right:12px;top:44px;font:700 9px var(--num);letter-spacing:.1em;color:var(--sub);border:1px solid var(--sub);padding:2px 4px;border-radius:2px}
/* Marktführer-Nachzeichnung (nur Vergleich, wird nie gebaut) */
.mf{--bg:#F2F2F7;--card:#fff;--ink:#000;--sub:#8E8E93;font-family:-apple-system,'SF Pro',system-ui,sans-serif}
.mf .card{background:#fff;border-radius:16px;box-shadow:0 2px 10px rgba(0,0,0,.06);padding:14px;margin-bottom:10px}
.mf .pill{display:inline-block;background:#E8F5EA;color:#1E9E3E;font:600 12px system-ui;padding:3px 8px;border-radius:99px}
/* Seite */
header.top{position:sticky;top:0;z-index:5;background:#111;color:#fff;padding:12px 18px}
header.top h1{font:800 18px system-ui}header.top p{font:13px/1.4 system-ui;color:#ccc;max-width:1100px;margin-top:4px}
.stile{display:flex;gap:8px;flex-wrap:wrap;margin-top:8px}.stile button{font:600 13px system-ui;padding:7px 10px;border-radius:6px;border:1px solid #666;background:#222;color:#fff;cursor:pointer}
.stile button.on{background:#fff;color:#111}
section{padding:22px 18px;border-bottom:1px solid #bbb}section h2{font:800 20px system-ui}section>p{font:14px/1.45 system-ui;max-width:900px;margin:4px 0 12px}
.reihe{display:flex;gap:22px;overflow-x:auto;padding-bottom:10px}.var{flex:none;width:390px}.var h3{font:700 14px system-ui;margin:0 0 4px}.var p{font:12.5px/1.4 system-ui;color:#333;margin-bottom:8px;min-height:52px}
.var.emp h3:after{content:" · Empfehlung";color:#B00}.var.mfx h3{color:#555}
#stilinfo{font:13px/1.4 system-ui;color:#eee;margin-top:6px}
"""
I = {
 "flug": '<svg class="ic" viewBox="0 0 24 24"><path d="M2 14l20-6-3 6H8l-3 3H2z"/></svg>',
 "such": '<svg class="ic" viewBox="0 0 24 24"><circle cx="10" cy="10" r="6"/><path d="M15 15l6 6"/></svg>',
 "buch": '<svg class="ic" viewBox="0 0 24 24"><path d="M4 4h12v16H4zM16 6h4v14h-4M7 9h6M7 13h6"/></svg>',
 "geld": '<svg class="ic" viewBox="0 0 24 24"><path d="M3 7h18v10H3zM7 7v10M17 7v10"/></svg>',
 "ich": '<svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4"/><path d="M4 21c1-5 15-5 16 0"/></svg>',
}
def tab(on):
    items=[("flug","Flüge"),("such","Suche"),("geld","Rechte"),("buch","Logbuch"),("ich","Ich")]
    return '<div class="tab">'+''.join(f'<div class="t{" on" if k==on else ""}"><span class="ln"></span>{I[k]}{n}</div>' for k,n in items)+'</div>'
def flap(s,cls=""): return f'<span class="flap {cls}">'+''.join(f'<b>{c if c!=" " else "&nbsp;"}</b>' for c in s)+'</span>'
SB='<div class="sb"><span>9:41</span><span>●●● ▮</span></div><span class="bsp">BEISPIEL</span>'
def ph(inner, mf=False): return f'<div class="ph{" mf" if mf else ""}">{SB}{inner}</div>'

# ---------- Bildschirme ----------
def start_mf():
    return ph('''<div class="pad" style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:28px">My Flights</b><span style="width:32px;height:32px;border-radius:50%;background:#ccc"></span></div>
<div style="margin:8px 16px;background:#E5E5EA;border-radius:9px;display:flex;padding:2px;font:600 13px system-ui"><span style="flex:1;text-align:center;background:#fff;border-radius:7px;padding:6px">My Flights</span><span style="flex:1;text-align:center;padding:6px">Friends</span></div>
<div style="height:230px;margin:0 16px;border-radius:16px;background:linear-gradient(#1b2b45,#24395c);position:relative"><svg width="358" height="230"><path d="M60 170 Q170 40 300 120" stroke="#fff" stroke-width="2" fill="none" stroke-dasharray="4 4"/><circle cx="60" cy="170" r="5" fill="#fff"/><circle cx="300" cy="120" r="5" fill="#fff"/></svg></div>
<div class="pad" style="margin-top:12px"><div style="font:600 13px system-ui;color:#8E8E93;margin-bottom:6px">UPCOMING</div>
<div class="card"><div style="display:flex;justify-content:space-between"><b>VIE → FRA</b><span class="pill">On Time</span></div><div style="color:#8E8E93;font-size:13px;margin-top:4px">OS 111 · Departs in 14h 20m</div></div>
<div class="card"><div style="display:flex;justify-content:space-between"><b>FRA → JFK</b><span class="pill">On Time</span></div><div style="color:#8E8E93;font-size:13px;margin-top:4px">LH 400 · Tomorrow</div></div></div>
<div class="tab" style="border-top:0;background:#fff;box-shadow:0 -1px 0 #ddd"><div class="t on">✈︎<br>My Flights</div><div class="t">⌕<br>Search</div><div class="t">◎<br>Passport</div></div>''', True)

def start_a():
    return ph(f'''<div class="pad" style="padding-top:14px"><div class="h1">Nächster Abflug</div>
<div class="row" style="align-items:flex-end;gap:14px"><div>{flap("06:50")}<div class="lab" style="margin-top:6px">Abflug morgen · Wien</div></div><div class="grow" style="text-align:right"><div class="lab">Gate</div><div class="val">F 27</div></div></div>
<div class="pass" style="margin-top:16px"><div class="l"><div class="row" style="justify-content:space-between"><span class="iata">VIE</span><span class="lab">OS 111 · A320</span><span class="iata">FRA</span></div>
<div class="row" style="justify-content:space-between;margin-top:6px"><span class="num">06:50</span><span class="sub" style="font-size:12px">1 h 25 min</span><span class="num">08:15</span></div></div>
<div class="r"><span class="lab">Sitz</span><span class="val">14 A</span><span class="lab">Terminal</span><span class="val">3</span></div></div>
<div class="h2"><span>Umstieg Frankfurt</span><span>1 h 50 min</span></div>
<div class="strip"><i style="width:22%;background:var(--ac)">landen</i><i style="width:20%;background:var(--sub)">Weg B→Z</i><i style="flex:1;background:var(--ok)">Puffer 58 min · gut</i></div>
<div class="h2"><span>Abflugtafel · kommend</span><span>3</span></div>
<div class="tr"><span class="num" style="width:44px">06:50</span><span class="grow"><b>Frankfurt</b><br><span class="sub num" style="font-size:12px">OS 111 · Di 15.12.</span></span>{flap("OK","s")}</div>
<div class="tr"><span class="num" style="width:44px">10:05</span><span class="grow"><b>New York JFK</b><br><span class="sub num" style="font-size:12px">LH 400 · Di 15.12.</span></span>{flap("OK","s")}</div>
<div class="tr"><span class="num" style="width:44px">18:40</span><span class="grow"><b>Wien</b><br><span class="sub num" style="font-size:12px">OS 88 · So 20.12.</span></span>{flap("--","s")}</div>
</div>{tab("flug")}''')

def start_b():
    return ph(f'''<div class="pad"><div class="h2" style="margin-top:6px"><span>Abflüge · Ihre Reisen</span><span>Wien 9:41</span></div>
<div class="box" style="padding:10px 12px;background:var(--ink);color:var(--bg)"><div class="row" style="font:700 11px var(--num);letter-spacing:.08em;opacity:.7"><span style="width:56px">ZEIT</span><span class="grow">NACH</span><span style="width:44px">GATE</span><span style="width:40px">STAND</span></div>
<div class="row" style="margin-top:8px;font:700 17px var(--num)"><span style="width:56px">06:50</span><span class="grow">FRANKFURT</span><span style="width:44px">F27</span><span style="width:40px;color:var(--ok)">OK</span></div>
<div class="row" style="margin-top:8px;font:700 17px var(--num)"><span style="width:56px">10:05</span><span class="grow">NEW YORK</span><span style="width:44px">Z50</span><span style="width:40px;color:var(--ok)">OK</span></div>
<div class="row" style="margin-top:8px;font:700 17px var(--num);opacity:.55"><span style="width:56px">18:40</span><span class="grow">WIEN</span><span style="width:44px">--</span><span style="width:40px">--</span></div></div>
<div class="h1" style="margin-top:18px;font-size:26px">Morgen 06:50 ab Wien, Sitz 14 A.</div>
<div class="sub">Check-in ist offen. Wir erinnern Sie um 03:50 und 05:20.</div>
<div class="h2"><span>Zuletzt geflogen</span><span>2026</span></div>
<div class="tr"><span class="grow"><b>Palma → Wien</b><br><span class="sub num" style="font-size:12px">EW 9581 · 3 h 41 min später</span></span><span class="stamp" style="font-size:11px">250 € prüfen</span></div>
</div>{tab("flug")}''')

def start_c():
    return ph(f'''<div class="pad"><div class="h1">Reise nach New York</div><div class="sub num" style="font-size:13px">15.–20.12. · 3 Flüge · 13 h 05 min in der Luft</div>
<div style="margin-top:16px;position:relative;padding-left:26px">
<div style="position:absolute;left:8px;top:6px;bottom:6px;width:2px;background:var(--line)"></div>
<div style="margin-bottom:16px"><span style="position:absolute;left:2px;width:14px;height:14px;background:var(--ac);border-radius:var(--radius)"></span><div class="lab">Di 06:50 · OS 111</div><div class="val">Wien → Frankfurt</div><div class="sub" style="font-size:13px">Gate F 27 · Sitz 14 A · pünktlich</div></div>
<div style="margin-bottom:16px"><span style="position:absolute;left:2px;width:14px;height:14px;border:2px solid var(--line);background:var(--bg)"></span><div class="lab">Umstieg · 1 h 50 min</div><div class="bar" style="margin-top:6px"><i style="width:68%"></i></div></div>
<div style="margin-bottom:16px"><span style="position:absolute;left:2px;width:14px;height:14px;background:var(--ac);border-radius:var(--radius)"></span><div class="lab">Di 10:05 · LH 400</div><div class="val">Frankfurt → New York</div><div class="sub" style="font-size:13px">Gate Z 50 · Sitz 32 K · Flugzeug kommt aus München</div></div>
<div><span style="position:absolute;left:2px;width:14px;height:14px;background:var(--ac);border-radius:var(--radius)"></span><div class="lab">So 18:40 · OS 88</div><div class="val">New York → Wien</div></div></div>
<div class="btn o" style="margin-top:22px">Flug hinzufügen</div></div>{tab("flug")}''')

def add_mf():
    return ph('''<div class="pad"><b style="font-size:28px">Search</b><div style="background:#E5E5EA;border-radius:10px;padding:10px;margin-top:10px;color:#8E8E93">Flight number, airport, route</div>
<div style="font:600 13px system-ui;color:#8E8E93;margin:16px 0 6px">RESULTS</div>
<div class="card"><b>LH 400</b> · Frankfurt → New York<div style="color:#8E8E93;font-size:13px">Tue, Dec 15 · 10:05 – 12:55</div><div style="margin-top:10px;background:#0A84FF;color:#fff;text-align:center;border-radius:10px;padding:9px;font-weight:600">Add Flight</div></div>
<div class="card"><b>LH 400</b> · Wed, Dec 16</div></div>''', True)

def add_a():
    return ph(f'''<div class="pad"><div class="h1">Flug eintragen</div><div class="lab">Flugnummer</div><div class="inp" style="margin-top:6px">LH 400<span style="opacity:.3">|</span></div>
<div class="lab" style="margin-top:14px">Datum</div><div class="row" style="gap:6px;margin-top:6px"><span class="chip">Heute</span><span class="chip on">Di 15.12.</span><span class="chip">Mi 16.12.</span><span class="chip">anderes</span></div>
<div class="h2"><span>Gefunden</span><span>1 Flug</span></div>
<div class="pass"><div class="l"><div class="row" style="justify-content:space-between"><span class="iata">FRA</span><span class="lab">LH 400 · A350</span><span class="iata">JFK</span></div><div class="row" style="justify-content:space-between;margin-top:6px"><span class="num">10:05</span><span class="sub" style="font-size:12px">8 h 50 min</span><span class="num">12:55</span></div></div><div class="r"><span class="lab">Dienstag</span><span class="val">15.12.</span></div></div>
<div class="btn" style="margin-top:16px">Hinzufügen</div><div class="h2"><span>Oder</span></div><div class="btn o">Bordkarte scannen</div><div class="sub" style="font-size:12px;margin-top:8px">Der Strichcode wird auf dem iPhone gelesen, das Bild nicht gespeichert.</div></div>{tab("such")}''')

def add_b():
    return ph(f'''<div class="pad"><div class="h1">Wohin geht es?</div><div class="row"><div class="inp grow" style="font-size:20px">VIE</div><span class="num" style="font-size:20px">→</span><div class="inp grow" style="font-size:20px">JFK</div></div>
<div class="row" style="gap:6px;margin-top:10px"><span class="chip on">Di 15.12.</span><span class="chip">mit Umstieg</span></div>
<div class="h2"><span>Verbindungen</span><span>4</span></div>
<div class="tr"><span class="grow"><b class="num">06:50 → 12:55</b><br><span class="sub" style="font-size:12px">OS 111 + LH 400 · Umstieg FRA 1 h 50</span></span><span class="tag acc">wählen</span></div>
<div class="tr"><span class="grow"><b class="num">07:10 → 14:20</b><br><span class="sub" style="font-size:12px">OS 177 + LH 410 · Umstieg MUC 2 h 05</span></span><span class="tag">wählen</span></div>
<div class="tr"><span class="grow"><b class="num">10:15 → 14:05</b><br><span class="sub" style="font-size:12px">OS 87 · direkt</span></span><span class="tag">wählen</span></div>
<div class="btn o" style="margin-top:16px">Bordkarte scannen</div></div>{tab("such")}''')

def add_c():
    return ph(f'''<div style="height:300px;background:#111;position:relative"><div style="position:absolute;left:40px;right:40px;top:60px;height:170px;background:#f4f1ea;padding:12px;color:#123;font:700 12px var(--num)">BOARDING PASS<br>LH 400 FRA JFK 15DEC 32K<div style="height:60px;margin-top:14px;background:repeating-linear-gradient(90deg,#123 0 2px,transparent 2px 5px)"></div></div><div style="position:absolute;left:28px;right:28px;top:130px;height:80px;border:3px solid var(--ac)"></div></div>
<div class="pad" style="margin-top:14px"><div class="h1" style="font-size:24px">Bordkarte erkannt</div>
<div class="tr"><span class="lab grow">Flug</span><span class="val">LH 400</span></div><div class="tr"><span class="lab grow">Strecke</span><span class="val">FRA → JFK</span></div><div class="tr"><span class="lab grow">Tag · Sitz</span><span class="val">15.12. · 32 K</span></div>
<div class="btn" style="margin-top:14px">Speichern</div></div>{tab("such")}''')

def det_mf():
    return ph('''<div style="height:300px;background:linear-gradient(#1b2b45,#24395c)"><svg width="390" height="300"><path d="M50 230 Q190 60 340 150" stroke="#fff" stroke-width="3" fill="none"/></svg></div>
<div style="background:#fff;border-radius:18px 18px 0 0;margin-top:-20px;position:relative;padding:16px"><div style="display:flex;justify-content:space-between"><b style="font-size:24px">FRA</b><span class="pill">On Time</span><b style="font-size:24px">JFK</b></div>
<div style="display:flex;justify-content:space-between;color:#8E8E93;font-size:13px;margin-top:4px"><span>10:05 Gate Z50</span><span>12:55 Terminal 1</span></div>
<div class="card" style="margin-top:14px;background:#F2F2F7;box-shadow:none"><b>Where's my plane?</b><div style="color:#8E8E93;font-size:13px">Arriving from Munich · landed</div></div>
<div class="card" style="background:#F2F2F7;box-shadow:none"><b>Delay prediction</b><div style="color:#8E8E93;font-size:13px">Low risk</div></div></div>''', True)

def det_a():
    return ph(f'''<div class="pad"><div class="lab" style="margin-top:4px">LH 400 · Dienstag 15.12.</div><div class="h1" style="font-size:30px">FRA nach JFK</div>
<div class="pass"><div class="l"><div class="lab">Abflug geplant · erwartet</div><div class="row" style="gap:8px;margin-top:4px">{flap("10:05")}<span class="sub">→</span>{flap("10:05")}</div>
<div class="lab" style="margin-top:12px">Ankunft geplant · erwartet</div><div class="row" style="gap:8px;margin-top:4px">{flap("12:55")}<span class="sub">→</span>{flap("13:10","w")}</div><div class="warn num" style="font-size:12px;margin-top:4px">+15 min</div></div>
<div class="r"><span class="lab">Gate</span><span class="val">Z 50</span><span class="lab">Sitz</span><span class="val">32 K</span></div></div>
<div class="h2"><span>Ihr Flugzeug kommt aus</span><span>D-AIXP · A350</span></div>
<div class="tr"><span class="grow"><b>München → Frankfurt</b><br><span class="sub" style="font-size:12.5px">LH 107 · gelandet 08:41</span></span><span class="tag ok">am Boden</span></div>
<div class="h2"><span>Woher die Angaben stammen</span></div>
<div class="sub" style="font-size:12.5px">Zeiten: Flugdaten-Dienst, zuletzt 09:38. Sitz: von Ihnen eingetragen.</div>
<div class="row" style="margin-top:14px;gap:8px"><div class="btn o grow">Teilen</div><div class="btn grow">Erinnerungen</div></div></div>{tab("flug")}''')

def det_b():
    return ph(f'''<div class="pad"><div class="row" style="justify-content:space-between;margin-top:4px"><span class="iata" style="font-size:52px">FRA</span><span class="sub num">8 h 50</span><span class="iata" style="font-size:52px">JFK</span></div>
<div class="bar" style="margin:10px 0"><i style="width:0%"></i></div>
<div class="tr"><span class="lab grow">Abflug</span><span class="val">10:05</span><span class="sub num" style="width:70px;text-align:right">pünktlich</span></div>
<div class="tr"><span class="lab grow">Ankunft</span><span class="val">13:10</span><span class="warn num" style="width:70px;text-align:right">+15 min</span></div>
<div class="tr"><span class="lab grow">Terminal · Gate</span><span class="val">1 · Z 50</span><span style="width:70px"></span></div>
<div class="tr"><span class="lab grow">Sitz</span><span class="val">32 K</span><span style="width:70px"></span></div>
<div class="tr"><span class="lab grow">Flugzeug</span><span class="val">A350 · D-AIXP</span><span style="width:70px"></span></div>
<div class="box" style="padding:12px;margin-top:14px"><b>Zubringer gelandet.</b> <span class="sub">Das Flugzeug kam 08:41 aus München, rund 1 h 24 vor Abflug.</span></div></div>{tab("flug")}''')

def det_c():
    return ph(f'''<div class="map" style="height:230px"><svg width="390" height="230"><g stroke="var(--hair)" stroke-width="1">{''.join(f'<path d="M0 {y} H390"/>' for y in range(20,230,30))}{''.join(f'<path d="M{x} 0 V230"/>' for x in range(20,390,40))}</g><path d="M60 170 Q190 40 330 120" stroke="var(--ac)" stroke-width="3" fill="none"/><text x="44" y="194" font-family="monospace" font-size="12" fill="var(--ink)">FRA</text><text x="318" y="144" font-family="monospace" font-size="12" fill="var(--ink)">JFK</text><text x="160" y="80" font-family="monospace" font-size="11" fill="var(--sub)">6 200 km · großer Kreis</text></svg></div>
<div class="pad" style="margin-top:12px"><div class="h1" style="font-size:24px">LH 400 · heute 10:05</div>
<div class="row" style="gap:8px"><div class="box grow" style="padding:10px"><div class="lab">Gate</div><div class="val">Z 50</div></div><div class="box grow" style="padding:10px"><div class="lab">Sitz</div><div class="val">32 K</div></div><div class="box grow" style="padding:10px"><div class="lab">Ankunft</div><div class="val warn">13:10</div></div></div>
<div class="tr" style="margin-top:12px"><span class="grow">Flugzeug aus München</span><span class="tag ok">gelandet</span></div></div>{tab("flug")}''')

def re_mf():
    return ph('''<div class="pad"><b style="font-size:24px">Flight Details</b><div class="card" style="margin-top:10px"><b>EW 9581 · Delayed 3h 41m</b><div style="color:#8E8E93;font-size:13px">Arrived 23:56</div></div>
<div class="card"><div style="color:#8E8E93;font-size:13px">Flighty zeigt Verspätungen, prüft aber keine Entschädigung. Nutzer gehen dafür zu einem Portal.</div></div></div>''', True)

def re_a():
    return ph(f'''<div class="pad"><div class="lab" style="margin-top:4px">EW 9581 · Palma → Wien · 2.11.</div><div class="h1" style="font-size:28px">Ihnen stehen voraussichtlich zu:</div>
<div class="row" style="align-items:flex-end;gap:12px"><span class="money warn">250 €</span><span class="stamp">EU 261</span></div>
<div class="h2"><span>Warum</span></div>
<div class="tr"><span class="grow">Ankunft 3 h 41 min später</span><span class="ok num">≥ 3 h ✓</span></div>
<div class="tr"><span class="grow">Strecke 1 362 km</span><span class="num">bis 1 500 km</span></div>
<div class="tr"><span class="grow">Abflug in der EU</span><span class="ok num">✓</span></div>
<div class="tr"><span class="grow">Grund laut Airline</span><span class="tag warn">erfragen</span></div><div class="sub" style="font-size:12px;padding-bottom:6px">Das Schreiben fragt den Grund gleich mit ab.</div>
<div class="h2"><span>Frist</span><span>bis 31.12.2029</span></div>
<div class="btn">Schreiben an die Airline kopieren</div><div class="sub" style="font-size:11.5px;margin-top:8px">Keine Rechtsberatung. Bei Unwetter oder Streik der Flugsicherung entfällt der Anspruch meist.</div></div>{tab("geld")}''')

def re_b():
    return ph(f'''<div class="pad"><div class="h1">Rechte prüfen</div><div class="sub">Drei Fragen, dann der Betrag.</div>
<div class="h2"><span>1 · Was ist passiert?</span></div><div class="row" style="gap:6px;flex-wrap:wrap"><span class="chip on">Verspätet</span><span class="chip">Annulliert</span><span class="chip">Nicht mitgenommen</span></div>
<div class="h2"><span>2 · Wie spät angekommen?</span><span>3 h 41</span></div><div class="strip"><i style="width:40%;background:var(--sub)">0–2 h</i><i style="width:20%;background:var(--sub);opacity:.7">2–3 h</i><i style="flex:1;background:var(--warn)">ab 3 h</i></div>
<div class="h2"><span>3 · Strecke</span><span>1 362 km</span></div>
<div class="row" style="gap:6px"><span class="chip on">≤ 1 500 km · 250 €</span><span class="chip">≤ 3 500 · 400 €</span><span class="chip">600 €</span></div>
<div class="box" style="padding:14px;margin-top:18px"><div class="lab">Ergebnis</div><div class="money warn" style="font-size:44px">250 €</div><div class="sub" style="font-size:12.5px">voraussichtlich, pro Person</div></div></div>{tab("geld")}''')

def re_c():
    return ph(f'''<div class="pad"><div class="h1">Offene Ansprüche</div><div class="row" style="align-items:baseline;gap:8px"><span class="money warn" style="font-size:44px">850 €</span><span class="sub">aus 2 Flügen</span></div>
<div class="h2"><span>Flug</span><span>Stand</span></div>
<div class="tr"><span class="grow"><b>EW 9581 Palma → Wien</b><br><span class="sub num" style="font-size:12px">2.11. · +3 h 41 · 250 €</span></span><span class="tag warn">nicht gefordert</span></div>
<div class="tr"><span class="grow"><b>LH 401 New York → Frankfurt</b><br><span class="sub num" style="font-size:12px">8.9. · annulliert · 600 €</span></span><span class="tag">gefordert 12.9.</span></div>
<div class="tr"><span class="grow"><b>OS 111 Wien → Frankfurt</b><br><span class="sub num" style="font-size:12px">3.8. · +0 h 40</span></span><span class="sub num">kein Anspruch</span></div>
<div class="btn" style="margin-top:18px">Flug prüfen</div></div>{tab("geld")}''')

def log_mf():
    return ph('''<div style="height:260px;background:linear-gradient(#1b2b45,#24395c)"><svg width="390" height="260"><path d="M60 180 Q150 60 220 140 M220 140 Q300 60 350 110" stroke="#fff" stroke-width="2" fill="none"/></svg></div>
<div class="pad" style="margin-top:12px"><b style="font-size:24px">Passport</b><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px"><div class="card"><b style="font-size:24px">42</b><div style="color:#8E8E93">Flights</div></div><div class="card"><b style="font-size:24px">81,204</b><div style="color:#8E8E93">km</div></div><div class="card"><b style="font-size:24px">112h</b><div style="color:#8E8E93">Flight time</div></div><div class="card"><b style="font-size:24px">23</b><div style="color:#8E8E93">Airports</div></div></div></div>''', True)

def log_a():
    rows="".join(f'<div class="tr"><span class="num sub" style="width:48px">{d}</span><span class="grow"><b class="num">{r}</b> <span class="sub" style="font-size:12px">{f}</span></span><span class="num">{k}</span></div>' for d,r,f,k in [("02.11","PMI–VIE","EW 9581","1 362"),("08.09","JFK–FRA","LH 401","6 200"),("01.09","FRA–JFK","LH 400","6 200"),("03.08","VIE–FRA","OS 111","  598"),("12.06","VIE–LIS","TP 1271","2 300")])
    return ph(f'''<div class="pad"><div class="h1">Logbuch 2026</div>
<div class="box" style="padding:12px"><div class="row" style="justify-content:space-between"><span class="lab">Flüge</span><span class="lab">Kilometer</span><span class="lab">In der Luft</span></div><div class="row" style="justify-content:space-between;margin-top:6px">{flap("18")}{flap("41300")}{flap("62H")}</div>
<div class="lab" style="margin-top:12px">Einmal um die Erde</div><div style="position:relative;height:26px;margin-top:6px;background:var(--ink);border-radius:var(--radius)"><div style="position:absolute;left:0;top:12px;right:0;border-top:2px dashed var(--bg);opacity:.6"></div><div style="position:absolute;right:0;top:0;bottom:0;width:3%;background:var(--warn)"></div></div><div class="row" style="justify-content:space-between;margin-top:4px"><span class="lab">0 km</span><span class="lab">40 075 km ✓ +1 225</span></div></div>
<div class="h2"><span>Letzte Flüge</span><span>km</span></div>{rows}
<div class="btn o" style="margin-top:14px">Als Tabelle teilen (CSV)</div></div>{tab("buch")}''')

def log_b():
    months=[2,1,0,3,1,4,2,1,2,0,1,1]
    bars="".join(f'<div style="flex:1;display:flex;flex-direction:column;justify-content:flex-end;align-items:center;gap:3px"><div style="width:100%;height:{m*22}px;background:var(--ac)"></div><span class="lab" style="font-size:9px">{"JFMAMJJASOND"[i]}</span></div>' for i,m in enumerate(months))
    return ph(f'''<div class="pad"><div class="h1">18 Flüge, 41 300 km</div><div class="sub">2026 · 11 Flughäfen · 6 Länder · 5 Airlines</div>
<div class="h2"><span>Flüge je Monat</span></div><div class="row" style="height:120px;align-items:flex-end;gap:4px;border-bottom:var(--rule) solid var(--line)">{bars}</div>
<div class="h2"><span>Am häufigsten</span></div>
<div class="tr"><span class="grow">Wien – Frankfurt</span><span class="num">6×</span></div><div class="tr"><span class="grow">Austrian</span><span class="num">8×</span></div><div class="tr"><span class="grow">Airbus A320</span><span class="num">7×</span></div></div>{tab("buch")}''')

def log_c():
    return ph(f'''<div class="map" style="height:300px"><svg width="390" height="300"><g stroke="var(--hair)">{''.join(f'<path d="M0 {y} H390"/>' for y in range(15,300,30))}</g>
<g stroke="var(--ac)" stroke-width="2" fill="none"><path d="M200 120 Q140 60 70 110"/><path d="M200 120 Q210 100 215 95"/><path d="M200 120 Q170 160 150 170"/><path d="M200 120 Q190 150 180 160"/></g>
<g fill="var(--ink)" font-family="monospace" font-size="11"><text x="203" y="125">VIE</text><text x="54" y="125">JFK</text><text x="150" y="186">LIS</text><text x="219" y="92">FRA</text></g></svg></div>
<div class="pad" style="margin-top:12px"><div class="h1" style="font-size:24px">11 Flughäfen</div><div class="tr"><span class="grow">Wien</span><span class="num">12×</span></div><div class="tr"><span class="grow">Frankfurt</span><span class="num">7×</span></div><div class="tr"><span class="grow">New York JFK</span><span class="num">2×</span></div></div>{tab("buch")}''')

def pay_mf():
    return ph('''<div style="height:220px;background:linear-gradient(#1b2b45,#24395c);color:#fff;padding:60px 20px 0"><b style="font-size:30px">Flighty Pro</b><div style="opacity:.8">Unlock everything</div></div>
<div class="pad" style="margin-top:14px"><div class="card">✓ Push notifications<br>✓ Live Activities<br>✓ Where's my plane<br>✓ Delay predictions</div>
<div class="card"><b>$59.99 / year</b><div style="color:#8E8E93">or $9.99 / month</div></div><div style="background:#0A84FF;color:#fff;text-align:center;border-radius:12px;padding:14px;font-weight:600">Start Free Trial</div></div>''', True)

def pay_a():
    rows="".join(f'<div class="tr" style="padding:9px 0"><span class="grow">{n}</span><span class="num" style="width:64px;text-align:center">{g}</span><span class="num" style="width:64px;text-align:center">{q}</span></div>' for n,g,q in [("Kommende Flüge","3","alle"),("Rechte-Prüfer","✓","✓"),("Logbuch","✓","✓"),("Erinnerungen","–","✓"),("Logbuch-Export","–","✓"),("Live-Stand*","–","✓")])
    return ph(f'''<div class="pad" style="padding-top:14px"><div class="h1">Startbahn Plus</div><div class="sub">Der Rechte-Prüfer bleibt immer gratis.</div>
<div class="row lab" style="margin-top:14px"><span class="grow"></span><span style="width:64px;text-align:center">Gratis</span><span style="width:64px;text-align:center;color:var(--ink)">Plus</span></div>{rows}
<div class="h2"><span>Laufzeit wählen</span></div>
<div class="pass" style="border-width:2.5px"><div class="l"><div class="row"><span style="width:18px;height:18px;border:2px solid var(--line);background:var(--ink);box-shadow:inset 0 0 0 3px var(--card)"></span><span class="lab">Jahr · 7 Tage gratis</span></div><div class="val" style="font-size:24px;margin-top:4px">19,99 €</div><div class="sub" style="font-size:12px">1,67 € im Monat</div></div><div class="r"><span class="stamp" style="font-size:10px">−44 %</span></div></div>
<div class="box row" style="padding:12px 14px;margin-top:8px"><span style="width:18px;height:18px;border:2px solid var(--line)"></span><span class="lab grow">Monat</span><span class="val">2,99 €</span></div>
<div class="btn" style="margin-top:14px">7 Tage gratis testen</div><div class="sub" style="font-size:11px;margin-top:8px">Erinnerung 2 Tage vor Ende. Kündigen in den iPhone-Einstellungen. *sobald verfügbar</div></div>''')

def pay_b():
    return ph(f'''<div class="pad"><div class="h1">Was kostet was</div>
<div class="row lab" style="margin-top:6px"><span class="grow"></span><span style="width:60px;text-align:center">Gratis</span><span style="width:60px;text-align:center">Plus</span></div>
{''.join(f'<div class="tr"><span class="grow">{n}</span><span class="num" style="width:60px;text-align:center">{a}</span><span class="num" style="width:60px;text-align:center">✓</span></div>' for n,a in [("Kommende Flüge","3"),("Rechte-Prüfer","✓"),("Logbuch","✓"),("Erinnerungen","–"),("Export","–")])}
<div class="row" style="gap:8px;margin-top:18px"><div class="box grow" style="padding:12px;border-width:2.5px"><div class="lab">Jahr</div><div class="val">19,99 €</div></div><div class="box grow" style="padding:12px"><div class="lab">Monat</div><div class="val">2,99 €</div></div></div>
<div class="btn" style="margin-top:14px">Weiter</div></div>''')

def pay_c():
    return ph(f'''<div class="pad"><div class="h1" style="font-size:26px">Eine Verspätung zahlt Plus 12 Jahre.</div><div class="sub">250 € Entschädigung gegen 19,99 € im Jahr. Den Prüfer gibt es auch gratis.</div>
<div class="h2"><span>Ihr Test</span></div>
<div class="tr"><span class="num" style="width:58px">Heute</span><span class="grow">alles frei</span></div><div class="tr"><span class="num" style="width:58px">Tag 5</span><span class="grow">Erinnerung</span></div><div class="tr"><span class="num" style="width:58px">Tag 7</span><span class="grow">19,99 € für ein Jahr</span></div>
<div class="btn" style="margin-top:18px">Gratis testen</div><div class="btn o" style="margin-top:8px">Monatlich 2,99 €</div></div>''')

SCREENS = [
 ("start","Start: Ihre Flüge","Was beim Öffnen zu sehen ist.",[
   (start_mf,"So macht es der Marktführer (Flighty)","Nachzeichnung zum Vergleich, wird nie gebaut: Karte mit Bogen oben, Umschalter, Karten-Liste mit grünem Stand."),
   (start_a,"A · Nächster Abflug als Klappziffer + Bordkarte","Statt Karte: die Abflugzeit groß in Klappziffern, darunter die Bordkarte und der Umsteige-Zeitstreifen; Liste als Abflugtafel."),
   (start_b,"B · Abflugtafel zuerst","Oben eine echte kleine Abflugtafel, darunter ein Satz als Überschrift; vergangene Flüge mit Entschädigungs-Stempel."),
   (start_c,"C · Reise als Fahrplan","Die ganze Reise als senkrechter Strich mit Umstieg-Balken; ruhig, ohne Karte."),]),
 ("add","Flug hinzufügen","Kernablauf in höchstens 3 Tipps.",[
   (add_mf,"So macht es der Marktführer (Flighty)","Suchfeld, Trefferkarten, blauer Knopf je Treffer."),
   (add_a,"A · Nummer, Tag, fertig","Große Nummer-Eingabe, Tage als Knöpfe, Treffer als Bordkarte, ein Knopf."),
   (add_b,"B · Strecke statt Nummer","Von–Nach, Verbindungen als Tabelle mit Umstieg."),
   (add_c,"C · Bordkarte scannen","Kamera liest den Strichcode der Bordkarte; Bild bleibt auf dem iPhone."),]),
 ("detail","Flug-Detail","Zeiten, Gate, Zubringer.",[
   (det_mf,"So macht es der Marktführer (Flighty)","Große Karte oben, Blatt von unten mit Karten für Zubringer und Vorhersage."),
   (det_a,"A · Bordkarte mit Klappziffern","Geplant und erwartet nebeneinander als Klappziffern, Verspätung rot; Zubringer als Tabellenzeile; Herkunft der Angaben."),
   (det_b,"B · Große Kürzel, Tabelle","Riesige Flughafen-Kürzel, darunter eine Tabelle; Zubringer als Satz."),
   (det_c,"C · Kurskarte","Luftfahrtkarte mit Großkreis-Linie, drei Kästen darunter."),]),
 ("rechte","Fluggastrechte (eigener Nutzen)","Gibt es beim Marktführer nicht.",[
   (re_mf,"So macht es der Marktführer (Flighty)","Zeigt die Verspätung, prüft keine Entschädigung."),
   (re_a,"A · Betrag mit Stempel und Begründung","Betrag groß, Stempel EU 261, jede Bedingung als Zeile mit Haken, Frist, Schreiben kopieren."),
   (re_b,"B · Drei Fragen","Geführter Rechner: Ereignis, Verspätung als Streifen, Entfernungs-Stufe."),
   (re_c,"C · Offene Ansprüche","Summe aller Ansprüche, Liste mit Stand gefordert/nicht gefordert."),]),
 ("logbuch","Logbuch","Statistik der eigenen Flüge.",[
   (log_mf,"So macht es der Marktführer (Flighty)","Karte mit Bögen, 2×2-Zahlenkacheln."),
   (log_a,"A · Zähler als Klappziffern + Flugliste","Drei Zähler wie an der Tafel, Vergleich „einmal um die Erde“, Liste mit km, Export."),
   (log_b,"B · Satz + Balken je Monat","Überschrift als Satz, Säulen je Monat, Häufigste."),
   (log_c,"C · Strecken-Stern","Karte mit Linien ab Heimatflughafen, Rangliste der Flughäfen."),]),
 ("plus","Bezahlseite","Ehrlich, Jahr + Monat, kein Wochenabo.",[
   (pay_mf,"So macht es der Marktführer (Flighty)","Farbiger Kopf, Haken-Karte, Preis-Karte, blauer Knopf."),
   (pay_a,"A · Liste + Preis als Bordkarte","Was gratis bleibt zuerst, Plus als Zeilen, Preise auf der Bordkarte."),
   (pay_b,"B · Tabelle Gratis/Plus","Vergleichstabelle, zwei Preiskästen."),
   (pay_c,"C · Rechnung + Test-Zeitleiste","Ehrliche Rechnung (Entschädigung gegen Preis), Zeitleiste des Tests."),]),
]
EMP = {"start":1,"add":1,"detail":1,"rechte":1,"logbuch":1,"plus":1}

def vars_css(d): return ";".join(f"--{k}:{v}" for k,v in d.items())
def build():
    btns="".join(f'<button data-s="{k}" class="{"on" if i==0 else ""}">{n}{" · Empfehlung" if e else ""}</button>' for i,(k,n,e,_,_) in enumerate(STILE))
    css_stile="".join(f'body[data-stil="{k}"] .app{{{vars_css(d)}}}\n' for k,_,_,_,d in STILE)
    info={k:t for k,_,_,t,_ in STILE}
    secs=""
    for sid,titel,txt,vs in SCREENS:
        cols=""
        for i,(fn,h,p) in enumerate(vs):
            cls="var"+(" mfx" if i==0 else "")+(" emp" if EMP[sid]==i else "")
            cols+=f'<div class="{cls}"><h3>{h}</h3><p>{p}</p><div class="{"" if i==0 else "app"}">{fn()}</div></div>'
        secs+=f'<section id="s-{sid}"><h2>{titel}</h2><p>{txt}</p><div class="reihe">{cols}</div></section>'
    js="const I="+repr(info).replace("'",'"')+";document.querySelectorAll('.stile button').forEach(b=>b.onclick=()=>{document.body.dataset.stil=b.dataset.s;document.querySelectorAll('.stile button').forEach(x=>x.classList.toggle('on',x===b));document.getElementById('stilinfo').textContent=I[b.dataset.s];});const q=new URLSearchParams(location.search).get('stil');if(q){document.querySelector('[data-s='+q+']').click()}"
    html=f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Startbahn Entwürfe</title><link rel="stylesheet" href="{FONTS}"><style>{CSS}{css_stile}</style></head>
<body data-stil="bordkarte"><header class="top"><h1>Startbahn (Flug-Tracker) · Entwürfe Runde 1</h1><p>Oben ein Grundstil wählen: alle eigenen Entwürfe färben sich um. Je Bildschirm links „So macht es der Marktführer (Flighty)“ zum Vergleich (wird nie gebaut), daneben drei eigene Varianten; „Empfehlung“ ist Platz 1. Alle Daten sind Beispiele.</p><div class="stile">{btns}</div><div id="stilinfo">{STILE[0][3]}</div></header>{secs}<script>{js}</script></body></html>'''
    (H/"auswahl.html").write_text(html)
build()
