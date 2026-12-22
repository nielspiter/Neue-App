# Astrologie („Aspekta“): Funktionsprüfung 22.12.2026
Zweig claude/astrologie-leitbild, Commit b8e3e6740. **Urteil:** Der Rechen-Kern stimmt im Grundsatz (Sonne, Mond, Zeichen, Aszendent, Häuser), aber der als „ehrlich“ beworbene Muster-Bericht erfindet bei reinem Zufall in 74–95 % der Fälle ein Muster, die Geburtszeit im Vergleich wird verworfen, und Tagebuch-Fotos sind nach dem Sichern nie wieder zu sehen.

## Gegenrechnung (unabhängig: Swiss Ephemeris 2.10 über pyswisseph; 3000 Zufallszeitpunkte 1920–2050, Breite ±65°, Swift-Code der App unverändert auf Linux übersetzt)
| Größe | größte Abweichung | falsche ganze Gradzahl angezeigt |
|---|---|---|
| Sonne / Mond | 0,017° / 0,094° | 0,5 % / 2,0 % |
| Merkur, Venus, Mars | 0,025° / 0,026° / 0,051° | 0,8–1,2 % |
| Jupiter / Saturn | 0,164° / 0,179° | **4,7 % / 7,7 %** |
| Uranus, Neptun, Pluto, Mondknoten | ≤ 0,040° | 0,2–1,4 % |
| Aszendent / MC / übrige Häuserspitzen (Placidus) | 0,056° / 0,005° / 0,015° | 0,3 % / 0,2 % |
| Höhe Sonne / Mond (mit Parallaxe) | 0,018° / 0,147° | – |
Mond-Auf-/Untergang (18.12.2026): Wien Aufgang App 13:30, richtig 13:17:53 (**12 Min. zu spät**), Untergang 3½ Min. zu spät; Sydney Aufgang 9 Min. zu spät. Ursache: Viertelstunden-Raster ohne Lichtbrechung.

## Funktionen
| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Planeten, Mond, Mondknoten im Zeichen | SOLL P1 | geht | Tabelle oben; Jupiter/Saturn grob |
| Aszendent, MC, Häuser bis 66° Breite | P1 | geht | Tabelle oben |
| Häuser über 66° Breite | P1 | halb | Chart/Ephemeris.swift:houses wechselt still auf ganze Zeichen, Text sagt weiter „Häuser nach Placidus“ (ChartScreen `chart.houses.note`) |
| Häuser-System umstellbar | P1 | fehlt | `HouseSystem` existiert, keine Auswahl in ProfileScreen |
| Mond ohne Geburtszeit | P1 | halb | Mittag angenommen, Zeichen wird als sicher gezeigt, auch wenn der Mond am Tag wechselt |
| Zeitzone/Sommerzeit am Geburtsort | P2 | geht | `BirthStore.instant`, Test Wien 1995; Zeitzone fehlt bei Apple → still iPhone-Zeitzone (BirthSetupView:search) = falsches Horoskop |
| Ortssuche ohne Netz | P2 | halb | Fehler wird verschluckt, Liste bleibt leer |
| Tagessatz + 3 Tun / 3 Lassen mit Grund | P3 | halb | Rechnet mit „jetzt“: Satz wechselt zwischen 7 und 21 Uhr an 5 %, Tipps an 33 % der Tage |
| Transite „Tiefer schauen“ mit Dauer | P4 | halb | Orbis ja, Anfang/Ende fehlt |
| Mondbogen (Aufgang, Untergang) | P1/V1 | halb | bis 12 Min. falsch; Geburtsort im Ausland wird ungenannt und in iPhone-Zeit gezeigt |
| Mondphase | Marktführer | fehlt | im ganzen Quelltext nicht vorhanden |
| Himmel: Höhe/Richtung, Kamera-Einblendung | V1 | geht (Rechnung) / am Gerät ungeprüft (Kompass, Kamera) | SkyTests, Tabelle oben |
| Tagebuch schreiben (Foto, Satz, Stimmung) | V2 | halb | Foto und KI-Satz werden gespeichert (DiaryViews:save), aber **nirgends mehr gezeigt**; nur die letzten 5 Tage sichtbar, kein Ändern, kein Löschen |
| KI-Stichworte zum Foto | V2 | KI ungeprüft | Rezept + Beispielergebnis |
| Muster-Bericht „ehrlich“ | V2 | **Schein** | `PatternReport`: Zufallsstimmung → „Muster“ in 74 % (14 Tage), 89 % (28), 95 % (60); zählt außerdem Einträge als Tage |
| Vergleich mit Geburtszeit | P5 | **Schein** | CompanionForm: Schalter „Ich kenne die Geburtszeit“ + Uhrzeit, gespeichert wird `timeKnown: false`, gerechnet immer mit Mittag; kein Ort, Zone des iPhones |
| Vergleich per QR | P5 | fehlt | – (in der App nicht versprochen) |
| Mitteilung „Tagessatz als Mitteilung“ | P6 | **Schein** | fester Text `reminder.body`, nie der Tagessatz; Schalter bleibt an, wenn Mitteilungen in iOS gesperrt oder Daten gelöscht sind |
| Teilen als Bild | P7 | halb | nur Text (`ShareLink(item: shareText)`) |
| 8 Sprachen, Umschalter | P8 | halb | App-Texte ja; Datums-/Zeitangaben per `.formatted` in iPhone-Sprache; Kern erst nach 4e7bac5b8 |
| Bezahlseite, Plus-Grenzen | P9 | geht | StoreKit im Kern, Grenzen in CompareSection/DiarySection |
| Altersgrenze 16+ | P10 | **Schein** | `minimumAge: 16` gesetzt, aber keine Geburtsjahr-Frage; Geburtsdatum wird nicht geprüft |
| Krisen-Hinweis | P10 | geht | SupportCheck + Test |
| Export, Löschen | P11 | halb | CSV ohne Hinweis „Fotos fehlen“; Löschen lässt Standort, Erinnerungsschalter und Export-Datei liegen |
| Frage „Was interessiert dich?“ | – | **Schein** | `onAnswers: { _ in }`, Antwort ändert nichts |
Zählung: geht 7 · halb 11 · Schein 5 · fehlt 3 (dazu 1 × KI ungeprüft). Tests prüfen Rechnung und Regeln, keine Wirkung der Speicher-/Löschwege.

## Aufgaben (keine braucht den Inhaber)
- **Astrologie-P1 Muster-Bericht ohne Fehlalarme.** Problem: Zufall wird als Muster verkauft. Änderung: `DailyText.swift` – Tage statt Einträge zählen, Zufallsprobe (Mischen der Stimmungen, Vergleich mit dem stärksten Zufallsfund über alle Transite), Mindestzahl Tage. Abnahme: Test mit 200 Zufalls-Tagebüchern meldet höchstens rund 5 % Muster; ein klares echtes Muster wird gefunden.
- **Astrologie-P2 Tagebuch, in dem man wiederfindet, was man gesichert hat.** Änderung: eigener Bereich Tagebuch mit allen Tagen, Foto, Stichworten, Satz; ansehen, ändern, löschen. Abnahme: Test sichert Eintrag mit Foto, ändert und löscht ihn; Bild zeigt Fotos in der Liste.
- **Astrologie-P3 Vergleich rechnet mit Zeit und Ort der Person.** Änderung: CompanionForm mit Ortssuche; Zeit/Zone gespeichert. Abnahme: Test – gleiche Person 1 Uhr/23 Uhr ergibt verschiedenen Mond; mit Zeit und Ort gibt es ihren Aszendenten.
- **Astrologie-P4 Auf-/Untergang minutengenau, Mondphase, Ort genannt.** Änderung: neue Rechnung für Sonne und Mond (Lichtbrechung, Halbmesser, Parallaxe, minutengenaue Suche), Mondphase, Ortszeit. Abnahme: Test gegen Swiss Ephemeris an Wien, New York, Sydney, Tromsø (Polarnacht = kein Aufgang), Sommerzeit-Tagen: ≤ 2 Min.
- **Astrologie-P5 Planeten so genau wie die Großen, Grenzen gesagt.** Änderung: volle Reihen statt Näherungsbahnen; Häuser-System wählbar; über 66° sagt die App „ganze Zeichen“; ohne Geburtszeit „Krebs oder Löwe“, wenn der Mond wechselt. Abnahme: Test ≤ 0,02° für alle Körper an Referenz-Zeitpunkten; Umschalter ändert die Häuser.
- **Astrologie-P6 Ein Satz für den ganzen Tag, auch als Mitteilung; Transit mit Dauer; Teilen als Bild.** Änderung: Tagestext für den festen Tag rechnen; Mitteilungen der nächsten 14 Tage mit dem jeweiligen Satz; Schalter zeigt nur „an“, wenn wirklich geplant. Abnahme: Test 0:05 = 23:55 Uhr; Test Mitteilungstext = Tagessatz des Tages.
- **Astrologie-P7 Eingaben und Löschen ehrlich.** Änderung: unter 16 kein Weiterkommen; Ortssuche mit Fehlermeldung und Zeitzone nur vom Ort; Löschen entfernt auch Standort, Erinnerung, Export-Datei. Abnahme: Tests je Punkt.
- **Astrologie-P8 Einstiegsfrage mit Wirkung, Sprache überall.** Änderung: Frage bestimmt die Startseite (im Profil änderbar); Datum/Uhrzeit in der App-Sprache. Abnahme: Test Startseite je Antwort; Foto auf Französisch ohne deutsche Reste.
