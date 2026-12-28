# MedizinWissen (TintaTempo), Lauf 1

Grundlage: `nachpruefung/MedizinWissen.md` (N1 bis N7, K1 bis K14). Ausgangsstand `c6dc4be75f26ff5cb1b8dbd7c3536d0e8c9e226d`.

## Stand
- App-Zweig `claude/medizinwissen-leitbild`: `4c94e5c379f1eddfe348e12a026d3170fb0158dd` (vorgespult, [skip ci]).
- Fünf Kern-Commits darin, in dieser Reihenfolge zu übernehmen (1 nie ohne 4 und 5):
  1. `d582369ad13ba5bcc801a900550d66ed1fe3ef51` Schwärzung sucht ganze Wörter.
  2. `d378dc054b97208305579d6432d1c71992511007` Rückfrage vor dem Entfernen erkannter Balken, Voreinstellung aus.
  3. `3632b5fb7043345f35249ec0574ebcaeba210037` Ergebnisse nicht in die Geräte-Sicherung, unverändert aus `2937236bb8a0cabc16895ff62481c88ee0a48842`.
  4. `af0e80ddcc314683bfc368287fe1d8c645866132` Schwärzung: Mehrzahl, zusammengesetzte Feldwörter, Name in eigener Zeile (R1, R2).
  5. `4c94e5c379f1eddfe348e12a026d3170fb0158dd` Schwärzung: Zuname, Gruppen, klein geschriebene Namen, Nummern; schmaler Balken unter leeren Feldern; Tempo (S1, S3, S4).
- Prüfzweig `claude/pruef-medizinwissen2`: `b6b46376a85c4da4b36a975e7ff7acd9da0808b6` (App-Stand plus die drei Änderungen an CI-Dateien und App-Liste).

## Prüflauf
- Bau, App-Tests und Kern-Tests (CI): Lauf 52209552991. Voller Fotosatz: Lauf 52209555947. Beide am 28.12. gestartet, bei Übergabe ohne Ergebnis.
- Alle früheren Läufe (auch 52205177022 und 52205179527 auf `claude/pruef-medizinwissen1`) sind abgebrochen; keiner hatte mit dem Bauen begonnen.
- Vorab unter Linux (Attrappen statt SwiftData und XCTest, ohne Oberfläche): App-Stand `650227aff`, mit Kern-Commit 5 wiederholt: neue Tests und 26 vorhandene Logik-Tests, 437 Prüfungen, 1 Fehler (Sicherungs-Kennzeichen, siehe unten); dazu 81 Prüfungen der Kern-Schwärzung, 0 Fehler. Los Angeles und Tokio nur beim ersten Stand geprüft (0 Fehler). Das ersetzt den Xcode-Bau nicht. Nach der Ergänzung (Rückfrage, Sicherung) schlägt dort nur die neue Prüfung des Sicherungs-Kennzeichens an, das es unter Linux nicht gibt; Rückfrage und Sicherung sind also noch nirgends gelaufen.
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

## Nachtrag nach der Nachprüfung (R1, R2, M1 bis M4)
| Punkt | Änderung | Test |
|---|---|---|
| R1, R2 | Feldwort zählt auch als Wortende, in der Mehrzahl und am Anfang eines Worts, wenn ein Name folgt. Steht es allein, wird die Zeile daneben oder darunter überdeckt | `testEveryHeaderCoveredBeforeStaysCovered` (80 feste Kopfzeilen mit den Listen von Rotstift `b048eff02` und Briefklar), `testLearningTextStaysFree`, `testNameOnItsOwnLineIsCovered`. Gegenprobe unter Linux: mit `d582369ad` scheitern alle drei |
| M1 | **nur zum Teil:** bloße Jahreszahl nach „geb.“ bleibt frei. „Generic name: …“, „Patient: a 45-year-old …“ und „Der Patient: Rechte …“ werden weiter schwarz | Skriptzeilen in `RedactionFieldsTests` (jetzt 70) |
| M2 | alle genannten Formen ergänzt, auch „Patient Müller, Hans“ | Patientenköpfe in `RedactionFieldsTests` (jetzt 63) |
| M3 | Fehlt ein tragendes Wort des Zitats auf dem Foto, wird der Wortlaut des Fotos gezeigt und markiert; „3“ und „drei“ sowie „CO₂“ fallen nicht mehr unnötig auf | `testWrongWordInTheQuoteIsFlagged`, `testSpelledNumbersAndFormulasAreEqual` |
| M4 | Abbruch hat ein eigenes Kennzeichen, die Lösungen erscheinen nicht mehr | `testRunningExamSurvivesARestart` (kein Stand nach Abbruch; das Bild beim Schließen ist nicht getestet) |

## Zweiter Nachtrag (S1, S3, S4), nur Kern-Commit 5
| Punkt | Änderung | Test |
|---|---|---|
| S1 | „zuname“ in `nameFields`, die vier Muster des Prüfers in `announces`, auch „Vor-/Zuname“ allein | 20 weitere feste Kopfzeilen in `testEveryHeaderCoveredBeforeStaysCovered` (jetzt 100) |
| S3 | Unter einem leeren Feld bleiben Rechnungen, Beträge und ein Teil der Überschriften frei. Der Balken ist dort nur so breit wie die Zeile; getrennt erkannte Vor- und Nachnamen auf derselben Höhe werden beide überdeckt | `testOnlyAnEntryBelowAnEmptyFieldIsCovered` |
| S4 | Kleinschreibung einmal je Zeile | keiner, gemessen |

Gegenprobe unter Linux: Mit der Suche aus `650227aff` scheitern der erweiterte und der neue Test.

Listen des Prüfers, unter Linux nachgerechnet („alt“ = `c6dc4be75`):
| Zeilen | alt schwarz | jetzt schwarz | verloren |
|---|---|---|---|
| 237 Kopfzeilen, Rotstift-Liste | 221 | 217 | 4: „Apellidos garcía“, „Classmate: Max“, „NameLena Beispiel“, „DatumLena“ |
| 104 Kopfzeilen, Briefklar-Liste | 54 | 52 | 2 (S2, nicht beauftragt) |
| 104 Kopfzeilen, `letterFields` | 77 | 74 | 3 (S2) |
| 92 harmlose Zeilen, Rotstift | 72 | 31 (vorher 30) | keine neu schwarz gegenüber alt |
| 50 harmlose Zeilen, Briefklar / `letterFields` | 4 / 16 | 3 / 11 | keine neu schwarz gegenüber alt |

Tempo (Linux, bester von drei Durchgängen, zwei Messungen; der Rechner war unterschiedlich ausgelastet):
| | alte Suche | vor Commit 5 | mit Commit 5 |
|---|---|---|---|
| MedizinWissen, 7316 Stichwörter, 50 Zeilen | 0,26 / 0,37 s | 0,61 / 1,02 s | 0,40 / 0,68 s |
| Rotstift, 200 Zeilen | 0,002 s | 0,08 / 0,15 s | 0,09 / 0,14 s |

Ein Drittel schneller, aber weiter langsamer als die alte Suche. Am iPhone nicht gemessen.

## Entscheidungen
- Überschriften unter einem leeren Feld erkennt der Kern nur an Artikeln (der, die, ein, the, les …) und an Wortenden wie „-rechnen“, „-aufgaben“, „-übung“. „Das“, „La“ und „De“ zählen bewusst nicht, weil Namen so beginnen (Das Gupta, La Rosa, De Vries).
- Kern nur nach Freigabe des Hauptstrangs geändert (Wortsuche, Rückfrage, Sicherung, R1 und R2). In Kern-Commit 4 zusätzlich: Stichwörter mit Doppelpunkt zählen am Zeilenanfang auch vor Vor- und Nachname; das braucht M2 und wirkt auch in Rotstift („Nom Léa Martin“).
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
- **M1, Rest:** Mit Stichwörtern allein lassen sich Ausnahmen („generic name:“) und Kleinschreibung („Patient: a …“) nicht ausdrücken. Dafür bräuchte der Kern eine abschaltbare eigene Regel je App; das war nicht freigegeben. Bis dahin schwarz und antippbar.
- Die Schwärzung im Kern ist jetzt absichtlich großzügiger. Ein kurzer Titel direkt unter einem alleinstehenden Feldwort („Vulkane“, „Das Wetter“) wird weiter mit überdeckt, sofern er nicht unter die Ausnahmen von S3 fällt; vom Namen „Lena“ ist er nicht zu unterscheiden. Frei bleibt „Klassenarbeit Lena“ (nur ein Vorname, nicht von „Klassenarbeit Mathe“ zu unterscheiden).
- Grenzen der Schwärzung: Name und Datum ganz ohne Feldwort („Beispiel, Erika 01.02.1950“) werden nicht erkannt; „Patient: 65 J., Husten“ in einer Fallgeschichte wird schwarz.
- Prüfläufe: bei Übergabe nicht ausgewertet; die neue Oberfläche ist damit noch nirgends übersetzt oder angesehen.
