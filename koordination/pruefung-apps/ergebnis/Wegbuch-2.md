# Wegbuch (Kilovia), Lauf 2: Bericht des Bauers, 28.12.2026

**Stand:** App-Zweig `claude/fahrtenbuch-leitbild` 7a202e3fd (Ausgang 5767547bc). Prüfzweig `claude/pruef-wegbuch1` bf23434df mit demselben App-Code.
**Prüflauf:** GitHub-Lauf 52191883351 (Bau und Tests) gestartet, Ergebnis offen. Swift-Ansichten sind bis dahin nicht übersetzt.
**Lokal (Swift für Linux):** 141 der 157 Tests in Berliner Zeit. Rot nur `testPdfContainsData`, weil der Linux-Ersatz kein PDF
erzeugt. New York und Indien liefen vor der letzten Testanpassung (siehe unten); rot waren dort dieser und der angepasste Test.

## Änderungen
| Punkt | Änderung | Test |
| --- | --- | --- |
| N1 | Eine Rechnung (`Rules.spans`) für App, PDF und Tabelle: Tacho zwischen zwei Ständen, minus Fahrten ohne Tachostand, gibt die Lücke. An der Lücke steht „Von 50 km stehen 12 km in Fahrten ohne Tachostand“ | `testTripsWithoutStandsAreNotCountedTwice` (32 und 60 km), `testRealGapKeepsWhatIsLeftAndNamesTheTrips` (38 km) |
| N1, mehr als der Tacho | Nichts wird gekappt: eigene Zeile „Unterschied zum Tacho“ mit Vorzeichen in PDF und Tabelle, Hinweis in „Fahrten“, Punkt in der Prüfliste. „Gefahren insgesamt“ folgt dem Tacho | `testMoreKilometresThanTheOdometerIsAPointToCheck` |
| N1, Überschneidung | Eine Fahrt, die während einer Fahrt mit Tachoständen erkannt wurde, zählt in der Summe nicht mehr doppelt; der Hinweis bleibt | `testDetectedDuringARecordedTripCountsOnce` |
| N1, Grenzen | Monat, Jahr, Fahrzeugwechsel | `testPeriodsShareTheKilometresWithoutLosingAny`, `testOtherVehicleDoesNotFillTheGap` |
| N1, Zufall | 200 Bücher über drei Monate: Summe = letzter minus erster Stand, auch als Summe der Tabelle und der Monate | `testRandomBooksAlwaysAddUpToTheOdometer` |
| k1 | Beginnt der Zeitraum mit einer Lücke, gilt der Stand vor ihr | in `testPeriodsShare…` und `testOdoRangeUsesTripsAndReadings` |
| k2 | Hinweis auf fehlende Strecke bleibt beim Zusammenführen und steht in der Rückfrage | `testMergeKeepsTheHintAboutMissingRoad` |
| k3 | Knopf „… km am Tacho nachgesehen“ mit Rückfrage; Protokoll zeigt „1.018 (gerechnet) → 1.018“, Grund „Am Tacho abgelesen“. Vermerk gilt auch am Beginn der nächsten Fahrt. PDF zeigt gerechnete Stände mit „≈“ | `testConfirmingACalculatedStandIsLoggedAndCarriedOver`, `testCalculatedStandIsNamedInTheHead` |
| k4 | Abweichung vom Tacho ist ein Punkt der Prüfliste | `testDeviationIsOnTheList` |
| k5 | Über 30 km/h zählt eine laufende Fahrt weiter, auch wenn der Sensor „nicht im Auto“ meldet | `testWrongSensorReportAtHighSpeedLosesNothing` |

**Gegenprobe:** N1 (zwei Stellen), k1, k2, k3 (zwei Stellen), k4 und k5 einzeln zurückgenommen; jedes Mal wurde ein Test rot.

## Angepasste alte Tests
- `testOdoRangeUsesTripsAndReadings`: verlangte 105 als Anfang bei einer Lücke 100 bis 105. Das war genau der Fehler k1; jetzt 100, dazu die Summe 40 km.
- `testGermanTableOpensRightInExcel`: Die Beispieldaten hatten 23,4 km Fahrt in einer Lücke von 10 km. Jetzt 40 km Abstand, Lücke 16,6 km.

## Entscheidungen
- Messungenauigkeit: Bis 1 km, bei langen Strecken bis 2 % der Kilometer laut Standort, ist ein Rest weder Lücke noch Prüfpunkt. Er steht trotzdem als „Unterschied zum Tacho“ in PDF und Tabelle.
- Liegen Fahrten ohne Tachostand in einer Lücke, führt der Knopf zuerst zu diesen Fahrten („Stände ergänzen“), damit niemand die Kilometer noch einmal einträgt.
- Reicht eine Strecke über die Monatsgrenze, zählt jede Fahrt an ihrem Tag. Der Berichtskopf nennt dann, wie viele Kilometer schon davor gezählt sind oder noch keinen Stand danach haben.
- Ist nur ein Stand einer Fahrt bekannt, zählt er jetzt als Stand in der Reihe.
- Kern, Proxy und gemeinsame Skripte unverändert.

## Bilder
Fotolauf 52189942372 wurde nicht angehalten; er macht den Stand 721bbc35a und wartete zuletzt noch. In den Beispieldaten haben alle
Fahrten Tachostände, deshalb erwarte ich an keinem der 28 Motive eine sichtbare Änderung. Kein Motiv zeigt die neuen Stellen:
Lücke mit Fahrten ohne Stand, Unterschied zum Tacho, Knopf zum Bestätigen. Vorschlag für die Design-Runde: je ein Bild davon.

## Offen
- Ergebnis von Lauf 52191883351, Fotos einsammeln und ansehen, PDF und Tabelle in echt öffnen.
- Widersprechen sich Tachostände (Tippfehler, Stand kleiner als früher), kann die Summe weiter abweichen; die Prüfliste nennt den Widerspruch.
- k5, Nebenwirkung: Wer binnen drei Minuten nach dem Parken in Bahn oder Bus schneller als 30 km/h weiterfährt, dessen Strecke hängt an der Autofahrt. Nur am iPhone prüfbar.
- Unverändert: Name und Anschrift (Inhaber), Steuerberater-Prüfung.
