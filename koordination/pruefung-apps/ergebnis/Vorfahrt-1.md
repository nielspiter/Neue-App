# Vorfahrt (Etavo), Lauf 1, 27.12.2026

App-Zweig `claude/fuehrerschein-leitbild`, Stand 7acc14fca. Prüfzweig `claude/pruef-vorfahrt1`.

## Prüflauf
- Prüfstand b24127651 (= 7acc14fca mit geänderten Lauf-Einstellungen).
- **Mac des Inhabers** (Xcode 27.2, iPhone Air, iOS 27.2): gebaut, 89 Tests, 0 Fehler. Angabe der Koordination; vom Bauer nicht selbst gesehen.
- **GitHub-Testlauf 52177959347:** wartete auf einen Mac, von der Koordination abgebrochen, ohne Testergebnis. Der volle Lauf mit Kauf-Test folgt nach der Funktions-Prüfung.
- **Fotolauf 52179329146** (voller Satz): bei Abgabe noch nicht fertig.

## Baufehler vom 24.12. (Lauf 51664899765, Stand 32bf0c7ab)
Besteht nicht mehr. Commit 4a376a4d8 hat die Schriftaufrufe in `PaywallView.swift` berichtigt; die Datei enthält heute keinen Aufruf mit `Font` an dieser Stelle. **Der Kern wurde in diesem Lauf nicht geändert.**

## Punkte
| Nr. | Änderung | Test |
|---|---|---|
| N1 | „Chance zu bestehen“ entfernt. „Prüfung“ zeigt gesehene Fragen, geübte Themen, zuletzt falsche. „Prüfungsreife (Schätzung)“ erst nach einer Übungsprüfung und ab 127 von 253 gesehenen Fragen; „keine Garantie“ steht offen darunter. Auch der Vergleich im Ergebnis folgt dieser Regel. „So rechnen wir“ erklärt die Prozente | `testNoTextPromisesAChanceOfPassing`, `testEstimateNeedsEnoughQuestions` |
| N2 | C617.1 im Datenschutz-Verzeichnis | `testPrivacyManifestNamesBothReasons` |
| N3 | Jede Frage eines Teils kommt gleich oft, jedes Thema nach seinem Anteil. 30 (20+10) und 20 (10+10) bleiben | `testExamDrawsEveryQuestionEquallyOften` (je 2000 Prüfungen) |
| K1 | Thema steht wieder bei jedem Fehler | `testMistakeNamesItsTopic` |
| K2 | Erinnerung ruht nach festem Termin, Uhrzeit bleibt, neuer Termin weckt sie. Ungefährer Termin beendet nichts; „Heute“ fragt nach dem richtigen | `testReminderPausesAndComesBack` |
| K3 | „Heute“ zeigt die angefangene Prüfung mit Restzeit | `testResumeExamFromToday` |
| K4 | Weitere Schilder auf dem Foto werden gelistet | `testAllSignsOfAPhotoAreShown` |
| K5 | Je Frage und Tag zählt nur die erste Antwort in die Quote | `testHitRateCountsFirstAnswerPerDay` |
| K6 | Verbrauch zählt für den Starttag der Runde | `testEveningRoundKeepsTomorrowFree` |
| K7 | Hinweis in der Auswahl „Fragen am Tag“ | `testGoalNote` |
| K8 | Verworfene Prüfung mit mindestens einer Antwort verbraucht die Gratis-Prüfung; das steht vorher da | `testDiscardedExamIsUsedUp` |
| K9 | 27 Erklärungen mit Fundstelle (DE, EN); „Stand der Fragen: Dezember 2026“ unter „Themen“ | `testSourcesAndDate` |
| K10 | Hinweis, wenn Speichern scheitert | `testFailedSaveIsNoticed` |
| K11 | Termin ab 1.7.2027: Hinweis auf neue Regeln steht offen | `testNewRulesHintDependsOnDate` |
| verloren | „Heute“: Wiederholungen und neue Fragen mit Themen; „Prüfung“: übrige Gratis-Prüfung | `testLegMixMatchesLeg` (Vorschau); die Gratis-Anzeige hat keinen eigenen Test |

Die Tests zu K1, K4, K7, K9 und K11 prüfen Rechnung und Text, nicht die gezeichnete Seite.

## Entscheidungen
- Schwelle der Schätzung: die Hälfte der Fragen. Mit 105 gesehenen (Beispiel aus N1) erscheint keine Prozentzahl mehr.
- Prüfungsreife bleibt unter „Prüfung“ und kommt nicht zusätzlich auf „Heute“: verschoben, nicht verloren.
- K8: Verwerfen ohne Antwort kostet nichts, wie bei der abgelaufenen Prüfung.
- Ladentexte: Fehler mit Thema; statt „Verweise auf die Vorschriften“ jetzt „bei Rechtsfragen meist“; Schätzung „keine Garantie“.

## Fundstellen
Die neuen Fundstellen stammen aus Fachwissen. Die amtlichen Seiten sind hier gesperrt, sie wurden **nicht gegen den Gesetzestext geprüft**.
Neu: g01 g17 g27 g34 v03 v42 v11 v50 v51 p02–p05 s01–s07 s25 b01 b02 b08 b33 t02 e21.
Bewusst ohne (55, meist Faustregeln, Technik, Gesundheit, Umwelt): g03 g05 v01 v02 u02 t03 t04 e02 e03 b07 t07 t08 g08 g09 u03 v19 v20 v21 g15 t11 e06 u04 v32 g20 t14 u09 u12 u13 e09 e12 t15 t16 t17 v36 t21 e15 u15 t22 e18 v43 g29 t23 e20 u16 g32 g36 v52 t24 t25 t26 e17 e19 u17 u18 u19.

## Offenes
- Neue Texte in sechs Sprachen ohne Muttersprachler; Name, Anschrift, E-Mail auf der Datenschutzseite (Inhaber); amtlicher Fragenkatalog (Lizenz).
- Ohne Gerät ungeprüft: Mitteilungen, Kauf, Schild-Kamera.
- Zum Vorgehen: Vorprobe der Rechenteile unter Linux, 53 Tests ohne Fehler. Sie startete bei nur etwa 1 GB freiem Speicher (Regel: 6 GB): Ich hatte die Anzeige nicht als Sperre eingebaut. Sie lief durch.
- **Fotos:** noch nicht eingesammelt und nicht angesehen. Besonders ansehen: „Heute“ (neue Zeile unter dem Knopf), „Prüfung“ (mehr Text oben, auch große Schrift und Französisch), Ergebnis (Thema je Fehler), „Themen“ (zweite Zeile).
- Ohne eigenes Motiv im Fotosatz: „Prüfung“ mit Prüfung, aber zu wenig Fragen; angefangene Prüfung auf „Heute“; vergangener Termin; mehrere Schilder; ruhende Erinnerung; Termin nach dem 1.7.2027.
