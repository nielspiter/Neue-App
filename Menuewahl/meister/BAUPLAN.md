# Bauplan, nach Wirkung sortiert
Maße in pt bei 393 Breite, Rand 24 (Karten auf dem Tuch 20). Koordinaten genau in `quelle/seiten.js`.

**0. Fehler zuerst** `Views/PlacesView.swift` → `VisitDetailView`: `WaiterCardView` mit `analysis.allergyQuestion`, `…Translation` und `profile.allergies` aufrufen. Test ergänzen: gewählter alter Besuch mit Allergie zeigt die Nachfrage.

**1. Bausteine** neu `Views/Tisch.swift`
- `Tischtuch(karo: 36)`: `Canvas`, senkrechte und waagerechte Streifen im Faden-Ton, Kreuzung im Vollton, darüber Diagonale 1 pt alle 3 pt weiß 20 %, Lichtverlauf oben links weiß 24 % nach unten rechts schwarz 7 %. Waagerecht mittig, oben und unten gleiche Reststreifen. Nur Schmuck, für VoiceOver verborgen.
- `Teller(durchmesser:)`: Spiegel 71 % des Durchmessers, Kante 1,6 von 200 weiß, Schatten y 6 % / weich 13 %.
- `Besteck`: Gabel und Messer als `Shape` (Pfade in `quelle/lib.js`), Höhe = Tellerdurchmesser.
- `Speisezeile(name:preis:)`: Name, Punktlinie (Punkt 2, Abstand 6), Preis mit gleich breiten Ziffern.
- `Recipe.swift`: Akzent #FFDC14, onAccent #14151A, Systemschrift statt rund, Hauptknopf Schwarz (dunkel Weiß), 56 hoch.

**2. Hauptseite** `TableView.swift`: Titel 34/39, Tuch y 186 bis 554. Teller Ø 104 / 140 / 186, Mitten (84,88) (120,276) (280,116) im Tuch. Teller tippen setzt nur `hungerRaw`, der Knopf öffnet die Kamera (heute startet das Tippen sofort die Kamera). Zeilen 52 hoch. Ab Bedienungshilfen-Schrift: ein Teller Ø 262, darunter Hunger als Liste, Knopf fest unten.

**3. Bestellkarte** `WaiterCardView.swift`: Karte 353 × 510, Falz bei 66,7 %. Oben 180° gedreht: Satz 35/41 semibold, Nachfrage 22/28. Unten: Übersetzung 20/26. „Drehen“ schaltet um und merkt sich die Lage. VoiceOver liest normal, erst Übersetzung, dann Satz in der Kartensprache. Bildschirm währenddessen nicht sperren. Vorlesen wie bisher mit Nachfrage.

**4. Ergebnis** `MenuResultView.swift`: Titel = `dish.dish` des offenen Gerichts 30/35, höchstens zwei Zeilen. Weiße Karte 353 breit, Innenrand 22, Ecke 6, Foto 4° gedreht dahinter (antippbar, groß ansehen). Knopf ruft `choose` und danach `showWaiter`. Bei langem Namen heißt er nur „Bestellen“. „Nach Nüssen fragt dein Satz mit.“ nur bei `profile.allergies`. Nie „ohne Nüsse“ beim Gericht.
Foto geraderichten: `VNDetectDocumentSegmentationRequest` und `CIPerspectiveCorrection` auf dem iPhone; schlägt das fehl, Foto unverändert im Rahmen.

**5. Bezahlseite**: eigener Kopf über `paywallHero`, Tuch 232 hoch. Preise, Datum und Gratis-Tage nur aus StoreKit. „Drei Speisekarten waren gratis“ nur, wenn sie verbraucht sind, sonst „Drei Speisekarten sind gratis.“ Die Erinnerung nach `Reminders` darf zusätzlich im Kleingedruckten stehen.

**6. Restaurants** `PlacesView.swift`: letztes Restaurant als Tisch 353 × 150, Teller Ø 126 (höchstens zwei, dann „+3“). Weitere: Tisch 86, Teller 66, Zeilenabstand 98. Gericht nicht gewählt: Tisch ohne Teller, „Was hattest du?“ öffnet den Besuch. Gerichtname im Teller höchstens zwei Zeilen, nie im Wort trennen, notfalls bis 11 pt kleiner.

**7. Einstieg, Ich, Bilanz**: `OnboardingFlow` Begrüßung mit Tuch 520 hoch. `ProfileScreen`: Kärtchen 305 × 172, darunter Zeilen; Allergien als eigene Unterseite. `RecordView`: letzte fünf Wahlen als Teller Ø 64, Haken ab `goodFit`, darunter Speisezeilen; „Dein Weg“ und Abzeichen je eine Zeile.

## Neue Texte
| Schlüssel | de | en |
|---|---|---|
| q.welcome.sub | Fotografiere die Speisekarte. Du bekommst drei Gerichte und den Satz zum Bestellen. | Photograph the menu. You get three dishes and the sentence to order with. |
| q.welcome.free | Drei Speisekarten gratis, ohne Konto. | Three menus free, no account. |
| table.scan.sub | Nimm den Teller, der zum Hunger passt. | Pick the plate that fits your hunger. |
| table.edit | Ändern | Edit |
| table.last | Zuletzt bei %@ | Last time at %@ |
| table.open.title | Noch offen: %@ | Still open: %@ |
| result.bestToday | Am besten passt heute | Best fit today |
| result.count | %d von %d Gerichten für dich | %d of %d dishes for you |
| result.asks | Nach %@ fragt dein Satz mit. | Your sentence also asks about %@. |
| result.all | Alle %d Gerichte ansehen | See all %d dishes |
| result.order | %@ bestellen | Order %@ |
| waiter.title | Leg das iPhone auf den Tisch. | Put your iPhone on the table. |
| waiter.hint | Oben liest die Bedienung, unten du. | Staff read the top, you read the bottom. |
| waiter.turn | Drehen | Turn |
| waiter.asks | Dazu die Frage, ob %@ drin sind. | Plus the question whether it contains %@. |
| waiter.saved | Gemerkt unter Restaurants | Saved in Restaurants |
| places.legend | Jeder Teller ist ein Besuch. | Each plate is one visit. |
| visit.notChosen | Was hattest du? | What did you have? |
| record.title | %d von %d passten zu deinem Ziel | %d of %d fit your goal |
| profile.title | So isst du gern | How you like to eat |
| profile.sub | Danach sucht Menüwahl für dich aus. | Menüwahl picks dishes based on this. |
| tab.profile | Ich | Me |
| paywall.headline | Jede Speisekarte, so oft du willst | Every menu, as often as you like |
| paywall.sub | Drei Speisekarten waren gratis. Mit Premium geht es ohne Grenze weiter. | Your three free menus are used up. Premium has no limit. |

Einzahl und Mehrzahl bei „%@ drin sind“ (Sesam, Ei) braucht je Allergie einen eigenen Text.
