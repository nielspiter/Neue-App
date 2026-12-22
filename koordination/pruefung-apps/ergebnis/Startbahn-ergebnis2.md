# Startbahn (Startbahn): Ergebnis Lauf 2

- Zweig: `claude/flugtracker-leitbild`
- Commit: `929b944017e9f5d2abb7792f675a45e21f5b8291`
- Prüflauf (Bauen und Tests): 50988052679, grün (Lauf davor 50977516628 rot: Rundungsfehler bei den Startbahn-Strichen, behoben)
- Fotolauf: 50988262630 und 51013830467, alle 18 abgelegt und angesehen, Fotos auf Zweig `claude/pruef-startbahn` unter `docs/screenshots/Startbahn-*.jpg`

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P3 | offen | kein Netzaufruf, die Texte sagen das offen | Inhaber: Datenanbieter und Vertrag |
| P7 | offen | hängt an P3 | Inhaber |
| N1 | umgesetzt | Datum am Abflugort in Anzeige und Schreiben; Test `testDateIsTheOneAtTheDepartureAirport` | – |
| N2 | umgesetzt | `Resources/citynames.tsv`; Test `testCitiesAreFoundInEveryLanguage` | – |
| N3 | umgesetzt | Rückfrage zum Ersatzflug (Art. 5 Abs. 1 c); Test in `Eu261`-Tests korrigiert | keine Rechtsberatung, fachliche Freigabe offen |
| N4 | umgesetzt | bekannte Airline geht vor; Test `testKnownAirlineBeatsOldAnswer` | – |
| N5 | umgesetzt | Gate, Nummer, Strecke lösen Neuplanung aus; Test `testNewGateChangesTheReminder` | – |
| N6 | teilweise | eigenes Ergebnis „eigene Regeln in Großbritannien“ statt „kein Anspruch“ | Rechtstext braucht Freigabe des Inhabers |
| D1 | umgesetzt | Startbahn mit 12 Strichen als Restzeit; Fotos 2, 2b, dunkel; Tests `testRunwayProgress`, `testCountdown` | – |
| D2 | umgesetzt | runde Doppelpunkte; Foto 2 | – |
| D3 | umgesetzt | feste Menüschrift, Bordkarte senkrecht; Fotos größte Schrift | – |
| D4 | umgesetzt | Foto 2-fluege | – |
| D5 | umgesetzt | Fotos 1, 7 | Käufe nur im echten App Store prüfbar |
| D6 | umgesetzt | Fotos 2c-leer, 3-neu | – |

Zusätzlich: eigene Seite „Ich“, weil die gemeinsame Seite eine Foto-Auswertung durch KI beschrieb, die es hier nicht gibt.

Nicht gesehen: die leere Startseite bei größter Schrift. Das Foto 9-leer-groesste-schrift zeigt versehentlich Beispielflüge.
