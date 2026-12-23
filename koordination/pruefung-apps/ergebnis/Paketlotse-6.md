# Paketlotse (Pakuno): Ergebnis Runde 6

- Zweig `claude/paket-leitbild`, Commit `ad16980ed` (davor `c0b9d7e97`: Kern-Fix, unverändert aus `e5e4f9f78`)
- Bau und Tests: Lauf 51316722409, grün, 69 Tests, 0 Fehler. Prüfstand `0ff059a14` = dieser Commit, Unterschied nur `scripts/aktive_apps.txt`
- Fotos: Lauf 51316921418, grün, 69 Bilder, gleicher Stand. Abgelegt auf `claude/pruef-paketlotse`, `docs/screenshots/Paketlotse-*.jpg`
- Ein Bauversuch, keine Nachbesserung. Der Foto-Lauf fand mehrmals keinen Mac und wurde neu angestellt; der automatische Zweitversuch 51321330067 wurde dabei abgebrochen
- Kern-Fix: auf dem Mac ohne Änderung übersetzt. Die eigenen Kern-Tests hat die Prüfung übersprungen, sein neuer Test lief also noch nie

Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`.

## Funktion
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Q1 | umgesetzt | `AppNav.heute`, neu gesetzt beim Zurückkommen, um Mitternacht, bei Uhr- und Zeitzonenwechsel (V`RootView.swift` `TagWechsel`); Start, Abholen, Retouren, Sendung, Archivtitel lesen es. Tests `testDeadlineSwitchesAtMidnight`, `testNewDayReachesThePages`, `testClockChangeCountsWholeDays`, `testTimeZoneChangeKeepsTheDay` | Die Meldung von iOS um Mitternacht hat kein Test ausgelöst. In Berlin eingetragene Tage rutschen in Neuseeland um einen Tag vor (Mittag dort = Mitternacht) |
| Q1, Zusatzfund | behoben | Tageszählung war in Ländern falsch, in denen der Umstellungstag um 1 Uhr beginnt (z. B. Chile), `Ledger.daysUntil` | |
| Q2 | umgesetzt | Satz und Mitteilung nehmen denselben Wert `Tarif.erinnerungsTag` aus `Reminders.trialReminderDay`: „Tag 5“ bei 7 Tagen, Bild 7. Test `testTrialReminderMatchesTheSentence` | Der Einstieg nennt keinen Erinnerungstag, dort war nichts umzustellen. Text nennt das Enddatum und „Ich“, „Abo verwalten oder kündigen“ statt „in zwei Tagen“ (stimmt so bei jeder Testdauer) |
| Q3 | umgesetzt | Neuer Eintrag oder Wiederherstellen lässt „Rückgängig“ derselben Sendung verfallen, das einer anderen bleibt. Tests `testUndoNeverRemovesNewerEntries`, `testUndoBringsTheReminderBack` | |
| Q4 | bleibt | nach Auftrag | Tester prüfen alte Abholfristen einmal von Hand |
| Q5 | umgesetzt | V`PickupView.swift`, V`ShipmentDetailView.swift`: mit Änderungen kein Wegwischen | nicht bedient; das X verwirft weiter ohne Rückfrage |
| Q6 | umgesetzt | Bild 9c, 8 Sprachen, `docs/paketlotse/privacy.html` | |
| Q7 | umgesetzt | `Ledger.defaultRefundBy` mittags, Test `testTimeZoneChangeKeepsTheDay` | schon gespeicherte Geldtage bleiben auf Mitternacht |
| Q8 | umgesetzt | Rückfrage bei langem Drücken und VoiceOver, „Löschen“ in der Retoure | nicht bedient, auf keinem Foto |
| Q9 | umgesetzt | `AppNav.waehle`, auch am neuen Tag; Test `testNewDayReachesThePages` | |
| Q10 | umgesetzt | Code Ziffer für Ziffer, „ausgeklappt/eingeklappt“, bei „Bewegung reduzieren“ kein Bandeinzug | nicht angehört, nicht gesehen |
| Q11 | umgesetzt | Hilfe- und Datenschutzseite, `STORE.md`; dazu „Offene Retouren“ statt „Offene Rücksendungen“ (deutsch) | Platzhalter für Name, Anschrift, E-Mail (Inhaber) |

## Design
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| D1 | umgesetzt | Bilder 3 (unverändert), 3d (ein Feld), 3i (drei Felder), 3j (14 Tage), 13-klein. Tests `testOneDayIsAlwaysTheSameLength`, `testDayNamesNeverTouch` (8 Sprachen, 320 breit), `testYesterdaysFieldTearsOffOnce` | Ein Tag ist ein Siebtel der Zeile, höchstens 52: auf dem Foto-iPhone rund 51 statt 52, sonst passten 7 Tage nicht. 8 bis 14 Tage teilen sich nach Vorgabe die ganze Zeile. Abreißen nicht als Bewegung gesehen |
| D2 | umgesetzt | Bilder 3c, 3h (Zeiger im Codefeld), 11-abholen-ohne-code; Test `testMissingCodeIsTheNextStep` | Beim Ort „Nachbar“ bleibt „Abgeholt“ Hauptknopf. Die Sendungsseite ohne Code folgt derselben Regel, davon kein Foto |
| D3 | umgesetzt | Bilder 11-start-lange-namen (deutsch, polnisch), 11-abholen-lange-namen, 11-bezahlseite, 11-erkannt; „Weihnachts-geschenk“. Tests `testLongWordsAreHyphenated`, `testLargestTitleFitsAfterHyphenation`; Silbenverzeichnis für alle 8 Sprachen vorhanden | Kunstwörter ohne Silben werden weiter kleiner. Beim Bearbeiten des Namens trennt iOS nicht |
| D4 | umgesetzt | Bilder 2b und 13-klein-start-abholung: Code so breit wie auf 3, alle vier Zeilen und „Zugestellt“ sichtbar; auf 2 und 2e bleibt er klein | |
| D5 | umgesetzt | Bilder 6c, 6e (gewählt, Speichern schwarz), 6d | Einfügen-Knopf ist auf 6d heller, wenn etwas kopiert ist; auf keinem Foto |
| D6 | umgesetzt | Bilder 7, 13-klein-bezahlseite. „Beispielpreise“ nur in der Testfassung (`Tarif.zeigtMuster`, `#if DEBUG`) | |

## Fotos
- Kleines iPhone (375 breit): 11 Bilder, ohne zweiten Lauf. Es zeigt sich nichts abgeschnitten.
- **Ein Aussetzer:** „3-abholen“ blieb beim ersten Start über 20 Sekunden leer, nach frischem Start gefüllt. Die Meldung im Protokoll „App läuft nicht mehr“ stimmt nicht: Die Messung danach zeigt die App lebend und in Ruhe (0 % Rechenlast, keine Endlosschleife, kein Absturz). Das spricht für den Simulator, bewiesen ist es nicht. Alle übrigen Bilder derselben Seite kamen beim ersten Mal. In Runde 5 trat das nicht auf; am iPhone beim Öffnen von „Abholen“ darauf achten.
- Englischer Tastatur-Hinweis auf 6b ist weg (`scripts/screenshots.sh`, nur App-Zweig).

## Geänderte Tests
Ein alter Test ersetzt (`testFreeFeaturesAreMarkedFree`), weil die beiden „ja / ja“-Zeilen nach D6 wegfallen; 13 neue Tests.

## Nicht geprüft
- Nichts auf einem echten iPhone: Mitternacht im Betrieb, Mitteilungen, Kauf, Kamera, Einfügen, VoiceOver, „Bewegung reduzieren“, Helligkeit, Abreißen des Bands.
- Tasten drückt kein Test; geprüft sind die Regeln dahinter. Kern-Tests nicht gelaufen. App-Store-Fassung (Release) nicht gebaut.
- Fremdsprachen nur in Auswahl fotografiert (pl, fr, es, pt), von keinem Muttersprachler gelesen.
- Offen beim Inhaber: Ja zum App-Symbol, Name und Anschrift auf den Webseiten, P3, P5.
