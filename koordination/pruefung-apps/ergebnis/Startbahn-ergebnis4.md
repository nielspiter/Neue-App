# Startbahn (Avinota): Ergebnis Lauf 4

- Zweig: `claude/flugtracker-leitbild` · Commit: `fd18ea4a60850205eceeb717574113b973fed2ad`
- Bau und Tests: Lauf 51236844372 (dritter Anlauf, zweimal kein Mac), grün, 48 Tests, 0 Fehler (Prüf-Zweig, Unterschied nur `scripts/aktive_apps.txt`)
- Fotolauf: 51246307625, grün, volle Serie · Foto-Zweig `claude/pruef-startbahn`, `docs/screenshots/Startbahn-*.jpg`
- Entwürfe: `scratchpad/entwurf4/Startbahn/` (v1, v2 neben dem alten Bildschirm)
- „umgesetzt“ bei Design heißt: auf den neuen Fotos angesehen, sofern im Rest nichts anderes steht. Nichts auf einem echten iPhone geprüft.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O1 | umgesetzt durch Entfernen | Sperrbildschirm-Anzeige samt Baustein `AvinotaWidget` entfernt. Grund: Nach dem Abflug kann sie ohne Server nicht verlässlich enden. Test `testNoLockScreenActivityIsShipped` | Marke D3 lebt nur noch in der App |
| O2 | umgesetzt | `Flight.isCancelled` als eine Regel für Start, Erinnerungen, Rechte, Logbuch; Test `testUserCancellationCountsBeforeDeparture` setzt nur `disruptionRaw` wie das Bearbeiten-Blatt. Zeile zu den Rechten auch bei offener Frage | Hinweis „OS 111 annulliert“ auf dem Start auf keinem Foto |
| O3 | umgesetzt durch Entfernen | siehe O1 | – |
| Zusatz | umgesetzt | Annullierter Flug zählt im Logbuch nur mit Ersatzflug, ist unter Rechte löschbar; „Nicht mitgenommen“ steht sofort in den Rechten; Tests dazu | – |
| Neu gedacht: Neu | umgesetzt | eine Bordkarte: oben Strichcode und Scannen, unter der Lochlinie Nummer und Tag; Foto 3-neu | unter der Karte rund 180 pt frei |
| Neu gedacht: Logbuch | umgesetzt | Linie je Flug im Maßstab, drei Zahlen statt drei Zeilen, Flug antippbar; Foto 5-logbuch; Test `testRunwayScales` | – |
| Marke in „Rechte“ | umgesetzt | Bahn mit Schwelle bei 3 h je verspätetem Flug; Foto 4-rechte | – |
| D1–D6 (Runde 5) | umgesetzt | aus Lauf 3, jetzt erstmals auf Fotos gesehen: 2-fluege, 2-fluege-3-stunden, 2b-detail, 3-neu, 4-rechte, 9-* | D3 ohne Sperrbildschirm |

## Offen
- Kleine Nachbesserung nach den Fotos, **nicht eingespielt, nicht gebaut** (je App war nur ein Lauf erlaubt): `scratchpad/bau/Startbahn-naechster-lauf.patch`: „EW 9581“ bricht im Knopf bei größter Schrift nicht mehr.
- P3, P7, N6: Inhaber, unverändert.
