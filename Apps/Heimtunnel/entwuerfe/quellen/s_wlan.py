# WLAN-Prüfung (Reiter „Unterwegs“) – Fassung 2, leicht und modern. Varianten 2–5 (Variante 1 = Marktführer kommt aus basis.marktfuehrer).
from basis import V, go, strecke, GO

# Herkunft je Aussage: gemessen = voller Punkt, vermutet = Ring, nicht prüfbar = gestrichelter Ring – immer mit Wort daneben
HK = (".o{font:400 12px var(--font-mono);color:var(--mute);white-space:nowrap}"
      ".o i{display:inline-block;width:7px;height:7px;border-radius:50%;border:1px solid var(--fg);margin-right:6px;vertical-align:0}"
      ".o.g i{background:var(--fg)}.o.n i{border-style:dashed;border-color:var(--mute)}")


def o(art):
    c, t = {"g": ("o g", "gemessen"), "v": ("o", "vermutet"), "n": ("o n", "nicht prüfbar")}[art]
    return "<span class='%s'><i></i>%s</span>" % (c, t)


VARIANTEN = [
    V("Zeugnis mit Herkunft je Aussage",
      "Anders als der Marktführer: statt Schalter-Karte und Zähl-Kacheln ein Zeugnis in Sätzen – Urteil oben in einem Satz, je Befund rechts, "
      "woher wir es wissen (gemessen · vermutet · nicht prüfbar); ein Knopf unten mit festem Ziel.",
      "empfehlung", "wl2v2",
      ".hd{padding:18px 24px 0}.hd h1{font:var(--w-num) 36px/1.08 var(--font-head);letter-spacing:-.02em;margin:8px 0 14px}"
      ".ur{font:500 20px/1.3 var(--font-head)}.ur .dot{width:10px;height:10px}.hd p{font-size:15px;color:var(--mute);margin-top:4px}"
      ".tb2{margin:26px 24px 0}.th{display:flex;justify-content:space-between;padding-bottom:8px}"
      ".tr{display:flex;gap:14px;padding:13px 0;border-top:1px solid var(--hair)}.tr div{flex:1;font-size:14px;color:var(--mute)}"
      ".tr b{display:block;font-size:16px;font-weight:500;color:var(--fg)}.tr .o{padding-top:3px}"
      ".hi{margin:6px 24px 0;padding-top:13px;border-top:1px solid var(--hair);font-size:14px;color:var(--mute)}.hi b{color:var(--fg);font-weight:500}" + HK + GO,
      '<div class=hd><div class=k>WLAN-Prüfung · 14:32 · 2,4 GHz</div><h1>Café am Naschmarkt</h1>'
      '<div class=ur><span class="dot w"></span>Nur mit Tunnel benutzen.</div><p>Offen für alle im Café – Ihr Zuhause ist erreichbar.</p></div>'
      '<div class=tb2><div class="th k"><span>Befund</span><span>Woher wir das wissen</span></div>'
      '<div class=tr><div><b>Kein Kennwort</b>Unverschlüsselte Seiten kann jeder in Reichweite mitlesen.</div>' + o("g") + '</div>'
      '<div class=tr><div><b>Keine Anmeldeseite gesehen</b>Manche WLANs zeigen sie erst nach Minuten.</div>' + o("v") + '</div>'
      '<div class=tr><div><b>Zuhause erreichbar</b>Ihre FRITZ!Box antwortet in 18 ms.</div>' + o("g") + '</div>'
      '<div class=tr><div><b>Ob jemand mitliest</b>Das kann keine App feststellen.</div>' + o("n") + '</div></div>'
      '<div class=hi><b>3-mal hier</b> seit November – jedes Mal mit Tunnel.</div>'
      + go("Nach Hause tunneln", "Wien 7."),
      tab="Unterwegs"),

    V("Nach Gewissheit geordnet",
      "Anders als der Marktführer: die Aussagen sind nach Gewissheit gruppiert (gemessen · vermutet · nicht prüfbar), eine feine geteilte Linie zeigt "
      "das Verhältnis; der Knopf „Tunnel starten“ sitzt als kleine Pille direkt unter dem Urteil oben, die Strecke schließt den Bildschirm unten ab.",
      "", "wl2v3",
      ".hd{padding:18px 24px 0}.hd h1{font:var(--w-num) 32px/1.12 var(--font-head);letter-spacing:-.02em;margin:10px 0 16px;max-width:330px}"
      ".pl{display:inline-flex;align-items:center;gap:8px;padding:12px 20px;border-radius:999px;background:var(--ac);color:var(--on-ac);font:600 16px var(--font-head);box-shadow:var(--shadow)}"
      ".pl small{font:400 14px var(--font);opacity:.8}"
      ".gl{margin:30px 24px 0}.gl svg{display:block;margin:8px 0 6px}.gl .lg{display:flex;gap:16px;font-size:13px;color:var(--mute)}"
      ".gr{margin:22px 24px 0}.gr h3{font:500 15px var(--font-head);margin-bottom:6px;display:flex;align-items:center}"
      ".gr p{font-size:15px;color:var(--mute);padding:3px 0 3px 13px;border-left:1px solid var(--hair);margin-left:3px}"
      ".sv{position:absolute;left:24px;right:24px;bottom:104px}" + HK,
      '<div class=hd><div class=k><span class="dot w"></span>ÖBB Railjet · geprüft 08:14</div>'
      '<h1>Das Zug-WLAN ist offen. Mit Tunnel sind Sie sicher.</h1>'
      '<span class=pl>Tunnel starten<small>nach Wien 7.</small></span></div>'
      '<div class=gl><div class=k>Wie sicher sind diese Aussagen?</div>'
      '<svg width=342 height=4><line x1=1 y1=2 x2=200 y2=2 style="stroke:var(--fg);stroke-width:2;stroke-linecap:round"/>'
      '<line x1=210 y1=2 x2=270 y2=2 style="stroke:var(--mute);stroke-width:2;stroke-linecap:round"/>'
      '<line x1=280 y1=2 x2=341 y2=2 style="stroke:var(--mute);stroke-width:2;stroke-dasharray:3 4"/></svg>'
      '<div class=lg><span>3 gemessen</span><span>1 vermutet</span><span>1 nicht prüfbar</span></div></div>'
      '<div class=gr><h3>' + o("g") + '</h3><p>Kein Kennwort – alle im Zug sind im selben WLAN.</p>'
      '<p>Die Anmeldeseite der ÖBB ist erledigt.</p><p>Ihr Zuhause Wien 7. antwortet in 64 ms.</p></div>'
      '<div class=gr><h3>' + o("v") + '</h3><p>Zwischen Waggons kann die Verbindung kurz abreißen.</p></div>'
      '<div class=gr><h3>' + o("n") + '</h3><p>Ob jemand mitliest.</p></div>'
      '<div class=sv>' + strecke(342, wlan="ÖBB Railjet", wlan2="offen, angemeldet", ziel="Wien 7.") + '</div>',
      tab="Unterwegs"),

    V("Hotel mit Anmeldeseite: drei Schritte",
      "Anders als der Marktführer: eigener Ablauf für WLANs mit Anmeldeseite – drei Schritte an einer senkrechten feinen Linie statt Schalter, damit der "
      "Tunnel nicht vor der Anmeldung hängen bleibt; das Zeugnis steht klein darunter, der Knopf öffnet Schritt 1.",
      "", "wl2v4",
      ".hd{padding:18px 24px 0}.hd h1{font:var(--w-num) 34px/1.1 var(--font-head);letter-spacing:-.02em;margin:10px 0 12px}.hd p{font-size:16px;color:var(--mute);max-width:330px}"
      ".st{margin:30px 24px 0 24px;position:relative}.st:before{content:'';position:absolute;left:11px;top:14px;bottom:30px;border-left:1px solid var(--line)}"
      ".sp{display:flex;gap:16px;padding-bottom:20px;position:relative}"
      ".sp i{flex:none;width:23px;height:23px;border-radius:50%;border:1px solid var(--line);background:var(--bg);font:500 12px/21px var(--font);text-align:center;font-style:normal;color:var(--mute)}"
      ".sp.on i{border-color:var(--ac);background:var(--ac);color:var(--on-ac)}"
      ".sp div{font-size:14px;color:var(--mute)}.sp b{display:block;font-size:17px;font-weight:500;color:var(--fg);margin-bottom:1px}.sp.on b{font-size:19px}"
      ".zg{margin:8px 24px 0}.zg .k{margin-bottom:4px}.zr{display:flex;justify-content:space-between;gap:10px;padding:10px 0;border-top:1px solid var(--hair);font-size:15px}"
      ".zr .dot{flex:none}" + HK + GO,
      '<div class=hd><div class=k><span class="dot w"></span>Anmeldeseite gefunden · 21:08</div><h1>Hotel Kärntnerhof – Gäste</h1>'
      '<p>Dieses WLAN will zuerst Zimmernummer und Namen. Solange kann kein Tunnel starten.</p></div>'
      '<div class=st><div class="sp on"><i>1</i><div><b>Anmeldeseite öffnen</b>Zimmer 214 und Nachname eingeben</div></div>'
      '<div class=sp><i>2</i><div><b>Zurück zu Homevia</b>Wir prüfen das WLAN von selbst neu</div></div>'
      '<div class=sp><i>3</i><div><b>Tunnel startet</b>nach Wien 7. – durch Auto-Schutz</div></div></div>'
      '<div class=zg><div class=k>Was wir schon wissen</div>'
      '<div class=zr><span><span class=dot></span>Verschlüsselt (WPA2)</span>' + o("g") + '</div>'
      '<div class=zr><span><span class="dot w"></span>Anmeldeseite vorhanden</span>' + o("g") + '</div>'
      '<div class=zr><span><span class="dot o"></span>Zuhause erreichbar?</span><span class=o>erst nach Anmeldung</span></div></div>'
      + go("Anmeldeseite öffnen", "Schritt 1 von 3"),
      tab="Unterwegs"),

    V("Empfehlung: hier und zu Hause im Vergleich",
      "Anders als der Marktführer: die Empfehlung „Tunnel starten“ ist ein großer Satz mit Grund, darunter steht das fremde WLAN neben dem eigenen "
      "Zuhause-WLAN (zwei Spalten statt Kacheln) und eine Punktreihe der letzten Besuche; Knopf unten, „als vertraut merken“ leise darüber.",
      "", "wl2v5",
      ".hd{padding:18px 24px 0}.hd .e{font-size:15px;color:var(--mute);margin-top:18px}"
      ".hd h1{font:var(--w-num) 44px/1.02 var(--font-head);letter-spacing:-.025em;margin:4px 0 12px}.hd p{font-size:16px;max-width:330px}"
      ".vg{margin:28px 24px 0;display:grid;grid-template-columns:1fr 1fr 1fr;column-gap:12px;font-size:14px}"
      ".vg span{padding:11px 0;border-top:1px solid var(--hair)}.vg .c{color:var(--mute);font-size:13px}.vg .h{border:0;padding:0 0 6px;font-weight:500;font-size:13px;color:var(--mute)}"
      ".vg .w{font-weight:500}"
      ".bs{margin:22px 24px 0}.bs .k{display:flex;justify-content:space-between;margin-bottom:10px}.bs svg{display:block}"
      ".vt{position:absolute;left:24px;right:24px;bottom:176px;font-size:14px;color:var(--mute);display:flex;justify-content:space-between}"
      ".vt span+span{color:var(--ac);font-weight:500}" + GO,
      '<div class=hd><div class=k><span class="dot w"></span>Pension Seeblick – Gäste · WPA2</div>'
      '<div class=e>Unsere Empfehlung</div><h1>Tunnel starten.</h1>'
      '<p>Das Kennwort hängt an der Rezeption – alle Gäste teilen es und könnten mitlesen.</p></div>'
      '<div class=vg><span class=h></span><span class=h>Hier</span><span class=h>Zu Hause</span>'
      '<span class=c>Kennwort</span><span>für alle Gäste</span><span>nur Familie</span>'
      '<span class=c>Wer liest mit?</span><span class=w>andere Gäste <small class=m>(vermutet)</small></span><span>niemand</span>'
      '<span class=c>Anmeldeseite</span><span>keine</span><span>keine</span>'
      '<span class=c>Tunnel nötig?</span><span class=w>ja</span><span>nein, vertraut</span></div>'
      '<div class=bs><div class=k><span>Ihre letzten 8 Besuche hier</span><span>7 mit Tunnel</span></div>'
      '<svg width=342 height=14>' + "".join(
          '<circle cx=%d cy=7 r=6 style="%s"/>' % (7 + i * 22, "fill:var(--line)" if i == 3 else "fill:var(--ok)") for i in range(8)) +
      '</svg></div>'
      '<div class=vt><span>Ziel Wien 7. · FRITZ!Box 7590</span><span>Als vertraut merken</span></div>'
      + go("Tunnel starten"),
      tab="Unterwegs"),
]
