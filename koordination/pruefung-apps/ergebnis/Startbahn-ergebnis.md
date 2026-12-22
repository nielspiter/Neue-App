# Startbahn (Avinota): Ergebnis
Zweig `claude/flugtracker-leitbild`, Prüf-Zweig `claude/pruef-startbahn`. Pfade ab `Apps/Startbahn/`. Tests: `Tests/WirkungTests.swift`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 Beispiele | umgesetzt | `Plan.used/canSave`, `LogbookStats`, `RightsView.candidates`, `ReminderPlanner.plans` ohne Beispiele; `DemoData` nur auf Tipp, „Beispiele entfernen“; Tests `testThreeOwnFlightsFitNextToSamples`, `testSamplesNeverReach…` | – |
| P2 erfundene Flüge | umgesetzt | Suche und `invented` gelöscht, `Sources/FlightDraft.swift` (Zeiten leer, bis der Nutzer sie eintippt), Kennzeichen „von Hand“; Test `testUnknownNumberStaysEmptyUntilUserEntersEverything` | – |
| P3 echte Flugdaten | offen | „Planmäßig“, „wie geplant“, Zubringer entfernt; STORE.md in 8 Sprachen ohne Live-Zusage | Anbieter und Kosten: Inhaber |
| P4 Erinnerungen | umgesetzt | `ReminderPlanner.refresh` fragt beim ersten eigenen Flug mit Plus, Hinweis bei Ablehnung; Test `testFirstFlightAsksAndPlansTwoReminders` | Dialog nicht auf einem iPhone gesehen |
| P5 Mehrstrecken | umgesetzt | `FlightDraft.queue`, `AddFlightView.next`; Test `testTwoLegPassGivesTwoFlights` | – |
| P6 Tabellen | umgesetzt | rund 7.960 Flughäfen `Resources/airports.tsv` (airportsdata, MIT), 163 Airlines, Verdikt `needsAirline`; Tests `testAirportTableAndSearch`, `testUnknownAirlineAsksForItsSeat` | Airline-Liste aus Fachwissen, ohne amtliche Quelle abgeglichen |
| P7 Push | offen | – | erst nach P3, laufende Kosten: Inhaber |
| Kamera-Erlaubnis (aus Paketlotse-P8) | umgesetzt | `CameraAccess` in `BoardingPassScanView.swift` | nur auf einem iPhone prüfbar |
| D1 Start | umgesetzt | `FlightsView.hero`, `ConnectionStrip`, Foto 2-fluege; „Zuletzt geflogen“ steht im Logbuch | – |
| D2 Flug auf der Startbahn | umgesetzt | `RunwayLine` in `Brand.swift`, Fotos 2, 2b, 5 | – |
| D3 Eintragen | umgesetzt | Foto 3-neu | Knopf heißt „Weiter“ statt „Flug suchen“, weil es keine Suche mehr gibt |
| D4 Plus-Zeile | teilweise | `ProfileView.plusRow`, Foto 6-ich: keine grüne Fläche | Preis rechts fehlt auf dem Foto (Simulator lädt keine Store-Preise); im App Store ungeprüft |

Umgesetzt: 8 ganz und 1 teilweise von 11 (dazu die Kamera-Erlaubnis), offen P3 und P7 (Datenanbieter, Kosten).
Läufe: CI 50927807685 rot (Ausdruck zu lang für den Übersetzer), CI 50932110420 grün, CI 50965197709 grün (0750d8787, Endstand); Fotos 50945659836 fertig.
Nach den Fotos geändert: Restzeit in Stunden statt „in 1 Tag“, niedrigere Plus-Zeile (gebaut und getestet, nicht neu fotografiert).
