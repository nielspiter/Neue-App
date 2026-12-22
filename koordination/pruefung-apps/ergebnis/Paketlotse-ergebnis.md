# Paketlotse (Pakuno): Ergebnis
Zweig `claude/paket-leitbild`, Prüf-Zweig `claude/pruef-paketlotse`. Pfade ab `Apps/Paketlotse/`. Tests: `Tests/PaketlotseTests.swift` (Klasse `WirkungTests`).

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 Erinnerungen | umgesetzt | `ReminderPlanner.askAndRefresh` (erst fragen, dann planen), `RootView` vergleicht die Erinnerungen selbst; Tests `testFirstReturnIsPlannedAfterPermission`, `testEveryRelevantChangeTriggersReplanning` | Dialog nicht auf einem iPhone gesehen |
| P2 Telefonnummern | umgesetzt | `Carriers.isCertain`, `Carriers.autoPick`; Test `testPhoneNumberIsNeverTakenAutomatically` | – |
| P3 Formate | umgesetzt | Hermes H+19, Amazon DE+10, GLS 8-stellig als Rückfrage; Test `testMoreNumberFormats` | echte Etiketten fehlen |
| P4 Webadressen | teilweise | Nummer liegt beim Öffnen in der Zwischenablage (`ShipmentDetailView`) | die 12 Adressen sind NICHT mit echten Nummern geprüft |
| P5 automatische Abfrage | offen | – | Vertrag, Schlüssel, Kosten: Inhaber |
| P6 Bezahlseite | umgesetzt | `Sources/Recipe.swift`; Test `testFreeFeaturesAreMarkedFree` | – |
| P7 Überfällig | umgesetzt | `Ledger.Group.overdue`; Test `testYesterdayIsOverdueNotToday` | – |
| P8 Kamera | umgesetzt | `CameraAccess` in `AddShipmentView.swift` | nur auf einem iPhone prüfbar |
| Fotos | umgesetzt | Liste war vorhanden, um „Hinzufügen“ ergänzt und das Dunkel-Foto repariert; 11 Fotos im Prüf-Zweig unter `docs/screenshots/` | aufgefallen, nicht geändert: „1 Sendungen warten auf dich“, gekürzter Titel „Sendung hin…“ |

Umgesetzt: 6 ganz und 1 teilweise von 8, offen P5.
Läufe: CI 50928072617 grün (09088d2fe, Endstand; erster Versuch bekam keinen Mac), Fotos 50928232362 grün.
