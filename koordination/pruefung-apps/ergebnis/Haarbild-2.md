# Haarbild · Bau-Lauf 2 · 28.12.2026

**Stand:** Zweig `claude/pruefung-haarbild`, Commit `77cb4448834de5865f5092ea3ca00a2ad47195c4` (vorher `789b9c5b0f72b477f13ebc5857f3fcdc1a7f94d9`).
Übernommen: `c9bbd5ca4` (Antworten auf Niederländisch und Polnisch). Der Inhalt von `41a6a9c07` war schon drin, der Commit wäre leer gewesen.
Kern `Packages/PhotoCore` unverändert. Vom Vermittler nur die übernommene Änderung.

## Prüflauf
- Prüfzweig `claude/pruef-haarbild2`, Commit beginnt mit `df02c6294` (App-Stand wie oben, macos-26-intel, nur Haarbild).
  - **Bau und Tests: Lauf 52221095467**, angelaufen, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52221104145**, angelaufen, Ergebnis offen. Keine Fotos gesehen.
- Läufe aus Lauf 1 (52216362567 und 52216371813) abgebrochen: Bei beiden hatte der App-Bau noch nicht begonnen.
- **Linux:** 73 Tests mit dem echten Quelltext der Logik und einem kleinen XCTest-Ersatz, 0 Fehler. 10 Änderungen einzeln zurückgebaut, jedes Mal scheitert ein Test.
  **Die Ansichten (SwiftUI) sind noch nirgends übersetzt**, nur auf Schreibfehler geprüft. `DataSheetTests` (N7) lief noch nicht, weil es den Kern braucht.
- Vermittler: Typprüfung und 165 von 165 Tests. `check_strings.py`: Übersetzungen OK. Die neuen Texte hat kein Muttersprachler gelesen.

## Neue Regel, gerechnet
Ab Check 4: erste zwei gegen letzte zwei, im Mittel ab 3 Punkten, jedes Paar ab 2,5. Ab Check 6: erste drei gegen letzte drei, im Mittel ab 2 Punkten, mindestens 6 der 9 Paare ab 1,5, keines in die andere Richtung.
Ein Sprung gleich nach dem Startbild wird nur gemeldet, wenn die letzten drei Checks im Mittel 5,5 Punkte abweichen. Darunter steht offen da, dass nur das erste Foto anders aussieht.

Sieben Checks, drei Bereiche, ganze Zahlen, 6.000 Reihen je Wert, echter Quelltext. Startwert 7, in Klammern der ungünstigste von 5, 6,5 und 8.

| Streuung (Bereich / Licht) | Falsch je Halbjahr | minus 3 ab Check 4 | langsam 8 → 5 | minus 2 ab Check 4 | 8 → 5, drei Checks später | Falsch in 13 Checks |
|---|---|---|---|---|---|---|
| 0,4 / 0,3 | 0,0 % (0,1) | 100 % | 60 % | 71 % | 95 % | 0,1 % |
| 0,6 / 0,4 | 1,6 % (1,6) | 97 % | 56 % | 65 % | 88 % | 4,3 % |
| 0,75 / 0,5 | 6,3 % (6,8) | 94 % | 53 % | 61 % | 83 % | 17,1 % |
| 0,9 / 0,6 | **14,2 %** (15,4) | 89 % | 50 % | 57 % | 79 % | 35,3 % |
| 0,6 / 0,4, 10 % der Fotos Ausreißer (3 Punkte) | 9,3 % (9,9) | 87 % | 51 % | 58 % | 80 % | **21,9 %** |
| dasselbe, dazu fehlende Bereiche und unsichere Fotos (je 15 %) | 4,8 % (5,5) | 71 % | 37 % | 40 % | 74 % | 17,1 % |
| 0,6 / 0,4, Ausreißer einzeln je Bereich (10 %) | **11,9 %** (12,8) | 87 % | 50 % | 57 % | 80 % | 29,0 % |
| 0,75 / 0,5, 10 % der Fotos Ausreißer | **15,3 %** (16,6) | 84 % | 48 % | 55 % | 77 % | 36,3 % |

- **Ziel unter 10 % mit Ausreißern erreicht, aber knapp, und nur bei 0,6 / 0,4 und Ausreißern je Foto.** Fett: darüber. Über ein ganzes Jahr steigt der Anteil.
- Vergleich bei 10 % Ausreißer-Fotos (Vorversuch in Python): bisherige Regel 21,8 % falsch, 88 / 59 / 56 % erkannt (minus 3 / langsam / minus 2). Empfohlene Regel mit reinem Mittelwert 21,3 %, 94 / 64 / 68 %. Der Median allein war schlechter (33,9 %).
- **Preis:** Mit Ausreißern wird ein langsamer Rückgang im ersten Halbjahr seltener erkannt als mit der bisherigen Regel (51 statt 59 %). Strengere Fassungen kamen bei beiden Ausreißer-Arten unter 8 %, erkannten langsamen Rückgang aber nur zu 42 bis 43 %.
- Alle Streuungen sind angenommen. Nach Doppelfotos mit der echten KI neu festlegen.

## Je Punkt
Neue Tests in `Tests/LangzeitTests.swift`, wenn nicht anders genannt.

| Nr. | Änderung | Test |
|---|---|---|
| N7 | Test erteilt vorher die Zustimmung für OpenAI und nimmt sie danach zurück. Prüfungen unverändert, dazu ein zweiter Test: ohne Zustimmung geht nichts raus. | `DataSheetTests.testNothingIsSentWithoutConsent` |
| N5 | Frage: „Was ist anders als auf dem letzten Foto?“ (andere Haarfarbe, viel kürzer oder länger, frisch rasiert). Ab der zweiten Unterbrechung ohne vier passende Checks dazwischen: „So ist kein Vergleich möglich“, daneben das allererste Startbild mit den Stufen damals und jetzt. Gilt auch bei jedem zweiten oder dritten Check und wenn „Ab hier neu vergleichen“ aus ist. Nach einem einzelnen Neubeginn wird ein deutlicher Unterschied zum ersten Startbild weiter genannt. | `testLossIsVisibleAlthoughEveryCheckRestarts` (9 → 3), `testEverySecondOrThirdRestartIsNamedToo`, `testOneRestartIsFineAndHidesNoLoss`, `testAJumpRightAfterTheStartIsNeverHidden` |
| N6 | Satz zum langsamen Rückgang und zur Hautarztpraxis an Ergebnis, Heute, Vergleich und Einzelansicht, unter „Noch kein sicherer Unterschied“ immer, unter „Kein Unterschied“ in den ersten sechs Checks; kürzer auf der Bezahlseite. „Der nächste Check zeigt mehr“ ist weg. „Gleich geblieben“ erst nach sechs sicheren Checks und nie bei „nicht sicher“. | `testSlowLossIsExplainedInEightLanguages`, `testSteadyBadgeForCalmSeries` |
| Regel | siehe oben | `testNothingIsReportedBeforeTheFourthCheck`, `testOutliersDoNotAddUp`, `testOutliersStayUnderTenPercent` |
| K10 | Ab dem zweiten unsicheren Foto in Folge: „Mit solchen Fotos gelingt kein Vergleich“ mit Tipps. „Ergebnis trotzdem ansehen“ verbraucht jetzt einen Gratis-Check, das steht vorher da. | `testPermanentlyUncertainPhotosAreNamed`, `testSeeingAWeakResultCountsOnce` (die Verbindung zum Zähler selbst ohne Test) |
| K11 | Fehlende Wörter ergänzt, rote Stellen in allen acht Sprachen, „Es juckt nicht“ löst nichts mehr aus, „Die Schmerzen gehen nicht weg“ weiterhin schon. | `testMoreWordsAndNegationsBehindTheWord` |
| K12 | 14 Kalendertage statt 14 mal 24 Stunden | `testTwoWeeksAreCountedInCalendarDays` |
| K13 | Vor dem Kauf: „Ein sicherer Vergleich ist frühestens ab dem vierten Check möglich.“ Auch im ersten Ergebnis und im leeren Vergleich. `SOLL.md`, `APP.md` und Hilfe-Seite angepasst. | `testSlowLossIsExplainedInEightLanguages` (Text vorhanden), Zahl in `testNothingIsReportedBeforeTheFourthCheck` |

## Geänderte alte Tests (bitte ansehen)
- `testSteadyBadgeForCalmSeries`: sechs statt drei Checks, dazu der Fall „nicht sicher“.
- `testLevelAndVerdictNeverContradict`: Reihe 7,4,4,4,4,4,4 durch 9,3,3,3,3,3,3 ersetzt. **Das ist eine echte Änderung:** 7 → 4 gleich nach dem Startbild wird nicht mehr als „lichter“ gemeldet, weil es von einem missglückten ersten Foto nicht zu unterscheiden ist. Es bleibt „Noch kein sicherer Unterschied“ mit eigenem Hinweis (`testAJumpRightAfterTheStartIsNeverHidden`).
- Kein Test entfernt.

## Entscheidungen
- Empfindlichkeit vor noch weniger Falschmeldungen: Regel knapp unter 10 % statt der strengeren Fassung.
- Der Hinweis „kein Vergleich möglich“ endet, sobald vier passende Checks zusammenkommen.
- Beispieldaten für „etwas lichter“ haben jetzt vier Checks. 13 neue Motive (kein Vergleich, immer unsicher, etwas lichter; auch groß, dunkel, klein, Polnisch).

## Offen
- Bau, Tests und Fotos auf GitHub ansehen, besonders Bezahlseite (eine Zeile Text mehr, klein und in größter Schrift) und „Vergleich“ mit dem neuen Text.
- Zahl der Gratis-Checks (3) entscheidet der Inhaber: Mit drei Checks ist kein sicherer Vergleich möglich.
- Streuung der echten KI messen.
- Vor dem Hochladen Rezept `hair` (Fassung 2) veröffentlichen, zusammen mit der Sprach-Änderung aus `c9bbd5ca4` im Vermittler.
