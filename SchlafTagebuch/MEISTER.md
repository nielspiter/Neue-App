# MEISTER Tintono (Ordner SchlafTagebuch)

Neu: **eine Sonne auf einem Horizont, in der ganzen App.** Abends tippt man auf die Sonne, sie sinkt und der Wecker ist gestellt. Morgens steigt sie mit dem Ton. Danach sagt man, wie hoch sie steht. Im Verlauf stehen dieselben Sonnen nebeneinander.
Zeichenregeln ausführbar in `arbeit/sonne.js`, Seiten in `arbeit/seiten.js`, **alle Beispieldaten nur in `arbeit/daten.js`**, neu bauen mit `arbeit/los.sh`, messen mit `arbeit/mess.js`. Bilder zeigen Inter statt SF Pro.

## Ein Satz je Seite
| Bild | Satz | groß und eigen |
|---|---|---|
| 01 Einstieg | Weckt Sie leise und wird langsam lauter. | Sonne mit Tonringen |
| 02 Nacht | Noch nicht gestellt, tippen Sie auf die Sonne. | Sonne als Knopf |
| 03 Weckzeit | Zeit wählen, Gute Nacht. | Uhrzeit als Rad |
| 04 Gestellt | Der Wecker ist gestellt: leise ab 6:40, laut um 7:00. | Weckzeit, Glut am Horizont |
| 04b Nachts | Es ist 3:12, der Wecker steht. | jetzige Uhrzeit |
| 05 Klingelt | Der Ton wächst, stehen Sie auf. | Sonne mit Tonringen |
| 06 Morgen | Wie war die Nacht? | Sonne mit Notenwort |
| 07 Verlauf | Früher im Bett: Morgens ging es besser. | sieben Sonnen mit Noten |
| 08 Bezahlseite | Plus zeigt, nach welchen Abenden Sie besser aufwachen. | zwei Sonnen mit Noten |
| 09, 09b größte Schrift | wie 02, Fließtext 53 pt, oben und gerollt | Sonne als Knopf |

## Am Code geprüft (Runde 2)
- **Schlummern:** `AlarmEngine.snooze` setzt die Weckzeit auf jetzt + Schlummerzeit, der leise Vorlauf dauert dann höchstens 2 Minuten (`AlarmPlan.snoozeWindow`). Alte Sicherungen werden gelöscht und neu gestellt. Wer um 6:55 tippt, wird also um 7:04 laut geweckt; um 7:01 klingelt nichts. Darum steht auf dem Knopf „Schlummern bis 7:04 / 4 Minuten nach Ihrer Weckzeit“. Unterzeile nur, wenn das Ergebnis nach der gestellten Zeit liegt (`Night.alarmTime`, bleibt beim Schlummern unverändert). Nach der Weckzeit nur „Schlummern bis …“.
- **Fehler im heutigen Code:** Tippt man früh im Vorlauf (6:42), wird es 6:51 voll laut, also VOR der gestellten Zeit 7:00, und 7:00 entfällt. Beim Bau: neue Zeit = das Spätere aus „jetzt + Schlummern“ und gestellter Weckzeit; Knopf dann „Schlummern bis 7:00“ ohne Unterzeile. Test für 6:42 und 6:55, auch für `systemSnooze`.
- **Sicherung 7:01:** `SystemWake.delay` = 60 s, nur ab iOS 26 mit Erlaubnis. `stop()` löscht ihn; wer aufsteht, hört ihn nie. Der Satz gilt nur bei gesetztem `safety.system`, mit dessen Uhrzeit.
- **Zeit nach dem Stellen ändern:** gibt es heute nicht. Der Motor kann es schon: `AlarmEngine.resume(NightState)` mit gleichem Beginn, neuer Weckzeit und `AlarmPlan.effectiveWindow` plant neu (`plan` zählt hoch); vorher `cancelBackups()` aufrufen und `Night.alarmTime`/`windowMinutes` speichern. **Muss mit gebaut werden, sonst „Ändern“ auf 04 weglassen.** Die Seite 03 zeigt dann als Hauptknopf „Wecker auf 7:00 stellen“, ohne „Nur Zeit speichern“. Die Nacht behält ihren Beginn.
- **„Leise ab 6:40“:** `AlarmPlan.windowStart` mit `engine.currentWindow` (verkürzt sich, wenn man sich spät hinlegt). Vorlauf 0: „Laut um 7:00, ohne Vorlauf“.
- **Nachtansicht 04b:** `NightScreen.dimmed` nach 20 s, ein Tipp hellt auf (`brighten`). Neu ist nur die Anordnung. Statt Deckkraft 0,35 feste Farben (A2A9B4), damit es lesbar bleibt. VoiceOver behält „Wecker ausschalten“. In der letzten halben Stunde vor dem Vorlauf bleibt der Knopf „Ich bin wach“ wie im Code sichtbar.
- **Gratis/Plus:** 7 Tage gratis, 30 Tage und Alle gesperrt (`TrendView.isLocked`), Vergleich der Abende Plus (`TrendView.comparison`), Protokoll als PDF Plus (`profile.pdf.locked`), Preise und 7 Tage (`Recipe.swift`).
- **Vergleich mit Sport:** aus `DemoNights.month` gerechnet: 4,3 zu 2,8, gerundet Gut und Okay (`Feeling.contrast`; bei gleichem Wort stehen dort Zahlen).

## Zeichen und Farben
- Sonne = Tag und Morgen. Ringe = der Ton klingt. Auf 03 reichen dieselben Ringe von der Sonne bis zum Griff: weiter gezogen heißt längerer Vorlauf. Die Höhe der Sonne steht auf 06, 07 und 08 für die Note, und dort steht immer das Wort dabei. Haken im Kreis = gestellt oder gewählt.
- **Orange nur noch für Sonne, Ringe und den Haken „gestellt“.** Alle Hauptknöpfe sind Tinte, nachts hell. Der Strich im Menü ist Tinte. Graue Uhrzeit = nicht gestellt, volle Farbe = gestellt.
- Akzent F59E1B wie `Palette.accent`. Sonne senkrecht verlaufend: oben FFB234, 55 % F59E1B, unten EC860C (nachts oben FFC04F, untergegangen FFC766). Kein Glanzpunkt, kein Schatten.
- Hell: Grund FFFFFF, Fläche F3F5F8, Linie E6E8EC, Tinte 191C23, Nebentext 5F6672, graue Uhrzeit und Nachbarzahlen am Rad 6E7785. Dunkel: Grund 0B0B0F, Fläche 1D1E25, Linie 303139, Tinte F3F4F6, Nebentext A2A9B4, graue Uhrzeit 7A818E. Nacht (04, 05): 000000, Fläche 1A1B21.

## Maße
- Rand 20. Kopfknöpfe 44 rund, Oberkante 58. Hauptknopf 58, auf 03 64, beim Klingeln 72; zweiter Knopf 56, Schlummern 60. Titel 27 bis 30, Einstieg 39/45. Uhrzeit 136 light, optisch bündig: bei „7“ 8 %, sonst 7 % der Größe nach links.
- Horizont: 2, runde Enden. Große Sonnen randlos, mehrere kleine von Rand zu Rand.
- Sichtbare Höhe je Note unverändert `SunShape.steps`; „Sehr gut“ schwebt 6 über dem Horizont.
- 01: Horizont y 440, Radius 74. 02 und 04: y 656, Radius 138, zu 88 % und 5,5 % sichtbar. 05: y 636, Radius 84. 06: y 430, Radius 126, Wort 44 mittig im sichtbaren Teil. 07: Radius 36, y 428 und 588, Spalten 88,3, Note 16 fett, Nacht 13. 08: Radius 80, y 372, Wort 30. 09: Radius 165, y 730.
- 03: Rad 212 hoch, Ziffern 112, Nachbarn 36, Mitte des Bildschirms. Horizont y 538 von 20 bis 373, Sonne Radius 30 bei x 343. Fünf Bögen, Radien 47, 69, 91, 113, 134, Dicken 11 bis 2,5, Winkel 80, 64, 50, 37, 26 Grad. Bei anderem Vorlauf die Radien anteilig zwischen Sonne und Griff; je 4 Minuten ein Bogen, höchstens fünf; ohne Vorlauf keiner. Griff 36, Tippfläche 44.
- Ringe 01 und 05, Abstand zum Sonnenrand / Dicke: 22/13, 48/10, 71,5/7, 91,5/4,5, 107,5/2,5. 05: Anzahl = aufgerundet 5 × Anteil des Vorlaufs, mindestens einer.
- Größte Schrift: Text 53/58, Uhrzeit 150. Die Seite rollt, die angeschnittene erste Zeile zeigt, dass es weitergeht. Die Leiste wächst wie bei iOS nicht mit, langes Drücken zeigt sie groß (`UILargeContentViewer`).
- Niedrige iPhones: Radius auf 02 folgt dem Platz, mindestens 96.

## Bewegung
- 01: Sonne steigt (0,6 s), dann erscheinen die Ringe von innen nach außen (je 0,12 s).
- 02 zu 04: Sonne sinkt in 0,8 s auf 5,5 %, Grund wird dabei schwarz, Uhrzeit wechselt von Grau zu Weiß, „Noch nicht gestellt“ blendet in den Haken und „Wecker gestellt“ über, Erfolgs-Haptik. Haken erst, wenn die Nacht wirklich läuft. Horizont, Tag und Uhrzeit bewegen sich nicht.
- Von 03 aus: Seite schließt, 02 ist kurz sichtbar, dann derselbe Übergang.
- 05: Sonne steigt minütlich weich, neuer Ring blendet ein. 05 zu 06: Grund wird hell, Sonne bleibt stehen, die Ringe verschwinden.
- 04 zu 04b: nach 20 s Überblendung in 0,8 s, ein Tipp führt zurück.
- 06: Tippen auf eines der fünf gleich breiten Felder (48 hoch) oder Ziehen an der Sonne, rastet mit leichter Haptik. Die zwei Pfeile in der Sonne zeigen, dass sie sich ziehen lässt. Bei „Schlecht“ und „Mäßig“ Wort 28 ohne Pfeile, bei „Sehr gut“ nur Pfeil nach unten.
- „Bewegung reduzieren“: nur Überblendung.

## Änderungen im Code
- `Palette.swift` `MainButtonStyle`: Fläche `pick`, Schrift `onPick`; auf dem Nachtbildschirm nightInk mit 111418. Neu dort: `RoundHeadButton` (44) statt `SheetHeader`-„Fertig“ und xmark der Bezahlseite.
- `Drawings.swift` `SunMark`: Verlauf, Lücke 0 ab Radius 30. Neu `SunScene(visible:rings:glow:radius:)` für 01, 02, 04, 05, 06; `ToneSun`, `RisingSun` entfallen.
- `NightHomeView`: Sonne ist der Knopf (`onSleep(true)`), Beschriftung „Gute Nacht“ / „Wecker stellen“, VoiceOver „Gute Nacht, Wecker auf 7:00 stellen“. Beim Drücken 96 % groß. Rampe und „Letzte Nacht“ entfallen hier (der Tonverlauf steht auf 03, die Nacht im Tagebuch). Unter dem Horizont zwei Pillen: „Abend notieren“ (danach „Abend: Sport“, mehrere „Abend: 2 Notizen“) und „Ohne Wecker schlafen“ (`onSleep(false)`).
  - Ist das Gefühl der letzten Nacht offen, heißt die linke Pille „Letzte Nacht eintragen“ und öffnet 06; danach wieder „Abend notieren“. `SafetyLine` steht als Zeile direkt unter „Noch nicht gestellt“, `ReminderOffer` zieht nach „Ich“ um.
- `AlarmSettingsSheet`: siehe Weckerfalle.
- `NightFlowView` `setPage`: Rampe entfällt; Haken, eine Zeile mit den zwei Uhrzeiten, dann EIN Hinweis. Mit System-Wecker wie im Bild; nur Mitteilung: „iPhone laden und Tintono offen lassen, sperren ist okay. Wird Tintono beendet, kommt um 7:00 nur eine Mitteilung.“; ohne Sicherung die bestehende Warnung. Warnungen zu Lautstärke und Kopfhörern stehen davor. „Ändern“ siehe oben. „Wecker ausschalten“ behält die Rückfrage.
- `NightFlowView` `ringingPage`: ab der Weckzeit volle Sonne, fünf Ringe, die Zeile „Der Ton wird lauter …“ entfällt.
- `MorningEntryView`: eine Sonne statt fünf. Vor der Wahl nichts vorausgewählt: nur Horizont, Wörter still, Knopf gesperrt, statt Wort „Tippen oder ziehen“ über dem Horizont. „Später“ wird das X (VoiceOver „Später“). Einschlafen wird eine Zeile mit kleinem Blatt. Notiz als fünfte Zeile, beginnt unter dem Knopf und ist durch Rollen erreichbar; dann Linie über dem Knopf. „Nacht löschen“ wie bisher ganz unten.
- `TrendView`: `NightColumns` und `proof` werden durch `NightGroups` ersetzt (zwei Reihen nach `TrendStatement.halves`, darin nach Datum). Bis vier Nächte je Reihe Radius 39, bis sieben Radius 22, bei 30 Tagen Radius 9 in Zeilen zu 15 ohne Uhrzeit. Unter jeder Sonne das Notenwort, darunter beide Tage der Nacht („Fr/Sa 23:12“: Tag vor dem Aufwachen / Tag des Aufwachens, Kürzel aus dem Kalender). Ist spät besser, steht „Nach Mitternacht im Bett“ oben und der Titel heißt „Später im Bett: Morgens ging es Ihnen besser.“ Ohne Unterschied: eine Reihe mit allen Nächten unter „Sie gingen im Schnitt gegen … ins Bett.“ „Alle“: je Monat eine mittlere Sonne. Darunter wie bisher alle Mittelwerte und der Vergleich der Abende.
- `PlusScreen`: zwei Sonnen mit dem Notenwort darin, darunter „Abende mit/ohne Sport“ und „Beispiel mit erfundenen Nächten“. Die zwei Preise stehen als ruhige Zeilen mit Trennlinie, ohne Rahmen; gewählt = Haken und fett. Preis steht direkt über dem Knopf, darum nicht auf ihm; bei größter Schrift bleibt er auf dem Knopf. Ohne Anspruch „Plus starten“ und kein Satz zur ersten Abbuchung; Monatlich wie `plus.fine.monthly`.
- `IntroView`: Seite 1 wie 01, Seite 2 nutzt das große Rad von 03 mit den Ringen bis zum Griff und Knopf „Weiter“.
- Neue Texte in acht Sprachen: Weckt Sie leise und wird langsam lauter. · Wecker stellen · Abend notieren · Abend: %@ · Ohne Wecker schlafen · Wecker auf %@ stellen · Nur Zeit speichern, klingelt noch nicht · Wird %d Minuten lang lauter · %@ leise · %@ laut · Leise ab %@, laut um %@ · Hinweis auf 04 (drei Fälle) · Wecker um %@ · Tippen zum Ändern · Wird lauter bis zu Ihrer Weckzeit %@. · %d Minuten nach Ihrer Weckzeit (auch Einzahl) · Früher/Später im Bett: … · Vor/Nach Mitternacht im Bett · Je höher die Sonne … · Abende mit/ohne %@ · Dazu der ganze Verlauf und das Protokoll als PDF.

## Fehler aus geraet4.md
1. **Weckerfalle:** Es gibt kein „Fertig“ mehr. Hauptknopf „Gute Nacht / Wecker auf 7:00 stellen“ (gleiche Worte wie auf der Sonne) speichert und ruft `onSleep(true)`. Darunter als Textknopf „Nur Zeit speichern, klingelt noch nicht“. X verwirft; dafür hält die Seite Uhrzeit, Vorlauf und Ton als Entwurf und schreibt erst beim Speichern in `AppStorage`. Als `fullScreenCover`, damit kein Wischen sie versehentlich schließt. Beide Knöpfe stehen fest, der Rest rollt nur bei kleinen Geräten. Schlummern, Vibrieren und Anhören liegen auf der Unterseite „Weckton“.
   Test: nach „Nur Zeit speichern“ zeigt 02 „Noch nicht gestellt“ und `AlarmEngine` läuft nicht; nach dem Hauptknopf läuft er mit der gewählten Zeit.
2. Verlauf: Vor und nach Mitternacht sind jetzt zwei Reihen mit Uhrzeit, das belegt die Überschrift. Nicht über Orange und Grau gelöst, weil Orange nur noch Sonne heißt.
3. Bezahlseite: ausgeschrieben, siehe oben. Rand 20 und X als runder Kopfknopf an derselben Kante.
4. Größte Schrift: 09 und 09b mit echten 53 pt; die Seite rollt, keine Wörter getrennt.
5. Tagebuch 07, Sonne vor dem Linienende: `NightLine` beendet die Linie bei `to` statt `to + radius + 5`; Sonnenmitte liegt auf `to`.
6. Rad „07“: eigenes Rad (zwei `ScrollView` mit Einrasten, 112 light, Nachbarn 36), Stunde ohne führende Null, bei 12 Stunden dritte Spalte AM/PM und Zahlen 88. VoiceOver: zwei verstellbare Elemente.
7. Rampe entfällt; unter Griff und Sonne stehen „6:40 leise“ und „7:00 laut“.

## Beispieldaten
Heute ist Samstag, 26.12.2026. Nacht Fr/Sa 23:12 bis 7:01 = 7 h 49, darum steht auf 02, 03 und 04 23:12 als Uhrzeit. Schnitt 7 h 33. Vor Mitternacht 4,0, danach 2,7. Erste Abbuchung 2.1.2027 = heute + 7 Tage.

## Messung
`mess.js`: kein Text unter 4,5:1, keine Überlappung, kein Abschneiden, alle Tippflächen mindestens 44. Gemeldet wird nur der leere Raum links in der großen Uhrzeit; die Ziffern selbst stehen auf 20.

## Offen
- 02 und 03 folgen hell/dunkel dem iPhone; eine von selbst dunkle Abendfassung wäre eine neue Einstellung.
- Tagebuch, Ich, Weckton-Seite und Abend notieren sind nicht neu gezeichnet; Tage dort ebenfalls als „Fr/Sa“ schreiben, damit Tagebuch und Verlauf gleich sprechen.
