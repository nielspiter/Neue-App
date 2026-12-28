# Rotstift (Margino), Lauf 1: Nachprüfung N1 bis N7, K1 bis K4

## Stand
- App-Zweig `claude/hausaufgaben-leitbild`, Commit `ef5caf17a9b85519fb42cf011117edc8c1d62c6b` (vorher `02f0a7a24`).
- Prüfzweig `claude/pruef-rotstift1`, Commit `69f4f7520ca586d69ea4e0f4d886ab06caa3d027` (Intel-Mac, 150 Minuten, nur Rotstift).
- Kern, Proxy, gemeinsame Skripte und `testflight.yml` sind unverändert.

## Prüflauf
- Bau und Tests: Lauf **52193451971**. Voller Fotosatz: Lauf **52193450477**. Beide am 28.12. um 01:14 Wien gestartet, bei Übergabe ohne Ergebnis.
- **Die App ist mit diesem Stand noch nie gebaut worden, die neuen Tests sind noch nie gelaufen.**
- Hier geprüft: Übersetzungen (`check_strings.py`: OK), Schreibweise der Swift-Dateien (nur Einlesen), Rechen-, Lesart- und Satzlogik unter Linux mit den Fällen aus dem Bericht. Die Satztrennung war dabei nachgebaut, weil Linux die von Apple nicht hat.

## Je Punkt
Alle Tests stehen in `Apps/Rotstift/Tests/NachpruefungTests.swift`.

| Punkt | Änderung | Test |
|---|---|---|
| N1 | Neue Ergebnisse werden auf dem iPhone nachgeprüft (`rechecked()`). Passt Urteil oder Lösung der KI nicht zur eigenen Rechnung, bleibt die Aufgabe offen: Fragezeichen, keine Punkte, keine Note. Ebenso, wenn Antwort und Lösung gleich sind, das Urteil aber nicht „richtig“ heißt. Nichts wird still umgedreht. „Selbst nachgerechnet“ steht nur bei Aufgaben, die die App gerechnet hat. | `testContradictingVerdictIsLeftOpen`, `testGoodResultsStayUntouched` |
| N2 | Die gewählte Lesart wird die Antwort; Urteil, Punkte und nötigenfalls die Lösung folgen daraus. Veraltete Erklärung, Tipp und Fehlerart fallen weg. Beide Lesarten stehen auch zur Wahl, wenn die KI die richtige gelesen hat. Ergebnis, Mappe und PDF lesen dieselbe Angabe. | `testChosenReadingBecomesTheAnswer`, `testBothReadingsAreOfferedWhenTheRightOneWasRead` (PDF nicht eigens geprüft) |
| N3 | Beispiel-Ergebnis nur noch bei Bildschirmfotos (`-shotScan`). Sonst: „Die Auswertung ist zurzeit nicht möglich. Es wurde nichts verschickt.“ | `testNoExampleWithoutServiceAddress` (Meldung und Zähler; nicht der ganze Weg durch die Kamera) |
| N4 | Übungsblatt: je Satz eine Aufgabe, alle Verbesserungen an ihrer Stelle, nur ganze Wörter. Bei „das das“ entscheidet der berichtigte Text. | `testPracticeSheetSolutionsFixEveryMistakeInPlace` |
| N5 | Kinderansicht: gelbe Stellen mit Fehlerart und Regel, Verbesserung je Stelle auf Tippen. Ganze Fassungen nur für Eltern. Regeln und Sätze, die eine Lösung verraten, fehlen dort. Gilt auch für die gespeicherte Arbeit. | `testChildSeesMarksButNoSolutionAtFirst` |
| N6 | Nach „Frag nach“ beginnt die Seite in der Elternansicht, die Antwort steht ganz oben. | `testParentsStartAtTheAnswer` (prüft die Ansicht, nicht die Reihenfolge auf der Seite) |
| N7 | C617.1 ergänzt. | `testPrivacyManifestNamesBothReasons` |
| K1 | „.5“ und „,5“ gelten. | `testLeadingPointOrCommaCounts` |
| K2 | Lesarten werden als Zahlen verglichen. | `testReadingsInAnotherNotationAreOffered` |
| K3 | Zuletzt gewähltes Lernprofil wird vorgeschlagen; „Alle Daten löschen“ vergisst es. | `testLastChosenLearnerIsSuggested` |
| K4 | Hinweis vor dem Senden: Gesichter erkennt Margino nicht, bitte selbst abdecken. An beiden Textfeldern: keine Namen. Das Datenblatt (APP.md) sagt dasselbe. | `testFacesAndNamesAreMentionedBeforeSending` |
| Weggefallene Prüfungen | Nachgezogen am heutigen Verhalten. | `testOpenCheckShowsThePageOfTheOpenTask`, `testStripHeightFollowsTheShownPage` |

Kein bestehender Test wurde geändert oder entfernt.

## Entscheidungen
- Keine Änderung am Proxy: Die Prüfung in der App genügt. Der im Bericht zusätzlich vorgeschlagene Test für `finalizeCorrection` entfällt damit.
- Schon gespeicherte Arbeiten werden nicht nachträglich nachgeprüft und laden unverändert.
- Auch „teilweise richtig“ wird offen gestellt, wenn Antwort und Lösung gleich sind. Das kann Eltern eine Rückfrage mehr bringen, etwa wenn nur der Rechenweg fehlte.
- Tippt jemand „Ist falsch“, obwohl die gelesene Zahl nach eigener Rechnung stimmt, steht als Antwort „?“. So steht nie „7 · 8 = 56“ als falsch da; die gelesene Zahl geht dabei verloren.
- Der Satz „Gestrichelt heißt“ lautet jetzt „noch zu prüfen“ statt „nicht sicher gelesen“, weil beides vorkommt.
- Keine Gesichtserkennung, nur der Hinweis.

## Offen
- Ergebnis beider Läufe ansehen. Auf den Fotos besonders: Schwärz-Seite (der Hinweis ist länger), Text in der Kinderansicht (dafür gibt es im Fotosatz kein eigenes Bild).
- Die neuen Texte in Fremdsprachen hat niemand gegengelesen.
- Die Fehlersammlung zeigt bei freien Texten weiter „falsch → richtig“ ohne Tippen. Sie gehörte nicht zu N5.
- Tipps auf dem Übungsblatt können bei Texten wie bisher ein Lösungswort enthalten („was/were: Einzahl → was“), wenn die Verbesserung aus mehreren Wörtern besteht.

## Vor dem Hochladen
Zuerst das KI-Rezept mit den Stellen (`mark`, `proxy/src/recipes/correction.ts` vom App-Zweig) veröffentlichen, dann die App. Auf dem Sammelzweig `870de4ef4` fehlt `mark`; ohne es bleiben die Blätter ohne Zeichen. Selbst veröffentlicht wurde nichts.
