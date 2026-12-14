# Meine Zuhause – Fassung 2, leicht und modern. Varianten 2–5 (Variante 1 = Marktführer kommt aus basis.marktfuehrer).
from basis import V, go, strecke, GO

PLUS = '<p class=pl>Gratis: 1 Zuhause. Mehrere Zuhause gehören zu Homevia Plus (einmalig 9,99 €, kein Abo).</p>'


def linie(seg, w=342):
    """Feine 24-Std.-Linie: seg = Liste (von %, bis %, art) mit art 'ok' (erreichbar) oder 'aus' (nicht erreichbar)."""
    s = '<line x1=0 y1=8 x2=%d y2=8 style="stroke:var(--hair);stroke-width:1"/>' % w
    for a, b, art in seg:
        x1, x2 = w * a // 100, w * b // 100
        if art == "ok":
            s += '<line x1=%d y1=8 x2=%d y2=8 style="stroke:var(--ok);stroke-width:var(--stroke);stroke-linecap:round"/>' % (x1, x2)
        else:
            s += '<line x1=%d y1=8 x2=%d y2=8 style="stroke:var(--warn);stroke-width:var(--stroke);stroke-dasharray:1 5;stroke-linecap:round"/>' % (x1, x2)
    return '<svg width=%d height=16 style="display:block;overflow:visible">%s</svg>' % (w, s)


VARIANTEN = [
    V("Standard-Ziel groß, weitere Zuhause leise",
      "Statt Suchfeld und alphabetischer Länderliste: das eigene Standard-Zuhause groß und leicht oben mit eigenem Verbinden-Knopf direkt darunter, "
      "die übrigen Zuhause als ruhige Zeilen mit „Verbinden“ als Wort rechts; Hinzufügen oben rechts.",
      "empfehlung", "zh2v2",
      ".hd{padding:16px 24px 0;display:flex;justify-content:space-between;align-items:baseline}.hd span{font-size:15px;font-weight:500;color:var(--ac)}"
      ".hr{margin:26px 24px 0}.hr h1{font:var(--w-num) 46px/1 var(--font-head);letter-spacing:-.025em;margin:6px 0 6px}"
      ".hr .rt{font-size:16px;color:var(--mute)}.hr .st{margin-top:18px;font-size:15px}.hr .st+p{font-size:14px;color:var(--mute);margin-top:4px;padding-left:15px}"
      ".cb{margin:22px 24px 0;height:54px;border-radius:var(--radius);background:var(--ac);color:var(--on-ac);box-shadow:var(--shadow);"
      "display:flex;align-items:center;justify-content:center;font:600 17px var(--font-head)}"
      ".ws{margin:40px 24px 0}.ws>.k{margin-bottom:6px}"
      ".r{display:flex;justify-content:space-between;align-items:center;gap:12px;padding:15px 0;border-top:1px solid var(--hair)}"
      ".r b{display:block;font-size:17px;font-weight:500}.r small{display:block;font-size:13px;color:var(--mute);margin-top:2px}"
      ".r em{font-style:normal;font-size:15px;font-weight:500;color:var(--ac);flex:none}.r em.of{color:var(--mute)}"
      ".pl{position:absolute;left:24px;right:24px;bottom:100px;font-size:12px;color:var(--mute);line-height:1.35}",
      '<div class=hd><div class=k>Meine Zuhause · 3</div><span>+ Hinzufügen</span></div>'
      '<div class=hr><div class=k>Standard-Ziel</div><h1>Wien 7.</h1><p class=rt>FRITZ!Box 7590 · WireGuard</p>'
      '<p class=st><span class=dot></span>Erreichbar – antwortet in 32 ms (gemessen)</p><p>Zuletzt verbunden heute, 08:12</p></div>'
      '<div class=cb>Mit Wien 7. verbinden</div>'
      '<div class=ws><div class=k>Weitere Zuhause</div>'
      '<div class=r><span><b>Ferienwohnung Grado</b><small><span class=dot></span>erreichbar · zuletzt 2. Aug.</small></span><em>Verbinden</em></div>'
      '<div class=r><span><b>Büro (Raspberry Pi)</b><small><span class="dot w"></span>nicht erreichbar seit Sa 17:40 · zuletzt Fr</small></span><em class=of>Verbinden</em></div></div>'
      + PLUS,
      tab="Zuhause"),

    V("24-Stunden-Linie je Zuhause",
      "Statt Länderliste mit Flaggen: je Zuhause eine feine Linie der letzten 24 Stunden (erreichbar durchgezogen, Ausfall gepunktet), gruppiert nach "
      "„bereit“ und „gerade nicht erreichbar“; Verbinden als kleine Pille in jeder Zeile.",
      "", "zh2v3",
      ".hd{padding:14px 24px 0;display:flex;justify-content:space-between;align-items:flex-end}.hd h1{font:500 30px/1.1 var(--font-head);letter-spacing:-.015em}"
      ".hd span{font-size:15px;font-weight:500;color:var(--ac);padding-bottom:3px}.sub{margin:6px 24px 0;font-size:14px;color:var(--mute)}"
      ".g{margin:26px 24px 0}.g>.k{padding-bottom:4px}"
      ".z{padding:14px 0 16px;border-top:1px solid var(--hair)}.z .t{display:flex;justify-content:space-between;align-items:baseline}"
      ".z b{font-size:18px;font-weight:500}.z .t span{font-size:13px}.z small{display:block;font-size:13px;color:var(--mute);margin:2px 0 12px}"
      ".z .f{display:flex;justify-content:space-between;align-items:center;margin-top:10px;font-size:13px;color:var(--mute)}"
      ".z u{text-decoration:none;font-size:14px;font-weight:500;color:var(--ac);border:1px solid var(--line);border-radius:99px;padding:5px 14px}"
      ".ax{display:flex;justify-content:space-between;font-size:11px;color:var(--mute);margin-top:4px}",
      '<div class=hd><h1>Meine Zuhause</h1><span>+ Zuhause</span></div>'
      '<p class=sub>Erreichbarkeit der letzten 24 Stunden, gemessen alle 15 Minuten.</p>'
      '<div class=g><div class=k>Bereit</div>'
      '<div class=z><div class=t><b>FRITZ!Box 7590 · Wien 7.</b><span><span class=dot></span>erreichbar</span></div><small>Standard · WireGuard · 32 ms</small>'
      + linie([(0, 100, "ok")]) +
      '<div class=f><span>zuletzt verbunden heute 08:12</span><u>Verbinden</u></div></div>'
      '<div class=z><div class=t><b>Ferienwohnung Grado</b><span><span class=dot></span>erreichbar</span></div><small>FRITZ!Box 6660 Cable · IPSec · 61 ms</small>'
      + linie([(0, 38, "ok"), (38, 44, "aus"), (44, 100, "ok")]) +
      '<div class=f><span>zuletzt verbunden 2. Aug.</span><u>Verbinden</u></div></div></div>'
      '<div class=g><div class=k>Gerade nicht erreichbar</div>'
      '<div class=z><div class=t><b>Büro (Raspberry Pi)</b><span><span class="dot w"></span>aus</span></div><small>WireGuard · seit Sa 17:40 keine Antwort</small>'
      + linie([(0, 100, "aus")]) +
      '<div class=ax><span>gestern 15 Uhr</span><span>Mitternacht</span><span>jetzt</span></div>'
      '<div class=f><span>Strom oder Internet im Büro prüfen</span><u>Verbinden</u></div></div></div>',
      tab="Zuhause"),

    V("Antwortzeit als große leichte Zahl",
      "Statt Flaggen-Liste mit Pfeil: links je Zuhause die gemessene Antwortzeit als große leichte Zahl (wie schnell es sich anfühlt), rechts Name, "
      "Zustand und ein Verbinden-Knopf; Hinzufügen als feine Zeile unten statt im Suchblatt.",
      "", "zh2v4",
      ".hd{padding:14px 24px 0}.hd h1{font:600 26px/1.15 var(--font-head);letter-spacing:-.01em}.hd p{font-size:14px;color:var(--mute);margin-top:4px}"
      ".ls{margin:28px 24px 0}"
      ".z{display:grid;grid-template-columns:92px 1fr;gap:6px;padding:18px 0;border-top:1px solid var(--hair)}.z:last-child{border-bottom:1px solid var(--hair)}"
      ".z .n{font-size:50px;line-height:.9}.z .n small{display:block;font:400 12px var(--font);color:var(--mute);letter-spacing:0;margin-top:8px}"
      ".z b{display:block;font-size:17px;font-weight:500;line-height:1.25}.z .s{font-size:13px;color:var(--mute);margin-top:3px}"
      ".z .q{display:flex;justify-content:space-between;align-items:center;margin-top:12px;font-size:13px}"
      ".z u{text-decoration:none;font-size:14px;font-weight:600;color:var(--on-ac);background:var(--ac);border-radius:99px;padding:7px 16px}"
      ".z u.o{background:none;color:var(--mute);border:1px solid var(--line);font-weight:500}"
      ".ad{position:absolute;left:24px;right:24px;bottom:112px;padding:14px 0;border-top:1px solid var(--hair);display:flex;justify-content:space-between;font-size:16px;font-weight:500}"
      ".ad span{color:var(--mute);font-weight:400;font-size:13px;padding-top:2px}.nt{position:absolute;left:24px;right:24px;bottom:176px;font-size:13px;color:var(--mute)}",
      '<div class=hd><h1>Meine Zuhause</h1><p>Antwortzeit in Millisekunden, eben gemessen von hier.</p></div>'
      '<div class=ls>'
      '<div class=z><div class=n>32<small>ms · schnell</small></div><div><b>FRITZ!Box 7590 · Wien 7.</b><p class=s>Standard · zuletzt heute 08:12</p>'
      '<div class=q><span><span class=dot></span>erreichbar</span><u>Verbinden</u></div></div></div>'
      '<div class=z><div class=n>61<small>ms · gut</small></div><div><b>Ferienwohnung Grado</b><p class=s>FRITZ!Box 6660 · zuletzt 2. Aug.</p>'
      '<div class=q><span><span class=dot></span>erreichbar</span><u>Verbinden</u></div></div></div>'
      '<div class=z><div class="n m">–<small>keine Antwort</small></div><div><b>Büro (Raspberry Pi)</b><p class=s>zuletzt Fr 17:40 · seit Sa still</p>'
      '<div class=q><span><span class="dot w"></span>nicht erreichbar</span><u class=o>Erneut prüfen</u></div></div></div></div>'
      '<p class=nt>Unter 100 ms merken Sie keinen Unterschied zum WLAN daheim.</p>'
      '<div class=ad>+ Zuhause hinzufügen<span>Plus ab dem 2.</span></div>',
      tab="Zuhause"),

    V("Ein Zuhause im Blick, Wechsel oben",
      "Statt Liste: oben eine feine Umschaltleiste der eigenen Zuhause, darunter nur das gewählte mit Strecke vom aktuellen WLAN und was im Heimnetz "
      "erreichbar ist; ein breiter Verbinden-Knopf unten für genau dieses Ziel.",
      "", "zh2v5",
      ".sw{display:flex;gap:6px;margin:12px 20px 0;padding-bottom:12px;border-bottom:1px solid var(--hair);font-size:14px;color:var(--mute)}"
      ".sw>span{padding:6px 11px;border-radius:99px;white-space:nowrap}.sw>.on{background:var(--card);color:var(--fg);font-weight:500}.sw i{margin-left:auto;font-style:normal;color:var(--ac);padding:6px 4px;font-size:18px;line-height:1}"
      ".hr{margin:24px 24px 0}.hr h1{font:var(--w-num) 40px/1.05 var(--font-head);letter-spacing:-.02em;margin:6px 0 8px}.hr p{font-size:15px}.hr p+p{color:var(--mute);font-size:14px;margin-top:2px;padding-left:15px}"
      ".sv{margin:26px 24px 0}"
      ".hn{margin:26px 24px 0}.hn>.k{margin-bottom:4px}.hn div{display:flex;justify-content:space-between;padding:11px 0;border-top:1px solid var(--hair);font-size:15px}"
      ".hn .mo{font-size:13px;color:var(--mute)}" + GO,
      '<div class=sw><span class=on><span class=dot></span>Wien 7.</span><span><span class=dot></span>Grado</span><span><span class="dot w"></span>Büro</span><i>+</i></div>'
      '<div class=hr><div class=k>FRITZ!Box 7590 · WireGuard</div><h1>Wien 7.</h1><p><span class=dot></span>Erreichbar · 32 ms (gemessen)</p><p>Standard-Ziel · zuletzt verbunden heute 08:12</p></div>'
      '<div class=sv>' + strecke(342, wlan="Hotel Kärntnerhof", wlan2="Gäste-WLAN", ziel="Wien 7.", ziel2="FRITZ!Box 7590") + '</div>'
      '<div class=hn><div class=k>Im Heimnetz, sobald der Tunnel steht</div>'
      '<div>NAS „Archiv“<span class=mo>192.168.178.20</span></div><div>Drucker im Flur<span class=mo>192.168.178.31</span></div>'
      '<div>2 Kameras im Garten<span class=mo>.40 / .41</span></div></div>'
      + go("Mit Wien 7. verbinden"),
      tab="Zuhause"),
]
