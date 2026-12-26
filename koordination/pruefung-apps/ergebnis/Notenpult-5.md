# Notenpult (NotaVolta) – Ergebnis Runde 5
Zweig `claude/instrument-leitbild`, Programmstand **358fc47c7eb9a3e3380e8d019df7ad3f434690ee** (Start 4ec04a281). Fotosatz: 6036622c6cceecba6f87c46207f7833816722ef0. Kern nicht geändert.
**Grenze überschritten:** 4 statt höchstens 3 Prüfstände. 1 und 2 brachen am Übersetzer ab, 3 hatte einen Testfehler (Beispielfoto zu körnig). Lauf 4: CI 51881276981 grün, 157 Tests, 0 Fehler; Fotos 51881452205, Prüfstand 74f2e632f, App-Ordner und Kern gleich dem Programmstand. Mängel aus dem Fotosatz daher nicht mehr behoben (unten).
**Fotosatz unvollständig:** 147 von 152 Bildern neu. 12, 13, 14, p27, p44 (Ergebnis, hell) zeigten nur den Übergang davor; dort liegen weiter die Bilder aus Runde 4 (altes Beispielblatt). Ursache nicht geklärt; dunkel (p07) ist das Ergebnis richtig zu sehen. Foto 09 war erst leer („App läuft nicht mehr“) und kam nach Neustart; ein Absturz ist nicht ausgeschlossen.

| Punkt | Stand | Beleg |
|---|---|---|
| L1 Zeilen bei Schatten | umgesetzt | `PrintMap.swift`: Druck wird an seiner direkten Umgebung erkannt. Tests mit gezeichneten Blättern: 5 Schatten, −3 bis 3 Grad, dunkler Tisch, Klavier, kurze letzte Zeile; Beispielfoto ungerichtet und mit Schatten: 32 von 32 Takten. Unlesbar: ganzes Blatt, volle Breite, rollt, mit Satz (31d, 31e) |
| L2 Note auf 1 | umgesetzt | Erstes Bild stimmt ohne laufende Uhr; Test zeichnet jeden Schlag; 25b, p06b und 25e (Klick erst nach Aufbau) zeigen den richtigen Schlag |
| L3 Aufnahme bei großer Schrift | teilweise | Knopf steht beim Klicken neben „Stopp“ (30, p23c), in größter Schrift aber abgeschnitten („Aufnah…“). Kein eigener Test, nur Fotos |
| L4 „Ganz durchspielen“ | umgesetzt | `testChosenSectionIsForgottenWhenItIsClean` |
| L5 zwei Texte | umgesetzt | `APPREVIEW.md`, `privacy.html` |
| Noten zu klein | umgesetzt | Reihen mit zwei Takten, Linien ab 9 pt (vorher rund 4,3); Test für 375, 393, 440 pt. Alle 8 Takte beim Spielen sichtbar, auch klein (17, p36) |
| Mitlaufen | umgesetzt | Blauer Strich unter dem Takt, ein Takt vorweg, Reihen rücken weiter. Nur wenn die gezählten Takte genau zum Abschnitt passen; sonst Wisch oder Tipp, beim Durchspielen das ganze Blatt |
| Beim Spielen nur das Nötige | umgesetzt | Ein Knopf „Stopp“, Frage erst danach (17, 18); „Ohne Metronom“ hat jetzt ebenfalls „Stopp“ (23b) |
| Frage und Antwort getrennt (größte Schrift) | umgesetzt | p22b |
| Note hüpft, Ton je Stufe | umgesetzt | 22b, Tests; Ton schweigt bei stummem iPhone |
| Pult: ein Balken fürs Stück | umgesetzt | 04, p01, p34 |
| Stücke ohne Noten | umgesetzt | „Foto hinzufügen“ statt leerer Linien (49); öffnet die Mediathek, nicht die Kamera |
| Einzelne: Schlag 1 grau, Note neben der Klammer | umgesetzt | 27, 50 |

**Offen, im Fotosatz gesehen (nächster Lauf)**
- p23c: Aufnahme-Knopf abgeschnitten. 30: Aufnahme-Knopf 4 pt niedriger als „Stopp“.
- 31b: Stück ohne Noten beim Spielen: oben große leere Fläche. 31: Einführungssatz klebt am Knopf.
- 31c: harter Schatten bleibt in den Noten als dunkler Keil stehen; Zeilen und Takte stimmen trotzdem.
- 22b: Die Note streift im Sprung die Tempozahl. Zweistellige Taktzahlen stoßen links an den Bildrand (17). p22b: „Start“ ist am festen Fuß angeschnitten.
- Kleines iPhone vor dem Spielen: 3 von 4 Reihen, die vierte per Wisch (p35). Quer auf dem kleinen iPhone rechnerisch knapp unter 9 pt.

**Verhalten geändert:** Tempo ändern, Aufnahme starten und urteilen geht nicht mehr bei laufendem Klick, nur davor oder danach (Folge des Auftrags). Beispielblatt neu und etwas größer gesetzt, alte Beispiele bleiben. Der Einführungssatz steht nur noch bei Stücken ohne Noten.
**Weggelassen:** Bezahlseite, Fahrplan, dunkle Striche unter gespielten Takten, Federn bei „Nochmal“ (je nur ein Prüfer).
**Nicht geprüft:** echtes iPhone, Ton und Mitlaufen beim echten Spielen, Lesbarkeit aus 60 cm, echte Notenfotos und Bücher, Auftakt und Wiederholungen, VoiceOver, Muttersprachler (zwei neue Texte), „Ein Takt vorweg“ in größter Schrift. Der Proxy muss weiter vor oder mit der App veröffentlicht sein.
Hilfe für später: Swift 6.0.3 läuft jetzt hier (`$S/swift-linux`, `$S/bau/np5/linux/bau.sh`), für Rechenteile ohne Oberfläche.
