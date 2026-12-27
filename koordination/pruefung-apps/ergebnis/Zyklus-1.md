# Zyklus (Calendula), Lauf 1: Bericht des Bauers

Stand: `claude/zyklus-leitbild`, Commit `da338a843a9ac2d997de86d9030786ed9d078474` (Basis 95b4ee1aa), [skip ci]. Gegenüber `a4a53b37c` kommen nur Beispielfälle für die Fotos und ein Test dazu. Auftrag: nachpruefung/Zyklus.md, N1–N4 und K1–K10.

## Prüflauf
- **Mit Xcode steht noch kein Ergebnis fest.** Auf Anweisung des Hauptstrangs läuft dieser Stand über GitHub statt über den Mac: Prüfzweig `claude/pruef-zyklus1`, Commit `467549ff76e78f9c4458dc626fdf4d4099c5fe20` (App-Stand a4a53b37c, nur Intel-Mac, 150 Minuten und Liste „Zyklus“ geändert).
  - Bau und Tests: Lauf **52190067927** (CI). Übersetzungen und Proxy erfolgreich, „App bauen (Zyklus)“ wartet auf einen Mac.
  - Dieser Lauf prüft `a4a53b37c`. Die später ergänzten Beispielfälle und ihr Test `testDemoCasesOfTheNewPages` sind darin nicht enthalten.
  - Voller Fotosatz: Lauf **52190558616** (Bildschirmfotos) auf `cfdf7233e50de73694f1a9aad1845be86e6bff0b` (App-Stand da338a843), noch ohne Fotos. Abgebrochen: 52190226694 (alter Stand) und 52190460071 (eigener Fehlstart, noch auf dem alten Stand).
- Vor dem Start den Diff der Oberfläche und der Sperre noch einmal auf Übersetzungsfehler gelesen (Importe, async/MainActor, Typen in Ansichten): nichts gefunden, nichts geändert. Das ersetzt keinen Bau.
- Hier unter Linux: alle Swift-Dateien ohne Syntaxfehler gelesen. Rechen- und Tagebuchteil übersetzt (Datenbank durch einfachen Ersatz vertreten): 109 Tests, 0 Fehler, davon 26 neue. Nicht dabei: 13 vorhandene Tests und der neue `testOpeningTheAppLogsNothing`; sie brauchen SwiftUI, den Kern oder die echte Datenbank.
- **Die Oberfläche (SwiftUI) und die Sperre wurden hier nicht auf Typfehler geprüft.** Dort sind Baufehler am ehesten möglich.
- Gegenprobe: 18-mal je eine Änderung zurückgenommen, jedes Mal scheiterte der passende Test. Es waren gezielte Rücknahmen; gegen den kompletten alten Stand lassen sich die neuen Tests nicht übersetzen.
- Die Excel-Kodierung (Windows-1252) kennt Linux hier nicht; im Linux-Lauf vertrat Latin-1 sie.
- `check_strings.py`: Übersetzungen OK. Vorhandene Tests unverändert, neue in `Tests/NachpruefungTests.swift`. Kern, Proxy und Skripte unverändert.

## Je Punkt
| Nr. | Änderung | Test |
|---|---|---|
| N1 | Öffnen der App trägt nichts mehr ein. „Heute“ fragt nach den offenen Tagen, erst „Ja, eintragen“ trägt ein. Der Ende-Vermerk zieht mit, wenn sich der erste Tag verschiebt. „Rückgängig“ stellt genau die entfernten Tage wieder her. Ist nur der Beginn eingetragen, steht „–“ statt einer Dauer | testOpeningTheAppLogsNothing (hier nicht gelaufen), testBackfilledPeriodStaysAsEntered, testSingleBleedingStaysOneDay, testEndMovesWithTheFirstDay, testOpenPeriodIsOnlySuggested, testSuggestionUsesTheOwnLength, testOnlyTheStartIsNoLength, testUndoOfTheEndRestoresExactlyWhatWasRemoved |
| N2 | Abstand über 45 Tage und mindestens das 1,5-Fache der übrigen Zyklen zählt nicht im Durchschnitt. Heute, Verlauf und PDF sagen das; „Periode nachtragen“ oder „Der Abstand stimmt“ | testForgottenPeriodDoesNotCount, testConfirmedGapCounts, testCycleWithPositiveTestDoesNotCount, testReportMarksTheGap, testOldSettingsStillLoad |
| N3 | Fruchtbare Tage vom kürzesten bis zum längsten Zyklus, sobald sie um mehr als 2 Tage schwanken; sonst sieben Tage. Kalender, Heute, Pflanze und Erinnerung gleich, mit Hinweis | testFertileDaysWidenWithTheCycles, testWideWindowFitsThePlant |
| N4 | Pille, Sex, Tests und Ausfluss sind keine Beschwerden und stehen nicht im PDF. Vorschau und PDF aus demselben Inhalt | testPillAndSexAreNoSymptoms, testReportContentIsComplete |
| K1 | Schalter „Mit Face ID oder Code öffnen“ (anfangs aus), Abdeckung beim Wechseln der Apps, voller Dateischutz der Datenbank | testLockRule (nur die Regel) |
| K2 | Rat zur Ärztin bei zwei Zyklen unter 21 oder über 35 Tagen und bei Blutung über 7 Tagen | testDoctorAdvice |
| K3 | Nach einer Schwangerschaft fragt die App nach der ersten Periode; alte Grundlage (über 60 Tage) wird genannt; gelöschter Test hebt die Pause auf | testAfterPregnancyAndLongGap, testDeletingThePositiveTestResumes |
| K4 | Periodentag im Kalender ersetzt die Schmierblutung | testCalendarDayReplacesSpotting |
| K5 | Tage werden über die Tagesnummer gezählt | testDaysWithoutMidnight |
| K6 | Erinnerung zwei Tage vor dem frühesten Beginn; angezeigte Mitteilungen werden beim Neuplanen entfernt | testReminderComesBeforeTheEarliestDay (nur der Termin) |
| K7 | Tabelle zeigt alle Zyklen, das Bild die letzten sechs; Store-Texte sagen „deine letzten Zyklen“ | **kein eigener Test** (reine Ansicht) |
| K8 | Liest auch 31.12.2026 und Windows-Dateien, nennt ungelesene Zeilen; Hinweis, was nicht in der Sicherung steht | testBackupWithChangedDates |
| K9 | Fehler beim Speichern wird gemeldet, das Blatt bleibt offen, nichts Halbes bleibt stehen | testFailedSaveIsReportedAndRolledBack (nicht die Anzeige) |
| K10 | Geteilte Datei wird auch beim Start gelöscht | **kein neuer Test**; das Löschen selbst prüft testSharedFileIsRemovedAgain |

Texte in 8 Sprachen, Hilfe- und Datenschutzseite (Sperre, Nachfrage), Store-Texte samt Zeichenzählung (höchstens 3981 von 4000) und APP.md nachgezogen. Die sechs Übersetzungen neben DE und EN hat kein Muttersprachler gelesen.

## Entscheidungen
- Beim Erststart trägt die App weiter die üblichen Tage ein; das Band zeigt sie vorher, und die Person speichert sie selbst.
- Tage, die ältere Fassungen von selbst eingetragen haben, sind nicht mehr von echten zu unterscheiden. Sie bleiben stehen.
- Abstände über 60 Tage gelten immer als „vermutlich fehlt etwas“, bis die Person sie bestätigt.
- Schwanken die Zyklen um mehr als 7 Tage, nennt die App keinen einzelnen Eisprungtag. Spätere Zyklen nennt sie nur bis 21 Tage Spanne.
- Der Hinweis im PDF zu nicht gezählten Zyklen erwähnt keinen positiven Test.
- Die Sicherung (CSV) enthält weiter alles, auch Sex und Pille, und sagt das vor dem Teilen.
- Datumsangaben mit Schrägstrich bleiben ungelesen, weil 03/04 mehrdeutig ist; sie werden mitgezählt.
- Eine Periode, von der nur der Beginn eingetragen ist, gilt nach dem Einlesen einer Sicherung als eintägig.
- Sperre gebaut, weil iOS die Abfrage übernimmt und die App keinen Code speichert. Hat das iPhone keinen Code mehr, öffnet die App ohne Abfrage, sonst käme niemand an die eigenen Einträge.

## Offen
- Ergebnis der beiden Läufe, danach alle Fotos ansehen.
- Neue Motive im Fotosatz (30 bis 39 und vier in größter Schrift): offene Tage, breite fruchtbare Tage samt Kalender und Erklärung, Verlauf mit Lücke samt Erklärung, nach einer Schwangerschaft, Berichtsvorschau. Die Beispieldaten gibt es nur im Fotomodus der Debug-Fassung. Die Sperre bleibt eine Prüfung am Gerät.
- Nur am Gerät prüfbar: Sperre, Abdeckung, Dateischutz (auch wenn das iPhone bei offener App gesperrt wird), Mitteilungen.
- Beim Inhaber: Ja zu den fruchtbaren Tagen, Marke, Anschrift.
