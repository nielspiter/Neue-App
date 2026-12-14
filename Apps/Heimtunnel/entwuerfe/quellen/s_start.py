# Start (Verbinden) – Fassung 2, leicht und modern. Varianten 2–5 (Variante 1 = Marktführer kommt aus basis.marktfuehrer).
from basis import V, go, strecke, GO

# Gemeinsam: kleiner iOS-Schalter (nur wo eine Einstellung direkt am Zustand hängt)
SW = (".sw{display:inline-block;flex:none;width:44px;height:26px;border-radius:13px;background:var(--ok);position:relative}"
      ".sw:after{content:'';position:absolute;right:2px;top:2px;width:22px;height:22px;border-radius:50%;background:#fff;box-shadow:0 1px 3px rgba(0,0,0,.2)}")


def tagesleiste(w=342):
    """Heute 0–24 Uhr als feine Linie, geschützte Zeiten als Akzentstrecke (Diagramm zur Sache: wann war ich geschützt)."""
    x = lambda h: round(6 + (w - 12) * h / 24)
    seg = "".join('<line x1=%d y1=14 x2=%d y2=14 style="stroke:var(--ok);stroke-width:4;stroke-linecap:round"/>' % (x(a), x(b))
                  for a, b in ((7.8, 8.6), (12.1, 12.5), (14.5, 15.7)))
    tk = "".join('<text x=%d y=36 text-anchor=%s style="fill:var(--mute);font:400 11px var(--font)">%s</text>' % (x(h), a, t)
                 for h, a, t in ((0, "start", "0"), (6, "middle", "6"), (12, "middle", "12"), (18, "middle", "18"), (24, "end", "24 Uhr")))
    now = '<line x1=%d y1=6 x2=%d y2=22 style="stroke:var(--fg);stroke-width:1"/>' % (x(15.7), x(15.7))
    return ('<svg width=%d height=40 style="display:block"><line x1=6 y1=14 x2=%d y2=14 style="stroke:var(--line);stroke-width:1"/>%s%s%s</svg>'
            % (w, w - 6, seg, now, tk))


VARIANTEN = [
    V("Ort, Strecke und Zeugnis in Sätzen",
      "Statt Knopf-Kreis und Länder-Blatt: der Ort groß und leicht oben, darunter die feine Strecke iPhone · WLAN · Zuhause, das WLAN-Zeugnis als drei "
      "Sätze mit Herkunft und ein breiter Knopf unten mit festem Ziel.",
      "empfehlung", "s2v2",
      ".hd{padding:18px 24px 0}.hd h1{font:var(--w-num) 40px/1.05 var(--font-head);letter-spacing:-.025em;margin:8px 0 10px}.hd p{font-size:16px;color:var(--mute);max-width:320px}"
      ".hd p b{color:var(--warn);font-weight:500}.sv{margin:30px 24px 0}"
      ".zg{margin:30px 24px 0}.zr{display:flex;gap:12px;padding:14px 0;border-top:1px solid var(--hair);font-size:15px;color:var(--mute)}"
      ".zr b{display:block;color:var(--fg);font-weight:500;margin-bottom:1px}.zr .dot{margin-top:7px;flex:none}.zr i{font-style:normal;font-size:13px}"
      ".zl{position:absolute;left:24px;right:24px;bottom:176px;display:flex;justify-content:space-between;font-size:14px;color:var(--mute)}.zl b{color:var(--fg);font-weight:500}"
      ".zl span+span{color:var(--ac);font-weight:500}" + GO,
      '<div class=hd><div class=k><span class="dot w"></span>Unterwegs · Wien 6., 14:32</div><h1>Café am Naschmarkt</h1>'
      '<p>Offenes WLAN ohne Kennwort. Was Sie hier senden, ist gerade <b>ungeschützt</b>.</p></div>'
      '<div class=sv>' + strecke(342) + '</div>'
      '<div class=zg><div class=zr><span class="dot w"></span><span><b>Nicht verschlüsselt</b>Andere im Café können mitlesen. <i>gemessen</i></span></div>'
      '<div class=zr><span class=dot></span><span><b>Keine Anmeldeseite</b>Der Tunnel kann sofort starten. <i>vermutet</i></span></div>'
      '<div class=zr><span class=dot></span><span><b>Zuhause erreichbar</b>Ihre FRITZ!Box antwortet. <i>gemessen</i></span></div></div>'
      '<div class=zl><span>Ziel <b>FRITZ!Box 7590 · Wien 7.</b></span><span>ändern</span></div>'
      + go("Nach Hause tunneln"),
      tab="Unterwegs"),

    V("Geschützt seit 14:32 – Auto-Schutz mit Notbremse",
      "Anders als der Marktführer: der geschützte Zustand als große leichte Uhrzeit statt Karte, darunter eine Tagesleiste (wann war ich heute geschützt), "
      "die Notbremse als eigene Zeile und statt eines großen Knopfs eine leise Pause-Wahl 15 Min. · 1 Std. · 24 Std. ganz unten.",
      "", "st2v3",
      ".hd{padding:18px 24px 0}.hd .t{font-size:17px;margin-top:14px}.big{display:flex;align-items:baseline;gap:12px;margin-top:2px}"
      ".big .n{font-size:76px;line-height:1}.big span+span{font-size:15px;color:var(--mute)}"
      ".sv{margin:26px 24px 0}.tl{margin:26px 24px 0}.tl .k{margin-bottom:8px;display:flex;justify-content:space-between}"
      ".mb{margin:18px 24px 0;display:flex;align-items:baseline;gap:10px;font-size:15px;color:var(--mute)}.mb .n{font-size:32px;color:var(--fg)}"
      ".nb{margin:22px 24px 0;padding:16px 0;border-top:1px solid var(--hair);border-bottom:1px solid var(--hair);display:flex;gap:16px;align-items:center}"
      ".nb div{flex:1;font-size:14px;color:var(--mute)}.nb b{display:block;font-size:16px;font-weight:500;color:var(--fg)}"
      ".pz{position:absolute;left:24px;right:24px;bottom:108px}.pz .k{margin-bottom:10px}"
      ".pr{display:flex;align-items:center;gap:8px}.pr span{padding:10px 16px;border-radius:999px;border:1px solid var(--line);font-size:15px;font-weight:500}"
      ".pr em{margin-left:auto;font-style:normal;font-size:15px;color:var(--warn);font-weight:500}" + SW,
      '<div class=hd><div class=k><span class=dot></span>Auto-Schutz hat den Tunnel gestartet</div>'
      '<div class=t>Geschützt seit</div><div class=big><span class=n>14:32</span><span>seit 1 Std. 12 Min.</span></div></div>'
      '<div class=sv>' + strecke(342, prot=True, wlan="ÖBB Railjet", wlan2="Zug-WLAN, offen", ziel="Wien 7.") + '</div>'
      '<div class=tl><div class=k><span>Heute geschützt</span><span>3 Strecken</span></div>' + tagesleiste() + '</div>'
      '<div class=mb><span class=n>38 MB</span><span>sicher über Ihr Zuhause gesendet</span></div>'
      '<div class=nb><div><b>Notbremse</b>Reißt der Tunnel ab, sperrt Homevia das Internet, bis er wieder steht.</div><span class=sw></span></div>'
      '<div class=pz><div class=k>Pausieren</div><div class=pr><span>15 Min.</span><span>1 Std.</span><span>24 Std.</span><em>Trennen</em></div></div>',
      tab="Unterwegs"),

    V("Meine Zuhause als Ziele",
      "Anders als der Marktführer: statt Schnell-Knopf und Länderliste stehen die eigenen Zuhause als Ziele untereinander – das wichtigste groß mit "
      "Strecke und eigenem Verbinden-Knopf in der Zeile, die übrigen klein mit Antwortzeit in Worten; dazu, was Auto-Schutz von selbst wählt.",
      "", "st2v4",
      ".hd{padding:18px 24px 0}.hd h1{font:var(--w-num) 34px/1.1 var(--font-head);letter-spacing:-.02em;margin:10px 0 6px}.hd p{font-size:15px;color:var(--mute)}"
      ".z1{margin:28px 24px 0;padding:20px 20px 18px;background:var(--card);border-radius:var(--radius)}"
      ".z1 .r{display:flex;justify-content:space-between;align-items:center;gap:12px}.z1 .n{font-size:40px;line-height:1.05}"
      ".z1 small{display:block;font-size:14px;color:var(--mute);margin-top:6px}"
      ".pl{flex:none;padding:11px 18px;border-radius:999px;background:var(--ac);color:var(--on-ac);font:600 15px var(--font-head)}.z1 svg{margin:2px 0 -40px}"
      ".zs{margin:10px 24px 0}.zr{display:flex;align-items:center;gap:14px;padding:16px 0;border-bottom:1px solid var(--hair)}"
      ".zr div{flex:1;min-width:0}.zr b{display:block;font-weight:500;font-size:16px}.zr small{font-size:13px;color:var(--mute)}"
      ""
      ".zr em{font-style:normal;font-size:15px;font-weight:500;color:var(--ac)}.zr em.m{color:var(--mute)}"
      ".ad{margin:16px 24px 0;font-size:15px;color:var(--ac);font-weight:500}.ad span{color:var(--mute);font-weight:400;font-size:13px}"
      ".au{position:absolute;left:24px;right:24px;bottom:106px;font-size:14px;color:var(--mute);padding-top:14px;border-top:1px solid var(--hair)}.au b{color:var(--fg);font-weight:500}",
      '<div class=hd><div class=k><span class="dot w"></span>Ungeschützt · Café am Naschmarkt, offenes WLAN</div><h1>Wohin tunneln?</h1>'
      '<p>Ihr Verkehr nimmt den Weg über das gewählte Zuhause.</p></div>'
      '<div class=z1><div class=r><div><span class=n>Wien 7.</span></div><span class=pl>Verbinden</span></div><small>FRITZ!Box 7590 · antwortet in 18 ms</small>'
      + strecke(302, labels=False) + '</div>'
      '<div class=zs><div class=zr><div><b>Ferienwohnung Grado</b><small><span class=dot></span>erreichbar · 41 ms</small></div><em>Verbinden</em></div>'
      '<div class=zr><div><b>Büro (Raspberry Pi)</b><small><span class="dot w"></span>antwortet nicht seit 09:10</small></div><em class=m>Prüfen</em></div></div>'
      '<div class=ad>Zuhause hinzufügen <span>· ab dem zweiten mit Homevia Plus</span></div>'
      '<div class=au><b>Auto-Schutz</b> nimmt in fremden WLANs von selbst Wien 7. – oder das nächste erreichbare Zuhause.</div>',
      tab="Unterwegs"),

    V("Pause als große leichte Zahl",
      "Anders als der Marktführer: der Zustand ist eine große leichte Restzeit („noch 14 Min.“) mit feiner Ablauflinie statt Karte; die Pause-Wahl "
      "15 Min. · 1 Std. · 24 Std. sitzt als schmale Leiste mitten im Bildschirm, der Hauptknopf heißt „Jetzt wieder schützen“.",
      "", "st2v5",
      ".hd{padding:18px 24px 0}.big{display:flex;align-items:baseline;gap:10px;margin-top:18px}.big .n{font-size:120px;line-height:.9}"
      ".big span+span{font:var(--w-num) 28px var(--font-head)}.hd p{font-size:17px;margin-top:14px;max-width:320px}.hd p b{font-weight:500}"
      ".cl{margin:22px 24px 0}.cl div{display:flex;justify-content:space-between;font-size:12px;color:var(--mute);margin-top:6px}"
      ".cl i{display:block;height:2px;border-radius:1px;background:var(--line);position:relative}"
      ".cl i:before{content:'';position:absolute;left:0;top:0;bottom:0;width:93%;background:var(--mute);border-radius:1px}"
      ".sv{margin:34px 24px 0}"
      ".sg{margin:34px 24px 0}.sg .k{margin-bottom:10px}.sr{display:flex;border:1px solid var(--line);border-radius:12px;padding:3px}"
      ".sr span{flex:1;text-align:center;padding:9px 0;font-size:15px;color:var(--mute);border-radius:9px}"
      ".sr .on{background:var(--card);color:var(--fg);font-weight:500;box-shadow:var(--shadow)}"
      ".wh{margin:20px 24px 0;font-size:14px;color:var(--mute)}" + GO,
      '<div class=hd><div class=k><span class="dot o"></span>Auto-Schutz pausiert · Hotel Kärntnerhof – Gäste</div>'
      '<div class=big><span class=n>14</span><span>Min.</span></div>'
      '<p>Um <b>15:01</b> schützt Homevia wieder von selbst. Bis dahin geht Ihr Verkehr offen durchs Hotel-WLAN.</p></div>'
      '<div class=cl><i></i><div><span>Pause seit 14:46</span><span>15:01</span></div></div>'
      '<div class=sv>' + strecke(342, wlan="Hotel-WLAN", wlan2="angemeldet, Zimmer 214", ziel="Wien 7.") + '</div>'
      '<div class=sg><div class=k>Pause ändern</div><div class=sr><span class=on>15 Min.</span><span>1 Std.</span><span>24 Std.</span></div></div>'
      '<div class=wh>Sie haben pausiert, um die Anmeldeseite des Hotels zu öffnen.</div>'
      + go("Jetzt wieder schützen"),
      tab="Unterwegs"),
]
