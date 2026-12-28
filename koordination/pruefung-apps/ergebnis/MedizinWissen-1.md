# MedizinWissen (TintaTempo), Lauf 1

Grundlage: `nachpruefung/MedizinWissen.md` (N1 bis N7, K1 bis K14). Ausgangsstand `c6dc4be75f26ff5cb1b8dbd7c3536d0e8c9e226d`.

## Stand
- App-Zweig `claude/medizinwissen-leitbild`: `bbb561d87840b3e83bf2d74708cacdfcac53ce8f` (vorgespult, [skip ci]).
- Drei Kern-Commits darin:
  1. `d582369ad13ba5bcc801a900550d66ed1fe3ef51` Schwärzung sucht ganze Wörter (für Rotstift und Briefklar).
  2. `d378dc054b97208305579d6432d1c71992511007` Rückfrage vor dem Entfernen erkannter Balken, Voreinstellung aus, andere Apps unverändert.
  3. `3632b5fb7043345f35249ec0574ebcaeba210037` Ergebnisse nicht in die Geräte-Sicherung, unverändert übernommen aus `2937236bb8a0cabc16895ff62481c88ee0a48842`.
- Prüfzweig `claude/pruef-medizinwissen1`: `3c22635106c5cd24dea117bd86fb69a0ab7fe94a` (App-Stand plus die drei Änderungen an CI-Dateien und App-Liste).

## Prüflauf
- Bau, App-Tests und Kern-Tests (CI): Lauf 52204028539. Voller Fotosatz: Lauf 52204031232. Beide am 28.12. gestartet, bei Übergabe ohne Ergebnis.
- Die früheren Läufe 52201941490, 52203091542 und 52201940664 sind abgebrochen; keiner hatte mit dem Bauen begonnen.
- Vorab unter Linux (Attrappen statt SwiftData und XCTest, ohne Oberfläche): neue Tests und 26 vorhandene Logik-Tests, 423 Prüfungen, 0 Fehler, auch mit Zeitzone Los Angeles und Tokio. Das ersetzt den Xcode-Bau nicht. Nach der Ergänzung (Rückfrage, Sicherung) schlägt dort nur die neue Prüfung des Sicherungs-Kennzeichens an, das es unter Linux nicht gibt; Rückfrage und Sicherung sind also noch nirgends gelaufen.
- Gegenprobe unter Linux: Für N2, N3, N4 (3 Teile), K2, K3, K4, K6 (2 Teile) und K7 wurde die Änderung einzeln ausgeschaltet; jedes Mal schlug mindestens ein Test an. Für N1 wären mit der alten Wortliste und der alten Suche 22 von 66 Skriptzeilen schwarz und 28 von 48 Patientenköpfen offen gewesen, jetzt 0 und 0. Für N5, N7, K1, K5, K8 bis K14 gibt es keine Gegenprobe.

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Kern: ganze Wörter. App: `PatientFields.swift`, Feld nur mit Doppelpunkt oder folgender Zahl, 8 Sprachen, auch ohne Akzente; Datum mit Stern; kurzer Hinweis über dem Foto. Rückfrage vor dem Entfernen eines Balkens über erkannten Angaben, auch bei „Letzten entfernen“; selbst gezogene Balken gehen sofort weg | `RedactionFieldsTests` (66 Skriptzeilen, 48 Patientenköpfe, alle Beispielseiten), `testRemovingARecognisedBarAsks`; Kern: `testKeywordsMatchWholeWordsOnly`, `testRealFieldsAreStillFound`, `testRemovingARecognisedBarAsksOnlyWhenWanted` |
| N2 | `Evidence.swift`: Zitat und Zahlen werden mit der erkannten Zeile verglichen. Fehlt sie, gibt es das Foto nicht oder weicht eine Zahl ab: „bitte prüfen“, auch in Anki. Nicht gefundenes Zitat ist keine Fundstelle. Begriffe: „Von der KI erklärt, bitte prüfen“ | `testInventedQuoteIsFlagged`, `testWrongNumberIsFlagged`, `testCorrectCardHasNoWarning`, `testSamplesHaveNoWarning`, `testPhotoThatDoesNotExistIsFlagged`, `testOldCardsAreCheckedOnce` |
| N3 | `LearnRound.swift`: Was in der Runde noch kommt, bleibt grau, auch nach „Nochmal“, bei Fallfragen und im Quellenblatt. Teilen sich zwei Antworten eine Zeile, wird ihr Wortlaut weder gezeigt noch vorgelesen | `testComingAnswersStayCovered`, `testSharedLineKeepsTheOtherAnswer` |
| N4 | Nach geänderter Frage, Antwort oder Lösung wird neu gesucht; nicht gefunden = keine Stelle. Andere richtige Antwort: alte Begründung fällt weg | `testPlaceFollowsTheNewAnswer`, `testSavedCardLosesItsOldPlace`, `testChoosingBackRestoresTheExplanation` |
| N5 | Beispiel-Auswertung nur noch für automatische Bildschirmfotos in Testbauten; Meldung „Zurzeit nicht möglich. Es wurde nichts verschickt.“ | `testNoSampleCardsForOwnPhotos` (prüft die Beispiel-Weiche, nicht den ganzen Ablauf) |
| N6 | nur festgehalten, siehe „Vor dem Hochladen“ | keiner |
| N7 | C617.1 im Datenschutz-Verzeichnis | `testPrivacyManifestNamesBothReasons` (liest die Datei aus der gebauten App) |
| K1 | Zustimmung: nur Unterlagen, die man dafür verwenden darf | Textprüfung (8 Sprachen vorhanden) |
| K2 | Aufzählungen bis zum letzten Glied verdeckt | `testListIsCoveredToItsLastItem` |
| K3 | KI-Hinweis bleibt beim Anhängen erhalten | `testNoteSurvivesAppending` |
| K4 | falsche Fotonummer zeigt nie auf ein fremdes Foto | `testPhotoThatDoesNotExistIsFlagged` |
| K5 | Text unter „Üben“ berichtigt | Textprüfung |
| K6 | Lerntag ab 4 Uhr, Termin ist ein Kalendertag, auch auf Reisen | `testMidnightDoesNotBringTheCardBack`, `testTravelKeepsTheCalendarDay`, `testClockChange`, `testTenMinutesStayExact` |
| K7 | Beginn des Lernplans wird gemerkt | `testPlanKeepsItsStart`, `testPlanStartIsStoredOnce` |
| K8 | Anki nennt „bitte prüfen“ und „steht nicht in deinem Skript“ | `testAnkiNamesWhatIsNotInTheScript` |
| K9 | „Skript löschen“ leert auch den Zwischenspeicher der Auswertungen | `testDeletingOneScriptKeepsTheOthers` |
| K10 | überall werden Fragen gezählt | `testTileCountsQuestions` |
| K11 | „Alle Daten löschen“ gibt die Gratis-Prüfung nicht zurück | `testDeletingKeepsTheFreeExamCounter` |
| K12 | laufende Prüfung und ungespeichertes Ergebnis überstehen einen Neustart; die Prüfungszeit läuft weiter | `testRunningExamSurvivesARestart`, `testUnsavedResultSurvivesARestart` (Ablage; das Wiederöffnen selbst ist ungeprüft) |
| K13 | Datenblatt nennt Ausbildungsrichtung und Sprache | keiner |
| K14 | VoiceOver-Doppeltippen holt eine ausgeschlossene Antwort zurück | keiner (steckt in der Ansicht) |

Weitere Lücken: `testWholeRound`, `testSubmitExam` (Lernstand, offene Fragen, Zähler, Zeit um), `testExamTodayOrPast`, `testMissedDaysAreDueToday`, `testSpokenTextsDoNotTellTheAnswer`, `testCardFields` (vorhanden). Kein vorhandener Test wurde geändert oder entfernt.

## Entscheidungen
- Kern nur nach Freigabe des Hauptstrangs geändert (Wortsuche, Rückfrage, Sicherung).
- „Angefangenes“ (laufende Prüfung, ungespeichertes Ergebnis) kommt wie der Zwischenspeicher des Kerns nicht in die Geräte-Sicherung. Die Datenschutzseite sagt jetzt auch, dass gespeicherte Skripte darin enthalten sein können.
- Zahlen werden streng verglichen: Nennt die Antwort eine Zahl, die nicht in der zitierten Zeile steht, wird die Karte markiert, auch wenn sie an anderer Stelle der Seite steht. Eher eine Markierung zu viel. Im Beispielskript fiel dafür „(48 mmol/mol)“ aus der HbA1c-Karte weg.
- Ältere Karten holen den Vergleich beim Öffnen einmal nach; dabei können schon als geprüft markierte Karten einmal wieder „bitte prüfen“ tragen. Danach gilt „Geprüft, stimmt“.
- Neue Speicherfelder haben Vorgaben, Skripte und Lernstände sollten ohne Verlust weiterlesen. Ein Test mit einer Datenbank der alten Fassung fehlt.
- Bezahlseite und Store-Texte sagen nicht mehr „Jede Karte mit Quelle“, weil ein nicht gefundener Beleg jetzt offen benannt wird.
- Datenschutz- und Hilfeseite ergänzt (Angefangenes, Zähler, Grenzen der Schwärzung). Sie liegen nur auf dem App-Zweig.

## Vor dem Hochladen
- Die KI-Anweisung dieser Fassung (Rezept Version „2“, `proxy/src/recipes/medizinwissen.ts`) vor der App veröffentlichen (N6). Der Sammelzweig hebc7k (Stand `870de4ef4`) hat noch Version 1. Danach mit `ki-dienst-pruefen.yml` prüfen. Hier wurde nichts veröffentlicht und der Sammelzweig nicht angefasst.

## Offen
- Das Fenster der Rückfrage ist auf keinem Bildschirmfoto des Satzes zu sehen; getestet ist nur die Entscheidung, wann gefragt wird. Am Gerät ansehen.
- Grenzen der Schwärzung: Name und Datum ganz ohne Feldwort („Beispiel, Erika 01.02.1950“) werden nicht erkannt; „Patient: 65 J., Husten“ in einer Fallgeschichte wird schwarz.
- Prüfläufe: bei Übergabe nicht ausgewertet; die neue Oberfläche ist damit noch nirgends übersetzt oder angesehen.
