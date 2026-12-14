# Einrichten (FRITZ!Box-Assistent) – Fassung 2, leicht und modern. Varianten 2–5 (Variante 1 = Marktführer kommt aus basis.marktfuehrer). Ohne Menüleiste.
from basis import V, go, strecke, GO

# Eigener Hauptknopf ohne Menüleiste: sitzt unten über dem Home-Balken
KN = (".kn{position:absolute;left:20px;right:20px;bottom:40px;height:56px;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);"
      "box-shadow:var(--shadow);display:flex;align-items:center;justify-content:center;font:600 17px var(--font-head)}")
TOP = ".tp{display:flex;justify-content:space-between;padding:12px 24px 0;font-size:15px;color:var(--mute)}.tp b{font-weight:500;color:var(--ac)}"
PFAD = '<span>Internet</span><i>›</i><span>Freigaben</span><i>›</i><span>VPN (WireGuard)</span>'
# Leichte Vorschau der iOS-Abfrage (nur Haarlinie + weicher Schatten, keine Abdunklung)
IOS = (".io{background:var(--bg);border:1px solid var(--hair);border-radius:14px;box-shadow:var(--shadow);font-size:13px;text-align:center;overflow:hidden}"
       ".io p{padding:12px 14px 10px;line-height:1.3}.io p b{display:block;font-weight:600;margin-bottom:2px}.io div{display:flex;border-top:1px solid var(--hair)}"
       ".io span{flex:1;padding:8px 0;color:var(--ac)}.io span+span{border-left:1px solid var(--hair);font-weight:600;color:var(--ac)}")
IOS_HTML = ('<div class=io><p><b>„Homevia“ möchte VPN-Konfigurationen hinzufügen</b>Alle Netzwerkaktivitäten dieses iPhones können über VPN gefiltert '
            'oder überwacht werden.</p><div><span>Nicht erlauben</span><span>Erlauben</span></div></div>')

IOS_KURZ = ('<div class=io><p><b>„Homevia“ möchte VPN-Konfigurationen hinzufügen</b></p><div><span>Nicht erlauben</span><span>Erlauben</span></div></div>')

VARIANTEN = [
    V("Ein Schritt je Bildschirm, groß erklärt",
      "Statt Willkommensbild und Konto-Pflicht: kein Konto, oben vier feine Teilstriche als Fortschritt, dann nur der aktuelle Schritt mit dem genauen "
      "FRITZ!Box-Menüweg als nummerierte Sätze; die iOS-Abfrage wird vorher angekündigt.",
      "", "ei2v2",
      TOP + ".pg{display:flex;gap:6px;margin:18px 24px 0}.pg i{flex:1;height:2px;border-radius:2px;background:var(--hair)}.pg .d{background:var(--ac)}"
      ".hd{margin:14px 24px 0}.hd h1{font:var(--w-num) 32px/1.12 var(--font-head);letter-spacing:-.02em;margin-top:6px}"
      ".pf{margin:18px 24px 0;font-size:16px;font-weight:500;color:var(--ac);display:flex;flex-wrap:wrap;gap:4px 8px}.pf i{font-style:normal;color:var(--mute);font-weight:400}"
      ".ol{margin:22px 24px 0}.ol div{display:grid;grid-template-columns:34px 1fr;padding:12px 0;border-top:1px solid var(--hair);font-size:16px;line-height:1.35}"
      ".ol .n{font-size:22px;line-height:1;color:var(--mute)}.ol q{quotes:'„' '“'}"
      ".ik{margin:18px 24px 0;padding-top:14px;border-top:1px solid var(--hair);font-size:14px;color:var(--mute);display:flex;gap:2px}.ik .dot{margin-top:6px;flex:none}"
      ".al{position:absolute;left:24px;right:24px;bottom:110px;display:flex;justify-content:space-between;font-size:15px;font-weight:500;color:var(--ac)}" + KN,
      '<div class=tp><span>‹ Zurück</span><span>Abbrechen</span></div>'
      '<div class=pg><i class=d></i><i class=d></i><i></i><i></i></div>'
      '<div class=hd><div class=k>Schritt 2 von 4 · ca. 3 Minuten · kein Konto nötig</div><h1>Zugang für dieses iPhone in der FRITZ!Box anlegen</h1></div>'
      '<div class=pf>' + PFAD + '</div>'
      '<div class=ol><div><span class=n>1</span><span>Am Computer zu Hause <b>fritz.box</b> öffnen und anmelden.</span></div>'
      '<div><span class=n>2</span><span>Dem Menüweg oben folgen, dann <q>Verbindung hinzufügen</q> und <q>Einzelgerät</q> wählen.</span></div>'
      '<div><span class=n>3</span><span>Als Namen <q>iPhone Anna</q> eintragen. Die FRITZ!Box zeigt nun einen QR-Code und eine Datei.</span></div></div>'
      '<p class=ik><span class="dot b"></span><span>Gleich fragt Ihr iPhone: „VPN-Konfiguration hinzufügen?“ – bitte „Erlauben“ tippen.</span></p>'
      '<div class=al><span>WireGuard-Datei öffnen</span><span>IPSec-Daten eintippen</span></div>'
      '<div class=kn>Code steht da – scannen</div>'),

    V("Alle Schritte auf einer feinen Linie",
      "Statt Konto-Seite und überraschender Systemabfrage: alle vier Schritte auf einer senkrechten Haarlinie, erledigte abgehakt, der aktuelle aufgeklappt "
      "mit Menüweg; der letzte Halt zeigt die iOS-Abfrage „VPN-Konfiguration hinzufügen“ schon vorab.",
      "empfehlung", "ei2v3",
      TOP + ".hd{margin:18px 24px 0}.hd h1{font:var(--w-num) 34px/1.08 var(--font-head);letter-spacing:-.02em}.hd p{font-size:14px;color:var(--mute);margin-top:6px}"
      ".ln{position:relative;margin:26px 24px 0;padding-left:30px}.ln:before{content:'';position:absolute;left:5px;top:8px;bottom:90px;width:1px;background:var(--line)}"
      ".s{position:relative;padding-bottom:18px;font-size:14px;color:var(--mute)}.s b{display:block;font-size:17px;font-weight:500;color:var(--fg)}"
      ".s:before{content:'';position:absolute;left:-30px;top:6px;width:11px;height:11px;border-radius:50%;background:var(--bg);border:1px solid var(--mute)}"
      ".s.ok:before{background:var(--ok);border-color:var(--ok)}.s.ok b{color:var(--mute);font-weight:400}"
      ".s.on:before{border:2px solid var(--ac);left:-31px;top:5px;width:13px;height:13px}"
      ".pf{display:flex;flex-wrap:wrap;gap:2px 7px;margin:8px 0 6px;font-size:15px;font-weight:500;color:var(--ac)}.pf i{font-style:normal;color:var(--mute);font-weight:400}"
      ".s .io{margin-top:10px;width:250px}"
      ".al{position:absolute;left:0;right:0;bottom:110px;text-align:center;font-size:15px;color:var(--mute)}.al b{color:var(--ac);font-weight:500}" + IOS + KN,
      '<div class=tp><span>Abbrechen</span><span>Schritt 2 von 4</span></div>'
      '<div class=hd><h1>FRITZ!Box 7590 einrichten</h1><p>Etwa 3 Minuten. Kein Konto, keine Anmeldung bei uns.</p></div>'
      '<div class=ln><div class="s ok"><b>fritz.box am Computer öffnen · erledigt</b></div>'
      '<div class="s on"><b>Zugang für dieses iPhone anlegen</b><div class=pf>' + PFAD + '</div>„Verbindung hinzufügen“ › „Einzelgerät“, Name „iPhone Anna“.</div>'
      '<div class=s><b>QR-Code scannen oder Datei laden</b>Die FRITZ!Box zeigt beides am Ende an.</div>'
      '<div class=s><b>Ihr iPhone fragt nach</b>Bitte „Erlauben“ tippen – das ist die iOS-Abfrage:' + IOS_HTML + '</div></div>'
      '<p class=al>Kein QR-Code? <b>IPSec-Daten eintippen</b></p>'
      '<div class=kn>QR-Code scannen</div>'),

    V("Zwei Wege nebeneinander, ehrlich verglichen",
      "Statt Registrieren/Anmelden: zwei Spalten mit den beiden echten Wegen (WireGuard-Code oder IPSec eintippen) und ihrer Dauer als große leichte Zahl, "
      "darunter die Fundstelle in der FRITZ!Box und eine Vorschau der iOS-Abfrage.",
      "", "ei2v4",
      TOP + ".hd{margin:20px 24px 0}.hd h1{font:500 27px/1.15 var(--font-head);letter-spacing:-.01em}"
      ".cl{display:grid;grid-template-columns:1fr 1fr;margin:24px 24px 0;border-top:1px solid var(--hair);border-bottom:1px solid var(--hair)}"
      ".cl>div{padding:16px 0 18px}.cl>div+div{border-left:1px solid var(--hair);padding-left:18px}.cl>div:first-child{padding-right:14px}"
      ".cl b{display:block;font-size:17px;font-weight:500}.cl small{font-size:12px;color:var(--ac);font-weight:500}"
      ".cl .n{display:block;font-size:52px;line-height:1;margin:14px 0 2px}.cl .n em{font:400 15px var(--font);color:var(--mute);font-style:normal;margin-left:4px;letter-spacing:0}"
      ".cl p{font-size:13px;color:var(--mute);line-height:1.35}"
      ".fs{margin:22px 24px 0;font-size:14px;color:var(--mute)}.fs div{display:flex;flex-wrap:wrap;gap:2px 7px;margin-top:6px;font-size:16px;font-weight:500;color:var(--fg)}"
      ".fs i{font-style:normal;color:var(--mute);font-weight:400}"
      ".nx{margin:24px 24px 0;display:grid;grid-template-columns:1fr 160px;gap:16px;align-items:start;font-size:14px;color:var(--mute)}.nx b{display:block;color:var(--fg);font-weight:500;font-size:15px;margin-bottom:4px}"
      ".nx .io{font-size:12px}.nx .io p{padding:12px 10px 10px}.nx .io span{padding:7px 0;font-size:11px;white-space:nowrap}"
      ".al{position:absolute;left:0;right:0;bottom:110px;text-align:center;font-size:15px;font-weight:500;color:var(--ac)}" + IOS + KN,
      '<div class=tp><span>‹ Zurück</span><span>Abbrechen</span></div>'
      '<div class=hd><div class=k>FRITZ!Box 7590 · Schritt 1 von 3</div><h1>Wie soll Ihr iPhone den Zugang bekommen?</h1></div>'
      '<div class=cl><div><b>QR-Code oder Datei</b><small>empfohlen · WireGuard</small><span class=n>3<em>Min.</em></span>'
      '<p>Ab FRITZ!OS 7.50. Scannen, fertig. Hält Verbindungen stabiler.</p></div>'
      '<div><b>Daten eintippen</b><small class=m>IPSec</small><span class=n>6<em>Min.</em></span>'
      '<p>Für ältere FRITZ!OS. Vier Angaben, wir zeigen, wo sie stehen.</p></div></div>'
      '<div class=fs>Den QR-Code finden Sie in der FRITZ!Box unter<div>' + PFAD + '</div></div>'
      '<div class=nx><div><b>Danach fragt Ihr iPhone</b>ob Homevia eine VPN-Konfiguration hinzufügen darf. Tippen Sie „Erlauben“. Wir sehen dabei nichts von Ihren Daten.</div>'
      + IOS_KURZ + '</div>'
      '<p class=al>Lieber IPSec-Daten eintippen</p>'
      '<div class=kn>Mit QR-Code weiter</div>'),

    V("Sucher zuerst, Auswege darunter",
      "Statt Begrüßung: die Kamera ist gleich offen (heller Sucher mit feinen Ecken), darunter in einem Satz, wo der Code in der FRITZ!Box steht, und zwei "
      "ruhige Auswege als Zeilen – Datei wählen oder IPSec eintippen; kein großer Knopf, der Scan startet von selbst.",
      "", "ei2v5",
      TOP + ".hd{margin:16px 24px 0}.hd h1{font:500 24px/1.2 var(--font-head);letter-spacing:-.01em;margin-top:4px}"
      ".vf{position:relative;margin:20px 24px 0;height:300px;border-radius:var(--radius);background:var(--card)}"
      ".vf i{position:absolute;width:34px;height:34px;border:0 solid var(--ac)}.vf p{position:absolute;left:64px;right:64px;top:24px;font-size:13px;color:var(--mute);text-align:center}"
      ".fs{margin:18px 24px 0;font-size:15px;line-height:1.45}.fs b{font-weight:500;color:var(--ac)}"
      ".rw{margin:18px 24px 0}.rw div{display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-top:1px solid var(--hair);font-size:16px}"
      ".rw div:last-child{border-bottom:1px solid var(--hair)}.rw small{display:block;font-size:13px;color:var(--mute)}.rw em{font-style:normal;color:var(--mute);font-size:18px}"
      ".ik{position:absolute;left:24px;right:24px;bottom:40px;font-size:13px;color:var(--mute);display:flex}.ik .dot{margin-top:5px;flex:none}",
      '<div class=tp><span>Abbrechen</span><span>Schritt 3 von 4</span></div>'
      '<div class=hd><div class=k>FRITZ!Box 7590 · Wien 7.</div><h1>Halten Sie das iPhone vor den QR-Code am Computer</h1></div>'
      '<div class=vf><i style="left:18px;top:18px;border-width:2px 0 0 2px;border-radius:8px 0 0 0"></i><i style="right:18px;top:18px;border-width:2px 2px 0 0;border-radius:0 8px 0 0"></i>'
      '<i style="left:18px;bottom:18px;border-width:0 0 2px 2px;border-radius:0 0 0 8px"></i><i style="right:18px;bottom:18px;border-width:0 2px 2px 0;border-radius:0 0 8px 0"></i>'
      '<p><span class="dot o"></span>Kamera sucht … der Scan startet von selbst</p></div>'
      '<p class=fs>Der Code steht in der FRITZ!Box unter <b>Internet › Freigaben › VPN (WireGuard)</b>, nach „Verbindung hinzufügen“.</p>'
      '<div class=rw><div><span>WireGuard-Datei wählen<small>z. B. aus Mail oder Dateien</small></span><em>›</em></div>'
      '<div><span>Kein QR-Code? IPSec-Daten eintippen<small>für ältere FRITZ!OS, vier Angaben</small></span><em>›</em></div></div>'
      '<p class=ik><span class="dot b"></span><span>Nach dem Scan fragt Ihr iPhone „VPN-Konfiguration hinzufügen?“ – bitte „Erlauben“ tippen.</span></p>'),
]
