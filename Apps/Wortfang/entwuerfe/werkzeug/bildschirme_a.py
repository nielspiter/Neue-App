from bausteine import *

# Merktreppe: eigenes Fortschrittsbild. Fünf Stufen 1–3–7–14–30 Tage steigen nach rechts an (Höhe = Stufe, nicht Menge);
# auf jeder Stufe liegt ein Band mit der Zahl der Wörter. Oben angekommen = „sitzt“.
FACH_CSS = (".@@tr{display:flex;align-items:flex-end;border-bottom:var(--bw) solid var(--line)}"
            ".@@tr div{flex:1;border:var(--bw) solid var(--line);border-bottom:0;margin-left:calc(var(--bw)*-1);background:var(--card);display:flex;flex-direction:column;align-items:center}"
            ".@@tr b{display:block;align-self:stretch;margin:-1px -1px 0;padding:3px 0;text-align:center;font:400 22px/1 var(--font-head);color:var(--onac);background:var(--ac);clip-path:polygon(5px 0,100% 0,calc(100% - 5px) 100%,0 100%)}"
            ".@@tr div.t b{background:var(--ac2)}.@@tr small{font:700 11px/1.2 var(--font);color:var(--mute);margin-top:5px;text-align:center}"
            ".@@trl{display:flex;justify-content:space-between;font:700 11px var(--font);color:var(--mute);margin-top:4px}")
def faecher(h, counts=(14, 22, 31, 18, 46), mx=None):
    lab = ["Stufe 1<br>morgen", "Stufe 2<br>3 Tage", "Stufe 3<br>7 Tage", "Stufe 4<br>14 Tage", "Stufe 5<br>30 Tage"]
    out = '<div class="@@tr">'
    for i, c in enumerate(counts):
        out += f'<div class="{"t" if i == 0 else ""}" style="height:{int(h * (0.46 + 0.135 * i))}px"><b>{c}</b><small>{lab[i]}</small></div>'
    return out + '</div><div class="@@trl"><span>↑ fällig heute: 14</span><span>oben = sitzt</span></div>'

S = {}

# ---------------- 1 HEUTE ----------------
S["heute"] = {"titel": "Heute (Start)", "varianten": [
 {"name": "So macht es der Marktführer (Duolingo): Lernpfad", "marke": "marktfuehrer",
  "text": "Nachzeichnung: Kopfzeile mit Kursflagge, Serie, Edelsteinen und Energie; farbiger Einheiten-Kopf; senkrechter Pfad aus runden Stationen im Zickzack, aktuelle Station mit „Start“-Blase, Truhe im Pfad; Menüleiste mit 5 Symbolen ohne Text.",
  "css": DUO_CSS + ".@@u{margin:14px 16px;background:var(--c1);color:var(--onac);border-radius:14px;padding:14px 16px;display:flex;justify-content:space-between;align-items:center;box-shadow:0 4px 0 var(--line)}"
         ".@@u small{font:800 13px var(--font-head);text-transform:uppercase;opacity:.8}.@@u b{display:block;font:800 19px var(--font-head)}"
         ".@@u i{width:44px;height:44px;border:2px solid var(--onac);border-radius:12px;display:flex;align-items:center;justify-content:center;font-style:normal;font-weight:800}"
         ".@@st{position:absolute;width:70px;height:62px;border-radius:50%;background:var(--rule);box-shadow:0 6px 0 var(--mute);display:flex;align-items:center;justify-content:center;color:var(--bg)}"
         ".@@st.ok{background:var(--c1);box-shadow:0 6px 0 var(--line)}.@@st.now{width:80px;height:72px;outline:8px solid var(--rule);outline-offset:4px}"
         ".@@go{position:absolute;left:142px;top:282px;background:var(--bg);border:2px solid var(--rule);border-radius:12px;padding:8px 14px;font:800 15px var(--font-head);color:var(--c1);text-transform:uppercase}",
  "body": SB + DUOHEAD + '<div class="@@u"><div><small>Abschnitt 1, Einheit 3</small><b>Im Café bestellen</b></div><i>≡</i></div>'
          + '<span class="@@st ok" style="left:160px;top:220px">✓</span><span class="@@go">Start</span>'
          + '<span class="@@st ok now" style="left:150px;top:340px">★</span><span class="@@st" style="left:94px;top:446px">★</span>'
          + '<span class="@@st" style="left:70px;top:540px;border-radius:14px">▣</span><span class="@@st" style="left:110px;top:636px">★</span>'
          + '<span class="@@st" style="left:200px;top:700px">★</span>' + duotabs("home")},

 {"name": "Runde oben, Merktreppe, Foto-Szenen", "marke": "empfehlung",
  "text": "Oben die Tagesrunde in einem Tipp (14 Karten, ca. 4 Min.), darunter die Merktreppe: fünf Stufen 1–3–7–14–30 Tage steigen nach rechts an, auf jeder Stufe ein Band mit der Wortzahl – oben angekommen sitzt das Wort, dann die eigenen Foto-Szenen mit Wort-Etiketten und der Reise-Streifen bis Bologna. Serie als 7 Striche mit freiem Tag.",
  "css": BASIS + TABS + FACH_CSS + ".@@w{padding:6px 20px 0}.@@hd{display:flex;justify-content:space-between;align-items:flex-end;margin-bottom:14px}"
         ".@@sr{text-align:right}.@@sr b{font:800 26px/1 var(--font-mono)}.@@ti{display:flex;gap:3px;margin-top:4px}.@@ti i{width:9px;height:16px;border:var(--bw) solid var(--line);background:var(--fg)}.@@ti i.f{background:var(--c2)}.@@ti i.o{background:none}"
         ".@@rd{background:var(--card);border:var(--bw) solid var(--line);border-top:5px solid var(--ac2);padding:12px 14px 14px;margin-bottom:16px}"
         ".@@rd p{font:400 14px var(--font);color:var(--mute);margin:6px 0 12px}"
         ".@@sz{display:flex;gap:8px;margin:8px 0 14px}.@@sz>div{position:relative;border:var(--bw) solid var(--line);overflow:hidden;height:104px}"
         ".@@tg{position:absolute;white-space:nowrap;background:var(--ac);color:var(--onac);font:400 15px var(--font-mono);letter-spacing:.06em;text-transform:uppercase;padding:2px 9px;clip-path:polygon(5px 0,100% 0,calc(100% - 5px) 100%,0 100%)}"
         ".@@cp{position:absolute;left:0;right:0;bottom:0;background:var(--card);border-top:var(--bw) solid var(--line);font:700 12px var(--font);padding:3px 6px}"
         ".@@ts{display:flex;border:var(--bw) dashed var(--line);font:700 13px var(--font-mono);align-items:center}.@@ts b{background:var(--fg);color:var(--bg);padding:9px 10px}.@@ts span{padding:0 10px}",
  "body": SB + '<div class="@@w"><div class="@@hd"><div><div class="@@lb">Mo 14.12. · Italienisch</div><div class="@@h2" style="margin-top:4px">Wortfang</div></div>'
          '<div class="@@sr"><b>12</b> <span class="@@lb">Tage</span><div class="@@ti"><i></i><i></i><i></i><i></i><i></i><i class="f"></i><i class="o"></i></div></div></div>'
          '<div class="@@rd"><div class="@@lb">Tagesrunde</div><div class="@@h1" style="margin-top:4px">14 Karten fällig</div>'
          '<p>aus „Meine Küche“ und „Bar Centrale“ · ca. 4 Min. · ohne Strafpunkte</p><div class="@@bt">Runde starten</div></div>'
          '<div class="@@lb" style="margin-bottom:6px">Merktreppe · 131 Wörter</div>' + faecher(140) +
          '<div class="@@lb" style="margin-top:14px">Eigene Szenen</div><div class="@@sz"><div style="flex:1.5">' + kueche(104)
          + '<span class="@@tg" style="left:30px;top:24px">la tazza</span><span class="@@tg" style="left:96px;top:58px">il cucchiaio</span><span class="@@cp">Meine Küche · 8</span></div>'
          '<div style="flex:1">' + bar(104) + '<span class="@@tg" style="left:20px;top:40px">il cornetto</span><span class="@@cp">Bar Centrale · 6</span></div></div>'
          '<div class="@@ts"><b>BOLOGNA</b><span>12.04.2027 · noch 119 Tage</span></div></div>' + tabs("heute")},

 {"name": "Abfahrtstafel", "marke": "",
  "text": "Der Tag als Abfahrtstafel: oben die nächste „Abfahrt“ (Tagesrunde jetzt), darunter weitere Zeilen mit Uhrzeit (Wiederholung abends, Reise-Szenen, morgen). Rechts groß die Serie. Ein Tipp auf die gelbe Zeile startet.",
  "css": BASIS + TABS + ".@@w{padding:8px 18px}.@@row{display:grid;grid-template-columns:62px 1fr auto;gap:10px;align-items:center;padding:12px 10px;border-bottom:var(--bw) solid var(--line);background:var(--card)}"
         ".@@row b{font:700 20px var(--font-mono)}.@@row span{font:700 17px var(--font-head);text-transform:uppercase;letter-spacing:.03em}.@@row small{display:block;font:400 13px var(--font);color:var(--mute);text-transform:none;letter-spacing:0}"
         ".@@row.on{background:var(--ac);color:var(--onac)}.@@row.on small{color:var(--onac)}.@@big{display:flex;justify-content:space-between;align-items:flex-end;margin:8px 0 18px}"
         ".@@num{font:800 72px/0.9 var(--font-head)}",
  "body": SB + '<div class="@@w"><div class="@@big"><div><div class="@@lb">Heute · Montag</div><div class="@@h1" style="margin-top:6px">Deine<br>Abfahrten</div></div>'
          '<div style="text-align:right"><div class="@@num">12</div><div class="@@lb">Tage Serie · 1 freier Tag</div></div></div>'
          '<div style="border:var(--bw) solid var(--line)"><div class="@@row on"><b>JETZT</b><span>Tagesrunde<small>14 Karten · 4 Min.</small></span><b>▶</b></div>'
          '<div class="@@row"><b>19:30</b><span>Küche wiederholen<small>Meine Küche · 3 Wörter</small></span><b>›</b></div>'
          '<div class="@@row"><b>BO</b><span>Reise Bologna<small>12.04.2027 · noch 119 Tage</small></span><b>›</b></div>'
          '<div class="@@row"><b>DI</b><span>Morgen<small>9 Karten aus Stufe 3</small></span><b>›</b></div></div>'
          '<div class="@@lb" style="margin:18px 0 8px">Zuletzt gefangen</div><div style="display:flex;gap:8px">'
          '<div style="flex:1;border:var(--bw) solid var(--line);height:120px;overflow:hidden">' + kueche(120) + '</div><div style="flex:1;border:var(--bw) solid var(--line);height:120px;overflow:hidden">' + bar(120) + '</div></div></div>' + tabs("heute")},

 {"name": "Foto zuerst", "marke": "",
  "text": "Die jüngste eigene Szene füllt die obere Hälfte, die Wörter hängen als Etiketten an den Dingen. Darunter die Tagesrunde als breiter Knopf und eine Zeile mit Serie und Reise.",
  "css": BASIS + TABS + ".@@ph{position:relative;height:380px;border-bottom:var(--bw) solid var(--line);overflow:hidden}"
         ".@@tg{position:absolute;background:var(--card);color:var(--fg);border:var(--bw) solid var(--line);font:700 14px var(--font-mono);padding:3px 7px}"
         ".@@tg:before{content:'';position:absolute;left:-7px;top:9px;width:6px;height:6px;background:var(--line)}"
         ".@@cap{position:absolute;left:16px;bottom:14px;background:var(--fg);color:var(--bg);padding:6px 10px;font:700 15px var(--font-head)}"
         ".@@w{padding:18px 20px}.@@ln{display:flex;justify-content:space-between;border-top:var(--bw) solid var(--line);padding:12px 0;font:600 15px var(--font)}",
  "body": SB + '<div class="@@ph">' + kueche(380) + '<span class="@@tg" style="left:60px;top:150px">la tazza</span><span class="@@tg" style="left:200px;top:180px">il cucchiaio</span>'
          '<span class="@@tg" style="left:270px;top:120px">il barattolo</span><span class="@@tg" style="left:250px;top:26px">la finestra</span><span class="@@cap">Meine Küche · 3 heute fällig</span></div>'
          '<div class="@@w"><div class="@@lb">Tagesrunde · 14 Karten · 4 Min.</div><div class="@@bt" style="margin:10px 0 16px">Runde starten</div>'
          '<div class="@@ln"><span>Serie</span><b>12 Tage · 1 freier Tag übrig</b></div><div class="@@ln"><span>Reise Bologna</span><b>12.04.2027 · 119 Tage</b></div></div>' + tabs("heute")},

 {"name": "Wochenzettel", "marke": "",
  "text": "Die Woche als sieben Spalten, jede mit dem Kartenstapel des Tages; heute hervorgehoben, Sonntag als freier Tag. Darunter Szenen als Textliste und unten breit „Runde starten“.",
  "css": BASIS + TABS + ".@@w{padding:8px 20px}.@@wk{display:flex;gap:5px;align-items:flex-end;height:200px;border-bottom:var(--bw) solid var(--line);margin:14px 0 6px}"
         ".@@wk div{flex:1;display:flex;flex-direction:column;justify-content:flex-end;align-items:stretch}"
         ".@@wk s{display:block;border:var(--bw) solid var(--line);background:repeating-linear-gradient(var(--c4) 0 6px,var(--line) 6px 7px)}"
         ".@@wk .t s{background:repeating-linear-gradient(var(--ac) 0 6px,var(--line) 6px 7px)}.@@wk em{font:700 13px var(--font-mono);font-style:normal;text-align:center}"
         ".@@dy{display:flex;gap:5px}.@@dy b{flex:1;text-align:center;font:700 12px var(--font-mono)}"
         ".@@li{border-top:var(--bw) solid var(--line);padding:10px 0;display:flex;justify-content:space-between;font:600 15px var(--font)}",
  "body": SB + '<div class="@@w"><div class="@@lb">KW 51 · Italienisch</div><div class="@@h1" style="margin-top:6px">Diese Woche<br>62 Karten</div>'
          '<div class="@@wk"><div><em>12</em><s style="height:60px"></s></div><div class="t"><em>14</em><s style="height:70px"></s></div><div><em>9</em><s style="height:45px"></s></div>'
          '<div><em>11</em><s style="height:55px"></s></div><div><em>8</em><s style="height:40px"></s></div><div><em>8</em><s style="height:40px"></s></div><div><em>frei</em><s style="height:0;border:0"></s></div></div>'
          '<div class="@@dy"><b>So</b><b>MO</b><b>Di</b><b>Mi</b><b>Do</b><b>Fr</b><b>Sa</b></div>'
          '<div class="@@lb" style="margin:18px 0 4px">Szenen mit fälligen Wörtern</div><div class="@@li"><span>Meine Küche</span><b>3</b></div>'
          '<div class="@@li"><span>Bar Centrale, Bologna</span><b>6</b></div><div class="@@li"><span>Startpaket: Bahnhof</span><b>5</b></div>'
          '<div class="@@bt" style="margin-top:14px">Runde starten · 14 Karten</div></div>' + tabs("heute")},
]}

# ---------------- 2 TAGESRUNDE ----------------
TOPX = '<div style="display:flex;align-items:center;gap:12px;padding:6px 18px 10px">' + svg("x") + '{mid}</div>'
S["runde"] = {"titel": "Tagesrunde (eine Aufgabe)", "varianten": [
 {"name": "So macht es der Marktführer (Duolingo): Satz übersetzen", "marke": "marktfuehrer",
  "text": "Nachzeichnung: Schließen-X, durchgehender Fortschrittsbalken und Energie oben; Auftrag „Übersetze diesen Satz“; Sprechblase mit dem Satz (Figur weggelassen); Antwortlinien; Wortkacheln mit Unterkante; großer Knopf „Überprüfen“ unten.",
  "css": DUO_CSS + ".@@pb{flex:1;height:16px;border-radius:8px;background:var(--rule);overflow:hidden}.@@pb i{display:block;height:100%;width:42%;background:var(--c1);border-radius:8px}"
         ".@@q{font:800 24px var(--font-head);padding:18px 20px}.@@bu{margin:0 20px 0 96px;border:2px solid var(--rule);border-radius:14px;padding:14px;font:600 17px var(--font);position:relative}"
         ".@@fig{position:absolute;left:20px;top:150px;width:64px;height:84px;border:2px dashed var(--rule);border-radius:12px}"
         ".@@al{margin:40px 20px 0;border-bottom:2px solid var(--rule);height:54px}.@@ti{display:flex;flex-wrap:wrap;gap:8px;justify-content:center;padding:40px 22px}"
         ".@@ti span{border:2px solid var(--rule);border-radius:12px;padding:10px 14px;font:600 17px var(--font);box-shadow:0 3px 0 var(--rule)}",
  "body": SB + TOPX.replace("{mid}", '<div class="@@pb"><i></i></div><span style="color:var(--ac);font:800 16px var(--font-head)">⚡24</span>')
          + '<div class="@@q">Übersetze diesen Satz</div><div class="@@fig"></div><div class="@@bu">Il cucchiaio è nel cassetto.</div>'
          '<div class="@@al"></div><div class="@@al" style="margin-top:0"></div><div class="@@ti"><span>Schublade</span><span>der</span><span>Tasse</span><span>Löffel</span>'
          '<span>ist</span><span>in</span><span>auf</span><span>der</span><span>Tisch</span></div>'
          '<div class="@@d3" style="position:absolute;left:20px;right:20px;bottom:40px;background:var(--rule);color:var(--mute);box-shadow:none">Überprüfen</div>'},

 {"name": "Karte aus der eigenen Küche", "marke": "empfehlung",
  "text": "Der Ausschnitt aus dem eigenen Foto und einer Markierung am Gegenstand; drei Antwort-Streifen mit Artikel in eigener Spalte; Anhören-Knopf; Zähler „5/14“ und eine Bandleiste mit 14 Feldern. Fehler verschieben die Karte nur auf morgen.",
  "css": BASIS + ".@@w{padding:0 20px}.@@cn{font:700 16px var(--font-mono)}.@@stk{display:flex;gap:2px;flex:1}.@@stk i{flex:1;height:10px;border:var(--bw) solid var(--line);background:var(--c1)}.@@stk i.d{background:var(--fg)}"
         ".@@kc{background:var(--card);border:var(--bw) solid var(--line);border-top:5px solid var(--ac2);margin-top:6px}"
         ".@@im{position:relative;height:190px;border-bottom:var(--bw) solid var(--line);overflow:hidden}.@@pin{position:absolute;left:70px;top:70px;width:66px;height:66px;border:3px solid var(--ac2)}"
         ".@@kq{padding:12px 14px 14px}"
         ".@@an{display:grid;grid-template-columns:56px 1fr 40px;align-items:center;border:var(--bw) solid var(--line);background:var(--card);margin-top:8px;height:56px}"
         ".@@an i{font:700 15px var(--font-mono);font-style:normal;text-align:center;border-right:var(--bw) solid var(--line);height:100%;display:flex;align-items:center;justify-content:center}"
         ".@@an b{font:800 21px var(--font-mono);padding-left:12px}.@@an.on{background:var(--ac);box-shadow:inset 0 0 0 2px var(--line)}"
         ".@@ft{position:absolute;left:20px;right:20px;bottom:34px}",
  "body": SB + TOPX.replace("{mid}", '<span class="@@cn">5/14</span><div class="@@stk">' + '<i class="d"></i>' * 4 + '<i></i>' * 10 + '</div>')
          + '<div class="@@w"><div class="@@kc"><div class="@@im">' + kueche(190) + '<span class="@@pin"></span></div>'
          '<div class="@@kq"><div class="@@lb">Bild → Wort · Meine Küche</div><div class="@@h2" style="margin-top:4px">Wie heißt das auf Italienisch?</div></div></div>'
          '<div class="@@an on"><i>la</i><b>tazza</b>' + svg("laut") + '</div><div class="@@an"><i>il</i><b>bicchiere</b>' + svg("laut") + '</div>'
          '<div class="@@an"><i>la</i><b>ciotola</b>' + svg("laut") + '</div>'
          '<div class="@@ft"><div class="@@bt">Prüfen</div><p style="font:400 13px var(--font);color:var(--mute);margin-top:10px;text-align:center">Daneben? Kein Abzug – die Karte kommt morgen wieder.</p></div></div>'},

 {"name": "Satz aus Prägeband legen", "marke": "",
  "text": "Satz legen mit Wort-Streifen wie geprägte Etiketten: oben der deutsche Satz, darunter die Leiste, in die die Streifen gezogen werden; unten die übrigen Streifen und der Prüfen-Knopf. Zähler als Zahl.",
  "css": BASIS + ".@@w{padding:10px 20px}.@@de{font:600 22px/1.3 var(--font);margin:6px 0 20px}"
         ".@@rl{min-height:70px;border-bottom:3px solid var(--line);display:flex;gap:8px;align-items:center;flex-wrap:wrap}"
         ".@@tp{display:inline-block;background:var(--card);color:var(--fg);border:var(--bw) solid var(--line);font:700 22px var(--font-mono);padding:8px 16px;letter-spacing:.06em;clip-path:polygon(8px 0,100% 0,calc(100% - 8px) 100%,0 100%)}"
         ".@@tp.f{background:var(--ac);color:var(--onac)}.@@pool{display:flex;flex-wrap:wrap;gap:10px;margin-top:40px}",
  "body": SB + TOPX.replace("{mid}", '<span class="@@lb" style="flex:1">Satz legen</span><b style="font:700 16px var(--font-mono)">5 / 14</b>')
          + '<div class="@@w"><div class="@@lb">Auf Italienisch</div><div class="@@de">Ich nehme die Tasse aus dem Schrank.</div>'
          '<div class="@@rl"><span class="@@tp f">PRENDO</span><span class="@@tp f">LA</span><span class="@@tp f">TAZZA</span></div><div class="@@rl"></div>'
          '<div class="@@pool"><span class="@@tp">DALL’</span><span class="@@tp">ARMADIO</span><span class="@@tp">IL</span><span class="@@tp">BICCHIERE</span><span class="@@tp">SUL</span></div>'
          '<div class="@@bt" style="position:absolute;left:20px;right:20px;bottom:40px">Prüfen</div></div>'},

 {"name": "Karte umdrehen", "marke": "",
  "text": "Klassische Lernkarte: vorn das Wort, umgedreht Übersetzung und Beispielsatz. Zwei breite Knöpfe nebeneinander sagen, wann die Karte wiederkommt (morgen oder in 7 Tagen) – der Plan wird sichtbar.",
  "css": BASIS + ".@@w{padding:10px 20px}.@@cd{border:var(--bw) solid var(--line);background:var(--card);height:430px;display:flex;flex-direction:column}"
         ".@@fr{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;border-bottom:var(--bw) dashed var(--line)}"
         ".@@wd{font:800 46px var(--font-mono)}.@@bk{flex:1;padding:18px}.@@two{position:absolute;left:20px;right:20px;bottom:40px;display:flex;gap:10px}"
         ".@@two div{flex:1;border:var(--bw) solid var(--line);border-radius:var(--radius);padding:10px;text-align:center;font:800 17px var(--font-head)}.@@two small{display:block;font:400 13px var(--font)}",
  "body": SB + TOPX.replace("{mid}", '<span class="@@lb" style="flex:1">Karte 5 von 14 · Stufe 3</span>')
          + '<div class="@@w"><div class="@@cd"><div class="@@fr"><span class="@@lb">Italienisch</span><span class="@@wd">la tazza</span>' + svg("laut") + '</div>'
          '<div class="@@bk"><div class="@@lb">Deutsch</div><div class="@@h2">die Tasse · Mz. le tazze</div><p style="font:italic 400 17px var(--font);margin-top:12px">„Bevo il caffè nella tazza blu.“</p>'
          '<p style="font:400 14px var(--font);color:var(--mute);margin-top:4px">Ich trinke den Kaffee aus der blauen Tasse.</p></div></div></div>'
          '<div class="@@two"><div>Nochmal<small>kommt morgen</small></div><div style="background:var(--ac);color:var(--onac)">Gewusst<small>in 7 Tagen</small></div></div>'},

 {"name": "Hören und Lücke", "marke": "",
  "text": "Hören-Aufgabe: großer Abspielknopf oben, darunter ein Satz aus der eigenen Bar-Szene mit Lücke; vier Wörter als schmale Liste, keine Kacheln. Fortschritt als Zahl in der Ecke.",
  "css": BASIS + ".@@w{padding:10px 20px}.@@pl{display:flex;align-items:center;gap:14px;border:var(--bw) solid var(--line);background:var(--ac);color:var(--onac);padding:16px;margin:10px 0 26px}"
         ".@@pl svg{width:40px;height:40px}.@@se{font:600 26px/1.35 var(--font)}.@@gap{display:inline-block;width:110px;border-bottom:3px solid var(--line)}"
         ".@@op{border-top:var(--bw) solid var(--line);padding:14px 4px;font:700 20px var(--font-mono);display:flex;justify-content:space-between}",
  "body": SB + TOPX.replace("{mid}", '<span class="@@lb" style="flex:1">Hören · Bar Centrale</span><b style="font:700 16px var(--font-mono)">5/14</b>')
          + '<div class="@@w"><div class="@@pl">' + svg("laut") + '<div><b style="font:800 18px var(--font-head)">Anhören</b><div style="font:400 13px var(--font)">langsam · normal</div></div></div>'
          '<div class="@@se">Un <span class="@@gap"></span> e un cappuccino, per favore.</div><div style="margin-top:30px">'
          '<div class="@@op"><span>cornetto</span><span>A</span></div><div class="@@op"><span>cucchiaio</span><span>B</span></div><div class="@@op"><span>bicchiere</span><span>C</span></div><div class="@@op" style="border-bottom:var(--bw) solid var(--line)"><span>tazza</span><span>D</span></div></div>'
          '<div class="@@bt" style="position:absolute;left:20px;right:20px;bottom:40px">Prüfen</div></div>'},
]}
