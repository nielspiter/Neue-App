# Restitu, Lauf 2 (27.12.2026)

**Stand:** `fff81acbb` auf `claude/sammelklagen-leitbild`, Auftrag aus `nachpruefung/Restitu.md`, „Funktion nach Lauf 1“.

**Prüflauf:** Mac (Meldung des Koordinators, nicht selbst gesehen): `fff81acbb`, 182 Tests, 0 Fehler, Kauf-Test ausgelassen, `testTripSheetOpensFilledTheFirstTime` ohne Fehler. Vorab unter Linux (nur Rechenlogik): 28 von 33 Tests der Datei `NachpruefungTests` gelaufen, 0 Fehler. Die übrigen Testdateien liefen dort nicht. `check_strings.py` und `pruefe_verfahren.py` in Ordnung. Kein GitHub-Testlauf gestartet. Der Fotolauf 52183256215 (Stand Lauf 1) abgebrochen. Neuer voller Fotolauf: 52185254499 auf `claude/pruef-restitu2` (`f46b0e74e`, App-Stand gleich `fff81acbb`), läuft.

| Punkt | Änderung | Test |
|---|---|---|
| P1 | „Reise und Vorfall“ öffnet mit `.sheet(item:)`, die Eingabe kommt mit (`TripEdit`). `CaseFile.update` lehnt ein anderes Verkehrsmittel ab | `testTripEditShowsTheCaseAndKeepsItsMode`; `testTripSheetOpensFilledTheFirstTime` öffnet das echte Blatt und liest Hamburg und Köln in den Feldern (nur Mac); Foto `12e-akte-bahn-aendern` |
| P2 | `CaseFlow.main`/`overdueStep` ist die eine Quelle für Akte, „Fristen“ und Mitteilung. Überholter Brief: „Neuen Brief ansehen“ und eigener Mitteilungstext in 8 Sprachen | `testOverdueStepIsTheSameEverywhere`, `testHomeButtonFollowsTheStep` (nur Mac) |
| S1 | Ohne Anspruch keine Mitteilung, keine Erinnerung, keine Schlichtung, keine Verjährungszeile; die Akte steht nie oben | `testNoClaimIsNeverPushed` |
| S2 | Jahre bis drei zurück; Tag 366 landet im Schaltjahr und wird nachgefragt | `testLeapDayPassAndOlderYears` |
| S3 | Nach dem Scan steht der gelesene Tag im ersten Schritt und ist dort änderbar | `testScannedDayStandsInTheFirstStep` |
| S4 | Kürzel statt Name: „SAS“ + „SK1172“ wird „SK 1172“ | `testNamesWithThreeLettersBecomeTheCode` |
| S5 | Künftiger Reisetag bleibt nach versehentlichem Wechsel erhalten | `testReadDaySurvivesAWrongTap` |
| S6 | Geteilter Wortlaut bleibt nach dem Zurücknehmen der Beleg, auch in der Sicherung | `testSharedTextSurvivesStepBack` |
| S7 | Art der Zeitkarte aus dem alten Betrag | `testOldSeasonTicketKeepsItsKind` |

## Entscheidungen
- Der überholte Brief geht jetzt auch nach der Erinnerung und nach einer Absage vor der Schlichtung (vorher stand dort die Schlichtung als Hauptknopf).
- Gibt es nach Fristende außer der Antwort nichts zu tun, heißt der Knopf auf „Fristen“ „Akte öffnen“ statt „Nächsten Schritt ansehen“.
- Zwei neue gespeicherte Felder mit Vorgabe (`letterWasShared`, `reminderWasShared`); alte Akten und Sicherungen bleiben lesbar. Für Briefe, die vor diesem Stand bestätigt wurden, ist nicht mehr bekannt, ob sie geteilt waren.
- Datumsfeld: Ein künftiger Tag wird auch bei „Verspätung“ so angezeigt, wie er gespeichert ist; „Prüfen“ verlangt weiter eine Korrektur.

## Offen
- Fotos aus Lauf 52185254499 auf den App-Zweig einsammeln und alle ansehen, besonders `12e-akte-bahn-aendern`. Kein Foto dieses Stands ist bisher angesehen.
- S7: Zeitkarten-Akten ohne Betrag (unter 60 Minuten) lassen die Kartenart nicht erkennen.
- Kürzel aus drei Buchstaben, die nicht der hinterlegte Name sind (etwa „TAP“), werden weiter nicht umgesetzt.
- Verordnung 2026/2202 weiter unbestätigt, Name und Anschrift des Anbieters offen (Inhaber).
