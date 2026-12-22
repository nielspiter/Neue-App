# Preiswacht (LimitBell): Ergebnis Lauf 2

- Zweig: `claude/preisalarme-leitbild`
- Commit: `e879eab2b88a72836bd4a44dc3709566deed03fb`
- Prüflauf (Bauen und Tests): 50987031086, grün
- Fotolauf: 50987218115, alle 18 abgelegt, Fotos auf Zweig `claude/pruef-preiswacht` unter `docs/screenshots/Preiswacht-*.jpg`

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P2 | offen | keine echte Shop-Seite in den Tests | Inhaber: Freigabe für echte Shops |
| P3 | offen | Guthaben beim KI-Dienst | Inhaber |
| P4 | umgesetzt | siehe N1 | – |
| N1 | umgesetzt | „ab“-Preis wird gezeigt, aber nie gemeldet; Test `testFromPriceNeverRings` | – |
| N2 | umgesetzt | ohne Netz zählt nicht als Prüfung; Test `testOfflineOpenDoesNotBlockTheNextCheck` | – |
| N3 | umgesetzt | Währung je Shop, fremde wird nicht verglichen; Test `testOtherCurrencyIsShownButNeverCompared` | – |
| N4 | umgesetzt | Texte in App und `STORE.md` gekürzt, Zusagen-Tabelle | – |
| N5 | umgesetzt | `machineNumber`; Test `testMachinePricesKeepTheDecimalPoint` | – |
| N6 | umgesetzt | letzter Fristtag zählt; Test `testLastDayOfTheDeadlineStillCounts` | – |
| D1 | umgesetzt | Beträge mit Versand gehen auf; Fotos 2, 6; Test `testDemoNumbersAddUp` | – |
| D2 | teilweise | Goldlinie lässt sich ziehen (Fotos 4, 4b, 3b); Test `testDraggingTheGoldLineChangesThePrice` | Bewegung „Treppe läuft durch die Linie“ nicht gebaut |
| D3 | umgesetzt | Foto 4-detail | – |
| D4 | umgesetzt | Foto 5-gekauft | – |
| D5 | umgesetzt | Foto 1-willkommen | – |
| D6 | umgesetzt | Fotos 6, 7 | Käufe nur im echten App Store prüfbar |

Zusätzlich behoben nach den Fotos: „gekauft“ verdeckte bei größter Schrift die Linie; Titelgröße der leeren Seite angeglichen. Fotos in EN/PL zeigen deutsche Beispielnamen, weil die Beispiele beim ersten Start in Deutsch angelegt werden.
