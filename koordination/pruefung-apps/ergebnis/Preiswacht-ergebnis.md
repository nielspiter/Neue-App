# Preiswacht (LimitBell): Ergebnis
Zweig `claude/preisalarme-leitbild`, Prüf-Zweig `claude/pruef-preiswacht`. Pfade ab `Apps/Preiswacht/`. Tests: `Tests/WirkungTests.swift`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 Alarm | umgesetzt | `Sources/WatchService.swift` `deliver` (sofort, `trigger: nil`), `notifyIfNeeded` (gilt erst nach Annahme als gemeldet), `AlertPresenter` (auch bei offener App); Tests `testAlarmIsDeliveredFiveTimesInARow`, `testFailedDeliveryIsRetriedAndCountsOnlyAfterSuccess` | Zustellung nur mit eingehängtem Dienst geprüft, nicht auf einem iPhone gesehen |
| P2 echte Shops | offen | Texte ehrlich gefasst (`add.link.hint`, STORE.md, 8 Sprachen) | 20 echte Shop-Seiten nicht geprüft, Shop-AGB klärt der Inhaber |
| P3 KI-Dienst | offen | – | Guthaben: Inhaber |
| P4 Variante, Lieferbarkeit | umgesetzt | `Sources/PriceFetcher.swift` (`urlMatch`, `stockValue`, `variants`), `VariantSheet`; 5 Tests | – |
| P5 Hintergrund | umgesetzt | `WatchService.checkAll` (älteste zuerst, 3 gleichzeitig, 8 s, Speichern je Seite, Abbruch kein Fehler); Tests mit 20 Wachen | iOS bestimmt weiter den Zeitpunkt |
| P6 Fristen | umgesetzt | `planDeadlines`/`replanDeadlines` beim Speichern, Löschen, Alles löschen; Test `testDeadlinePlannedOnSaveAndRemovedOnDelete` | – |
| P7 mehrere Shops, Teilen | umgesetzt | `ShopLink` in `Sources/Models.swift`, `Share/ShareViewController.swift`, `Shared/ShareInbox.swift`; Tests `testTwoShopsCheapestWins`, `testSharedLinkBecomesWatchWithinFreeLimit` | Teilen in Safari nur in Einzelteilen geprüft; App-Gruppe `group.com.nielspiter.preiswacht` und Kennung `com.nielspiter.preiswacht.teilen` müssen vor TestFlight bei Apple angelegt sein (steht in `scripts/asc_faehigkeiten.json`) |
| P8 Bezahlseite | umgesetzt | `Sources/Recipe.swift`; Test `testPaywallMatchesBehaviour` | Entscheidung: Nachkauf-Wache bleibt gratis, wie sie es im Code war. Der Inhaber kann das ändern |
| D1 Preistreppe | umgesetzt | `StairLine` in `Sources/Views/Brand.swift`, Foto 2-wache | – |
| D2 Detail | umgesetzt | `Sources/Views/WatchDetailView.swift`, Foto 4-detail | – |
| D3 Formen | umgesetzt | Fotos 2, 3, 5; Gelb nur noch am Wunschpreis | Kopf der Bezahlseite kommt aus dem Kern |
| D4 Erstattung | umgesetzt | `ReceiptCard`, `AddPurchaseSheet`, Foto 5-gekauft | – |
| D5 Hinzufügen | umgesetzt | Foto 3-hinzufuegen | – |
| D6 Ich | umgesetzt | `Sources/Views/ProfileView.swift`, Foto 6-ich („Noch 1,90 € bis zur ersten Ersparnis“) | „Premium“ im Abo-Block kommt aus dem Kern |

Umgesetzt: 12 von 14, offen P2 (Shops, Recht) und P3 (Guthaben).
Läufe: CI 50926670543 grün (a42809a2b), CI 50931053200 grün (7c2a72fc8); Fotos 50927053133, 50931263765 grün.
Letzter Commit f856523c2 ändert danach nur drei Zahlen der Datumsachse im Detail und ist selbst nicht gebaut; das dritte Datum war auf dem letzten Foto noch abgeschnitten.
Das erste Foto von „Ich“ war leer, das zweite vollständig (gleicher Code dieser Seite, vermutlich langsamer Mac).
