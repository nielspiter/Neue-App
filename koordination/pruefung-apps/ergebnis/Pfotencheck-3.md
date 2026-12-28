# Pfotencheck, Lauf 3 (28.12.2026)

**Stand:** Zweig `claude/pruefung-pfotencheck`, `b32ce64d5d5b11bd5f033b1ec37b2cbddf27c227` (gepusht).
**Prüflauf:** Zweig `claude/pruef-pfotencheck3` (`5437d5c71edf7e4acdefb5a9069a63a97dae136e`): CI 52265492787, voller Fotosatz 52265492024. Beide beim Übergeben noch am Laufen, nicht abgewartet.
Die alten Läufe 52220731161 und 52220731711 sind abgebrochen; der App-Bau hatte dort nicht begonnen, also keine Baufehler daraus.

**Geprüft unter Linux:** 79 Tests der Rechen-Dateien, 0 Fehler. Vermittler 168 von 168, tsc ohne Befund. Übersetzungen OK (609 Texte).
**Nicht geprüft:** Die Oberfläche ist nur auf Schreibfehler geprüft (`-parse`), noch in keinem Lauf übersetzt und nicht angesehen.

## Das Wichtigste zuerst: P2 ist bei neuen Sätzen nicht erreicht
Auf der vorher geschriebenen Liste fragt die App jetzt bei 0 von 80. Mit dieser Liste habe ich aber die Wörter ergänzt, die Zahl ist geschönt.
Auf neuen, vorher ungesehenen Sätzen fragt sie weiter bei mehr als der Hälfte. Solange alle Wörter bekannt sein müssen, sinkt das nur langsam mit mehr Wörtern.

| Liste | Erste Messung | Danach |
|---|---|---|
| 80 harmlose, vor dem Umbau geschrieben | 79 mit Fragen (alter Code), 5 nach dem ersten Ausbau | 0, alle Sprachen |
| 80 harmlose, blind 1 | 44: de 7, en 3, fr 6, es 5, it 6, pt 4, nl 6, pl 7 (je 10) | 2 |
| 80 harmlose, blind 2 | 53: de 6, en 7, fr 6, es 7, it 6, pt 6, nl 7, pl 8 | 1 |
| 80 harmlose, blind 3 | 52: de 6, en 6, fr 7, es 6, it 7, pt 6, nl 7, pl 7; 2 falsche Alarme, behoben | 3 |
| 80 harmlose, blind 4, danach kein Wort ergänzt | **65: de 9, en 7, fr 7, es 8, it 8, pt 9, nl 7, pl 10**, kein Alarm | unverändert |
| 8 Sätze des Prüfers | 8 | 0 |
| 80 Notfälle, vor dem Umbau geschrieben | 1 still, 23 ohne passende Frage | 0 still; mit ehrlicher Antwort alle mindestens „heute“ |
| 11 Sätze des Prüfers | 5 ohne passende Frage | 0 still, alle mindestens „heute“ |
| 64 Notfälle aus Alltagswörtern | 4 still (weißes Auge) | 0 still |
| 43 Notfälle nur aus erlaubten Wörtern, gezielt gesucht | 12 still („kann nur noch liegen“) | 0 still |
| 64 Notfälle, blind | 0 still | unverändert |

Alle älteren Notfall-Listen: weiter 0 still. Die größere Wortliste macht einen stillen Notfall grundsätzlich eher möglich; die 12 Treffer der Gegenprobe zeigen das.

## Je Punkt: Änderung und Test (`Tests/Nachpruefung3Tests.swift`)
- **P1:** „no“ der KI ändert nichts mehr, nur „yes“ hebt an. Offene Notiz nach lauter „Nein“: eigene Stufe mit grauem Punkt, „Nicht sicher einzuordnen, im Zweifel heute anrufen“, Anruf-Knopf. Tests: `testAnswerOfTheAIOnlyRaises`, `testOpenNoteHasItsOwnNeutralHeading`.
- **P2:** drei neue Fragen (plötzlich schlechter; passiert, verschluckt, zu heiß; Bauch, vergebliches Pressen oder Würgen, kein Urin), acht Sprachen. Neue Zeichen: schwarzer Kot, Eiter aus der Scheide oder Pressen ohne Junges, gelbe Augen oder Haut, plötzlich blind. Ruhig bleibt eine Notiz nur mit einem alltäglichen Thema; Gelb nur bei Zähnen, Weiß nicht an Auge oder Zahnfleisch. Tests: `testHonestAnswersReachTheVet`, `testOrdinaryNotesAreRarelyQuestioned`, `testKnownWordsAloneAreNotEnough`, `testFixedQuestionsRepeatNothing`.
- **P3:** ab 7 % einmal: „Etwas leichter als zuletzt. Wieg in ein bis zwei Wochen noch einmal.“ (4,00 auf 3,64 ja, auf 3,90 nein). Nachwiegen ersetzt nur noch am selben Tag. Der abgeschwächte Test steht wieder auf „7 Prozent werden benannt“. Tests: `testSevenPercentIsNamed`, `testWeighingAgainKeepsTheOldWeight`.
- **Fast erwachsen:** Hinweis „nicht zugenommen“ ohne Anruf-Rat und ohne Knopf. Test: `testNearlyGrownAnimalIsNotSentToTheVet`.
- **Mittel-Filter:** Namen fallen immer weg, auch in Warnungen und neben „Vergiftung“, in App und Vermittler. Dafür feste Texte: „Gib keine Medikamente, ohne die Praxis zu fragen.“ und bei Giftverdacht „Vergiftung“ ohne Namen. Der Filter kennt eine Liste; ein Name, der dort fehlt, kommt durch. Test: `testNoMedicineIsEverNamed`, `pethealth.test.ts`.
- **Hamster:** Anruf-Rat unter 200 g erst nach zwei Wägungen oder einem Sprung um 30 %. Eigene Rechnung mit 8 % Schwankung: etwa 9 % der gesunden Tiere im Jahr (vorher 34 %). Test: `testHamsterWeightMaySwing`.

## Geänderte ältere Tests
- Die Erwartung „no ergibt Weiter beobachten“ ist umgekehrt (P1); die Namen der drei Fragen sind angepasst.
- Warnsätze mit Mittelnamen („Gib nie Ibuprofen“) mussten bisher stehen bleiben und müssen jetzt wegfallen.
- `testStableWeightStaysQuiet` ist an einer Stelle lockerer: „jeder Hinweis unter 5 % im halben Jahr“ verträgt sich bei 3 % Schwankung nicht mit P3. Jetzt gilt: Anruf-Rat unter 5 % der Tiere im halben Jahr, Bitte ums Nachwiegen unter 5 % der Wägungen. Bitte vom Prüfer ansehen.

## Entscheidungen
- „Ja“ auf eine der drei Fragen führt zur Notfall-Seite, nicht nur zu „heute“.
- Gift wird eigens gefragt, sobald die Notiz etwas Gefressenes oder ein Gift nennt.
- Die neue Stufe erinnert nicht nach und gilt nicht als offener Tierarztbesuch.
- Vier neue Fotos: Ergebnis bei unklarer Notiz (hell, dunkel, große Schrift, Französisch).

## Offen
- Zu veröffentlichen: Vermittler mit `pethealth` (Fassung 4), `petfood`, `shared/pfote_text.ts` und `types.ts`; dazu die Datenschutzseite aus Lauf 2.
- Tierärztliche Durchsicht: Für schwarzen Kot, Eiter, Gelbsucht und plötzliche Blindheit ist die Quelle offen (APP.md).
- Laufzeit: Alle Tests zusammen brauchen unter Linux gut zwei Minuten Rechenzeit samt Übersetzen; die langsamsten zwei liegen in `Nachpruefung2Tests`. Auf dem GitHub-Mac nicht gemessen.
