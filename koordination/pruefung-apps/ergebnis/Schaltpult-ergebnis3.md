# Schaltpult (Zapuno) – Ergebnis Lauf 3
- Zweig `claude/fernbedienung-leitbild`, Commit `e8a805760` (Kern unverändert)
- Bau und Tests: Lauf 51237342667 grün, 60 Tests, 0 Fehler, auf Stand `a3c168004`
- Fotos: Lauf 51241476185 grün (volle Serie), Zweig `claude/pruef-schaltpult`, `docs/screenshots/Schaltpult-*.jpg`
- **Nicht gebaut und nicht fotografiert:** der letzte Commit `e8a805760` (2 Zeilen: Fehlerzeile mittig statt mit Leerraum oben, Stumm-Symbol bei größter Schrift 28 statt 22 pt). Nur ein Lauf je App war erlaubt.
- Kein echter Fernseher geprüft; alle Wirkungstests laufen gegen einen nachgebauten.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| M1 Neu koppeln | umgesetzt | Menü am Gerät und Fehlerzeile „Neu koppeln“ (Bild 35); Koppeln fragt immer neu mit 45 s, bei Misserfolg bleibt der alte Schlüssel. Tests `NeuKoppelnTests` (Zulassen nach 10 s → ein Eintrag, gleicher Name; Ablehnung; Abbrechen) | an echten Geräten bestätigen. Eine normale Taste wartet nicht 45 s, sondern meldet „nicht mehr gekoppelt“ und führt zum Koppeln |
| M2 Neue Adresse bei offener App | umgesetzt | `TVStore.lookAgain`: bei Rückkehr und nach gescheiterter Taste, höchstens einmal je Minute. Tests `WiederfindenTests` | am Gerät bestätigen |
| M3 „Gesendet“ nach geschlossenem Feld | umgesetzt | `ATVState.update`; Test `testGeschlossenesFeldNimmtKeinenTextMehr` | am Google TV bestätigen |
| D1 Umriss spiegelt jede Taste | umgesetzt | Bilder 4, 5, 6, 34: gleiche Stelle auf drei Seiten, „ARD“, Lautstärkebalken; Tests `UmrissTests` | Bewegung (Pfeil, Zusammenfallen) auf Fotos nicht zu sehen; „Aus“-Bild nur bei LG und Philips, weil sonst unklar ist, ob das Gerät an- oder ausgeht |
| D2 Größte Schrift | umgesetzt | Bilder 25, 26: „Gesperrt“ einzeilig, Tasten 120 pt mit 30 pt Schrift, Sender zweispaltig, Zurück/Home als Symbol | – |
| D3 Keine Verbindung | umgesetzt | Bild 18: alles blass, OK grau, ein grüner Knopf „Prüfen“ | – |
| D4 Eine Bezahlseite | umgesetzt | Bilder 13 und 23 gleich, mit drei Fernsehern | – |
| D5 Weißer Grund | umgesetzt | Bilder 4, 5, 6, 12: kein Farbsprung zur Leiste, keine Schatten | – |
| D6 Apps und Zulassen | umgesetzt | Bild 6: gleiche Kacheln, zuletzt benutzte zuerst; Bild 20: Umriss mit Knopf, „Abbrechen“ (LG: „Akzeptieren“, Samsung: „Zulassen“) | – |

Zusätzlich: Polnische Kanal-Pfeile stehen gleich hoch (31).
Offen beim Inhaber: P8 echte Geräte.
