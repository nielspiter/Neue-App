# Startbahn (Avinota): Ergebnis Runde 6

- Zweig `claude/flugtracker-leitbild` · Commit `5d6d7fb32518cac23a0d9c9543cd3e694343beab` (Hauptteil 646218856)
- Bau und Tests: Lauf 51357532993 (mehrere Anläufe, weil kein Mac frei war), grün, 61 Tests ausgeführt, 0 Fehler, auf genau diesem Stand (Prüf-Commit 2343fe2ca, Unterschied nur `scripts/aktive_apps.txt`).
- Fotos: alle Bilder aus Lauf 51326306985 (Stand 646218856); 2b, 3b, 4c, 9-…, 11-fr-fluege, 11-pl-fluege und bezahlseite danach neu aus Lauf 51367262195 (Endstand). Die übrigen Bilder sind vom Stand davor. Auf `claude/pruef-startbahn` liegen in `docs/screenshots/` nur die zuletzt gemachten, die früheren in der Versionsgeschichte des Zweigs und unter `/tmp/claude-0/s/817574311366/scratchpad/bau/shots/Startbahn/`.
- „Leeres Bildschirmfoto“: kommt in den Protokollen beider Foto-Läufe nicht vor.
- Funktionsprüfung der Runde 5: entfällt laut Anweisung.

| Punkt (G.txt) | Stand | Beleg | Rest |
|---|---|---|---|
| Kern: Erinnerung zwei Tage vorher | umgesetzt | `Tarif.erinnerungsTag`, `erinnerung(ab:)`; Text nennt „in zwei Tagen“, 24 Stunden und den Weg zum Kündigen; `testTrialReminderDayMatchesTheNotification`; Foto 7 „Tag 5“ | echte Mitteilung nicht ausgelöst |
| 1 Bahn: eine Linie, drei Halte, ein Flugzeug | umgesetzt | `RunwayTrack`, `RunwayLine`; `testRunwayMarks`, `testRunwayCountsTheHours` mit den Prüfwerten; Fotos 22 h, 20 h, 3 h, 45 min, 30 min | – |
| 2 Start und Regel für den nächsten Termin | umgesetzt | `TravelDay.next(now)`; `testNextEventAtEveryBoundary`, `testNextEventWithMissingTimes`, `testNextEventFollowsTheNewDeparture` (Verspätung), `testNextEventAcrossTimeZones`, `testTravelTimesAreReadAtTheDepartureAirport`, `testLandedFlightLeavesTheStart` | Zwischen 24 und 48 h ohne zwei Kalendertage steht „27 h“ statt „1 Tag“ |
| 3 Ein Flug | umgesetzt | Fotos 2b, 9-detail | Über 3.500 km steht „Ab 4 h … 600 €“, weil es für 3 bis 4 h nach der Regel der App nur die Hälfte gibt |
| 4 Neu | umgesetzt | Fotos 3, 3b, 3c, 10-neu-nummer-dunkel; `testCodeDrawingIsFixed` | Tageszahl ohne Punkt („24“, G zeigt „24.“). „Kein Lesegerät erkennt die Zeichnung“ nur gezeichnet geprüft, nicht mit einer Kamera |
| 5 Rechte | umgesetzt | Fotos 4, 4b, 4c, 9-rechte; `testRightsPromiseMatchesTheCalculation`, `testDelayPlaneCrossesTheThresholdWithTheClaim` | Zeile „Ankunft … später“ bleibt zusätzlich zur Zeichnung. Ohne eingetragene Ankunft behauptet die App keine Pünktlichkeit mehr |
| 6 Logbuch | umgesetzt | Fotos 5, 9-logbuch | – |
| 7 Bezahlseite | umgesetzt | Fotos 7, bezahlseite | – |
| 8 Begrüßung, Leer, Ich, Waage | umgesetzt | Fotos 1, 2c, 6, 11-pl-begruessung, 12-begruessung-klein | Deutung der Waage durch Unbeteiligte nicht erhoben |
| 9 Bewegung | umgesetzt | „Bewegung reduzieren“ zeigt sofort den Endzustand (Code) | auf keinem Foto, nur am Gerät zu beurteilen |
| 10 Größte Schrift | umgesetzt | acht Fotos | Text endet bei Bedienungshilfen-Größe 2 (rund 33 pt, G erlaubt höchstens 36) |
| 11 VoiceOver | umgesetzt | Beschriftungen im Code | nicht vorgelesen gehört |
| 12 Texte in 8 Sprachen | umgesetzt | `check_strings.py` ohne Fehler; Fotos en, fr, pl | es, it, pt, nl auf keinem Foto |
| 13, 14 Beispieldaten, Fotos | umgesetzt | ein Bestand für alle Bilder, Uhr der Statusleiste passt zum Zustand | G nennt „Abflug in 4 Tagen“; vom 23. auf den 29. Dezember sind es 6, so steht es auf dem Foto |
| „Heute“ nach Mitternacht oder in anderer Zeitzone | umgesetzt | `Tagesuhr.swift`, `testClockRedrawsAfterMidnightAndTimeZoneChange` | – |

Beim Fotovergleich gefunden und behoben: Frist und Verjährungssatz standen auch bei „kein Anspruch“; Zeile begann bei größter Schrift mit „·“; Umstiegssatz auf Französisch zweizeilig; Knopf der Begrüßung bei größter Schrift zu niedrig; Erinnerungssatz auf der Bezahlseite bei größter Schrift zu groß; Bild 3b war beim Öffnen aufgenommen (blass).

## Funktionen vorher / nachher
| Funktion | vorher | nachher |
|---|---|---|
| Bordkarte scannen, Flugnummer, von Hand, Flug ändern und löschen | ja | ja, Losfahren und Boarding jetzt auch dort |
| Start mit nächstem Flug, Umstieg, weitere Flüge | ja | ja, Umstieg öffnet den Anschlussflug |
| Flug teilen, Kalender und Erinnerungen vor Abflug (Plus) | ja | ja, Teilen bei größter Schrift am Seitenende |
| Rechte prüfen, Ersatzflug und Airline erfragen, Schreiben kopieren, als gefordert markieren, Angaben korrigieren | ja | ja |
| Logbuch, Jahreswahl, CSV (Plus) | ja | ja |
| Abo, Sprache, Aussehen, Datenblatt, Beispiel ansehen, alles löschen | ja | ja |

Gespeicherte Daten: keine Felder geändert oder entfernt.

## Tests
Vorher 50, nachher 61, keiner fehlt (Namen verglichen). Neu: 11. An die neue Vorgabe angepasst mit gleichem Namen: `testRunwayCountsTheHours`, `testCountdown`, `testRunwayMarks`, `testDelayPlaneCrossesTheThresholdWithTheClaim`, `testDepartureTitleNamesDayAndCity`.

## Nicht geprüft
Echtes iPhone, echte Bordkarte, echter Kauf, Mitteilungen, VoiceOver, Bewegungen. „Zurück“, „Ändern“ und „Abbrechen“ tragen den runden Hintergrund von iOS 26, G zeigt sie ohne.
