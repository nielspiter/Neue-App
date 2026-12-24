# Preiswacht (LimitBell): Ergebnis Runde 6

- Zweig `claude/preisalarme-leitbild` · Commit `4d6c57e6ae7f2f3e123e8c573d559553440eb18a` (Kern-Übernahme 9df590047, Hauptteil cd1b86fbd)
- Bau und Tests: Lauf 51357549103 (mehrere Anläufe, weil kein Mac frei war), grün, 74 Tests ausgeführt, 0 Fehler, auf genau diesem Stand (Prüf-Commit c24ec36ea, Unterschied nur `scripts/aktive_apps.txt`).
- Fotos: alle Bilder aus Lauf 51323127929 (Stand cd1b86fbd); danach 4 bis 4d und 6 neu aus Lauf 51331529974 (Stand fc8263524); 1, 7 und bezahlseite neu aus Lauf 51366187572 (Endstand). Die übrigen Bilder sind vom ersten Stand. Seitdem geändert: Lage des Rückgängig-Streifens, zweistellige Minuten, Reihenfolge der Einstellungen, Schriftgrenzen auf Begrüßung und Bezahlseite. Auf `claude/pruef-preiswacht` liegen in `docs/screenshots/` nur die zuletzt gemachten, die früheren in der Versionsgeschichte des Zweigs und unter `/tmp/claude-0/s/817574311366/scratchpad/bau/shots/Preiswacht/`.
- „Leeres Bildschirmfoto“: kommt in den Protokollen der drei Foto-Läufe nicht vor.
- Funktionsprüfung der Runde 5: entfällt laut Anweisung.

| Punkt (G.txt) | Stand | Beleg | Rest |
|---|---|---|---|
| Kern: Erinnerung zwei Tage vorher | umgesetzt | `Tarif.erinnerungsTag`, `Tarif.erinnerung(ab:)` rechnen über `Reminders.trialReminderDay`; Text nennt „in zwei Tagen“, 24 Stunden und den Weg „Ich“, „Abo verwalten oder kündigen“; Test `testTrialReminderDayMatchesTheNotification`; Foto 7 „Tag 5“ | echte Mitteilung nicht ausgelöst |
| 1 Zeichenregel, wahre Zeitachse | umgesetzt | `StairLine`, `ScaleStairs`; Tests `testAllStairsShareTheTimeAxis`, `testDetailScaleIsTrue` | Bei Treffern endet die Achse mit dem Preis, der den Treffer auslöste |
| 2 Farben | umgesetzt | `Palette` | – |
| 3 Start, Alltag | umgesetzt | Fotos 2, 9-wache-en, 9-wache-pl; `testGapSentenceNamesBothAmounts` | – |
| 4 Start, Treffer | umgesetzt | Fotos 2d, 8-treffer-dunkel, 11-treffer-klein; Delle 28 tief, `testGoldStringKeepsItsDent`, `testHitPlaysOncePerHit` | Bewegung selbst auf keinem Foto |
| 5 Leer | umgesetzt | Fotos 2c, 9-leer-pl | – |
| 6 Eine Wache | umgesetzt | Fotos 4, 4b, 4c, 4d, 11-detail-klein („Zum Shop“ ganz sichtbar); Rückgängig 5 s, `testDeletedMarkComesBackToItsPlace` | Zurück-Pfeil trägt den runden Hintergrund von iOS 26, G zeigt nur den Pfeil. „Tiefster Preis“ steht jetzt im Preisverlauf |
| 7 Hinzufügen | umgesetzt | Fotos 3, 3b, 3c | „Abbrechen“ mit iOS-26-Hintergrund. Shop-Name aus einem eingefügten Link erscheint nur unter „Von Hand“ |
| 8 Gekauft | umgesetzt | Fotos 5, 5b, 5c, 9-gekauft-pl/-fr; `testClaimAmountStaysInThePicture`, `testPurchaseIsUrgentInTheLastFourDays` | – |
| 9 Begrüßung, 10 Bezahlseite, 11 Ich, 12 Leiste | umgesetzt | Fotos 1, 7, 6 | „Ich, weiter unten“ hat kein eigenes Foto |
| 13 Bewegung | umgesetzt | „Bewegung reduzieren“ zeigt sofort den Endzustand (Code) | nur am Gerät zu beurteilen |
| 14 Größte Schrift | umgesetzt | fünf Fotos 10-… und bezahlseite | Textgröße endet wie in G vorgegeben bei Bedienungshilfen-Größe 2. Auf „Gekauft“ fehlt der Seitentitel bei größter Schrift, damit die Taste oben steht. Kreis bei „Gerade geprüft“ bleibt dort klein. Auf der Bezahlseite steht bei größter Schrift eine halbe Zeile über dem Knopf |
| 15 VoiceOver | umgesetzt | Beschriftungen und Aktionen im Code | nicht vorgelesen gehört |
| 16 Texte in 8 Sprachen | umgesetzt | `check_strings.py` ohne Fehler | es, it, pt, nl auf keinem Foto |
| 17, 18 Beispieldaten, Fotos | umgesetzt | ein Bestand für alle Bilder, 35 Bilder | – |
| „Heute“ und Fristen nach Mitternacht oder Reise | umgesetzt | `Tagesuhr.swift`; `testClockRedrawsAfterMidnightAndTimeZoneChange`, `testDeadlineKeepsItsDayWhenTravelling` (Berlin, New York, Tokio, Los Angeles) | – |

Beim Fotovergleich gefunden und behoben: Rückgängig-Streifen lag unter der Leiste; „08:2“ statt „08:02“ (`testMeasurementTimeHasTwoDigitMinutes`); Reihenfolge der Einstellungen; Schrift der Bezahlseite und Knopf der Begrüßung bei größter Schrift.

## Funktionen vorher / nachher
| Funktion | vorher | nachher |
|---|---|---|
| Preis per Foto, Link, von Hand; Teilen aus Safari | ja | ja |
| Wunschpreis ziehen, eintippen | ja | ja, Linie bleibt auch bei Preisgleichheit greifbar |
| Weitere Shops, prüfen, Shop öffnen, Shop entfernen | ja | ja, Entfernen im Menü „…“ |
| Messung nachtragen, löschen | ja (Kreuz) | ja, Wischen oder langes Drücken, 5 s Rückgängig |
| Versand, Währung | ja | ja |
| Gekauft: Kauf eintragen, Erstattungstext teilen, Frist | ja | ja |
| Abo, Wiederherstellen, Verwalten; Sprache; Aussehen; Mitteilungen; Datenblatt; alles löschen | ja | ja |

Gespeicherte Daten: keine Felder geändert oder entfernt.

## Tests
Vorher 62, nachher 74, keiner fehlt (Namen verglichen). Neu: 12. An die neue Vorgabe angepasst, nicht gelöscht: Delle 28 statt 14, Lage des Betrags, Treppen mit Datum, Bezahlseite.

## Nicht geprüft
Echtes iPhone, echte Shops, echter Kauf, Mitteilungen, VoiceOver, Bewegungen und Tippen des iPhones.
