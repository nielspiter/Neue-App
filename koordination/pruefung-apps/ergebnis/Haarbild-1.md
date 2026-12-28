# Haarbild · Bau-Lauf 1 · 28.12.2026

**Stand:** Zweig `claude/pruefung-haarbild`, Commit `789b9c5b0f72b477f13ebc5857f3fcdc1a7f94d9` (vorher `a4577f34b60a96f170e47d3a9c09cd02f2082b10`).
Kern `Packages/PhotoCore`, Vermittler-Kern und gemeinsame Skripte unverändert.

## Prüflauf
- Prüfzweig `claude/pruef-haarbild1`, Commit `6ee2cd6b776b79a9a31d2fd6cf6e988e57258b74` (App-Stand wie oben, macos-26-intel, nur Haarbild).
  - **Bau und Tests: Lauf 52216362567**, angelaufen, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52216371813** (109 Motive), angelaufen, Ergebnis offen. Keine Fotos gesehen.
- Nur auf dem Prüfzweig: `scripts/screenshots.sh` in der Fassung von `claude/boerse-leitbild` (`ba90dc1763580950a545835287e5f6705e5fc600`), weil nur sie das kleine iPhone kennt.
- **Linux:** Logik aus dem echten Quelltext übersetzt, 61 Tests (alte und neue) mit kleinem XCTest-Ersatz, 0 Fehler.
  **Die Ansichten (SwiftUI) sind noch nirgends übersetzt**, nur auf Schreibfehler geprüft. Auch die Tests zu Datenschutz-Datei, Datenblatt und PDF-Datei liefen noch nicht.
- Gegenprobe: 7 Änderungen einzeln zurückgebaut (Sicherheit, Stufen-Spanne, Zeichengrenze, Nachfrage, Verneinung, Takt, Zeitzone), jedes Mal scheitert ein Test. Für die übrigen Punkte nicht gemacht.
- Vermittler: Typprüfung und 164 von 164 Tests. Kein echter KI-Aufruf. `check_strings.py`: Übersetzungen OK (8 Sprachen).

## Vor dem Hochladen zu veröffentlichen
Rezept **`hair`** (`proxy/src/recipes/hair.ts`, jetzt Fassung 2). Ohne die neue Fassung fehlt das Feld für die Aufnahmebedingungen: Ein nasses erstes Foto fiele dann nur über niedrige Sicherheit auf.

## Falschmeldungen und Erkennung
Zufallsreihen mit dem echten Quelltext, sieben Checks, 4.000 Reihen je Wert. „Falsch“ = mindestens einmal „lichter“ oder „dichter“ bei unverändertem Haar, ungünstigster von vier Startwerten. „Vorher“ ist die alte Regel, in Python nachgebaut, ungünstigster Startwert, in Klammern die Zahl des Prüfers.

| Streuung (Bereich / Licht) | Falsch vorher | Falsch jetzt | minus 3 Punkte ab Check 4 | langsam 8 → 5 | minus 2 ab Check 4 | minus 3 ab Check 2 | 13 Checks, 8 → 3 |
|---|---|---|---|---|---|---|---|
| 0,5 / 0 | 59 % (53) | 0,1 % | 99 % | 55 % | 55 % | 70 % | 100 % |
| 0,5 / 0,5 | 88 % (88) | 1,7 % | 94 % | 56 % | 52 % | 64 % | 100 % |
| 0,75 / 0,5 | 98 % (98) | 9,0 % | 89 % | 57 % | 52 % | 63 % | 100 % |
| 0,5 / 0,5, nur Ansatz | 56 % (56) | 0,7 % | 94 % | 54 % | 50 % | 63 % | 100 % |

- **Ziel unter 10 % erreicht, bei der größten Streuung aber knapp** (frühere eigene Rechnung mit anderem Zufall: 9,3 %).
- **Preis:** Ein langsamer oder kleiner Rückgang wird im ersten Halbjahr nur etwa jedes zweite Mal bestätigt, sonst steht „Noch kein sicherer Unterschied“. Das steht auch bei unverändertem Haar oft da: je Check 18 bis 62 %, je nach Streuung.
- Die Streuung ist angenommen, nicht gemessen.

## Je Punkt
Neue Tests in `Tests/BestaetigungTests.swift`, wenn nicht anders genannt.

| Nr. | Änderung | Test |
|---|---|---|
| N1 | Neue Rechnung `Sources/HairTrend.swift`: mindestens zwei sichere Checks in Folge, Abstand ab zwei Wochen. Im Mittel 3 Punkte über 2 Checks, 2,5 über 3 oder 2 über 4, gegen das Mittel der ersten beiden (gegen das Startbild allein 4, 3,3, 3). Davor „Noch kein sicherer Unterschied. Der nächste Check zeigt mehr.“ Teilweise vergleichbar oder niedrige Sicherheit bestätigt nie, der Grund steht überall dabei. | `testOneOutlierIsNeverThinner`, `testTwoMatchingChecksInARowConfirm`, `testUncertainPhotosNeverConfirm`, `testAProbeAfterAFewDaysConfirmsNothing`, `testFixedRandomSeriesStaysUnderTenPercent` |
| N1 Haar geändert | Vor der Kamera: anders geschnitten, gefärbt, rasiert, nass. Nass sperrt den Start. Sonst „Ab hier neu vergleichen“ (an, abschaltbar). Auch nachträglich als Korrektur-Grund. | `testChangedHairIsNotCompared`, `testAMarkedHaircutCanBecomeTheNewStart` |
| N2 | Rezept beurteilt die Aufnahme immer, auch beim ersten Foto. Unsicheres Startbild: „Für dein Startbild lieber noch einmal“ mit Grund, kostet keinen Gratis-Check. „Ergebnis trotzdem ansehen“ sichert ohne Vergleich. | `testTheStartPhotoIsCheckedAsStrictly`, `proxy/test/hair.test.ts`; Fall `nasses_haar` in `qa/testfotos/faelle.json` (Foto fehlt noch) |
| N3 | Bezug ist das Startbild. 8,7,7,6,6,5,5 ergibt „Ansatz etwas lichter“, Stufe von dicht auf licht, kein Abzeichen, PDF mit demselben Satz. | `testSlowLossChangesTheLevelTheBadgeAndTheReport`, `testLevelAndVerdictNeverContradict`, `testSteadyBadgeForCalmSeries` |
| N4 | Datenschutz-Datei: C617.1, Geräte-Kennung, Gesundheit, sonstige Inhalte, ohne Verfolgen | `testPrivacyFileNamesEverythingThatIsSent` |
| K1 | Zähler und Grenze je Feld, beide kommen ganz an | `testBothFieldsArriveInEveryLanguage` |
| K2 | Eingetippte Schmerzen, Brennen, Narben, Wunden, Rötung, plötzlicher oder runder Ausfall: sofort Hinweis auf die Hautarztpraxis, acht Sprachen, ohne KI, auch bei unbrauchbarem Foto. Gespeichert wird nur die Art. Keine Diagnose. | `testTypedSymptomsAreFoundInEightLanguages`, `testTheHintIsShownWithoutTheAI` |
| K3 | Scheitert die Nachfrage, bringt ein Knopf das vorige Ergebnis zurück. Reine Fragen ändern die Dichte nicht. | `testAPureQuestionKeepsTheAssessment` (Knopf selbst ohne Test) |
| K4 | Stufe immer als Spanne, nur mit Ansatzfoto keine hohe Stufe | `testAStageIsAlwaysARange` |
| K5 | Pflege-Erinnerung danach wöchentlich (8 Wochen), Check-Erinnerung noch nach 3, 7 und 14 Tagen | `testRemindersDoNotFallSilent` |
| K6 | Halbjahr beginnt mit dem Startbild, fester Takt, Reisetag bleibt, „plötzlich“ gilt 8 Wochen als aktuell | `testBeingLateDoesNotSkipAPlace`, `testATripDoesNotMoveATickedDay`, `testSuddenIsNotRecentForever` |
| K7 | `services` im Datenblatt, Geräte-Kennung im englischen Text, Löschen räumt den Zwischenspeicher | `testDeletingClearsTheCachedAnswers`, `DataSheetTests` |
| K8 | Im Jahr des 18. Geburtstags fragt die App „Bist du schon 18?“ | `testTheYearOfThe18thBirthdayIsAsked` |
| K9 | Bei laufender Behandlung: nichts wegen der Fotos beenden, erst in der Praxis fragen | `testTreatmentNoteOnlyWhenItMatters` |

## Geänderte alte Tests (bitte ansehen)
Sie verlangten eine Meldung nach nur einem Check: `testChartNeverContradictsResult`, `testStoryNamesTheChangeAndTheCheckBefore`, `testShownLevelFollowsTheSingleZone`. Sie prüfen jetzt dasselbe mit Bestätigung.
`DataSheetTests` erlaubt zusätzlich `services` und sendet wie die App mit dem zugestimmten Dienst. Kein Test entfernt.

## Entscheidungen
- Die Frage heißt „Deutlich anders geschnitten“, damit der übliche Schnitt auf gleiche Länge nicht jedes Mal neu beginnen lässt.
- Schwellen gerechnet, nicht gemessen. Nach Doppelfotos mit der echten KI prüfen.
- Beim Löschen eines Checks oder Fotos werden alle zwischengespeicherten KI-Antworten entfernt, weil sie keinem Check zugeordnet sind.
- Nach einem neuen Startbild bleiben ältere Checks sichtbar, werden aber nicht mehr verglichen.

## Offen
- Ergebnis beider Läufe, danach Fotos ansehen: neue Seiten vor der Kamera, Startbild wiederholen, Hinweis auf die Praxis, große Schrift, klein.
- Name und Anschrift auf der Datenschutzseite, E-Mail auf der Hilfeseite (Inhaber).
- Angaben zum Datenschutz in App Store Connect angleichen (Geräte-Kennung, Gesundheit, sonstige Inhalte).
- Foto „nasses Haar“ für den Testsatz, Streuung und Trefferquote der echten KI.
- Kern: Die Altersprüfung selbst nimmt weiter nur das Geburtsjahr, die Nachfrage liegt in der App.
