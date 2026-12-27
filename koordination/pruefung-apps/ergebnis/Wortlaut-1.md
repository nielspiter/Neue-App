# Wortlaut (Fonotinta), Runde 1: N1–N4, K1–K6, R1

Bericht des Bauers, 27.12.2026. Ob es reicht, entscheidet ein anderer Prüfer.

## Stand

- App-Zweig `claude/mitschrift-leitbild`: **f9d5d278f**, gepusht.
- Prüfzweig `claude/pruef-wortlaut1`: **1bc64b8ba** (derselbe App-Stand, dazu Intel-Mac und 150 Minuten im Ablauf).

## Prüfläufe

| Lauf | Stand | Ergebnis |
|---|---|---|
| GitHub 52172221000 | 45fc91d44 | rot, kein Test gelaufen: Der Übersetzer brach an einer alten Rechenzeile in `Recorder.demo()` ab („unable to type-check in reasonable time“). Zeile geteilt, zwei ähnliche vorsorglich auch |
| Mac des Inhabers (von der Steuerung gemeldet) | 1dff6568e | 188 Tests, 4 Fehler (Wechsel-Test, Kauf-Prüfung); 10 Bedientests, 0 Fehler, 1 übersprungen |
| Mac des Inhabers (gemeldet) | f6984ecaa | Modultests grün; Preise und Gratis-Tage im Test-Laden grün; Kauf-Test hing am Anmeldefenster; danach 2 Bedientests rot |
| Mac des Inhabers (gemeldet) | 1bc64b8ba | „TEST SUCCEEDED“, Modultests und 10 Bedientests ohne Fehler, 1 übersprungen, **Kauf-Test ausgelassen** |
| GitHub 52183249229 | 1bc64b8ba | wartet auf einen Mac, kein Ergebnis |
| GitHub-Fotos 52184185392 | 1bc64b8ba | voller Satz angefordert, kein Ergebnis |

GitHub 52175766090 und 52179280821 sind durch neuere Stände ersetzt und abgebrochen. Eine grüne GitHub-Prüfung gibt es noch nicht.

Unter Linux gerechnet: 42 Tests mit dem echten Quelltext (Datenbank und Löschen nachgebaut), alle grün. „Gegenprobe“ heißt unten: mit dem alten oder absichtlich verfälschten Verhalten gerechnet, der Test scheitert.

## Je Punkt

| Punkt | Änderung | Test | Gegenprobe |
|---|---|---|---|
| N1 | `Edits.swift`: Jede Änderung nennt die Kennung des Absatzes und wirkt auf den jetzigen Stand. „Wer spricht?“ gibt nur Namen weiter, auch bei „Rückgängig“; nachgeholte Absätze erscheinen im offenen Blatt; bei neuer Abschrift schließt es mit Meldung | `testNamesDoNotEraseARecoveredGap`, `…BringBackTheOldTranscript`, `…TouchNothingElse` | scheitert |
| N2 | Aufgabe nur mit „TODO:“ am Zeilenanfang; Anweisung an das Modell passt dazu; im PDF steht die Überschrift statt des Kennzeichens | `testSummaryLines`, `testOnlyTheSignMakesATask` (8 Sprachen), `testInstructionsMatchTheReading`, `testSharedSummaryShowsNoSign` | scheitert (die ersten beiden) |
| N3 | Erst entscheiden die Zeiten, dann nach 1 s Pause der Anteil verlorener Wörter (ab einem Viertel: neuer Satz) | `testShortAnswersSurviveARestart`, `testCorrectionsAreStillReplaced`, `testTimesOfTheFinalResultDecide` | scheitert; der mittlere ist der Schutz vor Doppeltem und war auch vorher grün |
| N4 | Satz fragt in 8 Sprachen nach Aufnahme und Mitschrift, ohne Rechtszusage | `testConsentPhraseAsksForRecordingAndTranscript` | nicht gerechnet |
| K1 | Korrektur an einem ersetzten Absatz: Blatt bleibt offen, Text lässt sich kopieren. Korrektur während des Neuerstellens: Meldung mit dem Weg zur früheren Fassung | `testCorrectionAfterRewriting…`, `testCorrectionDuringRewriting…`, `testCorrectionAndRecoveredGapBothStay` | scheitert (die zweite) |
| K2 | Zusammenfassen läuft beim Verlassen der Seite weiter, endet beim Löschen, Abgehaktes bleibt abgehakt | 4 Tests `test…Summary…` in `EditsTests` | scheitert (3 Tests) |
| K3 | Lehnt Apples Modell den Inhalt ab, eigene Meldung | `testSummaryErrorsAreExplained`, `testDeclinedSummaryLeavesAMessage` | scheitert |
| K4 | „Stopp“ schreibt auch den aufgehobenen Ton nach Pause, Anruf oder Wechsel ab; „Stopp“ kann dadurch rund 3 s länger dauern | `testWordsBeforeAPauseAreNotLostAtStop`, `testWordsDuringAHandoverAreNotLostAtStop` | nur am Quelltext begründet (braucht Apples Tonbausteine) |
| K5 | Datenblatt und Datenschutzseite nennen Zusammenfassungen und abgehakte Aufgaben | `testDataSheetNamesTheSummary` | nicht gerechnet |
| K6 | Bleibt beim Neuerstellen ein Absatz stehen, bleibt der Vermerk „von Hand korrigiert“ | `testKeptCorrectionKeepsItsNote` | scheitert |
| R1 | Ein fertiger Satz mit Zeiten bleibt, wenn der nächste mit demselben Wort beginnt | `testFinishedSentenceSurvivesTheSameFirstWord` | scheitert |

Fehlende Tests ergänzt: Gratis-Schranken (`FreePlanTests`, `testPDFNeedsPlus`, `testThirdFolderNeedsPlus`), Einwilligung (`testConsentIsAskedBeforeTheFirstRecording`, `testConsentComesBeforeTheFirstRecording`, `testSwitchedOffConsentIsNotAskedAgain`), Kauf (gemeinsame Kauf-Prüfung eingebunden).

## Nachgebessert nach den Mac-Läufen

- **Wechsel-Test:** Fehler im Test, kein Textverlust. Er wartete auf genau 2,0 s Ton, nach der Umrechnung kann es knapp weniger sein. Aussage unverändert.
- **Zwei Bedientests:** Die App öffnet Plus bei jedem Testkauf, der noch im Simulator liegt. Dass der abgebrochene Kauf-Test einen hinterließ, passt dazu, ist aber nicht belegt. Beide starten jetzt mit `-qaPlan free` (nur Debug).

## Entscheidungen

- Zusammenfassung mit Lücken: Hinweis auf der Seite und im PDF, das Modell erfährt es ebenfalls. Das war nicht ausdrücklich beauftragt.
- Im Zweifel bleiben bei N3 beide Sätze stehen: Doppeltes sieht man, Fehlendes nicht.
- Kern, Proxy und gemeinsame Tests unverändert. Kein Test entfernt; die Zeile „Aufgabe: Termin“ in `testSummaryLines` gilt nach N2 nicht mehr als Aufgabe und wurde umgestellt.

## Offen

1. **Fotos:** Lauf 52184185392 abwarten, auf den App-Zweig einsammeln, alle ansehen. Bisher ist **kein** Foto angesehen. Besonders: Zusammenfassung, Satz zum Vorlesen, Korrektur-Blatt mit Meldung, Datenblatt.
2. **GitHub-Prüflauf** 52183249229 abwarten.
3. **R2–R6** aus der Nachprüfung, mit den Design-Punkten.
4. **Kauf-Prüfung:** „Jahresabo wurde nicht geladen“ trat einmal auf und einmal nicht, Ursache offen. Kaufen, Wiederherstellen und Ablauf sind nirgends durchgelaufen.
5. **Kein Test** öffnet „Wer spricht?“ in der laufenden App, während neu erstellt wird.
6. **Nur am iPhone:** wann die Erkennung nach Pausen neu beginnt und ob sie Zeiten nennt (N3); ob Apples Modell „TODO:“ zuverlässig schreibt und wie es ablehnt (N2, K3); echter Kauf mit Testkonto.
