# Preiswacht (LimitBell): Ergebnis Lauf 3

- Zweig: `claude/preisalarme-leitbild`
- Commit: `ad45b706d1d49228f563dffa96bb48a56d1c024c`
- Bau und Tests: Lauf 51181127809, grün, 50 Tests ohne Fehler (vorher Lauf 51153283027 rot: fehlender Import in `Brand.swift`, behoben)
- Fotolauf: keine neuen Fotos: Lauf 51209150718 bekam zweimal keinen Mac (ein Neustart war erlaubt)
- Fotos (alter Stand): Zweig `claude/pruef-preiswacht`, `docs/screenshots/Preiswacht-*.jpg`
- **Aussehen ungeprüft:** „umgesetzt“ heißt bei den Design-Punkten (D…) geschrieben und gegengelesen, nicht auf Bildern gesehen. Die Fotos auf dem Prüf-Zweig stammen aus der Zeit vor Lauf 3.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P2, P3 | offen | unverändert | Inhaber |
| M1 (N3) | umgesetzt | Währung am Preis wählbar (`CurrencyMenu`), Kauf mit Währung des iPhones (`Watch.purchase`), „ab“-Preis merkt die Währung (`WatchService.note`), abweichende Shop-Währung wird nachgefragt (`suggestedCurrency`, `setCurrency`). Tests `testPurchaseInZlotyRingsOnceInZloty`, `testWrongCurrencyIsAskedAndThenRings`, `testCurrencyQuestionOnlyWhenItIsClear`, `testSharedFromPriceKeepsItsCurrency` | Sind schon Shop-Preise mit Währung gemessen, ist sie fest. Die App deutet nie von selbst um, der Nutzer bestätigt |
| M2 | umgesetzt | `PriceRules.status`; Test `testFromPageWithOwnPriceShowsTheGap` | – |
| M3 | umgesetzt | `ProfileView.erase`, `Prefs.reset`; Test `testDeleteAllClearsWatchesAndSettings` | – |
| D1 | umgesetzt | `GoldLine.swift`: Pille 44 pt mit Pfeilen, einmal wippen, 200 pt hoch, Datum 8 pt unter der Linie, alter Wert gestrichelt | Wippen nur am iPhone sichtbar |
| D2 | umgesetzt | `HitStairs`, neues Foto `2d-wache-treffer` vorbereitet | Bewegung nur am iPhone sichtbar |
| D3 | umgesetzt | `StairLine.clearance`; Test `testDotTouchesTheLineOnlyWhenReached`; Bereich heißt englisch „Prices“ | – |
| D4 | umgesetzt | `emptyStart`, `EmptyStairs`; Teilen-Weg erst beim ersten Eintrag | – |
| D5 | umgesetzt | `ReceiptCard`, `NextHitHero`, `ScreenTitle` | – |
| D6 | umgesetzt | `NumberEdge` nach den echten Maßen der Schrift, „Preise auf Wache“, Kauf-Treppe 190 pt mit Preisen | – |
| Zusatz | umgesetzt | Ersparnis wird nie über Währungen zusammengezählt; eigener Versand nicht auf fremde Währung; Bezahltabelle und „Ich“ in größter Schrift | – |
