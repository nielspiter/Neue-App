# Ich (Einstellungen) – Fassung 2, leicht und modern. Varianten 2–5 (Variante 1 = Marktführer kommt aus basis.marktfuehrer).
from basis import V, go, strecke, GO

# Feiner Schiebeschalter (wie iOS, aber schmaler); .off = aus
SW = (".sw{width:42px;height:26px;border-radius:13px;background:var(--ok);position:relative;flex:none;display:inline-block}"
      ".sw:after{content:'';position:absolute;top:3px;right:3px;width:20px;height:20px;border-radius:50%;background:var(--bg);box-shadow:0 1px 3px rgba(0,0,0,.18)}"
      ".sw.off{background:var(--line)}.sw.off:after{right:auto;left:3px}")
SPR = ["DE", "EN", "FR", "ES", "IT", "PT", "NL", "PL"]
VERTRAUT = ["Zuhause-WLAN", "Büro (Raspberry Pi)", "Ferienwohnung Grado"]


def sw(on=True):
    return "<i class='sw%s'></i>" % ("" if on else " off")


# ---------------------------------------------------------------- Variante 2: Regeln als ganze Sätze
V2 = V("Regeln als ganze Sätze",
       "Statt Konto-Kopf mit E-Mail und Symbol-Zeilen: oben, was von selbst passiert, als ganze Sätze mit feinen Schaltern; vertraute WLANs, Pause, Sprache "
       "und Plus darunter in schlichten Zeilen, der Datenschutz als ein klarer Satz am Ende.",
       "empfehlung", "pr2v2",
       ".hd{padding:12px 24px 0;display:flex;justify-content:space-between;align-items:baseline}.hd h1{font:var(--w-num) 36px var(--font-head);letter-spacing:-.02em}"
       ".hd span{font-size:13px;color:var(--mute)}.hd span b{color:var(--fg);font-weight:500}"
       ".g{margin:12px 24px 0}.g h3{font:500 13px var(--font);color:var(--mute);margin:12px 0 2px}"
       ".r{display:flex;align-items:center;justify-content:space-between;gap:14px;padding:9px 0;border-top:1px solid var(--hair);font-size:16px;line-height:1.3}"
       ".r small{display:block;font-size:13px;color:var(--mute);margin-top:1px}.r .v{color:var(--mute);font-size:15px;white-space:nowrap}"
       ".tg{display:flex;flex-wrap:wrap;gap:6px 14px;padding:9px 0;border-top:1px solid var(--hair);font-size:15px}.tg .a{font-weight:500}"
       ".seg{display:flex;gap:4px;font-size:14px}.seg span{padding:4px 10px;border-radius:99px;color:var(--mute)}.seg .on{background:var(--card);color:var(--fg);font-weight:500}"
       ".lg{display:flex;justify-content:space-between;font:400 12px var(--font-mono);color:var(--mute);padding:2px 0 9px}.lg .on{color:var(--fg)}"
       ".pv{position:absolute;left:24px;right:24px;bottom:96px;font-size:13px;color:var(--mute);border-top:1px solid var(--hair);padding-top:9px}.pv b{color:var(--fg);font-weight:500}" + SW,
       '<div class=hd><h1>Ich</h1><span><span class=dot></span><b>Homevia Plus</b> · gekauft</span></div>'
       '<div class=g><h3>Was von selbst passiert</h3>'
       '<div class=r><span>In fremden WLANs selbst nach Hause tunneln<small>Auto-Schutz · nicht in vertrauten WLANs</small></span>' + sw() + '</div>'
       '<div class=r><span>Ohne Tunnel kein Internet<small>Notbremse · nur in fremden WLANs</small></span>' + sw() + '</div>'
       '<div class=r><span>Auch im Mobilfunk schützen</span>' + sw(False) + '</div>'
       '<h3>Vertraute WLANs – hier kein Tunnel</h3>'
       '<div class=tg>' + "".join("<span>%s</span>" % w for w in VERTRAUT) + '<span class=a>+ Dieses WLAN</span></div>'
       '<h3>Allgemein</h3>'
       '<div class=r><span>Pause dauert</span><span class=seg><span>15 Min.</span><span class=on>1 Std.</span><span>24 Std.</span></span></div>'
       '<div class=r><span>Mitteilungen</span><span class=v>Nur bei Problemen ›</span></div>'
       '<div class=r><span>Sprache</span><span class=v>Wie das iPhone ›</span></div>'
       '<div class=lg>' + "".join("<span%s>%s</span>" % (" class=on" if c == "DE" else "", c) for c in SPR) + '</div></div>'
       '<div class=pv><b>Alles bleibt auf diesem iPhone.</b> Kein Konto, bei uns gespeichert: nichts. Version 1.0</div>',
       tab="Ich")


# ---------------------------------------------------------------- Variante 3: Wenn-dann-Strecke
def regel(w=342):
    xs = [6, w // 2, w - 6]
    t = [("Fremdes WLAN", "z. B. Café, Hotel, Zug"), ("Tunnel startet", "Auto-Schutz an"), ("Notbremse", "hält dicht, bis er steht")]
    o = ['<line x1=6 y1=14 x2=%d y2=14 style="stroke:var(--ok);stroke-width:var(--stroke);stroke-linecap:round"/>' % (w - 6)]
    for i, x in enumerate(xs):
        o.append('<circle cx=%d cy=14 r=6 style="fill:%s;stroke:var(--ok);stroke-width:1.5"/>' % (x, "var(--bg)" if i == 0 else "var(--ok)"))
        a = "start" if i == 0 else ("end" if i == 2 else "middle")
        xx = x - 6 if i == 0 else (x + 6 if i == 2 else x)
        o.append('<text x=%d y=44 text-anchor=%s style="fill:var(--fg);font:500 14px var(--font)">%s</text>' % (xx, a, t[i][0]))
        o.append('<text x=%d y=61 text-anchor=%s style="fill:var(--mute);font:400 12px var(--font)">%s</text>' % (xx, a, t[i][1]))
    return '<svg width=%d height=66 style="display:block;overflow:visible">%s</svg>' % (w, "".join(o))


V3 = V("Die Regel als Strecke",
       "Statt Konto-Kopf und Schalterliste: die Automatik als feine Strecke „Fremdes WLAN → Tunnel startet → Notbremse“ mit zwei Schaltern darunter; "
       "Ausnahmen und Pause als eigene Gruppe, der Rest in einer kurzen Zeilenliste.",
       "", "pr2v3",
       ".hd{padding:12px 24px 0}.hd h1{font:500 26px var(--font-head)}.hd p{font-size:15px;color:var(--mute);margin-top:2px}"
       ".rg{margin:22px 24px 0}.sr{display:grid;grid-template-columns:1fr 1fr 1fr;margin:14px 0 0;font-size:13px;color:var(--mute)}.sr span{display:flex;flex-direction:column;gap:5px;align-items:center}.sr span:first-child{align-items:flex-start}.sr span:last-child{align-items:flex-end}"
       ".bl{margin:18px 24px 0;padding:12px 16px;background:var(--card);border-radius:var(--radius)}.bl h3{font:500 14px var(--font-head);margin-bottom:6px}"
       ".bl .r{display:flex;justify-content:space-between;font-size:15px;padding:5px 0}.bl .r .m{font-size:13px}.bl .a{font-size:14px;margin-top:4px;font-weight:500}"
       ".bl .p{display:flex;gap:18px;font-size:15px;margin-top:2px}.bl .p .on{color:var(--fg);font-weight:500;text-decoration:underline;text-underline-offset:5px}.bl .p span{color:var(--mute)}"
       ".ls{margin:14px 24px 0}.ls .r{display:flex;justify-content:space-between;padding:9px 0;border-bottom:1px solid var(--hair);font-size:15px}.ls .r span:last-child{color:var(--mute)}" + SW,
       '<div class=hd><h1>Was von selbst passiert</h1><p>Sie bestimmen die Regel – ändern geht jederzeit.</p></div>'
       '<div class=rg>' + regel() + '<div class=sr><span>' + sw(False) + 'auch im Mobilfunk</span><span>' + sw() + 'Auto-Schutz</span><span>' + sw() + 'Notbremse</span></div></div>'
       '<div class=bl><h3>Ausnahmen: hier startet kein Tunnel</h3>'
       + "".join('<div class=r><span>%s</span><span class=m>entfernen</span></div>' % w for w in VERTRAUT) +
       '<div class="a a">+ Aktuelles WLAN hinzufügen</div></div>'
       '<div class=bl style="margin-top:10px"><h3>Pause dauert</h3><div class=p><span>15 Min.</span><span class=on>1 Std.</span><span>24 Std.</span></div></div>'
       '<div class=ls><div class=r><span>Mitteilungen</span><span>Nur bei Problemen</span></div>'
       '<div class=r><span>Sprache</span><span>Wie das iPhone</span></div>'
       '<div class=r><span>Homevia Plus</span><span><span class=dot></span>gekauft</span></div>'
       '<div class=r><span>Datenschutz</span><span>alles auf dem iPhone</span></div></div>',
       tab="Ich")


# ---------------------------------------------------------------- Variante 4: Datenschutz zuerst
V4 = V("Datenschutz zuerst, dann Schalter",
       "Statt Konto-Kopf mit E-Mail: oben groß und leicht „Alles bleibt auf diesem iPhone“ mit einer feinen Gegenüberstellung, was wo liegt; "
       "die Schalter folgen kompakt, die Sprache als offene Reihe aller neun Möglichkeiten.",
       "", "pr2v4",
       ".hd{padding:12px 24px 0}.hd h1{font:var(--w-num) 34px/1.1 var(--font-head);letter-spacing:-.02em;margin:6px 0 0}"
       ".cp{display:grid;grid-template-columns:1fr 1fr;margin:18px 24px 0;font-size:14px;line-height:1.5}.cp div{padding:0 14px 0 0}.cp div+div{padding:0 0 0 14px;border-left:1px solid var(--line)}"
       ".cp b{display:block;font:500 13px var(--font);color:var(--mute);margin-bottom:4px}.cp .n{font-size:30px;line-height:1.1;display:block}"
       ".g{margin:22px 24px 0}.r{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:10px 0;border-top:1px solid var(--hair);font-size:15px}"
       ".r small{color:var(--mute);font-size:13px;display:block}.r .v{color:var(--mute);white-space:nowrap}"
       ".lg{display:flex;flex-wrap:wrap;gap:6px;padding:4px 0 10px}.lg span{font-size:13px;padding:5px 10px;border-radius:99px;border:1px solid var(--hair);color:var(--mute)}"
       ".lg .on{border-color:var(--fg);color:var(--fg);font-weight:500}" + SW,
       '<div class=hd><div class=k>Ich · Datenschutz</div><h1>Alles bleibt auf<br>diesem iPhone.</h1></div>'
       '<div class=cp><div><b>Auf diesem iPhone</b>Tagebuch, 42 Einträge<br>2 Zuhause mit Schlüssel<br>3 vertraute WLANs</div>'
       '<div><b>Bei Homevia</b><span class=n>nichts</span>Kein Konto, kein Server dazwischen.</div></div>'
       '<div class=g>'
       '<div class=r><span>Auto-Schutz<small>außer in 3 vertrauten WLANs</small></span>' + sw() + '</div>'
       '<div class=r><span>Notbremse<small>kein Internet ohne Tunnel</small></span>' + sw() + '</div>'
       '<div class=r><span>Pause dauert</span><span class=v>1 Std. ›</span></div>'
       '<div class=r><span>Mitteilungen</span><span class=v>Nur bei Problemen ›</span></div>'
       '<div class=r><span>Homevia Plus</span><span class=v><span class=dot></span>gekauft am 2. Dez.</span></div>'
       '<div class=r style="border-bottom:0"><span>Sprache</span></div>'
       '<div class=lg><span class=on>Wie das iPhone</span>' + "".join("<span>%s</span>" % c for c in ["Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"]) + '</div></div>',
       tab="Ich")


# ---------------------------------------------------------------- Variante 5: Verzeichnis mit Werten, Sprache aufgeklappt
V5 = V("Verzeichnis mit sichtbaren Werten",
       "Statt Symbol-Zeilen ohne Werte: ein großes, ruhiges Verzeichnis, in dem jede Zeile ihren aktuellen Stand in Worten zeigt; "
       "die gerade geöffnete Sprache klappt in der Zeile auf, Plus und Datenschutz stehen als Sätze oben.",
       "", "pr2v5",
       ".hd{padding:12px 24px 0}.hd h1{font:var(--w-num) 40px var(--font-head);letter-spacing:-.02em}.hd p{font-size:14px;color:var(--mute);margin-top:4px}.hd p b{color:var(--fg);font-weight:500}"
       ".ls{margin:18px 24px 0}.r{padding:12px 0;border-top:1px solid var(--hair);display:flex;justify-content:space-between;align-items:baseline;gap:12px}"
       ".r b{font:500 17px var(--font-head)}.r span{font-size:14px;color:var(--mute);text-align:right}"
       ".op{padding:0 0 10px;columns:2;column-gap:18px;font-size:14px}.op span{display:block;padding:4px 0;color:var(--mute)}.op .on{color:var(--fg);font-weight:500}.op .on:after{content:' ✓';color:var(--ac)}",
       '<div class=hd><h1>Ich</h1><p><b>Homevia Plus</b> gekauft – einmal, ohne Abo. Alles bleibt auf diesem iPhone.</p></div>'
       '<div class=ls>'
       '<div class=r><b>Auto-Schutz</b><span><span class=dot></span>an, außer in 3 WLANs</span></div>'
       '<div class=r><b>Vertraute WLANs</b><span>Zuhause, Büro, Grado</span></div>'
       '<div class=r><b>Notbremse</b><span><span class=dot></span>an</span></div>'
       '<div class=r><b>Pause dauert</b><span>1 Std.</span></div>'
       '<div class=r><b>Mitteilungen</b><span>nur bei Problemen</span></div>'
       '<div class=r><b>Sprache</b><span>Wie das iPhone ⌃</span></div>'
       '<div class=op>' + "".join("<span%s>%s</span>" % (" class=on" if i == 0 else "", c) for i, c in enumerate(
           ["Wie das iPhone", "Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"])) + '</div>'
       '<div class=r><b>Daten auf dem iPhone</b><span>Tagebuch, 42 Einträge</span></div></div>',
       tab="Ich")

VARIANTEN = [V2, V3, V4, V5]
