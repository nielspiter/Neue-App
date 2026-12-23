# Preiswacht (LimitBell): Ergebnis Lauf 4

- Zweig: `claude/preisalarme-leitbild` · Commit: `6e0d331f7569bb0fc33989bb7427b4cdcaba27fd`
- Bau und Tests: Lauf 51237607933 (zweiter Anlauf), grün, 56 Tests, 0 Fehler (Prüf-Zweig, Unterschied nur `scripts/aktive_apps.txt`)
- Fotolauf: 51242777558 (zweiter Anlauf), grün, volle Serie · Foto-Zweig `claude/pruef-preiswacht`, `docs/screenshots/Preiswacht-*.jpg`
- Entwürfe: `scratchpad/entwurf4/Preiswacht/` (v1, v2 neben dem alten Bildschirm)
- „umgesetzt“ bei Design heißt: auf den neuen Fotos angesehen, sofern im Rest nichts anderes steht. Nichts auf einem echten iPhone geprüft.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O1 | umgesetzt | `Watch.shopsLeftCurrency`, `restart`: Rückfrage, Treppe beginnt neu, neuer Wunschpreis. Test `testShopSwitchToOtherCurrencyAsksRestartsAndRings` (genau der Ablauf, danach eine Mitteilung), Gegenprobe `testNoRestartWhileOneShopStillCounts` | Rückfrage auf keinem Foto |
| O1 Zusatz | umgesetzt | Kauf im Shop mit anderer Währung wacht weiter: `WatchService.buy`, Test `testBuyingInAnotherCurrencyKeepsWatching` | – |
| O2 / D2 | umgesetzt | Zähler fest 16 pt, 1 lesbar, „Wache“ frei; Foto 10-treffer-groesste-schrift | – |
| D1 | umgesetzt | gleicher Maßstab in allen Zeilen (`ScaleStairs`), Wunschpreis unter der gelben Linie; Test `testListStairsShareOneScale`; Foto 2-wache | mindestens 5 pt Abstand, solange etwas fehlt (sonst wirkte 2 % wie erreicht) |
| D3 | umgesetzt | Fläche weg, gestrichelter Rest mit Betrag; Fotos 4-detail, 4b-ziehen, dunkel | ist der Rest niedriger als 24 pt, steht der Betrag nur in der Zeile darunter (so auf 4-detail) |
| D4 + neu gedacht: Von Hand | umgesetzt | Preis und Goldlinie zuerst, Angaben als Zeilen, Knopf fest unten; Foto 3b | Preis erscheint etwa halb so groß wie im Entwurf, siehe unten |
| D5 | umgesetzt | „Gerade geprüft“, Versandzeile ganz sichtbar; Test `testCheckedTextHasNoSeconds` | – |
| D6 + neu gedacht: Gekauft | umgesetzt | Klammer mit 30 €, Frist auf derselben Zeitachse; Fotos 5-gekauft, 9-gekauft-pl; Test `testBoughtStairsStartAtThePurchase` | – |

## Offen
- Kleine Nachbesserung nach den Fotos, **nicht eingespielt, nicht gebaut** (je App war nur ein Lauf erlaubt): `scratchpad/bau/Preiswacht-naechster-lauf.patch`: Preis im Formular in voller Größe (iOS verkleinert ihn sonst).
- P2, P3: Inhaber, unverändert.
