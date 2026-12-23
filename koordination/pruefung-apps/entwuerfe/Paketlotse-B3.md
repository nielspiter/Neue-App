B3 „Pakete“: vollständige Bauvorgabe. Ersetzt B2.txt.
Bilder: B3.jpg, B3-probe.jpg, B3-rest.jpg (sechs Bilder: „Ich“ in zwei Rollständen). Zeichnung zum Nachrechnen: paket3.py, Symbol: symbol.py.
Maße in pt bei 393 pt Breite. SF Pro (im Bild Inter). Bei Widerspruch gilt dieser Text.

1 GRUNDREGELN
Ein Blickfang je Bildschirm. Weißer Grund, keine Karten, keine Schatten, keine Verläufe, kein Pink.
Raster: alle Abstände 4, 8, 12, 16, 20, 24, 28, 32. Rand links und rechts 24. Inhalt beginnt bei y 58, Kopfzeile 44.
Bild, Titel, Text beginnen bei 24. In Listen beginnt der Text bei 88, egal wie breit das Bild ist (Retouren: 96).
Es wird nie etwas geraten: Jede Angabe stammt aus einem Datenfeld (Abschnitt 14).

2 FARBEN hell / dunkel
Grund #FFFFFF / #0D1118 · Text, Knopf, Schalter an, Plus #10151F / #F3F6FB (Schrift auf Knopf = Grund) · Nebentext #586273 / #A0ACBE · Linie #E8ECF2 / #232B38
Paket Deckel f1 #E9F1FC / #A9C1EC · vorn f2 #CFDFF5 / #6F8FC9 · Seite f3 #B6CCEB / #4F6FAB · Boden innen #6F8FBD / #22345A · Wand innen #8FAAD0 / #33497A
Paketlinie k #34507E / #D6E4FF · Band Deckel #FF6A4D beide · Band vorn #F0552F / #E8512F · Etikett #FFFFFF beide, Striche und Rand #93A6C3 / #4F6FAB
Leerer Karton #6F84A5 / #7F95B8 · knappe Frist #C93A17 / #FF8A70 · Problemwort #B3261E / #FF8A7A
Kontrast gemessen: Problemwort 6,5 / 8,3 · Paketlinie zum Grund 8,1 / 14,8 · Nebentext 6,2 / 8,2 · knappe Frist hell 5,1.
Rot nur an den Wörtern Problem, Verzögert, Zustellversuch, Überfällig. Knappe Frist (0 bis 3 Tage) nur an Fristtexten. Nie Farbe ohne Wort.

3 SCHRIFT Größe/Zeile
Titel 34/40 Semibold, Laufweite -0,9 · großer Code 88/88 Medium, -4 % · kleiner Code 28/36 Semibold · Text und Name 17/22 · Nebentext 15/20 · Leiste 16 · Kleinstes 13/18.
Semibold sonst nur: Knopf, aktiver Reiter, Fristsatz, Rückgabefrist, zählender Betrag, Problemwort, aktueller Stand, gewähltes Abo, letzter Tag.
Code einzeilig, minimumScaleFactor 0,5. Sechs Ziffern 3+3, sonst wie eingegeben.

4 BAUTEILE
Knopf 345×56, Ecke 28. Textknopf: Schrift 17, Tippfläche 44, sichtbare Abstände zählen ab Text.
Zeile mit Linie: 52, Linie 1 oben. Schalter: System, Farbe Text. Auswahl: Wert Nebentext + Auf-ab-Pfeil 20.
Leiste: 96 mit unterem Rand, deckend, 8 oben; Sendungen, Abholen, Retouren je 52 hoch; Plus 52 rund, rechts bei 24. Linie oben nur, wenn Inhalt darunter liegt. Inhalt unten 112 Innenabstand.
Plus öffnet auf Sendungen und Abholen „Neue Sendung“, auf Retouren „Neue Retoure“. Das bisherige Auswahlblatt entfällt.
Listenzeile (Start, Abholen): Bildfeld 44 breit, senkrecht mittig zum Text; Name 17, dann 15. Nach JEDER Zeile 24, ohne Mindesthöhe. Name höchstens zwei Zeilen.
Bild 44 breit, höchstens 42 hoch; ohne Datum 36 breit, höchstens 35 hoch. Abholzeilen immer 44.
Klebeband: Breite 345, Höhe 20, links gezackt (3 Zähne, 5 tief), Ecke rechts 2, Trennung 1 in Grundfarbe.

5 START
Der Blickfang ist immer der Titel mit seinem Bild. Er gehört genau einer Sache, erste passende Regel:
 1. etwas kommt heute (Gruppe „today“): eine Sendung „Heute: Laufschuhe“, darunter der Dienst. Mehrere „Heute: 3 Pakete“, darunter die Namen mit Komma, höchstens zwei Zeilen; Tippen klappt sie als Listenzeilen auf.
 2. sonst Abholung mit der nächsten Frist: „Winterjacke abholen“, „Ort · bis Di. 29. Dez.“, 8, Code 28.
 3. sonst die älteste Ausnahme oder Überfällige: Titel „Kinderbett“, darunter „Hermes · Problem“.
 4. sonst „5 Pakete offen“ / „1 Paket offen“, ohne Bild.
 5. nichts offen: Seite „Nichts unterwegs“.
Kein Code auf dem Start ist größer als 28. Was im Kopf steht, steht nicht noch einmal in der Liste.
Kopf: Kopfzeile · 8 · Bild in Feld 150×96, unten bündig · 16 · Titel · Unterzeile 17 · 32 · Liste. Ohne Bild: Kopfzeile · 8 · Titel · 32.
Reihenfolge der Liste: Abholen nach Frist → Problem, Verzögert, Zustellversuch, Überfällig → mit Datum aufsteigend → ohne Datum, neueste zuerst → „Zugestellt (6)“ mit Pfeil, öffnet das Archiv.
Bei mehr als einer Abholung nur die nächste mit Code, danach „2 weitere abholen“ (17 Nebentext, Pfeil), öffnet Abholen. So sind auch bei drei Lieferungen, drei Abholungen und zwei Problemen beide Problemzeilen ohne Rollen sichtbar (Probebild oben rechts).
Bildschirmhöhe unter 700: Bild im Kopf entfällt.
Untertext: „Dienst · Zusatz“. Zusatz = Ausnahmewort, sonst morgen, sonst „Mo. 28. Dez.“, sonst Stand klein (hinzugefügt, unterwegs, in Zustellung). Nie „kein Termin“. Überfällig: „DPD · Überfällig, Stand prüfen“.
Ohne Namen: „DHL ···4418“, Untertext nur der Zusatz. Ort auf dem Start: Adresse bis zum ersten Komma, sonst Art des Orts.
Langes Drücken wie heute (zugestellt, wieder in Zustellung, löschen).

6 ABHOLEN
12 · Bild in Feld 88×88 · 16 · Name (Titel) · Ort 17 Nebentext · 20 · Code 88 · 12 · „Abholen bis Dienstag, 29. Dez.“ 17 Semibold · 16 · Band · 8 · Wochentag 13 / Zahl 17 · 28 · „Abgeholt“ · 16 · „Angaben ändern“ · 28 · weitere Abholungen als Listenzeilen (Name, Code 28, „Ort · bis …“) ohne Linien.
Der Kopf ist bei einer und bei mehreren gleich; die dritte Abholung darf angeschnitten sein. Tippen auf eine Zeile tauscht sie nach oben.
Band: ein Feld je Tag von heute bis Frist, letzter Tag Semibold. Über 7 Tage nur erster und letzter Tag beschriftet, über 14 kein Band.
Letzter Tag: „Heute letzter Tag“ in knapper Farbe. Vorbei: „Frist abgelaufen (Di. 29. Dez.)“, kein Band. Ohne Code: „Code fehlt“ 34/40, tippt auf Angaben ändern.
Leer: Titel „Nichts abzuholen“ bei y 110, Text pickup.empty.text darunter. Helligkeit wie heute hochziehen.
Angaben ändern: Blatt mit Zeilen Abholcode, Ort (Auswahl), Adresse, Abholen bis (Datum), darunter der bestehende Hinweis zur DHL-App 13.
Achtung: Ohne Eingabe setzt die App heute 7 Tage Frist. Solange niemand das Datum bestätigt hat, darf kein Band und kein Fristsatz erscheinen, sondern „Frist eintragen“ als Textknopf. Dafür das automatische Vorbelegen beim Öffnen des Details entfernen.

7 DETAIL
Kopf wie Start (Bild 150×96, Titel = Name, antippbar) · Dienst · 16 · Zeile „Stand“ mit Auswahl · „Trägst du selbst ein“ 15 (Eintrag vom Dienst: „Vom Paketdienst“) · 24 · „Bei DPD ansehen“ · 8 · „An DPD geht nur die Nummer.“ 13 mittig · 16 · „Ist angekommen“ · 24 · Nummer (Vierergruppen; kopiert ohne Leerzeichen) · Erwartet am (leer: „Tag eintragen“) · Verlauf, neueste zuerst, ohne den aktuellen Stand; erste Zeile 52 mit Linie, weitere 28 · Notiz, falls vorhanden.
Drei Punkte: Paketdienst ändern, Notiz, Löschen; bei zugestellten auch Wiederherstellen.
Liegt zur Abholung: statt der Stand-Gruppe zuerst Code 28 und „bis …“, Knopf „Abgeholt“, „Bei DPD ansehen“ als Textknopf. Alte Zustellung: Knopf „Heute wieder in Zustellung“, Ansehen als Textknopf.

8 RETOUREN
Titel bei y 110: Summe nur der abgeschickten, nicht erstatteten. „kommen noch zurück“ 17 Text · „für Stiefel, schon zurückgeschickt“ 15 (mehrere: „für 2 Retouren, schon zurückgeschickt“) · 32 · Zeilen, Abstand 28.
Nichts abgeschickt: Titel „1 Retoure offen“, Unterzeile „noch nicht zurückgeschickt“, keine Summe. Nichts offen: „Keine Retoure offen“, Text, Knopf „Retoure eintragen“.
Zeile: Bild in Feld 60 (offen 60, zu 52), Text ab 96: Name 17 und Betrag rechts, Laden 15, Schritt 17.
 Noch bei dir (zuerst, nach Frist): Betrag Nebentext normal, „Zurückschicken bis Mi. 30. Dez.“ Semibold; 0 bis 3 Tage in knapper Farbe; verpasst: „Frist verpasst“ + „beim Laden nachfragen“; ohne Frist „Rücksendefrist eintragen“.
 Abgeschickt: Betrag Semibold, „Geld bis Sa. 2. Jan. erwartet“ normal; überfällig: „Geld überfällig, nachfragen“ Semibold.
Regel zum Prüfen: Summe oben = alle Beträge in Semibold.
Danach Zeile „Erledigt (1)“, klappt auf; darin Name, Betrag Nebentext, „Geld da am Fr. 18. Dez.“, ohne Bild.
Neue Retoure / Bearbeiten: X, offener Karton 150×96, Titel, dann Zeilen 52 mit den bestehenden Feldern (Was geht zurück?, Laden, Betrag, Zurück bis, Schon abgeschickt, Abgeschickt am, Nummer, Geld erwartet bis, Geld ist angekommen), „Speichern“ fest unten. Hinweis 14 Tage 13.

9 NEUE SENDUNG
Kamera (B3-rest 2): X · 8 · „Neue Sendung“ · 24 · Bild 345×240, Ecke 16 · 12 · bestehender Hinweis 15 · 28 · Nummernfeld 52 · 20 · „Einfügen“ (Einfüge-Schaltfläche des Systems, dunkel getönt; liegt nichts in der Ablage, entfällt sie). Die Markierung auf dem Etikett zeichnet das iPhone selbst, Farbe nicht steuerbar.
Keine Erlaubnis: statt Bild der bestehende Text und „Einstellungen öffnen“.
Erkannt: X, „Neu scannen“ · Karton ohne Band · „UPS erkannt“ · „Anderen Dienst wählen“ · 8 · Nummer 52 · Name 52 · 20 · „Speichern“, bleibt über der Tastatur sichtbar. Höhe unter 700: Bild entfällt.
Mehrdeutig: Titel „Welcher Dienst?“, Kandidaten als Zeilen 52, dann „Anderer Dienst“. Speichern gesperrt: Fläche #E8ECF2 / #232B38, Schrift Nebentext.

10 ÜBRIGE BILDSCHIRME (B3-rest)
Begrüßung: 28 · Titel · 32 · Paket 88 · 16 · Name, Ort · 20 · Code 88 · 16 · Band mit Tagen · 32 · Text 17 Nebentext. Unten fest: Knopf, 12, Preishinweis 13 aus onb.price.trial. Es ist ein Beispiel und nicht antippbar.
Bezahlseite: X · drei Pakete, 62 hoch, Abstand 12 · 16 · „Pakuno Plus“ · Satz 15 · 20 · zwei Zeilen mit Auswahlkreis 22 (gewählt: Ring 7) · Erinnerungssatz 13 · 20 · Vergleich, Zeilen 40, Spalten 56 und 96. Fest unten 128 mit Linie: Knopf, 8, erste Abbuchung.
 Darunter rollend: Gratis-Hinweis, voller Abotext, Wiederherstellen · Bedingungen · Datenschutz (44 hoch). Preise und Testtage immer aus dem App Store, nie fest. Ohne Testzeit: „Jetzt starten“, die Testsätze entfallen. Fehler-, Warte- und Ladezustände wie heute, als Text ohne Fläche.
Archiv „Zugestellt“: Zurück · 8 · Titel · 32 · je Monat (17 Nebentext, 16) Zeilen ohne Bild: Name, „Dienst · Tag der Zustellung“. Tippen öffnet Detail, langes Drücken: Wiederherstellen, Löschen. Tag = letzter Eintrag „Zugestellt“.
Ich: über das Personen-Symbol. Gratis: „5 von 5 aktiven Sendungen (gratis)“, Band mit 5 Feldern (frei = Linie-Farbe, Zacken nur wenn das erste Feld belegt ist), Satz; mit Plus: „Plus ist aktiv“ und Zahl offener Sendungen statt Band. Danach die bestehenden Zeilen in Gruppen mit 24 Abstand. Einzelne Erinnerungen 16 eingerückt, nur wenn Erinnerungen an.
 „Was gespeichert wird“ öffnet das Datenblatt (Zeilentext, ohne Symbole), „Datenschutz“ die Webseite. Unter der letzten Gruppe stehen beide bestehenden Sätze (Kein Konto … und „Bei … ansehen“ …), dann Version.
Leer: gestrichelter Karton 168 · 24 · Titel · 8 · Text · 28 · Knopf. Plus entfällt nur hier.

11 PAKETZEICHNUNG
Projektion (x Breite, y Tiefe, z Höhe): px = 0,93x - 0,50y ; py = 0,23x + 0,40y - 0,92z. Auf Zielfeld einpassen, Rand = halbe Linie + 0,3.
Drei Formen mit fast gleichem Rauminhalt, damit keine wie „klein“ oder „groß“ wirkt: breit 1,48/1,00/0,66 · gleich 1,14/0,96/0,86 · hoch 0,96/0,88/1,10. Dazu jede gespiegelt (scaleX -1): sechs Bilder.
Auswahl je Sendung und Retoure fest: Summe der 16 UUID-Bytes mod 6; 0 bis 2 = breit, gleich, hoch; 3 bis 5 = gespiegelt. Nicht hashValue (wechselt je Start). Überall dasselbe Bild für dieselbe Sendung. Form sagt nichts über Größe oder Inhalt; das steht auch im Datenblatt nicht als Aussage und wird nie vorgelesen.
Beispielbilder (Leer, Neue Sendung) sind fest: breit bzw. gleich.
Ecken als Anteil der Breite x/y (A hinten links, B hinten rechts, C rechts unten, D vorn unten, E links unten, F links oben, J vordere obere Ecke):
 breit  Höhe 0,718  A ,266/0 B 1/,181 C 1/,505 D ,734/,718 E 0/,537 F 0/,213 J ,734/,395
 gleich Höhe 0,933  A ,312/0 B 1/,170 C 1/,684 D ,688/,933 E 0/,763 F 0/,249 J ,688/,420
 hoch   Höhe 1,189  A ,330/0 B 1/,166 C 1/,925 D ,670/1,189 E 0/1,023 F 0/,264 J ,670/,430
Zeichnen: Umriss A-B-C-D-E-F, Eckradius max(1,2; 1,8 % Breite) als Maske; darin vorn FJDE f2, Seite JBCD f3, Deckel ABJF f1; Band oder Naht; Etikett; Innenkanten von J: nach F 95 %, nach B 93 %, nach D 90 % der Länge, runde Enden; Umriss.
Linie nach Zielbreite: bis 60: 1,25 · bis 99: 1,5 · bis 200: 2.
Band: Mitte w/2, Breite 0,21 (Bild bis 64 breit: 0,273). Deckel ganz, vorn min(0,30; 0,46h) herab; Zähne 0,045 hoch, 4 Stück, klein 2.
Naht: x = w/2, y 0,03d bis d, 80 % Linie.
Etikett groß (ab 65): x 0,07w bis 0,36w bei breit, sonst ab 0,08w; z 0,18h bis 0,66h; zwei Striche ab 16 %, 60 % und 40 % lang, in 64 % und 34 % der Höhe, 1,5 dick, ab 100 Breite 2. Klein: x 0,62w bis 0,92w, z 0,16h bis 0,60h, Rand 0,9, ohne Striche.
Offen (a = 0,46d, b = 0,36w, e = 0,05), Klappen f1 mit Linie:
 hinten (0,0,h)(w,0,h)(w-ew,-0,62a,h+0,62a)(ew,-0,62a,h+0,62a) · links (0,0,h)(0,d,h)(-0,8b,d-ed,h+0,34b)(-0,8b,ed,h+0,34b)
 rechts (w,0,h)(w,d,h)(w+0,72b,d-ed,h+0,1b)(w+0,72b,ed,h+0,1b) · vorn (0,d,h)(w,d,h)(w-ew,d+0,7a,h-0,42a)(ew,d+0,7a,h-0,42a)
 Folge: hinten, links, Boden (Deckelfläche), linke Wand bis min(0,7h; 0,55), vorn-Fläche, Seite, Kanten, Klappe rechts, Klappe vorn.
Gestrichelt: Umriss und drei Innenkanten, Strich 3×, Lücke 3,2× Linie, runde Enden.
BEDEUTUNG, überall gleich: ohne Band = nur eingetragen · Band = unterwegs, in Zustellung, auch Problem · Band und Etikett = abholbereit · offen = Retoure noch bei dir · Band bei Retoure = abgeschickt · gestrichelt = nichts da · zugestellt oder Geld da = kein Bild. 36 statt 44 breit = noch kein Tag bekannt.
Jeder Stand steht immer auch als Wort da.

12 APP-SYMBOL
Idee: Die Kachel selbst ist das Paket. Man sieht nur seine obere Ecke, das Klebeband läuft über die Kante und ist unten abgerissen. Kein freigestellter Karton.
symbol-hell.png, symbol-dunkel.png, symbol-einfarbig.png: je 1024×1024, eckig, ohne Durchsichtigkeit. Quellen als .svg daneben.
Hell: Deckel #E9F1FC, vorn #C3D7F3, Seite #9DB9E2, Linie #34507E 22 breit, Band #FF6A4D und #F0552F. Dunkel: #4A6CA5, #24406F, #182C50, Linie #D6E4FF, Band #FF7A5E und #F0552F. Einfarbig: Graustufen, Band weiß; iOS färbt es ein.
29 und kleiner ohne Linien (symbol.py, klein=True); mit einer einzigen 1024er Datei verkleinert iOS selbst, auch das bleibt lesbar.
Ersetzt die pinke P-Marke und braucht das Ja des Inhabers.

13 BEWEGUNG, GROSSE SCHRIFT, VORLESEN
„Abgeholt“: Erfolgs-Ruck. 0 bis 0,25 s reißt das Band am ersten Strich, der Rest kippt 6°, fällt 48 und blendet aus. 0,20 bis 0,45 s gleitet der Kopf 40 nach links und blendet aus, die nächste Abholung rückt nach (spring 0,35 / 0,9). Danach speichern, 5 s „Rückgängig“ über der Leiste.
Neuer Stand „Unterwegs“ bei einem Paket ohne Band: Band zieht sich in 0,3 s von hinten nach vorn. Speichern selbst hat keine Paketbewegung.
Bewegung reduzieren: nur 0,2 s Überblenden, Ruck und Rückgängig bleiben.
Ab Bedienungshilfen-Größe 1: alle Paketbilder und Bänder aus, Datum auf Start aus, alles untereinander ab x 24. Titel und Namen bis zur höchsten Stufe (53/60), Nebentext und Knopf höchstens Stufe 3 (im Bild 38/45 und 40), Code 88 auf Abholen, 80 auf Start. Knopf 84. Abholen: Name, Code, Frist, Knopf, Ort, Ändern. Start-Zeile: Name, Code, Frist, Ort. Silbentrennung an. Leiste fest, langes Drücken vergrößert.
VoiceOver: Bilder aus. Titel ist Überschrift. Zeile ein Element: „Kinderbett, Hermes, Problem“. Abholen: „Winterjacke, Code 4 8 2 9 1 3, Packstation 127, Lindenstraße 4, abholen bis Dienstag, 29. Dezember, noch 6 Tage“; Band stumm. Stand: „Stand, In Zustellung, trägst du selbst ein“. Retourensumme: ein Element mit allen drei Zeilen. Rotor-Aktionen: Abgeholt, Ist angekommen, Löschen. Nach „Abgeholt“ Fokus auf die nächste Abholung.

14 DATENABGLEICH (geprüft an Models.swift, Carriers.swift, Views)
Vorhanden: Name, Nummer, Dienst (12), acht Stände, erwarteter Tag, Verlauf mit Zeit und Herkunft, Notiz, Abholcode, Art des Orts, Adresse, Frist; Retoure mit Name, Laden, Betrag, Zurück bis, Abgeschickt am, Nummer, Geld bis, Geld da am. Gratisgrenzen 5 und 2. Preise 9,99 und 1,99, 7 Tage.
Berichtigt gegenüber B2: „Verspätet“ heißt in der App „Verzögert“. Zustellversuch und Überfällig fehlten.
Mehr als 5 offene Sendungen gibt es nur mit Plus; das Probebild mit 20 zeigt also Plus.
Neu zu bauen, noch nicht in der App: Rückgängig, eigene Archivseite, Tausch in der Abholliste, „2 weitere abholen“, Aufklappen der heutigen Namen, Frist erst nach Eingabe. Neue Texte in allen acht Sprachen: Heute: %@ · Heute: %d Pakete · %@ abholen · %d Pakete offen · %d weitere abholen · Zugestellt (%d) · Trägst du selbst ein · An %@ geht nur die Nummer. · Ist angekommen · Angaben ändern · für %@, schon zurückgeschickt · für %d Retouren, schon zurückgeschickt · Zurückschicken bis %@ · Geld bis %@ erwartet · Erledigt (%d) · Neu scannen · Anderen Dienst wählen · Was ist drin? (freiwillig) · Frist eintragen · Was gespeichert wird · unbegrenzt · Alle Erinnerungen · Werbefrei, ohne Konto · Rückgängig.
Entfällt: Pink, Abholschein mit Lochreihe, Wochenstreifen auf dem Start, Dienst-Farbpunkte, Auswahlblatt am Plus, Symbole und Zahl in der Leiste, Reiter „Ich“, WillkommensBild und KassenBild.

15 ABWEICHUNGEN VON URTEIL2
Das Band beim Problem bleibt (Karton ist unterwegs); nur das Wort warnt. Symbol: statt nur vergrößertem Karton die Ecke als ganze Kachel, damit Band und Riss bei 29 fast die halbe Breite haben. Retourenabstand 28 statt 24, weil die Zeilen dreizeilig sind.
