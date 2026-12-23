# Startbahn (Avinota): Ergebnis Lauf 3

- Zweig: `claude/flugtracker-leitbild`
- Commit: `713d02e8f92ff10d6f4b9dd78fa3bf9d71432a3c`
- Bau und Tests: Lauf 51155334531 ohne Ergebnis: zweimal keinen Mac bekommen
- Fotolauf: nicht gestartet (erst nach grünem Bau)
- Fotos (alter Stand): Zweig `claude/pruef-startbahn`, `docs/screenshots/Startbahn-*.jpg`
- **Nie übersetzt, nie getestet:** Für diesen Stand gibt es kein Bau- und kein Testergebnis. „umgesetzt“ heißt nur geschrieben und gegengelesen; die genannten Tests sind geschrieben, aber nie gelaufen. **Aussehen ungeprüft:** „umgesetzt“ heißt bei den Design-Punkten (D…) geschrieben und gegengelesen, nicht auf Bildern gesehen. Die Fotos auf dem Prüf-Zweig stammen aus der Zeit vor Lauf 3. Neu und deshalb besonders zu prüfen: der zusätzliche Baustein `AvinotaWidget` (Live-Aktivität).

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P3, P7 | offen | unverändert | Inhaber |
| N6 | offen | Rechtstext Großbritannien | Ja des Inhabers |
| M1 | umgesetzt | `SearchWords`, ae/oe/ue; Test `testHolidayPlacesAreFound`, alle 160 bisherigen Städtenamen vorab nachgerechnet | – |
| M2 | umgesetzt | `Eu261.asksIfRerouted`, Frage in `RightsView` und beim Bearbeiten; Test `testCancellation` (die alte Erwartung 250 € ohne Angabe war der gemeldete Fehler) | – |
| M3 | umgesetzt | `ProfileView.erase`, `Prefs.reset`; Test `testDeleteAllClearsFlightsAndSettings` | – |
| D1 | umgesetzt | `IchAuswahl`: Wert ganz lesbar, gleiche Kante | – |
| D2 | umgesetzt | `departureTitle`, „noch 20 h“, „Ankunft“; Test `testDepartureTitleNamesDayAndCity` | – |
| D3 | umgesetzt | `DepartureRunway` (Marken, Abheben, Strecke), Live-Aktivität `FlightLive`/`Widget`; Tests `testRunwayMarks`, `testLiveActivityPicksTheRightFlight` | Die letzten 3 h zeigen einen 4-Stunden-Ausschnitt der Bahn. „Los“ und „Boarding“ nur, wenn eingetragen. Sperrbildschirm nur am iPhone prüfbar; startet nur, wenn die App in den letzten 4 h geöffnet wird; dort Fortschrittsbalken statt fahrendem Flugzeug (iOS lässt nichts anderes ohne Server zu) |
| D4 | umgesetzt | `DetailPass`, Teilen und Ändern oben rechts, Löschen frei | – |
| D5 | umgesetzt | `RightsView`: Geld, Knopf mit Flug, Liste, Rechtstext | – |
| D6 | umgesetzt | „Weiter“ erst mit Flugnummer, Scan-Karte 160 pt, vier Tage genau in der Breite | – |
