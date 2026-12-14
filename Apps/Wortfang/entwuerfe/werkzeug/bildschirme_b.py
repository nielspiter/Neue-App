from bausteine import *
from bildschirme_a import FACH_CSS, faecher

S = {}
PRF = ".@@pf{display:inline-block;border:2px solid var(--ac2);color:var(--ac2);font:700 11px var(--font-mono);text-transform:uppercase;letter-spacing:.06em;padding:1px 5px;transform:rotate(-3deg)}"

# ---------------- 3 FANGEN ----------------
S["fangen"] = {"titel": "Fangen (Ergebnis nach dem Foto)", "varianten": [
 {"name": "So macht es der Marktführer (Duolingo): Neue-Wörter-Liste", "marke": "marktfuehrer",
  "text": "Der Marktführer hat keine Foto-Erkennung; nachgezeichnet ist, wie er neue Wörter zeigt: großer zentrierter Titel, runde Wortkarten untereinander mit rundem Lautsprecher-Knopf, großer Weiter-Knopf unten, kein Menü.",
  "css": DUO_CSS + ".@@t{font:800 28px var(--font-head);text-align:center;padding:30px 20px 6px}.@@s{text-align:center;color:var(--mute);font:600 15px var(--font);margin-bottom:22px}"
         ".@@c{display:flex;align-items:center;gap:14px;margin:0 20px 12px;border:2px solid var(--rule);border-radius:16px;padding:14px;box-shadow:0 3px 0 var(--rule)}"
         ".@@c i{width:44px;height:44px;border-radius:50%;background:var(--c4);display:flex;align-items:center;justify-content:center;color:var(--fg)}.@@c b{font:800 19px var(--font-head);display:block}",
  "body": SB + '<div class="@@t">Neue Wörter!</div><div class="@@s">Lerne diese 5 Wörter</div>'
          + "".join(f'<div class="@@c"><i>{svg("laut")}</i><div><b>{a}</b>{b}</div></div>' for a, b in
                    [("la tazza", "die Tasse"), ("il cucchiaio", "der Löffel"), ("il piattino", "die Untertasse"), ("il barattolo", "das Glas, die Dose"), ("la finestra", "das Fenster")])
          + '<div class="@@d3" style="position:absolute;left:20px;right:20px;bottom:40px">Weiter</div>'},

 {"name": "Nummern am Foto + Karteiliste", "marke": "empfehlung",
  "text": "Oben das eigene Foto mit nummerierten Markierungen an den Dingen; darunter je Wort eine Zeile wie auf einer Karteikarte: Artikel und Wort groß, Übersetzung, Beispielsatz, Sicherheit als Wort; unsichere Wörter mit Stempel „bitte prüfen“ und Stift. Unten Szenen-Name und breiter Knopf „Als Szene sichern“ – Foto bis Szene in 3 Tipps.",
  "css": BASIS + PRF + ".@@im{position:relative;height:214px;border-bottom:var(--bw) solid var(--line);overflow:hidden}"
         ".@@n{position:absolute;width:26px;height:26px;background:var(--ac);color:var(--onac);border:var(--bw) solid var(--line);font:700 14px/23px var(--font-mono);text-align:center}"
         ".@@hd{display:flex;justify-content:space-between;align-items:baseline;padding:10px 16px 4px}"
         ".@@ls{margin:0 12px;background:var(--card);border:var(--bw) solid var(--line);border-top:5px solid var(--ac2)}"
         ".@@ro{display:grid;grid-template-columns:28px 1fr auto;gap:2px 8px;padding:7px 10px;border-bottom:1px solid var(--rule)}"
         ".@@ro>i{font:700 14px var(--font-mono);font-style:normal;color:var(--mute)}.@@ro b{font:800 18px var(--font-mono)}.@@ro b small{font:400 14px var(--font);color:var(--mute)}"
         ".@@ro p{grid-column:2/4;font:italic 400 13px var(--font);color:var(--mute)}.@@ro em{font:700 11px var(--font-mono);font-style:normal;text-transform:uppercase;align-self:center}"
         ".@@ft{margin:14px 12px 0}.@@nm{display:flex;justify-content:space-between;align-items:center;border:var(--bw) solid var(--line);background:var(--card);padding:8px 10px;margin-bottom:8px;font:700 15px var(--font)}",
  "body": SB + '<div class="@@im">' + kueche(214) + '<span class="@@n" style="left:70px;top:96px">1</span><span class="@@n" style="left:190px;top:104px">2</span>'
          '<span class="@@n" style="left:80px;top:150px">3</span><span class="@@n" style="left:290px;top:120px">4</span><span class="@@n" style="left:40px;top:54px">5</span></div>'
          '<div class="@@hd"><span class="@@h2">5 Wörter gefangen</span><span class="@@lb">Italienisch</span></div><div class="@@ls">'
          '<div class="@@ro"><i>1</i><b>la tazza <small>die Tasse</small></b><em>sicher</em><p>Bevo il caffè nella tazza blu.</p></div>'
          '<div class="@@ro"><i>2</i><b>il cucchiaio <small>der Löffel</small></b><em>sicher</em><p>Il cucchiaio è nel cassetto.</p></div>'
          '<div class="@@ro"><i>3</i><b>il piattino <small>die Untertasse</small></b><em>ziemlich</em><p>Metti la tazza sul piattino.</p></div>'
          '<div class="@@ro"><i>4</i><b>il barattolo <small>das Glas</small></b><span class="@@pf">bitte prüfen</span><p>Vorschlag – auch „la scatola“ möglich.</p></div>'
          '<div class="@@ro" style="border:0"><i>5</i><b>lo scaffale <small>das Regal</small></b><span class="@@pf">bitte prüfen</span><p>Tippen, um zu ändern oder zu löschen.</p></div></div>'
          '<div class="@@ft"><div class="@@nm"><span><span class="@@lb">Szene </span>Meine Küche</span>' + svg("stift") + '</div><div class="@@bt">Als Szene sichern · 5 Wörter</div></div>'},

 {"name": "Etiketten am Bild", "marke": "",
  "text": "Das Foto bleibt groß; jedes erkannte Ding bekommt ein Etikett mit Artikel und Wort direkt am Gegenstand, unsichere Etiketten gestrichelt. Unten eine schmale Leiste mit Name und Sichern-Knopf; Antippen eines Etiketts öffnet Beispielsatz.",
  "css": BASIS + ".@@im{position:relative;height:560px;overflow:hidden;border-bottom:var(--bw) solid var(--line)}"
         ".@@tg{position:absolute;white-space:nowrap;background:var(--card);border:var(--bw) solid var(--line);padding:4px 8px;font:700 15px var(--font-mono)}"
         ".@@tg small{display:block;font:400 11px var(--font);color:var(--mute)}.@@tg.u{border-style:dashed}"
         ".@@bar{padding:14px 18px}.@@inf{position:absolute;left:12px;top:12px;background:var(--fg);color:var(--bg);font:700 13px var(--font-mono);padding:4px 8px}",
  "body": SB + '<div class="@@im">' + kueche(560) + '<span class="@@inf">5 WÖRTER · 2 UNSICHER</span>'
          '<span class="@@tg" style="left:30px;top:250px">la tazza<small>die Tasse · sicher</small></span><span class="@@tg" style="left:180px;top:330px">il cucchiaio<small>der Löffel · sicher</small></span>'
          '<span class="@@tg" style="left:40px;top:390px">il piattino<small>Untertasse · ziemlich</small></span><span class="@@tg u" style="left:230px;top:180px">il barattolo?<small>bitte prüfen</small></span>'
          '<span class="@@tg u" style="left:200px;top:60px">lo scaffale?<small>bitte prüfen</small></span></div>'
          '<div class="@@bar"><div class="@@lb">Szene</div><div style="display:flex;gap:10px;align-items:center;margin-top:6px"><div class="@@h2" style="flex:1">Meine Küche</div><div class="@@bt" style="padding:0 18px">Sichern</div></div></div>'},

 {"name": "Text-Foto: Speisekarte Zeile für Zeile", "marke": "",
  "text": "Für Text-Fotos (Speisekarte, Schild): Zeile für Zeile Original und Übersetzung untereinander, rechts ein Kästchen „merken“. Oben ein schmaler Streifen vom Foto. Unten „5 Wörter merken“ als Szene „Bar Centrale“.",
  "css": BASIS + ".@@im{height:120px;overflow:hidden;border-bottom:var(--bw) solid var(--line)}.@@w{padding:12px 18px}"
         ".@@ln{display:grid;grid-template-columns:1fr 30px;border-bottom:1px solid var(--rule);padding:9px 0}.@@ln b{font:800 17px var(--font-mono)}.@@ln p{font:400 14px var(--font);color:var(--mute)}"
         ".@@ck{width:26px;height:26px;border:var(--bw) solid var(--line);align-self:center;text-align:center;font:800 16px/23px var(--font)}.@@ck.on{background:var(--ac);color:var(--onac)}",
  "body": SB + '<div class="@@im">' + bar(120) + '</div><div class="@@w"><div class="@@lb">Text erkannt · Speisekarte · 6 Zeilen</div><div class="@@h2" style="margin:4px 0 8px">Bar Centrale, Bologna</div>'
          + "".join(f'<div class="@@ln"><div><b>{a}</b><p>{b}</p></div><span class="@@ck{" on" if c else ""}">{"✓" if c else ""}</span></div>' for a, b, c in
                    [("cornetto alla crema", "Hörnchen mit Vanillecreme", 1), ("spremuta d’arancia", "frisch gepresster Orangensaft", 1), ("tramezzino tonno", "Sandwich mit Thunfisch", 1),
                     ("caffè macchiato", "Espresso mit etwas Milchschaum", 0), ("acqua frizzante", "Mineralwasser mit Kohlensäure", 1), ("coperto 1,50 €", "Gedeck pro Person", 1)])
          + '<div class="@@bt" style="margin-top:14px">5 Wörter merken</div></div>'},

 {"name": "Wörterbuch-Einträge", "marke": "",
  "text": "Jedes erkannte Wort als Wörterbuch-Eintrag: Stichwort mit Artikel, Lautschrift, Mehrzahl, Beispielsatz; die Sicherheit als drei Striche. Kleines Foto oben rechts neben dem Szenen-Namen.",
  "css": BASIS + PRF + ".@@w{padding:8px 18px}.@@top{display:flex;gap:12px;align-items:center;border-bottom:var(--bw) solid var(--line);padding-bottom:12px}"
         ".@@th{width:96px;height:64px;overflow:hidden;border:var(--bw) solid var(--line)}"
         ".@@e{padding:10px 0;border-bottom:1px solid var(--rule)}.@@e b{font:800 19px var(--font-mono)}.@@e span{font:400 14px var(--font);color:var(--mute)}"
         ".@@e p{font:italic 400 14px var(--font);margin-top:2px}.@@sg{display:inline-flex;gap:2px;margin-left:6px}.@@sg i{width:12px;height:6px;background:var(--fg)}.@@sg i.o{background:var(--rule)}",
  "body": SB + '<div class="@@w"><div class="@@top"><div class="@@th">' + kueche(64) + '</div><div><div class="@@lb">Neue Szene · 5 Wörter</div><div class="@@h2">Meine Küche</div></div></div>'
          + "".join(f'<div class="@@e"><b>{a}</b> <span>{l} · {m}</span><span class="@@sg">{s}</span>{x}<p>{p}</p></div>' for a, l, m, s, x, p in [
              ("la tazza", "[ˈtattsa]", "Mz. le tazze", "<i></i><i></i><i></i>", "", "Bevo il caffè nella tazza blu. – Ich trinke …"),
              ("il cucchiaio", "[kukˈkjaːjo]", "Mz. i cucchiai", "<i></i><i></i><i></i>", "", "Il cucchiaio è nel cassetto."),
              ("il piattino", "[pjatˈtiːno]", "Mz. i piattini", "<i></i><i></i><i class=o></i>", "", "Metti la tazza sul piattino."),
              ("il barattolo", "[baˈrattolo]", "Mz. i barattoli", "<i></i><i class=o></i><i class=o></i>", ' <span class="@@pf">bitte prüfen</span>', "Il barattolo del caffè è vuoto."),
              ("lo scaffale", "[skafˈfaːle]", "Mz. gli scaffali", "<i></i><i class=o></i><i class=o></i>", ' <span class="@@pf">bitte prüfen</span>', "Lo scaffale è sopra il lavello.")])
          + '<div class="@@bt" style="margin-top:14px">Als Szene sichern</div></div>'},
]}

# ---------------- 4 SZENEN ----------------
S["szenen"] = {"titel": "Szenen (eigene + Startpaket)", "varianten": [
 {"name": "So macht es der Marktführer (Duolingo): Abschnitte-Übersicht", "marke": "marktfuehrer",
  "text": "Nachzeichnung der Kurs-Übersicht: Kopfzeile mit Flagge/Serie/Edelsteinen/Energie, große runde Abschnitts-Karten untereinander mit Niveau, Fortschrittsbalken und Weiter-Knopf; gesperrte Abschnitte grau mit Schloss.",
  "css": DUO_CSS + ".@@c{margin:14px 16px 0;border:2px solid var(--rule);border-radius:16px;padding:16px;box-shadow:0 3px 0 var(--rule)}"
         ".@@c small{font:800 13px var(--font-head);color:var(--mute);text-transform:uppercase}.@@c b{display:block;font:800 21px var(--font-head);margin:2px 0 10px}"
         ".@@pb{height:14px;border-radius:7px;background:var(--rule);overflow:hidden;margin-bottom:12px}.@@pb i{display:block;height:100%;background:var(--c1);border-radius:7px}",
  "body": SB + DUOHEAD + '<div class="@@c"><small>Abschnitt 1 · A1</small><b>Grundlagen</b><div class="@@pb"><i style="width:100%"></i></div><div class="@@d3" style="height:44px">Wiederholen</div></div>'
          '<div class="@@c"><small>Abschnitt 2 · A1</small><b>Alltag und Café</b><div class="@@pb"><i style="width:38%"></i></div><div class="@@d3" style="height:44px">Weiter</div></div>'
          '<div class="@@c" style="opacity:.55"><small>Abschnitt 3 · A2 · gesperrt</small><b>Reisen und Unterwegs</b><div class="@@pb"><i style="width:0"></i></div><div class="@@d3" style="height:44px;background:var(--rule);color:var(--mute)">Überspringen?</div></div>'
          + duotabs("ueben")},

 {"name": "Registerkarten + Szenen-Liste", "marke": "empfehlung",
  "text": "Reiter wie im Karteikasten: „Meine 6“, „Startpaket 12“, „Reise Bologna“. Jede Szene als Zeile mit Foto-Ausschnitt, Name, Wortzahl, fällig heute und Datum; rechts ein Mini-Stapel. Das Startpaket als schlichte zweispaltige Textliste.",
  "css": BASIS + TABS + ".@@w{padding:6px 16px}.@@rg{display:flex;gap:4px;margin:12px 0 0}.@@rg span{border:var(--bw) solid var(--line);border-bottom:0;padding:7px 10px;font:700 13px var(--font-mono);background:var(--card);color:var(--mute)}"
         ".@@rg span.on{background:var(--ac);color:var(--onac);padding-top:10px;margin-top:-3px}"
         ".@@bx{border:var(--bw) solid var(--line);background:var(--card)}.@@ro{display:grid;grid-template-columns:74px 1fr 30px;gap:10px;align-items:center;padding:8px;border-bottom:1px solid var(--rule)}"
         ".@@th{height:56px;overflow:hidden;border:var(--bw) solid var(--line)}.@@ro b{font:800 16px var(--font)}.@@ro p{font:700 12px var(--font-mono);color:var(--mute)}"
         ".@@mn{display:flex;flex-direction:column;gap:2px}.@@mn i{height:5px;border:1px solid var(--line);background:var(--c1)}"
         ".@@sp{display:grid;grid-template-columns:1fr 1fr;column-gap:16px;margin-top:6px}.@@sp span{border-bottom:1px solid var(--line);padding:6px 0;font:600 14px var(--font);display:flex;justify-content:space-between}",
  "body": SB + '<div class="@@w"><div class="@@h1">Szenen</div><div class="@@rg"><span class="on">Meine · 6</span><span>Startpaket · 12</span><span>Reise</span></div><div class="@@bx">'
          + "".join(f'<div class="@@ro"><div class="@@th">{ph}</div><div><b>{n}</b><p>{p}</p></div><div class="@@mn">{"<i></i>" * k}</div></div>' for ph, n, p, k in [
              (kueche(56), "Meine Küche", "8 Wörter · 3 fällig · 12.12.", 3), (bar(56), "Bar Centrale, Bologna", "6 Wörter · 6 fällig · Reise", 5),
              (kueche(56, ";filter:grayscale(.6)"), "Schreibtisch im Büro", "7 Wörter · 0 fällig · 09.12.", 0), (bar(56, ";transform:scaleX(-1)"), "Bäckerei Hauptstraße", "5 Wörter · 2 fällig · 05.12.", 2)])
          + '</div><div class="@@lb" style="margin-top:14px">Startpaket Italienisch · ohne Kamera</div><div class="@@sp">'
          + "".join(f'<span>{a}<b>{b}</b></span>' for a, b in [("Café", 9), ("Bahnhof", 10), ("Arzt", 8), ("Supermarkt", 12), ("Hotel", 9), ("Restaurant", 11)])
          + '</div></div>' + tabs("szenen")},

 {"name": "Kontaktbogen", "marke": "",
  "text": "Alle Szenen als Kontaktbogen in ungleichen Feldern: die meistgeübte groß, die anderen klein, darunter je Name und Wortzahl. Startpaket als letzte Reihe mit gestricheltem Rand.",
  "css": BASIS + TABS + ".@@w{padding:6px 16px}.@@g{display:grid;grid-template-columns:2fr 1fr;grid-auto-rows:120px;gap:8px;margin-top:12px}"
         ".@@g div{position:relative;border:var(--bw) solid var(--line);overflow:hidden}.@@g div.b{grid-row:span 2}"
         ".@@g p{position:absolute;left:0;bottom:0;background:var(--card);border-top:var(--bw) solid var(--line);border-right:var(--bw) solid var(--line);padding:3px 7px;font:700 13px var(--font)}"
         ".@@g div.d{border-style:dashed;display:flex;align-items:center;justify-content:center;font:700 14px var(--font-mono);text-align:center}",
  "body": SB + '<div class="@@w"><div class="@@h1">Szenen</div><div class="@@lb" style="margin-top:4px">6 eigene · 12 im Startpaket</div><div class="@@g">'
          '<div class="b">' + kueche(248) + '<p>Meine Küche · 8</p></div><div>' + bar(120) + '<p>Bar Centrale · 6</p></div><div>' + kueche(120, ";filter:grayscale(.6)") + '<p>Büro · 7</p></div>'
          '<div>' + bar(120, ";transform:scaleX(-1)") + '<p>Bäckerei · 5</p></div><div class="d">+ 12 Startpaket-Szenen<br>Café, Bahnhof, Arzt …</div></div></div>' + tabs("szenen")},

 {"name": "Nach Orten gruppiert", "marke": "",
  "text": "Szenen nach Orten: Zuhause, Unterwegs, Bologna (Reise). Jeder Ort als Überschrift mit Linie, darunter Textzeilen mit Wortzahl und kleinem Fälligkeits-Strich. Ohne Bilder, sehr dicht.",
  "css": BASIS + TABS + ".@@w{padding:6px 20px}.@@o{display:flex;justify-content:space-between;align-items:baseline;border-bottom:3px solid var(--line);margin-top:18px;padding-bottom:4px}"
         ".@@r2{display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid var(--rule);font:600 16px var(--font)}.@@r2 em{font:700 13px var(--font-mono);font-style:normal;color:var(--mute)}",
  "body": SB + '<div class="@@w"><div class="@@h1">Szenen</div>'
          + "".join(f'<div class="@@o"><span class="@@h2">{o}</span><span class="@@lb">{z}</span></div>' + "".join(f'<div class="@@r2"><span>{a}</span><em>{b}</em></div>' for a, b in rows)
                    for o, z, rows in [("Zuhause", "2 Szenen", [("Meine Küche", "8 W · 3 fällig"), ("Schreibtisch", "7 W")]),
                                       ("Unterwegs", "2 Szenen", [("Bäckerei Hauptstraße", "5 W · 2 fällig"), ("Bushaltestelle", "4 W")]),
                                       ("Bologna · 12.04.2027", "Reise", [("Bar Centrale", "6 W · 6 fällig"), ("Startpaket Bahnhof", "10 W"), ("Startpaket Hotel", "9 W")])])
          + '</div>' + tabs("szenen")},

 {"name": "Szenen als Abfahrten", "marke": "",
  "text": "Szenen wie Zeilen einer Abfahrtstafel: links die Zahl fälliger Wörter in einer Klappe, Mitte Name und Ort, rechts das letzte Übungsdatum. Das Startpaket als eigene Tafel darunter.",
  "css": BASIS + TABS + ".@@w{padding:6px 16px}.@@t{border:var(--bw) solid var(--line);background:var(--card);margin-top:10px}"
         ".@@ro{display:grid;grid-template-columns:52px 1fr auto;gap:12px;align-items:center;padding:10px;border-bottom:var(--bw) solid var(--line)}"
         ".@@kl{height:44px;background:var(--fg);color:var(--bg);font:800 24px/44px var(--font-mono);text-align:center;position:relative}.@@kl:after{content:'';position:absolute;left:0;right:0;top:21px;height:2px;background:var(--bg)}"
         ".@@ro b{font:800 17px var(--font-head);text-transform:uppercase}.@@ro p{font:400 13px var(--font);color:var(--mute)}.@@ro em{font:700 13px var(--font-mono);font-style:normal}",
  "body": SB + '<div class="@@w"><div class="@@h1">Szenen</div><div class="@@lb" style="margin-top:8px">Eigene · fällige Wörter</div><div class="@@t">'
          + "".join(f'<div class="@@ro"><span class="@@kl">{k}</span><div><b>{a}</b><p>{b}</p></div><em>{c}</em></div>' for k, a, b, c in [
              (6, "Bar Centrale", "Bologna · 6 Wörter", "Reise"), (3, "Meine Küche", "Zuhause · 8 Wörter", "12.12."), (2, "Bäckerei", "Hauptstraße · 5 Wörter", "05.12.")])
          + '</div><div class="@@lb" style="margin-top:16px">Startpaket · 12 Szenen</div><div class="@@t">'
          + "".join(f'<div class="@@ro"><span class="@@kl">{k}</span><div><b>{a}</b><p>{b}</p></div><em>›</em></div>' for k, a, b in [(9, "Café", "9 Wörter"), (10, "Bahnhof", "10 Wörter")])
          + '</div></div>' + tabs("szenen")},
]}

# ---------------- 5 WÖRTER ----------------
S["woerter"] = {"titel": "Wörter (Sammlung + Wiederholungsplan)", "varianten": [
 {"name": "So macht es der Marktführer (Duolingo): Üben-Reiter mit Wortliste", "marke": "marktfuehrer",
  "text": "Nachzeichnung des Üben-Reiters: Kopfzeile, große runde Karte „Persönliche Übung“ mit Knopf, darunter Zeile „Wörter“ mit Zahl, dann Wortliste mit rundem Lautsprecher je Zeile.",
  "css": DUO_CSS + ".@@c{margin:16px;border:2px solid var(--rule);border-radius:16px;padding:18px;box-shadow:0 3px 0 var(--rule)}.@@c b{display:block;font:800 22px var(--font-head);margin-bottom:6px}"
         ".@@r2{display:flex;align-items:center;gap:12px;padding:12px 20px;border-bottom:2px solid var(--rule)}.@@r2 i{width:38px;height:38px;border-radius:50%;background:var(--c4);display:flex;align-items:center;justify-content:center}"
         ".@@r2 b{font:800 17px var(--font-head);display:block}",
  "body": SB + DUOHEAD + '<div class="@@c"><b>Persönliche Übung</b><p style="color:var(--mute);margin-bottom:14px">Wiederhole deine Fehler und schwierige Wörter.</p><div class="@@d3">Los geht’s</div></div>'
          '<div class="@@r2" style="justify-content:space-between;font:800 18px var(--font-head)"><span>Wörter</span><span style="color:var(--mute)">131 ›</span></div>'
          + "".join(f'<div class="@@r2"><i>{svg("laut")}</i><div><b>{a}</b>{b}</div></div>' for a, b in [("la tazza", "die Tasse"), ("il cucchiaio", "der Löffel"), ("il cornetto", "das Hörnchen"), ("la finestra", "das Fenster")])
          + duotabs("ueben")},

 {"name": "Karteikasten-Fächer + Plan", "marke": "empfehlung",
  "text": "Das Fortschrittsbild: fünf Fächer 1–3–7–14–30 Tage, jedes mit seinem Kartenstapel in eigener Farbe und Zahl. Darunter eine Zeile „heute 14 · morgen 9 · diese Woche 41“, dann die Wortliste mit Fach und nächstem Termin; unsichere Wörter gestempelt.",
  "css": BASIS + TABS + FACH_CSS + PRF + ".@@w{padding:6px 16px}.@@pl{display:flex;border:var(--bw) solid var(--line);margin:12px 0 10px;background:var(--card)}"
         ".@@pl div{flex:1;padding:6px 8px;border-right:var(--bw) solid var(--line)}.@@pl div:last-child{border:0}.@@pl b{font:800 22px var(--font-head);display:block}"
         ".@@ro{display:grid;grid-template-columns:1fr auto;padding:7px 0;border-bottom:1px solid var(--line)}.@@ro b{font:800 16px var(--font-mono)}.@@ro span{font:400 13px var(--font);color:var(--mute)}"
         ".@@ro em{font:700 12px var(--font-mono);font-style:normal;text-align:right}",
  "body": SB + '<div class="@@w"><div style="display:flex;justify-content:space-between;align-items:baseline"><span class="@@h1">Wörter</span><span class="@@lb">131 im Kasten</span></div>'
          '<div style="margin-top:10px">' + faecher(190) + '</div>'
          '<div class="@@pl"><div><span class="@@lb">heute</span><b>14</b></div><div><span class="@@lb">morgen</span><b>9</b></div><div><span class="@@lb">diese Woche</span><b>41</b></div></div>'
          + "".join(f'<div class="@@ro"><div><b>{a}</b> <span>{b}</span></div><em>{c}</em></div>' for a, b, c in [
              ("la tazza", "die Tasse", "Fach 3 · 21.12."), ("il cornetto", "das Hörnchen", "Fach 1 · heute"), ("il cucchiaio", "der Löffel", "Fach 2 · 17.12."),
              ("il binario", "das Gleis", "Fach 5 · 13.01.")])
          + '<div class="@@ro"><div><b>il barattolo</b> <span class="@@pf">bitte prüfen</span></div><em>Fach 1 · heute</em></div></div>' + tabs("woerter")},

 {"name": "Fälligkeits-Streifen 30 Tage", "marke": "",
  "text": "Ein waagerechter Streifen über die nächsten 30 Tage: je Tag ein senkrechter Strich, so hoch wie die Zahl fälliger Wörter; heute markiert. Darunter die Wörter nach Termin gruppiert.",
  "css": BASIS + TABS + ".@@w{padding:6px 18px}.@@str{display:flex;gap:3px;align-items:flex-end;height:120px;border-bottom:var(--bw) solid var(--line);margin-top:14px}"
         ".@@str i{flex:1;background:var(--fg)}.@@str i.t{background:var(--ac);border:var(--bw) solid var(--line)}.@@ax{display:flex;justify-content:space-between;font:700 11px var(--font-mono);color:var(--mute);margin-top:4px}"
         ".@@gh{font:700 13px var(--font-mono);text-transform:uppercase;margin-top:16px;border-bottom:var(--bw) solid var(--line);padding-bottom:3px}.@@ro{display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid var(--rule);font:600 15px var(--font)}",
  "body": SB + '<div class="@@w"><div class="@@h1">Wörter</div><div class="@@lb" style="margin-top:4px">131 Wörter · nächste 30 Tage</div><div class="@@str">'
          + "".join(f'<i class="{"t" if n == 0 else ""}" style="height:{h}px"></i>' for n, h in enumerate([84, 54, 30, 66, 40, 22, 6, 70, 30, 18, 44, 12, 8, 36, 60, 10, 6, 24, 14, 8, 30, 50, 8, 6, 20, 12, 8, 40, 16, 10]))
          + '</div><div class="@@ax"><span>heute 14</span><span>21.12.</span><span>28.12.</span><span>13.01.</span></div>'
          '<div class="@@gh">Heute · 14</div><div class="@@ro"><span>il cornetto</span><span>das Hörnchen</span></div><div class="@@ro"><span>la spremuta</span><span>der Saft</span></div>'
          '<div class="@@gh">Morgen · 9</div><div class="@@ro"><span>il cucchiaio</span><span>der Löffel</span></div><div class="@@ro"><span>la finestra</span><span>das Fenster</span></div></div>' + tabs("woerter")},

 {"name": "Wörterbuch A–Z mit Daumenregister", "marke": "",
  "text": "Alle Wörter alphabetisch in zwei Spalten wie ein Wörterbuch, am rechten Rand ein Daumenregister A–Z. Hinter jedem Wort ein kleiner Punkt-Code für das Fach (1–5).",
  "css": BASIS + TABS + ".@@w{padding:6px 44px 0 16px}.@@cl{columns:2;column-gap:14px;column-rule:1px solid var(--line);margin-top:10px}"
         ".@@e{break-inside:avoid;padding:4px 0;font:400 13px var(--font)}.@@e b{font:800 15px var(--font-mono);display:block}.@@lt{font:800 26px var(--font-head);color:var(--ac2);border-bottom:var(--bw) solid var(--line);margin:4px 0}"
         ".@@dr{position:absolute;right:0;top:110px;width:30px;display:flex;flex-direction:column}.@@dr b{height:26px;background:var(--fg);color:var(--bg);font:700 12px/26px var(--font-mono);text-align:center;border-bottom:1px solid var(--bg)}.@@dr b.on{background:var(--ac);color:var(--onac)}",
  "body": SB + '<div class="@@w"><div class="@@h1">Wörter</div><div class="@@lb">131 · Fach ●○○○○</div><div class="@@cl"><div class="@@lt">B</div>'
          + "".join(f'<div class="@@e"><b>{a}</b>{b}</div>' for a, b in [("il barattolo", "Glas, Dose ●○○○○"), ("il bicchiere", "Glas ●●●○○"), ("il binario", "Gleis ●●●●●"), ("la brioche", "Hörnchen ●●○○○")])
          + '<div class="@@lt">C</div>' + "".join(f'<div class="@@e"><b>{a}</b>{b}</div>' for a, b in [("il caffè", "Kaffee ●●●●○"), ("il cassetto", "Schublade ●●○○○"), ("il conto", "Rechnung ●●●○○"), ("il cornetto", "Hörnchen ●○○○○"), ("il cucchiaio", "Löffel ●●○○○"), ("la ciotola", "Schüssel ●○○○○"), ("il coperto", "Gedeck ●○○○○")])
          + '</div></div><div class="@@dr">' + "".join(f'<b class="{"on" if c == "C" else ""}">{c}</b>' for c in "ABCDFGLMPST") + '</div>' + tabs("woerter")},

 {"name": "Etiketten-Wand", "marke": "",
  "text": "Wörter als Prägeband-Etiketten in fließender Anordnung; die Bandfarbe zeigt das Fach (1 bis 5), die Länge ergibt sich aus dem Wort. Oben ein Filter nach Szene, unten die Zahl fälliger Wörter mit Knopf.",
  "css": BASIS + TABS + ".@@w{padding:6px 16px}.@@f{display:flex;gap:6px;margin:10px 0}.@@f span{border:var(--bw) solid var(--line);padding:4px 9px;font:700 13px var(--font)}.@@f span.on{background:var(--fg);color:var(--bg)}"
         ".@@wl{display:flex;flex-wrap:wrap;gap:8px}.@@tp{color:var(--onac);font:700 17px var(--font-mono);letter-spacing:.05em;padding:6px 12px;text-transform:uppercase;border:var(--bw) solid var(--line);clip-path:polygon(6px 0,100% 0,calc(100% - 6px) 100%,0 100%)}"
         ".@@lg{display:flex;gap:10px;margin-top:16px;font:700 12px var(--font-mono)}.@@lg i{display:inline-block;width:14px;height:10px;margin-right:3px;border:1px solid var(--line)}",
  "body": SB + '<div class="@@w"><div class="@@h1">Wörter</div><div class="@@f"><span class="on">Alle 131</span><span>Küche</span><span>Bar Centrale</span><span>Bahnhof</span></div><div class="@@wl">'
          + "".join(f'<span class="@@tp" style="background:var(--c{c});{"color:var(--fg)" if c in (2, 5) else ""}">{w}</span>' for w, c in [
              ("la tazza", 3), ("il cornetto", 1), ("il cucchiaio", 2), ("la finestra", 4), ("il binario", 5), ("lo scaffale", 1), ("il conto", 3), ("la ciotola", 1), ("il piattino", 2),
              ("la spremuta", 1), ("il treno", 4), ("il biglietto", 3), ("il caffè", 5), ("il cassetto", 2), ("l’acqua", 4), ("il bicchiere", 3)])
          + '</div><div class="@@lg">' + "".join(f'<span><i style="background:var(--c{i})"></i>{d}</span>' for i, d in [(1, "1 T"), (2, "3 T"), (3, "7 T"), (4, "14 T"), (5, "30 T")])
          + '</div><div class="@@bt" style="margin-top:18px">14 fällige üben</div></div>' + tabs("woerter")},
]}

# ---------------- 6 ICH ----------------
SPR = ["Wie das iPhone", "Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"]
S["ich"] = {"titel": "Ich (Profil, Sprache, Serie)", "varianten": [
 {"name": "So macht es der Marktführer (Duolingo): Profil mit Statistik-Kacheln", "marke": "marktfuehrer",
  "text": "Nachzeichnung des Profils: große Fläche mit Profilbild oben, Name, Nutzername und „Dabei seit“, Folge-Zahlen, dann „Statistik“ als 2×2-Kacheln (Serie, XP, Liga, Top-3), darunter Erfolge mit Balken. Sprachwahl versteckt in den Einstellungen (Zahnrad).",
  "css": DUO_CSS + ".@@av{height:190px;background:var(--c4);display:flex;align-items:center;justify-content:center;position:relative}.@@av i{width:110px;height:110px;border-radius:50%;background:var(--bg);border:3px dashed var(--line)}"
         ".@@w{padding:14px 18px}.@@g{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px}.@@g div{border:2px solid var(--rule);border-radius:14px;padding:12px}"
         ".@@g b{font:800 20px var(--font-head);display:block}.@@g span{color:var(--mute);font:600 13px var(--font)}"
         ".@@pb{height:12px;border-radius:6px;background:var(--rule);margin-top:6px}.@@pb i{display:block;height:100%;width:60%;border-radius:6px;background:var(--ac)}",
  "body": SB + '<div class="@@av"><i></i><span style="position:absolute;right:18px;top:14px;font-size:22px">⚙</span></div><div class="@@w"><div class="@@h2" style="font-size:24px">Lena</div>'
          '<div style="color:var(--mute);font:600 14px var(--font)">lena_lernt · Dabei seit Dezember 2026</div><div style="margin:8px 0;font:700 14px var(--font)">3 Folge ich · 5 Follower</div>'
          '<div class="@@h2" style="margin-top:14px">Statistik</div><div class="@@g"><div><b>12</b><span>Tage-Serie</span></div><div><b>1.240</b><span>Gesamt-XP</span></div><div><b>Bronze</b><span>Aktuelle Liga</span></div><div><b>0</b><span>Top-3-Platzierungen</span></div></div>'
          '<div class="@@h2" style="margin-top:16px">Erfolge</div><div style="margin-top:8px;font:700 15px var(--font)">Feuerfest · Stufe 2</div><div class="@@pb"><i></i></div></div>' + duotabs("profil")},

 {"name": "Lernausweis", "marke": "empfehlung",
  "text": "Oben ein Lernausweis wie eine Karteikarte: Lernsprache, Niveau, Anlass mit Reisedatum, Minuten je Tag. Darunter die Serie als 7 Kästchen der Woche mit dem freien Tag (1 je Woche, ohne Bezahlen). Dann die App-Sprache direkt sichtbar: „Wie das iPhone“ + 8 Sprachen in zwei Spalten. Zuletzt Datenschutz-Zeile.",
  "css": BASIS + TABS + ".@@w{padding:4px 16px}.@@id{background:var(--card);border:var(--bw) solid var(--line);border-top:5px solid var(--ac2);display:grid;grid-template-columns:1fr 1fr}"
         ".@@id div{padding:7px 10px;border-bottom:1px solid var(--rule);border-right:1px solid var(--rule)}.@@id b{display:block;font:800 16px var(--font-mono)}"
         ".@@wk{display:flex;gap:4px;margin-top:6px}.@@wk span{flex:1;height:46px;border:var(--bw) solid var(--line);font:700 11px var(--font-mono);display:flex;flex-direction:column;align-items:center;justify-content:center;background:var(--card)}"
         ".@@wk span.x{background:var(--fg);color:var(--bg)}.@@wk span.f{background:var(--c2)}.@@wk span.t{background:var(--ac);color:var(--onac)}"
         ".@@sp{display:grid;grid-template-columns:1fr 1fr;column-gap:12px;margin-top:4px}.@@sp span{display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid var(--rule);font:600 14px var(--font)}"
         ".@@sp i{width:14px;height:14px;border:var(--bw) solid var(--line)}.@@sp i.on{background:var(--fg);box-shadow:inset 0 0 0 3px var(--card)}",
  "body": SB + '<div class="@@w"><div class="@@h1" style="margin-bottom:8px">Ich</div><div class="@@id">'
          '<div><span class="@@lb">Lerne</span><b>Italienisch</b></div><div><span class="@@lb">Niveau</span><b>A2 (selbst)</b></div>'
          '<div><span class="@@lb">Anlass</span><b>Reise Bologna</b></div><div><span class="@@lb">Abreise</span><b>12.04.2027</b></div>'
          '<div style="border-bottom:0"><span class="@@lb">Pro Tag</span><b>5 Minuten</b></div><div style="border-bottom:0"><span class="@@lb">Erinnerung</span><b>19:30</b></div></div>'
          '<div style="display:flex;justify-content:space-between;margin-top:14px"><span class="@@lb">Serie · 12 Tage</span><span class="@@lb">1 freier Tag je Woche</span></div><div class="@@wk">'
          + "".join(f'<span class="{c}">{d}<b>{s}</b></span>' for d, c, s in [("MO", "x", "✓"), ("DI", "x", "✓"), ("MI", "x", "✓"), ("DO", "f", "frei"), ("FR", "x", "✓"), ("SA", "x", "✓"), ("SO", "t", "heute")])
          + '</div><div class="@@lb" style="margin-top:14px">App-Sprache</div><div class="@@sp">'
          + "".join(f'<span><i class="{"on" if s == "Wie das iPhone" else ""}"></i>{s}</span>' for s in SPR)
          + '<span><i></i>Lernsprache ändern ›</span></div><p style="font:400 13px var(--font);color:var(--mute);margin-top:10px">Wörter, Fotos und Serie bleiben nur auf diesem iPhone. Nur das Foto geht kurz zur Auswertung.</p></div>' + tabs("ich")},

 {"name": "Einstellungs-Liste mit Kopfzahl", "marke": "",
  "text": "Oben groß die Serie als Zahl mit Satz „davon 1 freier Tag diese Woche noch offen“; darunter eine dichte Einstellungs-Liste mit Werten rechts (Lernsprache, App-Sprache, Niveau, Minuten, Reise, Daten).",
  "css": BASIS + TABS + ".@@w{padding:6px 20px}.@@big{font:800 96px/0.9 var(--font-head)}.@@ro{display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--bw) solid var(--line);font:600 16px var(--font)}.@@ro b{font:700 15px var(--font-mono)}",
  "body": SB + '<div class="@@w"><div class="@@lb">Serie</div><div style="display:flex;align-items:flex-end;gap:12px;margin:4px 0 6px"><span class="@@big">12</span><span class="@@h2">Tage<br>am Stück</span></div>'
          '<p style="font:400 14px var(--font);color:var(--mute);margin-bottom:16px">Diese Woche ist noch 1 freier Tag offen – ohne Bezahlen.</p>'
          + "".join(f'<div class="@@ro"><span>{a}</span><b>{b}</b></div>' for a, b in [("Lernsprache", "Italienisch ›"), ("App-Sprache", "Wie das iPhone ›"), ("Niveau", "A2 ›"), ("Minuten am Tag", "5 ›"), ("Reise", "Bologna · 12.04.2027 ›"), ("Erinnerung", "19:30 ›"), ("Wortfang Voll", "testen ›"), ("Daten", "nur auf dem iPhone ›")])
          + '</div>' + tabs("ich")},

 {"name": "Sprachen-Tafel", "marke": "",
  "text": "Die Sprachwahl als Tafel aus 9 Klappen (Wie das iPhone + 8), die gewählte gelb. Darüber Lernsprache und Serie in einer Zeile, darunter Reise-Modus und Daten. Für Menschen, die häufig umstellen.",
  "css": BASIS + TABS + ".@@w{padding:6px 16px}.@@kl{display:grid;grid-template-columns:1fr 1fr 1fr;gap:6px;margin-top:8px}"
         ".@@kl span{height:58px;background:var(--fg);color:var(--bg);display:flex;align-items:center;justify-content:center;text-align:center;font:700 14px var(--font-mono);text-transform:uppercase;position:relative;border-radius:var(--radius)}"
         ".@@kl span.on{background:var(--ac);color:var(--onac)}"
         ".@@ln{display:flex;justify-content:space-between;border-bottom:var(--bw) solid var(--line);padding:11px 0;font:600 15px var(--font)}",
  "body": SB + '<div class="@@w"><div class="@@h1">Ich</div><div class="@@ln" style="margin-top:10px"><span>Italienisch · A2</span><b>Serie 12 · 1 frei</b></div>'
          '<div class="@@lb" style="margin-top:16px">App-Sprache</div><div class="@@kl">' + "".join(f'<span class="{"on" if s == "Deutsch" else ""}">{s}</span>' for s in SPR) + '</div>'
          + "".join(f'<div class="@@ln"><span>{a}</span><b>{b}</b></div>' for a, b in [("Reise-Modus", "Bologna 12.04.2027"), ("Minuten am Tag", "5"), ("Daten", "nur auf diesem iPhone")]) + '</div>' + tabs("ich")},

 {"name": "Jahres-Kalenderblatt", "marke": "",
  "text": "Die Serie als Kalenderblatt Dezember: geübte Tage schwarz, freier Tag schraffiert, heute gelb. Darunter Profil-Zeilen und die Sprachwahl als aufklappbare Zeile.",
  "css": BASIS + TABS + ".@@w{padding:6px 18px}.@@cal{display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin-top:8px}.@@cal span{height:34px;border:var(--bw) solid var(--line);font:700 12px/32px var(--font-mono);text-align:center}"
         ".@@cal .x{background:var(--fg);color:var(--bg)}.@@cal .f{background:repeating-linear-gradient(45deg,var(--card) 0 3px,var(--line) 3px 4px)}.@@cal .t{background:var(--ac);color:var(--onac)}"
         ".@@ln{display:flex;justify-content:space-between;border-bottom:1px solid var(--line);padding:11px 0;font:600 15px var(--font)}",
  "body": SB + '<div class="@@w"><div class="@@h1">Dezember</div><div class="@@lb" style="margin-top:4px">12 Tage Serie · freier Tag am Do</div><div class="@@cal">'
          + "".join(f'<span class="{"x" if 2 <= d <= 13 and d != 10 else "f" if d == 10 else "t" if d == 14 else ""}">{d}</span>' for d in range(1, 32))
          + '</div><div style="margin-top:14px">' + "".join(f'<div class="@@ln"><span>{a}</span><b>{b}</b></div>' for a, b in [("Lernsprache", "Italienisch"), ("App-Sprache", "Wie das iPhone ▾"), ("Niveau", "A2"), ("Minuten am Tag", "5"), ("Daten", "nur auf dem iPhone")])
          + '</div></div>' + tabs("ich")},
]}

# ---------------- 7 BEZAHLSEITE ----------------
GRATIS = ["Startpaket mit 12 Szenen", "3 Fotos am Tag fangen", "Tagesrunde und Serie", "Alle gefangenen Wörter behalten"]
VOLL = ["Unbegrenzt Fotos und Text-Fotos", "Reise-Modus mit Datum", "Alle 8 Lernsprachen"]
S["bezahl"] = {"titel": "Bezahlseite", "varianten": [
 {"name": "So macht es der Marktführer (Duolingo): Super-Angebot mit Vergleichstabelle", "marke": "marktfuehrer",
  "text": "Nachzeichnung: farbige Vollfläche, großer Titel „7 Tage kostenlos testen“, Vergleichstabelle Gratis gegen Abo mit Häkchen, Zeitleiste Heute/Tag 5/Tag 7, großer Knopf unten, darunter klein „Nein danke“.",
  "css": DUO_CSS + ".@@r{background:var(--c4)}.@@t{font:800 30px/1.1 var(--font-head);text-align:center;padding:28px 24px 18px}.@@tb2{margin:0 18px;background:var(--bg);border-radius:16px;padding:6px 14px}"
         ".@@tr{display:grid;grid-template-columns:1fr 56px 56px;padding:10px 0;border-bottom:2px solid var(--rule);font:700 15px var(--font);text-align:center}.@@tr span:first-child{text-align:left}"
         ".@@tl{margin:18px 30px;border-left:4px solid var(--bg);padding-left:16px;font:700 15px var(--font)}.@@tl p{margin-bottom:12px}",
  "body": SB + '<div class="@@t">7 Tage kostenlos testen</div><div class="@@tb2"><div class="@@tr" style="color:var(--mute)"><span></span><span>Gratis</span><span>Super</span></div>'
          + "".join(f'<div class="@@tr"><span>{a}</span><span>{b}</span><span>✓</span></div>' for a, b in [("Unbegrenzte Energie", "–"), ("Keine Werbung", "–"), ("Persönliche Übung", "–"), ("Lektionen", "✓")])
          + '</div><div class="@@tl"><p>Heute · volle Funktionen</p><p>Tag 5 · Erinnerung</p><p>Tag 7 · Abo beginnt</p></div>'
          '<div class="@@d3" style="position:absolute;left:20px;right:20px;bottom:76px">Kostenlos testen</div><div style="position:absolute;left:0;right:0;bottom:36px;text-align:center;font:800 15px var(--font-head);text-transform:uppercase">Nein danke</div>'},

 {"name": "Beleg mit Abbuchungstag", "marke": "empfehlung",
  "text": "Ruhige Seite wie ein Beleg: oben, was gratis bleibt (zuerst!), dann was „Voll“ dazu bringt; zwei Preis-Zeilen (Jahr vorausgewählt mit Monatswert, Monat); darunter der Ablauf mit echten Daten: heute 0,00 €, Erinnerung am 19.12., Abbuchung am 21.12.2026. Breiter Knopf, Kündigen-Hinweis, Wiederherstellen.",
  "css": BASIS + ".@@w{padding:4px 18px}.@@x{position:absolute;right:18px;top:52px}.@@cl{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:10px 0}"
         ".@@cl div{border-top:3px solid var(--line);padding-top:4px}.@@cl p{font:400 13px/1.35 var(--font);margin-top:3px}"
         ".@@pr{display:grid;grid-template-columns:22px 1fr auto;gap:10px;align-items:center;border:var(--bw) solid var(--line);background:var(--card);padding:10px 12px;margin-top:6px}"
         ".@@pr i{width:18px;height:18px;border:var(--bw) solid var(--line);border-radius:50%}.@@pr.on{border-width:3px}.@@pr.on i{background:var(--fg);box-shadow:inset 0 0 0 3px var(--card)}"
         ".@@pr b{font:800 17px var(--font)}.@@pr span{font:400 13px var(--font);color:var(--mute)}.@@pr em{font:800 18px var(--font-mono);font-style:normal}"
         ".@@bg{background:var(--card);border:var(--bw) dashed var(--line);margin-top:12px;padding:8px 12px}.@@bg div{display:flex;justify-content:space-between;font:700 14px var(--font-mono);padding:4px 0}"
         ".@@sm{font:400 12px var(--font);color:var(--mute);text-align:center;margin-top:8px}",
  "body": SB + '<span class="@@x">' + svg("x") + '</span><div class="@@w"><div class="@@lb">Wortfang Voll</div><div class="@@h1" style="margin-top:4px">Ehrlich gerechnet.</div>'
          '<div class="@@cl"><div><span class="@@lb">Bleibt gratis</span>' + "".join(f'<p>{g}</p>' for g in GRATIS) + '</div><div><span class="@@lb">Voll bringt dazu</span>' + "".join(f'<p>{g}</p>' for g in VOLL) + '<p>Keine Werbung – nie, auch gratis nicht</p></div></div>'
          '<div class="@@pr on"><i></i><div><b>Jahr</b><br><span>entspricht 4,17 € im Monat · 53 % günstiger</span></div><em>49,99 €</em></div>'
          '<div class="@@pr"><i></i><div><b>Monat</b><br><span>monatlich kündbar</span></div><em>8,99 €</em></div>'
          '<div class="@@bg"><div><span>Heute, 14.12.</span><span>0,00 €</span></div><div><span>19.12. Erinnerung</span><span>Mitteilung</span></div><div style="border-top:var(--bw) solid var(--line)"><span>21.12.2026 Abbuchung</span><span>49,99 €</span></div></div>'
          '<div class="@@bt" style="margin-top:12px">7 Tage kostenlos testen</div><p class="@@sm">Bis 20.12. in den iPhone-Einstellungen kündigen – dann kostet es nichts.<br>Käufe wiederherstellen · Bedingungen · Datenschutz</p></div>'},

 {"name": "Zwei Spalten gratis/voll", "marke": "",
  "text": "Zwei gleich breite Spalten nebeneinander: links „gratis“, rechts „Voll“, jede mit ihrer Liste; darunter die Preise als zwei Knöpfe nebeneinander und eine Zeile mit Abbuchungstag.",
  "css": BASIS + ".@@w{padding:8px 18px}.@@two{display:flex;border:var(--bw) solid var(--line);margin-top:14px}.@@two div{flex:1;padding:12px}.@@two div+div{border-left:var(--bw) solid var(--line);background:var(--card)}"
         ".@@two p{font:400 14px var(--font);padding:5px 0;border-bottom:1px solid var(--rule)}.@@pp{display:flex;gap:10px;margin-top:16px}.@@pp div{flex:1;border:var(--bw) solid var(--line);padding:12px;text-align:center}"
         ".@@pp b{display:block;font:800 22px var(--font-head)}.@@pp div.on{background:var(--ac);color:var(--onac);border-width:3px}",
  "body": SB + '<div class="@@w"><div class="@@h1">Gratis oder Voll?</div><div class="@@two"><div><span class="@@lb">gratis</span>' + "".join(f'<p>{g}</p>' for g in GRATIS)
          + '</div><div><span class="@@lb">Voll</span>' + "".join(f'<p>{g}</p>' for g in VOLL) + '<p>plus alles aus „gratis“</p></div></div>'
          '<div class="@@pp"><div class="on"><b>49,99 €</b>im Jahr</div><div><b>8,99 €</b>im Monat</div></div>'
          '<p style="font:600 14px var(--font);margin-top:14px">7 Tage gratis. Erste Abbuchung am 21.12.2026, Erinnerung zwei Tage vorher.</p>'
          '<div class="@@bt" style="position:absolute;left:18px;right:18px;bottom:60px">Test starten</div><p style="position:absolute;left:0;right:0;bottom:30px;text-align:center;font:400 12px var(--font);color:var(--mute)">Kündigen in den iPhone-Einstellungen · Wiederherstellen</p></div>'},

 {"name": "Zeitleiste zuerst", "marke": "",
  "text": "Die Seite beginnt mit dem Ablauf als senkrechter Linie: heute, 19.12. Erinnerung, 21.12. Abbuchung. Danach erst Preise und was gratis bleibt; für Menschen, die Abo-Fallen fürchten.",
  "css": BASIS + ".@@w{padding:8px 20px}.@@tl{border-left:3px solid var(--line);margin:18px 0 18px 8px;padding-left:18px}.@@tl div{position:relative;padding-bottom:18px}"
         ".@@tl div:before{content:'';position:absolute;left:-27px;top:2px;width:14px;height:14px;background:var(--bg);border:3px solid var(--line)}.@@tl div.on:before{background:var(--ac)}"
         ".@@tl b{font:800 18px var(--font-head);display:block}.@@tl span{font:400 14px var(--font);color:var(--mute)}"
         ".@@ro{display:flex;justify-content:space-between;border-top:var(--bw) solid var(--line);padding:10px 0;font:700 16px var(--font)}",
  "body": SB + '<div class="@@w"><div class="@@h1">So läuft der Test</div><div class="@@tl"><div class="on"><b>Heute, 14.12.</b><span>Alles frei, 0,00 €</span></div><div><b>19.12.</b><span>Wir erinnern dich per Mitteilung</span></div>'
          '<div style="padding-bottom:0"><b>21.12.2026</b><span>49,99 € fürs Jahr – außer du kündigst vorher</span></div></div>'
          '<div class="@@ro"><span>Jahr</span><span>49,99 € · 4,17 €/Monat</span></div><div class="@@ro"><span>Monat</span><span>8,99 €</span></div>'
          '<div class="@@ro" style="font-weight:400;font-size:14px"><span>Gratis bleibt</span><span>Startpaket · 3 Fotos/Tag · Tagesrunde</span></div>'
          '<div class="@@bt" style="margin-top:16px">7 Tage testen</div></div>'},

 {"name": "Preisschild-Etiketten", "marke": "",
  "text": "Die beiden Preise als große Etiketten (Prägeband), daneben in einem Satz, was sie bedeuten. Oben eine Liste „gratis für immer“, unten Abbuchungstag und Knopf.",
  "css": BASIS + ".@@w{padding:8px 18px}.@@tp{display:inline-block;background:var(--ac);color:var(--onac);font:800 30px var(--font-mono);padding:8px 18px;border:var(--bw) solid var(--line);clip-path:polygon(10px 0,100% 0,calc(100% - 10px) 100%,0 100%)}"
         ".@@tp.b{background:var(--card);color:var(--fg)}.@@pr{display:flex;align-items:center;gap:14px;margin-top:12px}.@@pr p{font:400 14px var(--font)}"
         ".@@g p{font:600 15px var(--font);border-bottom:1px solid var(--rule);padding:6px 0}",
  "body": SB + '<div class="@@w"><div class="@@lb">gratis für immer</div><div class="@@g" style="margin:6px 0 20px">' + "".join(f'<p>{g}</p>' for g in GRATIS) + '</div>'
          '<div class="@@h2">Wortfang Voll</div><div class="@@pr"><span class="@@tp">49,99 €</span><p>pro Jahr,<br>4,17 € im Monat</p></div><div class="@@pr"><span class="@@tp b">8,99 €</span><p>pro Monat,<br>monatlich kündbar</p></div>'
          '<p style="font:400 14px var(--font);margin-top:18px">7 Tage gratis · Abbuchung am 21.12.2026 · Erinnerung am 19.12.</p><div class="@@bt" style="margin-top:14px">Test starten</div></div>'},
]}
