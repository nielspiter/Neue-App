# Tagebuch – Fassung 2, leicht und modern. Varianten 2–5 (Variante 1 = Marktführer kommt aus basis.marktfuehrer).
from basis import V, go, strecke, GO

# Beispielwoche (8.–14. Dez.): je Tag Abschnitte in fremden WLANs (Start-Std., End-Std., geschützt?)
WOCHE = [("Di", [(7.2, 8.6, 1), (17.5, 18.3, 1)]), ("Mi", [(12.2, 13.4, 1)]), ("Do", [(8.2, 8.67, 0), (19, 22.5, 1)]),
         ("Fr", [(7.1, 8.5, 1), (20, 23.8, 1)]), ("Sa", [(0, 9.5, 1), (15, 16.2, 1)]), ("So", [(10.5, 12, 1)]), ("Mo", [(7.1, 8.6, 1), (14.5, 15.7, 1)])]


def wochenlinien(w=342, x0=40, row=27, heute="Mo"):
    """Feine 24-Std.-Linien je Tag: Haarlinie = ganzer Tag, Strecke = Zeit in fremden WLANs (grün geschützt, rot ungeschützt)."""
    sc = (w - x0) / 24.0
    o = []
    for i, (d, segs) in enumerate(WOCHE):
        y = 10 + i * row
        o.append('<text x=0 y=%d style="fill:%s;font:%s 12px var(--font)">%s</text>' % (y + 4, "var(--fg)" if d == heute else "var(--mute)", "600" if d == heute else "400", d))
        o.append('<line x1=%d y1=%d x2=%d y2=%d style="stroke:var(--hair);stroke-width:1"/>' % (x0, y, w, y))
        for a, b, p in segs:
            o.append('<line x1=%.1f y1=%d x2=%.1f y2=%d style="stroke:var(--%s);stroke-width:4;stroke-linecap:round"/>' % (x0 + a * sc + 2, y, x0 + b * sc - 2, y, "ok" if p else "warn"))
    yb = 10 + 7 * row - 6
    for h in (0, 6, 12, 18, 24):
        o.append('<text x=%.1f y=%d text-anchor=%s style="fill:var(--mute);font:400 11px var(--font-mono)">%d</text>' % (x0 + h * sc, yb + 8, "start" if h == 0 else ("end" if h == 24 else "middle"), h))
    return '<svg width=%d height=%d style="display:block">%s</svg>' % (w, yb + 12, "".join(o))


# ---------------------------------------------------------------- Variante 2: große Zahl + Wochenlinien + Heute
V2 = V("Große Zahl, feine Wochenlinien, Heute",
       "Statt Laufzeit-Uhr, Datenkacheln und Standard-Kurve: oben groß und leicht „11 von 12“ fremden WLANs geschützt mit dem einen Ausreißer in Worten, "
       "darunter je Tag eine feine 24-Std.-Linie und die Einträge von heute als ruhige Liste.",
       "empfehlung", "tg2v2",
       ".hd{padding:14px 24px 0}.big{font:var(--w-num) 72px/1 var(--font-head);letter-spacing:-.03em;margin:10px 0 4px}.big span{font-size:28px;color:var(--mute);letter-spacing:0}"
       ".hd p{font-size:16px;color:var(--fg)}.hd p.m{font-size:14px;margin-top:6px;color:var(--mute)}.hd p b{font-weight:500;color:var(--warn)}"
       ".ch{margin:22px 24px 0}.lg{display:flex;gap:16px;font-size:12px;color:var(--mute);margin-top:8px}"
       ".li{margin:20px 24px 0}.li h3{font:500 13px var(--font);color:var(--mute);margin-bottom:2px}"
       ".r{display:flex;justify-content:space-between;gap:12px;padding:11px 0;border-top:1px solid var(--hair);font-size:15px}"
       ".r b{font-weight:500;display:block}.r small{color:var(--mute);font-size:13px}.r .t{text-align:right;white-space:nowrap;font-family:var(--font-mono);font-size:13px;color:var(--mute)}"
       ".ft{position:absolute;left:24px;right:24px;bottom:96px;font-size:12px;color:var(--mute);display:flex;justify-content:space-between}",
       '<div class=hd><div class=k>Tagebuch · 8.–14. Dezember</div>'
       '<div class="big n">11 <span>von 12</span></div>'
       '<p>fremden WLANs waren geschützt.</p>'
       '<p class=m>Einmal nicht: <b>ÖBB Railjet</b>, Do 8:12 – die Anmeldeseite war noch offen. '
       'Über Zuhause geleitet: 1,4 GB. Auto-Schutz startete 9-mal von selbst.</p></div>'
       '<div class=ch>' + wochenlinien() + '<div class=lg><span><span class=dot></span>geschützt</span><span><span class="dot w"></span>ungeschützt</span><span>Linie = Zeit im fremden WLAN</span></div></div>'
       '<div class=li><h3>Heute</h3>'
       '<div class=r><span><b>Café am Naschmarkt</b><small><span class=dot></span>geschützt · Auto-Schutz · 84 MB</small></span><span class=t>14:32–15:40</span></div>'
       '<div class=r><span><b>ÖBB Railjet</b><small><span class=dot></span>geschützt nach Anmeldeseite · 212 MB</small></span><span class=t>7:05–8:36</span></div></div>'
       '<div class=ft><span>Nur auf diesem iPhone gespeichert</span><span>Teilen · Löschen</span></div>',
       tab="Tagebuch")


# ---------------------------------------------------------------- Variante 3: ein Tag als senkrechte Zeitachse
def tagesachse():
    # senkrechte 6–24-Uhr-Achse, 14 px je Stunde
    o, top, ph = [], 8, 19
    y = lambda h: top + (h - 6) * ph
    o.append('<line x1=52 y1=%d x2=52 y2=%d style="stroke:var(--line);stroke-width:1"/>' % (y(6), y(24)))
    for h in (6, 9, 12, 15, 18, 21, 24):
        o.append('<text x=40 y=%d text-anchor=end style="fill:var(--mute);font:400 11px var(--font-mono)">%02d:00</text>' % (y(h) + 4, h % 24))
    ev = [(7.08, 8.6, "ok", "ÖBB Railjet", "nach Anmeldeseite geschützt · 212 MB"), (14.53, 15.67, "ok", "Café am Naschmarkt", "offenes WLAN · Auto-Schutz · 84 MB"),
          (19.5, 23.2, "line", "Zuhause-WLAN", "vertraut · kein Tunnel nötig")]
    for a, b, c, t, s in ev:
        o.append('<line x1=52 y1=%.1f x2=52 y2=%.1f style="stroke:var(--%s);stroke-width:4;stroke-linecap:round"/>' % (y(a) + 2, y(b) - 2, c))
        ty = y(a) + 6
        o.append('<text x=70 y=%.1f style="fill:var(--fg);font:500 15px var(--font)">%s</text>' % (ty + 4, t))
        o.append('<text x=342 y=%.1f text-anchor=end style="fill:var(--mute);font:400 12px var(--font-mono)">%s–%s</text>' % (ty + 4, fm(a), fm(b)))
        o.append('<text x=70 y=%.1f style="fill:var(--mute);font:400 13px var(--font)">%s</text>' % (ty + 22, s))
    o.append('<circle cx=52 cy=%.1f r=4 style="fill:var(--bg);stroke:var(--ac);stroke-width:1.5"/>' % y(15.67))
    return '<svg width=342 height=%d style="display:block;overflow:visible">%s</svg>' % (y(24) + 8, "".join(o))


def fm(h):
    return "%d:%02d" % (int(h), round((h - int(h)) * 60))


V3 = V("Ein Tag als senkrechte Zeitachse",
       "Statt Kennzahl-Kacheln und Kurve: ein Tag von 6 bis 24 Uhr als feine senkrechte Linie, jede Strecke ein WLAN mit Ort, Schutz und Datenmenge; "
       "oben eine Tagesleiste zum Blättern und die geschützte Zeit als leichte Zahl.",
       "", "tg2v3",
       ".hd{padding:14px 24px 0;display:flex;justify-content:space-between;align-items:flex-end}.hd h1{font:500 26px var(--font-head);letter-spacing:-.01em}"
       ".hd .n{font-size:30px;text-align:right;line-height:1}.hd .n small{display:block;font:400 12px var(--font);color:var(--mute);margin-top:4px;letter-spacing:0}"
       ".dy{display:flex;justify-content:space-between;margin:18px 24px 0;padding-bottom:12px;border-bottom:1px solid var(--hair)}"
       ".dy span{text-align:center;font-size:12px;color:var(--mute);width:38px}.dy b{display:block;font:400 17px var(--font-head);color:var(--fg);margin:2px 0 5px}"
       ".dy .on b{font-weight:600}.dy .on{color:var(--fg)}.dy .dot{margin:0}.ax{margin:18px 24px 0}"
       ".ft{position:absolute;left:24px;right:24px;bottom:100px;font-size:13px;color:var(--mute);border-top:1px solid var(--hair);padding-top:10px}",
       '<div class=hd><div><div class=k>Tagebuch</div><h1>Montag, 14. Dez.</h1></div><div class=n>2 Std. 42<small>heute geschützt</small></div></div>'
       '<div class=dy>' + "".join('<span%s>%s<b>%d</b><i class="dot%s"></i></span>' % (" class=on" if d == "Mo" else "", d, n, " w" if d == "Do" else "")
                                  for d, n in [("Di", 8), ("Mi", 9), ("Do", 10), ("Fr", 11), ("Sa", 12), ("So", 13), ("Mo", 14)]) + '</div>'
       '<div class=ax>' + tagesachse() + '</div>'
       '<div class=ft>Mobilfunk wird nicht aufgezeichnet. Alles bleibt auf diesem iPhone.</div>',
       tab="Tagebuch")


# ---------------------------------------------------------------- Variante 4: nach Orten, Datenmenge als feine Linie
ORTE = [("Café am Naschmarkt", "offenes WLAN", 4, 4, 310), ("ÖBB Railjet", "Zug-WLAN mit Anmeldeseite", 3, 2, 520),
        ("Hotel Kärntnerhof – Gäste", "mit Kennwort", 2, 2, 460), ("Ferienwohnung Grado", "Gast-WLAN der Vermieterin", 2, 2, 140), ("Bahnhof Meidling", "offenes WLAN", 1, 1, 12)]
V4 = V("Nach Orten, Datenmenge als Linie",
       "Statt Zeitansicht einer Verbindung: das Tagebuch nach Orten geordnet – je WLAN wie oft, wie oft geschützt und die Datenmenge als feine Linie; "
       "darunter ein Vorschlag, welches WLAN vertraut werden könnte.",
       "", "tg2v4",
       ".hd{padding:14px 24px 0}.hd h1{font:var(--w-num) 34px/1.1 var(--font-head);letter-spacing:-.02em;margin:8px 0 6px}.hd p{font-size:15px;color:var(--mute)}"
       ".sg{display:flex;gap:18px;margin:16px 24px 0;font-size:14px;color:var(--mute)}.sg .on{color:var(--fg);font-weight:500;border-bottom:1px solid var(--fg);padding-bottom:4px}"
       ".ls{margin:14px 24px 0}.o{padding:12px 0;border-top:1px solid var(--hair)}.o .t{display:flex;justify-content:space-between;align-items:baseline}"
       ".o b{font-weight:500;font-size:16px}.o .n{font-size:22px}.o small{display:block;font-size:13px;color:var(--mute);margin-top:1px}"
       ".bar{height:2px;background:var(--hair);margin-top:8px;position:relative}.bar i{position:absolute;left:0;top:0;bottom:0;background:var(--ok);border-radius:1px}"
       ".bar i.w{background:var(--warn);box-shadow:-2px 0 0 var(--bg)}"
       ".tip{position:absolute;left:24px;right:24px;bottom:100px;font-size:14px;padding:14px 0 0;border-top:1px solid var(--line)}.tip b{font-weight:500}.tip .a{float:right}",
       '<div class=hd><div class=k>Tagebuch · Dezember</div><h1>12 fremde WLANs,<br>11 davon geschützt</h1><p>1,4 GB über Ihr Zuhause geleitet · 9 Auto-Schutz-Starts</p></div>'
       '<div class=sg><span class=on>Nach Orten</span><span>Nach Tagen</span></div>'
       '<div class=ls>' + "".join(
           '<div class=o><div class=t><b>%s</b><span class=n>%d<span class=m style="font-size:14px"> MB</span></span></div>'
           '<small><span class="dot%s"></span>%s · %d-mal, %s</small><div class=bar><i style="width:%d%%"></i>%s</div></div>' % (
               n, mb, "" if g == k else " w", s, k, ("immer geschützt" if g == k else "%d-mal geschützt" % g), max(3, mb * 100 // 520),
               "" if g == k else '<i class=w style="left:%d%%;width:5%%"></i>' % (mb * 100 // 520 - 5))
           for n, s, k, g, mb in ORTE) + '</div>'
       '<div class=tip><b>Ferienwohnung Grado</b> als vertraut merken? Dort startet der Tunnel dann nicht mehr von selbst.<span class=a> Merken</span></div>',
       tab="Tagebuch")


# ---------------------------------------------------------------- Variante 5: Monatsraster aus Punkten
import calendar
TAGE = {d: ("" if d % 3 else "o") for d in range(1, 15)}
TAGE.update({10: "w", 13: "", 14: "", 6: "o", 7: ""})
cal = calendar.Calendar(0).monthdayscalendar(2026, 12)
V5 = V("Monat aus Punkten, ein Tag aufgeklappt",
       "Statt Laufzeit-Uhr und Datenkacheln: ein ruhiger Monat aus Punkten (grün = alles geschützt, rot = einmal ungeschützt, grau = kein fremdes WLAN) "
       "mit großer leichter Stundenzahl; der angetippte Tag klappt darunter mit seinen WLANs auf.",
       "", "tg2v5",
       ".hd{padding:14px 24px 0;display:flex;align-items:flex-end;gap:14px}.hd .n{font-size:64px;line-height:.9}.hd p{font-size:15px;line-height:1.3;padding-bottom:4px}.hd p span{color:var(--mute);display:block;font-size:13px}"
       ".mo{margin:22px 24px 0}.mo h3{font:500 15px var(--font-head);display:flex;justify-content:space-between;margin-bottom:10px}.mo h3 span{font:400 13px var(--font);color:var(--mute)}"
       ".gr{display:grid;grid-template-columns:repeat(7,1fr);row-gap:8px;text-align:center;font-size:13px}.gr i{font-style:normal;color:var(--mute);font-size:11px}"
       ".gr span{display:flex;flex-direction:column;align-items:center;gap:5px;color:var(--fg)}.gr .dot{margin:0}.gr .f{color:var(--mute)}"
       ".gr .sel b{font-weight:600}.gr .sel{color:var(--fg)}.gr .sel .dot{box-shadow:0 0 0 4px var(--bg),0 0 0 5px var(--warn)}.gr b{font-weight:400}"
       ".dt{margin:18px 24px 0;border-top:1px solid var(--hair);padding-top:14px}.dt h4{font:500 17px var(--font-head);margin-bottom:6px}"
       ".dt .r{display:flex;justify-content:space-between;font-size:14px;padding:7px 0}.dt .r span:last-child{color:var(--mute);font-family:var(--font-mono);font-size:12px}"
       ".dt p{font-size:13px;color:var(--mute);margin-top:6px}"
       ".ft{position:absolute;left:24px;right:24px;bottom:100px;font-size:12px;color:var(--mute);display:flex;justify-content:space-between;border-top:1px solid var(--hair);padding-top:10px}",
       '<div class=hd><span class=n>38</span><p>Stunden geschützt im Dezember<span>1,4 GB über Zuhause · 9-mal Auto-Schutz</span></p></div>'
       '<div class=mo><h3>Dezember 2026<span>11 von 12 WLANs geschützt</span></h3><div class=gr>'
       + "".join("<i>%s</i>" % d for d in ("Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"))
       + "".join(("<span></span>" if d == 0 else '<span class="%s%s"><b>%d</b><i class="dot%s"></i></span>' % (
           "f" if d > 14 else "", " sel" if d == 10 else "", d,
           " o" if d > 14 or TAGE.get(d) == "o" else (" w" if TAGE.get(d) == "w" else ""))) for wk in cal for d in wk)
       + '</div></div>'
       '<div class=dt><h4>Donnerstag, 10. Dezember</h4>'
       '<div class=r><span><span class="dot w"></span>ÖBB Railjet · ungeschützt</span><span>8:12–8:40</span></div>'
       '<div class=r><span><span class=dot></span>Hotel Kärntnerhof – Gäste</span><span>19:00–22:30</span></div>'
       '<p>Im Zug war die Anmeldeseite noch offen, darum wartete der Auto-Schutz.</p></div>'
       '<div class=ft><span>Nur auf diesem iPhone gespeichert</span><span>Teilen · Löschen</span></div>',
       tab="Tagebuch")

VARIANTEN = [V2, V3, V4, V5]
