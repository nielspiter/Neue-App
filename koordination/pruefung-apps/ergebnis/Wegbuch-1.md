# Wegbuch (Kilovia), Lauf 1: Bericht des Bauers, 27.12.2026

**Stand:** Zweig `claude/fahrtenbuch-leitbild`, 5767547bc (Ausgang e32e6d5af). Prüfzweig `claude/pruef-wegbuch1`, CI-Lauf 52180954237.
**Lokal (Swift für Linux):** Regeln, Buch und Tabelle mit 129 der 145 Tests, in Berliner und New Yorker Zeit gelaufen. Rot war nur der
PDF-Test, weil der Linux-Ersatz kein PDF erzeugt. 16 Tests brauchen das iPhone-System und laufen nur auf dem Mac.
**Mac-Lauf und Fotos:** siehe unten. Der CI-Lauf ist nicht zu Ende gelaufen.

## Was geändert wurde
| Punkt | Änderung | Test |
| --- | --- | --- |
| M1 | Automatisch erkannte Fahrten werden immer gespeichert, auch bei laufender Aufzeichnung. Überschneidung nur als Vermerk; doppelt gemeldete Fahrten werden an der Startzeit erkannt | `testDetectedTripsStayDuringForgottenRecording`, `testDetectedTripOverlappingARecordedOneIsMarked` |
| M2 | Startstand beim Beenden sichtbar und zu berichtigen; Warnung, wenn Tacho und Messung stark abweichen; Rückfrage vor „Verwerfen“ | `testStartReadingCanBeCorrectedWhenEnding`, `testOdometerFarFromMeasuredDistanceIsNoticed` |
| M3 | Standort entzogen, Abo-Ende oder Schalter aus: Strecke bis dahin wird gespeichert; beim Ausschalten in der Fahrt fragt die App | `testLosingAccessWhileDrivingKeepsTheDistance` |
| M4 | Im Auto 15 statt 3 Minuten Wartezeit; Strecke ohne Empfang als Luftlinie mit Vermerk; längere Lücken nur als Hinweis | vier Tests zu Tunnel und Stau, dazu Tanken, lange Funkstille, App-Ende im Tunnel |
| M5, M6 | App, PDF und Tabelle nutzen `ReportFacts`. Lücken auch vor der ersten und nach der letzten Fahrt; Widersprüche, Überschneidung und fehlendes Kennzeichen in der Prüfliste | `testReadingsOpenGapsAtBothEnds`, `testReportFactsAddUpToTheOdometer`, `testAppAndPdfNameTheSameKilometres`, `testContradictingReadingsAreAPointOnTheList` |
| M7 | Tabelle je App-Sprache: Trennzeichen, Dezimalzeichen, Datum, übersetzte Fahrtart, Lücken als Zeilen, Zeitzone | `testGermanTableOpensRightInExcel` |
| M8 | Zusammenführen nur bei gleicher oder offener Fahrtart und anschließenden Ständen; Kilometer, Anlässe und Partner bleiben | `testMergeAddsRouteKilometres`, `testPrivateNeverBecomesBusinessByMerging`, `testMergeKeepsBothReasonsAndPartners` |
| M9 | Änderung an Name, Kennzeichen, Stilllegung mit altem und neuem Wert im Protokoll | `testPlateChangeStandsInTheLog` |
| M10 | Eingelesene Sicherung steht mit Prüfsumme des ersetzten Buchs im Protokoll; während einer Aufzeichnung abgelehnt | `testRestoringABackupLeavesATrace` |
| M11 | Mehr → „Pflichtangaben“ mit Quellen und Stand 24.12.2026; Österreich, Schweiz, andere Länder: „keine geprüfte Liste“, auch im Bericht | `testRulesNameSourceAndCountry` |
| Kleine | Enddatum über Mitternacht, Jahreswechsel, Zeitzone je Fahrt, gerundete und als „gerechnet“ markierte Stände, Aufteilen über der Gratis-Grenze, Stand bei Fahrzeugwechsel, Koordinaten gelten nicht als Ziel | je ein eigener Test |
| Store | Stichwort „1%-regel“ entfernt; Protokoll und Prüfsumme nur noch beim PDF genannt; `C617.1` ergänzt | Sichtprüfung |
| Altes Buch | Alte Einträge und Zwischenstände ohne die neuen Felder bleiben unverändert lesbar | `testOldBookAndDetectorStateStayReadable` |

Gegenprobe: Für M1, M4, M8 und M10 wurde die Änderung probeweise zurückgenommen; die zugehörigen Tests wurden rot. Für die übrigen
Punkte ist das nicht einzeln nachgestellt.

K5 (Neustart vor dem ersten Entsperren): Die Einstellungen werden nach dem Entsperren neu gelesen. Dafür gibt es keinen Test, nur am iPhone prüfbar.

## Angepasste alte Tests
- `testCsvEscapesSeparators`, `testCsvUsesLocalDayAndMarksEncoding`: neuer Aufbau der Tabelle.
- `testBackupCanBeRestored…`: verlangt jetzt das alte Buch Zeile für Zeile plus genau eine Protokollzeile.
- `testApplyingRoute…`: 1018 statt 1017,5, weil ein Tacho ganze Kilometer zeigt.

## Entscheidungen
- Wartezeit im Auto 15 Minuten. Lücken zählen zum Zeitraum, in dem sie enden.
- Fahrzeugänderungen kommen erst ins Protokoll, wenn das Fahrzeug Einträge hat.
- 1-%-Vergleich nicht gebaut. Kern, Proxy und gemeinsame Skripte unverändert.

## Offen
- Name und Anschrift im Bericht (Inhaber). Steuerberater-Prüfung der Annahmen.
- Nur am echten iPhone zu prüfen: Tunnel, Stau, Entsperren nach Neustart, Standort während der Fahrt entziehen.
- Meldet das iPhone im Stau „steht“ statt „im Auto“, kann die Fahrt weiter nach 3 Minuten enden; beide Teile bleiben erhalten.
- Überschneidende Fahrten zählen doppelt, bis eine gelöscht ist; die App weist darauf hin.

## Mac-Lauf und Fotos
- **Mac (Angabe des Hauptstrangs, von mir nicht selbst gesehen):** Stand 721bbc35a, 145 Tests, 0 Fehler, Kauf-Test ausgelassen.
  721bbc35a hat denselben App-Code wie 5767547bc; anders sind nur Mac-Art, App-Liste und zwei zusätzliche Fotos.
- **CI-Lauf 52180954237:** wartete noch auf einen Mac und wurde laut Hauptstrang abgebrochen; kein Ergebnis. Bei meiner letzten Abfrage stand er noch auf „queued“.
- **Fotos:** voller Satz angefordert, Lauf 52189942372 auf `claude/pruef-wegbuch1` (26 Motive, dazu `27-fahrt-beenden` und
  `28-pflichtangaben` nur auf dem Prüfzweig). Noch nicht fertig, nicht auf den App-Zweig eingesammelt und nicht angesehen.
  Das Aussehen der neuen Stellen ist damit ungeprüft: Startstand beim Beenden, Hinweise, Seite „Pflichtangaben“, neue Prüfzeilen im Bericht.
