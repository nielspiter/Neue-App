Avinota (Startbahn), Fassung G: allein gültige, vollständige Bauvorgabe. Nur die Änderungen gegenüber der heutigen App; was hier nicht steht, bleibt.
Bilder: G.jpg (20 Bildschirme), G-probe.jpg (10: dunkel, größte Schrift, Polnisch, Französisch, kleines iPhone). Zeichnung zum Nachrechnen: mkG.py, Funktionen bahn() und spaet().
Maße in pt bei 393 Breite. Bei Widerspruch gilt dieser Text. Die Uhr in der Statusleiste passt in den Bildern zur Restzeit. Jeder Abschnitt endet mit seiner Abnahme.

0 BLEIBT UNVERÄNDERT
Farben (Palette), Schriften Outfit und Onest, Rand 18, Bordkarte mit Ecke 18, runder Knopf 56, grüner Doppelpunkt, Umstiegsbalken, Rechenregeln (EU 261, Umstieg), Scanner, Hinweiszeilen (Beispiele, Mitteilungen aus, annulliert), Kauf-Ablauf, Reiter. Keine neuen Daten.
ABNAHME: Vorhandene Tests zu EU 261, Umstieg, Erinnerungen und Gratis-Grenze laufen unverändert.

1 DIE BAHN: EINE LINIE, DREI HALTE, EIN FLUGZEUG (ersetzt RunwayPlan, RunwayGeometry, RunwayLine)
Warum: Striche laden zum Zählen ein, und jeder Wechsel des Maßstabs lässt das Flugzeug springen. Darum keine Striche und kein Maßstab. Die Bahn zeigt, zwischen welchen Halten des Reisetags man steht.
Breite B = Inhalt (357 bei 393). Linie 4 stark, runde Enden, von 2 bis B-24. Schwelle B-16 bis B: 4 Streifen 16×3, Abstand 3, grün. Hinter dem Flugzeug Tinte #142338 / #EEF2F8, davor #C3CBD8 / #465267, je 4 Luft zum Flugzeug. Der dunkle Teil erscheint erst ab 8 Länge.
Halte: Ring außen 12 (Radius 5, Strich 2). Mitte bei 26 + Anteil × (B-50). Beide eingetragen: Los 0,56 · Boarding 0,78. Nur einer: 0,60. Keiner: kein Ring.
 Kommend: innen Grundfarbe, Rand Nebentext #55617A / #9AA8BB; der nächste Halt hat den Rand in Tinte. Erreicht: ganz gefüllt in Tinte.
Flugzeug 26 breit, gerechnet wird die Nase. Es verdeckt nie einen Halt: Vor einem Halt endet sein Weg 6 vor dem Ring (Mitte - 11), nach einem Halt beginnt er mit dem Heck 6 hinter dem Ring (Mitte + 37). Vor der Schwelle endet er 6 vor dem Linienende (B-30). Bahnanfang: Nase 26.
 nase = von + (bis - von) × (z1 - rest) / (z1 - z2), z = Minuten vor Abflug: Anfang 1440, dann Los, Boarding, Abflug 0. Mehr als 24 h: Nase 26.
 Prüfwerte B 357, Los 150, Boarding 40: 22 h 41,0 · 20 h 55,9 · 3 h 183,2 · 45 min 253,6 · 30 min 308,6. Ringe bei 197,9 und 265,5.
 Ohne Halte: 22 h 51,1 · 20 h 76,2 · 3 h 289,4 · 45 min 317,6.
 In der Minute, in der ein Halt erreicht ist, rollt das Flugzeug über ihn hinweg (Abschnitt 9).
 Los nach Boarding oder nach Abflug, oder früher als 24 h: diese Zeit weglassen.
Beschriftung 16 unter der Linie: mittig unter dem Ring Wort 13 und darunter Uhrzeit 13; rechts bündig „Abflug“ und darunter IMMER die Abflugzeit („06:50“), auch ohne Halte und an jedem Tag. Alles Nebentext Regular; der Halt, den der Titel nennt (Abschnitt 2), Tinte Semibold. Links steht nichts. Höhe 68.
Die Halte stehen immer da, nicht erst in den letzten drei Stunden; edit.dayFooter: „Diese Uhrzeiten stehen auf der Startbahn.“
ABNAHME: Prüfwerte der Nase ±0,5. In keinem Zustand überdeckt das Flugzeug einen Ring (Test über alle Minuten 1440 bis 0, mit 0, 1 und 2 Halten). Die Abflugzeit ist auf Start immer ohne Rollen sichtbar.

2 START
DIE REGEL: Titel und größte Zahl meinen immer dasselbe Ereignis, und zwar das nächste.
Aufbau: Zeile 15 Nebentext „Heute ab Wien · Do. 24. Dez.“ · Titel 30/38 Medium · 4 · größte Zahl 72 mit grünem Doppelpunkt, rechts „Terminal 3 · Gate“ 13 und „F 27“ 28 Light · 12 · Bahn 68 · 32 · Flugzeile · 32 · Umstieg · 28 · weitere Flüge.
 mehr als 24 h: „Abflug in 4 Tagen“ + Abflugzeit
 bis 3 h vor dem ersten eingetragenen Halt: „Abflug in 20 h“ + 06:50
 danach bis Los: „Los in 30 min“ + 04:20 · bis Boarding: „Boarding in 5 min“ + 06:10 · bis Abflug: „Abflug in 30 min“ + 06:50
 ohne Halte immer Abflug. Im Moment selbst: „Jetzt los“, „Boarding jetzt“, „Abflug jetzt“ bis zur nächsten Minute.
 in der Luft: Zeile „Nach Frankfurt · laut Plan unterwegs“, „Ankunft in 43 min“ + 08:15 (Ortszeit), statt der Bahn die Streckenlinie mit VIE und FRA.
 Dauer wie heute gerundet („2 h 10 min“, über 12 h nur Stunden). Titel einzeilig, verkleinert bis 80 %. Es gibt keine zweite Restzeit und keine Zeile unter der Bahn.
Zeile oben: „Heute ab …“, „Morgen ab …“, sonst „Ab New York“, immer mit Datum.
Ohne Gate: „Terminal“ über „3“. Ohne beides bleibt rechts leer.
FLUGZEILE statt Bordkarte, ohne Rahmen und Kerben, höchstens 56 hoch: links „VIE → FRA“ 22/30 Light, rechts auf derselben Grundlinie „Sitz 14A“ 17; darunter 4, „OS 111 · 1 h 25 min“ 13. Ohne Umstieg zusätzlich „ · Ankunft 09:25“, am Folgetag „ · Ankunft 09:25 am Mi. 30. Dez.“. Ohne Sitz bleibt rechts leer. Antippen (ganze Breite, mindestens 56) öffnet den Flug.
Umstieg wie heute; rechts unter 10:05 steht „LH 400 Frankfurt → New York“ statt „Abflug“ und öffnet diesen Flug, der dann nicht noch einmal folgt. In der Luft entfällt links 08:15.
WEITERE FLÜGE: „New York → Wien“ 15 Semibold, darunter 4, „Di. 29. Dez. · 18:40 · OS 88“ 13. Je Flug 28 Abstand, Tippfläche mindestens 44. Keine Uhrzeitspalte, kein Wort „Danach“, keine Linie.
Fehlen Sitz, Boarding und Losfahren: Textknopf „Sitz, Boarding und Losfahren ergänzen“ nach der Flugzeile, öffnet „Ändern“.
Verspätet eingetragen: Titel, Zahl und Bahn rechnen mit der neuen Abflugzeit.
ABNAHME 24. Dez.: 3:50 „Los in 30 min“ + 04:20 · 6:05 „Boarding in 5 min“ + 06:10 · 6:20 „Abflug in 30 min“ + 06:50 · 23. Dez. 10:50 „Abflug in 20 h“ + 06:50. Kein gerahmtes Element auf Start. Bei jedem Flug stehen Start und Ziel ohne Öffnen da, auch Polnisch und Französisch.

3 EIN FLUG
Zurück, rechts Teilen-Zeichen und „Ändern“ · 8 · Titel · Datum 15 ausgeschrieben · 16 · Bordkarte 206 mit „OS 111 · 1 h 25 min · 621 km · A320“ · 28 · „Abflug in 20 h“ 17 Semibold (derselbe Satz wie der Titel auf Start) · 8 · Bahn · 28 · Zeile „Ihre Rechte“ 64 · 16 · Herkunft 13.
Abschnitt „Angaben“ mit „Strecke“ entfällt. Gepäckband, Terminal bei Ankunft, Buchungscode erscheinen nur, wenn eingetragen, als Zeilen 52 vor „Ihre Rechte“.
Zeile „Ihre Rechte“, kommender Flug: „Ab 3 h Verspätung voraussichtlich 250 €“ (Betrag aus der Strecke: bis 1.500 km 250, bis 3.500 km und innerhalb der EU 400, sonst 600; nur wenn die Verordnung für die Strecke gilt, sonst entfällt die Zeile). Tippen öffnet die Erklärung hinter „Mehr“. Gestörter Flug: bestehender Text mit Betrag, öffnet den Fall.
Vergangener Flug: statt der Bahn die Streckenlinie, keine Restzeit.
ABNAHME: Titel vor Datum; Teilen und Ändern bei jeder Schriftgröße erreichbar; keine Angabe doppelt außer der Abflugzeit an der Bahn.

4 NEU
Je Zustand genau ein voller Knopf, beide in derselben Karte mit Abriss.
Noch keine Nummer: Code 112 · 20 · „Bordkarte scannen“ voll · 8 · Hinweis 13 · Abriss bei 262 · „oder Flugnummer“ · Platzhalter 40 in #A9B4C6 / #5B6980 · Tage · Hinweis 13. Karte 518.
Nummer eingetippt (ab gültiger Nummer): Code · 12 · „Bordkarte scannen“ als Textknopf · Abriss bei 204 · „Flugnummer“ · Eingabe 40 in Tinte, Strich 1,5 grün · Tage · 20 · „Weiter“ voll. Karte 500. Bei offener Tastatur rückt die Karte so weit hoch, dass „Weiter“ 12 über ihr steht. Der bisherige feste „Weiter“-Knopf entfällt.
Tage: Monat einmal darüber („Dezember 2026“ 13; bei Monatswechsel „Dezember / Januar“). Vier Felder und „Datum“ mit Kalender 20, je 64×60, ohne Abstand, das erste beginnt genau an der Textkante 16, innen je 8. Wort 13, Tag „23.“ 17 Semibold. Gewählt: Fläche #EEF6E9 / #1B2A14, Rand 1,5 grün. Zu lange Wörter kürzen (Französisch „Auj.“). Gestern über „Datum“.
Code: Er ist eine Zeichnung und kein Code. 15×15 Punkte mit runden Punkten (Durchmesser 80 % der Zelle), in der Mitte ein runder Rahmen 5,4 Zellen breit, 0,8 stark, mit rundem Kern 1,8. Keine Ausrichtungsmarken, kein ruhiger Rand, darum für kein Lesegerät ein gültiger Code. Punkte als feste Liste aus mkG.py übernehmen, nicht bei jedem Start neu würfeln. Farbe Tinte, im Leerbild #A9B4C6 / #5B6980. Darüber die grüne Suchlinie 2, je 14 überstehend. Nicht antippbar, VoiceOver stumm. Der alte Strichcode (BarcodeArt) entfällt überall.
Blatt „Strecke und Zeiten“: Zeilen 52, „Speichern“ fest unten, Reisetag gleich mit eintragbar (freiwillig, bestehende Felder).
ABNAHME: Je Zustand genau ein voller Knopf. Kein Lesegerät erkennt die Zeichnung als Code (mit der iPhone-Kamera und dem eigenen Scanner geprüft). Text im Tagesfeld mindestens 8 vom Rand.

5 RECHTE
Titel · 20 · Betrag 72/76 (heute 48) · „voraussichtlich offen aus 2 Flügen“ 15 · 32 · erster Fall: Name 17 Semibold, Datum 15 · 16 · Verspätungsbahn über die volle Breite · 16 · Knopf „250 € fordern“ · 8 · „voraussichtlich, pro Person“ 13 mittig · 24 · „Weitere“ · Zeilen 64.
Verspätungsbahn (ersetzt DelayLine), 72 hoch: oben die Dauer „3 h 41 min“ 13 Semibold, ihre Mitte genau über der Mitte des Flugzeugs (am Rand höchstens so weit verschoben, dass sie nicht übersteht). Darunter Linie, Schwelle und Flugzeug. Unten links „pünktlich“ 13, „3 h“ 13 mittig unter der Schwelle.
Schwelle beginnt bei T = 70 % der Breite = 180 min, Maßstab davor und dahinter gleich: Nase = Minuten × T / 180, mindestens 26, höchstens B-2. Ab 180 min steht das ganze Flugzeug mit mindestens 10 Abstand hinter der Schwelle. Prüfwert 221 min: Nase 306,9, Mitte 293,9. Zwischen Schwelle und Flugzeug keine Linie.
Unter 3 h: Flugzeug höchstens 6 vor der Schwelle, Rest bis dahin hell, kein Knopf; „pünktlich“ entfällt unter 60 min. Fall dazu: Überschrift „Voraussichtlich kein Anspruch“ 28, „Geld gibt es erst ab 3 Stunden Verspätung bei der Ankunft.“, Bahn, Gründe, „Angaben korrigieren“. Annulliert oder nicht mitgenommen: keine Bahn, stattdessen das Wort in der Datumszeile.
Es gibt genau einen grünen Knopf. In „Weitere“ steht „250 €“ 17 Semibold, darunter „voraussichtlich“ 13, und ein Pfeil, „gefordert 12.12.“, „kein Anspruch“ oder die offene Frage. Der erste Fall steht nicht noch einmal in der Liste. Reihenfolge wie heute: der jüngste offene Fall zuerst.
Fall: Titel „Palma nach Wien“ 28 · Betrag 72 · „pro Person, voraussichtlich, je nach Grund“ 15 (bei klarer Lage ohne „je nach Grund“) · Bahn · Gründe als Zeilen 52 · Frist · „Schreiben an die Airline kopieren“ · „Als gefordert markieren“ · „Angaben korrigieren“ · voller Hinweis. Fragen (Ersatzflug, Airline) wie heute zwischen Betrag und Gründen, ohne graue Fläche.
ABNAHME: Jede Geldsumme trägt „voraussichtlich“ direkt daneben oder darunter, auch im Logbuch, im Flug und im kopierten Hinweis der App (nicht im Schreiben an die Airline). Genau ein grüner Knopf. Text und Flugzeug mittig auf ±1.

6 LOGBUCH
Zahl 72, sonst wie heute. Zeilen: Flugzeug 22. Statt „250 € prüfen“ steht „250 € fordern“ 15 Semibold grün, darunter „voraussichtlich“ 13; öffnet denselben Fall. Leer: bestehender Satz.
ABNAHME: Dieselbe Handlung heißt in Rechte und Logbuch gleich („%@ fordern“, ein einziger Textschlüssel).

7 BEZAHLSEITE
Auswahl als Bordkarte: links Name, Testzeit, Monatswert; hinter dem Abriss (128 breit) der Preis 26 Outfit Light und „pro Jahr“ 13. Jährlich 92 hoch, monatlich 68, 12 Abstand. Gewählt: Rand 2 grün, auch um die Kerben.
Der volle Abbuchungsbetrag bleibt der größte Preis. Tabelle Zeilen 48: Kommende Flüge (3 / „ohne Limit“ statt „∞“), Erinnerungen vor Abflug, Logbuch als Tabelle. Die Zeile „Rechte-Prüfer“ entfällt, der Satz unter dem Titel sagt es schon. Erinnerung 13: „Wenn Sie Mitteilungen erlauben, erinnern wir Sie an Tag 5, bevor der Gratis-Test endet.“ Tag aus Reminders.trialReminderDay(trialDays:), nie selbst rechnen (heute testTage - 1); bei 7 Tagen Tag 5. pay.notification sagt darum „endet in zwei Tagen“ statt „endet morgen“, geplant für denselben Tag. Fuß deckend mit Linie, ohne Verlauf. Der Gratis-Satz entfällt; Abotext und Verweise folgen rollend mit 24 Abstand. „Beispielpreise …“ auf keinem Werbebild.
Größte Schrift: „19,99 € pro Jahr“ und „2,99 € pro Monat“ je eine Zeile 28, ohne Abschnitt; Untertitel und Testhinweis erst darunter, damit beide Preise ohne Rollen stehen.
ABNAHME: „Tag 5“ auf der Seite und Tag der geplanten Mitteilung stimmen überein; beide Preise bei größter Schrift ohne Rollen; keine halbe Zeile über dem Knopf.

8 BEGRÜSSUNG, LEER, ICH
Begrüßung: ein Bild, ein Satz, ein Knopf. Titel „Wissen, wann es losgeht“ 30, y 106 · 32 · 06:50 in 72 mit grünem Doppelpunkt · 16 · Bahn (Stand 20 h vorher), 18 breiter, sodass die Schwelle am rechten Bildrand endet; „Abflug 06:50“ bleibt am Textrand · 32 · „Bordkarte scannen, Umstieg sehen, Entschädigung prüfen.“ 17. Karte, „Beispiel“ und „Ohne Konto …“ entfallen (steht im Datenblatt; „Uhrzeiten tragen Sie selbst ein“ steht in Neu). VoiceOver sagt „Beispiel“ dazu. Höhe unter 700: Titel y 48, Abstände 16 und 24.
Leer: Karte 262 hoch, leere Kürzel, Abriss bei 110, Code 112 blass. Bei größter Schrift bleibt nur der obere Teil, 96 hoch.
Ich: Titel, darunter „6 Flüge, 3 kommend“ 15 (ersetzt zwei Zeilen) · Abo · Einstellungen · „Daten und Hilfe“. Erinnerungen ohne Plus: rechts „Plus“ in Grün statt eines Schalters, der nichts bewirkt; mit Plus der Schalter. „Beispiel ansehen“ bleibt, nach „Datenblatt“ nur ohne eigene Flüge. „Alle Daten löschen“ und Version am Ende.
Menüzeichen „Rechte“: Waage statt Gewicht. Feld 24, Strich 1,75, runde Enden: Säule (12;3,5) bis (12;20), Fuß (7,5;20,5) bis (16,5;20,5), Balken (4,5;7,5) (12;5,5) (19,5;7,5), je Seite zwei Fäden von (5;7,5) nach (2;14) und (8;14) mit Schale darunter, rechts gespiegelt.
ABNAHME: Begrüßung bei 375×667 mit mindestens 40 Luft vor dem Preishinweis. Drei Unbeteiligte deuten die Waage ohne Beschriftung als Recht.

9 BEWEGUNG
Das Flugzeug rückt jede Minute ohne Animation. Beim Erreichen eines Halts rollt es in 0,6 s über ihn, der Ring füllt sich, Titel und große Zahl wechseln gemeinsam mit Überblenden. Beim Öffnen rollt es einmal in 0,6 s (ease-out) vom Bahnanfang an seinen Platz, die dunkle Linie wächst mit. Abheben beim Abflug wie heute. Rechte: Flugzeug rollt in 0,7 s über die Schwelle.
Bewegung reduzieren: sofort am Platz, Abflug nur Überblenden.
ABNAHME: Titel und Zahl zeigen nie für einen Moment verschiedene Ereignisse; mit „Bewegung reduzieren“ rollt nichts.

10 GRÖSSTE SCHRIFT
Titel höchstens 40, Text höchstens 36/43, Knopf 34 mindestens 84 hoch, Zeit höchstens 112, Betrag 88.
Start: „Heute ab Wien“ 36, Titel 40, Zahl 112, Bahn ohne Beschriftung, dann die übrigen Zeiten als Zeilen („Boarding 06:10“, „Abflug 06:50“), 16, Terminal, Gate, Sitz je eine Zeile, Linie, Umstieg.
Rechte: Betrag, erster Fall, Bahn mit „3 h“ 28, Knopf; alles ohne Rollen. Detail: Teilen als Textknopf am Seitenende.
Höhe unter 700: weitere Flüge liegen unter dem Rand, sonst gleich.
ABNAHME: Titel, größte Zahl und Abflugzeit ohne Rollen; „250 € fordern“ ganz sichtbar; kein Wort abgeschnitten.

11 VOICEOVER
Bahn ein Element: „Los 4 Uhr 20 vorbei, Boarding 6 Uhr 10, Abflug 6 Uhr 50.“ Zeile oben, Titel und Zahl sind ein Element davor: „Heute ab Wien, Donnerstag, 24. Dezember. Boarding in 5 Minuten, 6 Uhr 10“. Verspätungsbahn: „Ankunft 3 Stunden 41 Minuten später, ab 3 Stunden gibt es Geld“. Umstieg wie heute, der Anschluss als eigene Taste.
ABNAHME: Jede Zeit wird höchstens zweimal gelesen (Titel, Bahn).

12 NEUE TEXTE (acht Sprachen)
Heute ab %1$@ · %2$@ (ebenso Morgen, Ab) · Los in %@ · Boarding in %@ · Abflug in %@ · Jetzt los · Boarding jetzt · Abflug jetzt · Terminal %@ · Gate · Wissen, wann es losgeht · Geld gibt es erst ab 3 Stunden Verspätung bei der Ankunft. · %@ fordern · pünktlich · Ankunft in %@ · Nach %@ · laut Plan unterwegs · Ankunft %1$@ am %2$@ · voraussichtlich · voraussichtlich offen aus %d Flügen (Mehrzahl) · voraussichtlich, pro Person · Sitz %@ · Sitz, Boarding und Losfahren ergänzen · Ab 3 h Verspätung voraussichtlich %@ · Ihre Rechte · Datum · ohne Limit · %1$d Flüge, %2$d kommend · Daten und Hilfe · pro Person, voraussichtlich, je nach Grund · neuer edit.dayFooter.
Polnisch: Städtenamen lassen sich nicht beugen. Zeile oben darum „Odlot jutro: Wiedeń“, „Odlot dziś: Wiedeń“.
Polnisch auch „Boarding za %@“, „Wyjście za %@“, „Odlot za %@“.
Französisch: runway.leave „Partir“ statt „Départ“, sonst steht „Départ“ zweimal auf der Bahn.
Geändert: pay.notification „… endet in zwei Tagen.“
Entfällt in der Anzeige: flights.after, flights.check, time.left auf Start, detail.facts, detail.distance, rights.claim, rights.claimFor, me.upcoming, paywall.free.
ABNAHME: scripts/check_strings.py ohne Meldung in allen acht Sprachen; kein Städtename in falschem Fall.

13 BEISPIELDATEN FÜR BILDER
OS 111 Do. 24. Dez. 2026 06:50, Los 04:20, Boarding 06:10, Gate F 27, Sitz 14A, Terminal 3, Ankunft 08:15. LH 400 10:05. OS 88 Di. 29. Dez. 18:40, Ankunft 09:25 am 30. Dez. Rechte: EW 9581 +3 h 41, LX 1571 annulliert, TP 1271 +12 min. Diese Zeiten in jedem Bild gleich, auch auf der Begrüßung. ShotDemo muss dafür Los, Boarding, Gate, Sitz und Terminal eintragen.
ABNAHME: Uhr in der Statusleiste und Restzeit passen auf jedem Foto zusammen.

14 NÖTIGE FOTOS (screenshots.txt; * = neu oder geändert; Uhr mit simctl status_bar setzen)
1-begruessung · 2c-leer · 2-fluege* (-shotRest 20, Uhr 10:50) · 2-fluege-22-stunden* (22, 8:50) · 2-fluege-3-stunden* (3, 3:50) · 2-fluege-45-minuten* (0.75, 6:05) · 2-fluege-30-minuten* (0.5, 6:20) · 2-in-der-luft* (-shotAir 0.5, 7:32) · 2-nur-ein-flug* (-shotOnly OS88) · 2b-detail · 3-neu · 3b-neu-nummer* (-shotNumber OS111) · 3c-strecke* (-shotManual YES) · 4-rechte · 4b-fall* (-shotCase EW9581) · 4c-kein-anspruch* (-shotCase TP1271) · 5-logbuch · 6-ich · 7-bezahlseite
Dunkel: 10-fluege (45 Minuten) · 10-rechte* · 10-neu-nummer*
Sprachen: 11-en-fluege · 11-pl-fluege (45 Minuten) · 11-fr-fluege* · 11-pl-begruessung
Größte Schrift: 8-fluege (3 Stunden) · 9-rechte · 9-ich · 9-leer · 9-detail · 9-logbuch · 9-begruessung* · bezahlseite
Kleines iPhone (375×667): 12-fluege* (3 Stunden) · 12-begruessung*
ABNAHME: Alle Fotos aus demselben Bau; je Foto Vergleich mit dem gleichnamigen Bild in G.jpg oder G-probe.jpg.
