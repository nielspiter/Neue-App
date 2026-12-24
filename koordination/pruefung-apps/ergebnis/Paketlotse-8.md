# Paketlotse (Pakuno): Ergebnis Runde 8

- Zweig `claude/paket-leitbild`, letzter Code-Commit `1323db613` (davor `db526be8a` Hauptteil, `d5682d29f` Nachbesserung). Kern (`Packages/`) und `docs/EINRICHTUNG.md` nicht geändert. Fotosatz: 94 Bilder, vollständig nach `screenshots.txt`, abgeschlossen mit `a8013fca8`

| Lauf | Inhalt | App-Stand | Prüfstand | Ergebnis |
|---|---|---|---|---|
| 51464852452 | Bau und Tests | db526be8a | 5efafcca4 | grün, 88 Tests, 0 Fehler |
| 51464996814 | alle Fotos | db526be8a | 5efafcca4 | halb: Teil 2 fertig (47 Bilder), bei Teil 1 verlor der Mac die Verbindung; überholt |
| 51485653888 | Bau und Tests | d5682d29f | 93e8c3692 | grün, 88 Tests, 0 Fehler |
| 51485813986 | alle Fotos, 94 | d5682d29f | 93e8c3692 | grün |
| 51520770028 | Bau und Tests | **1323db613** | 17729f47d | grün, 88 Tests, 0 Fehler |
| 51520925593 | Fotos der geänderten Seiten und des kleinen Starts | **1323db613** | 17729f47d | grün, 7 Bilder |

Alle Läufe auf Intel-Macs. Drei Stände statt einem: Die Fotos zeigten Mängel (unten). Den eigenen, noch wartenden Rest von 51464996814 habe ich abgebrochen, zuletzt hart, weil er den neuen Fotolauf über eine Stunde blockierte. Der Prüfstand weicht vom App-Zweig nur in `scripts/aktive_apps.txt`, `ci.yml` und `screenshots.yml` ab.

Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Fotos: `docs/screenshots/Paketlotse-*.jpg`.

## Funktion
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| S1 | umgesetzt | `AppNav.waehleStand` (`Sources/PaketlotseApp.swift`), aus `setze` aufgerufen: Von einer Abholung auf „Unterwegs“ oder „In Zustellung“ gehen Code und Frist mit. Zusätzlich fünf Sekunden „Rückgängig“, damit ein Vertippen den Code nicht kostet. Tests `testTakingBackAPickupClearsCodeAndDeadline`, `testOtherStatesKeepTheCode` (auch Wiederherstellen aus dem Archiv) | Ort und Adresse bleiben stehen. Das lange Drücken auf eine Listenzeile ändert den Code wie bisher nicht |
| S2 | umgesetzt | `Ledger.platzSatz`, V`ProfileView.swift`, Satz steht direkt unter „Aktive Sendungen“; Bilder 9-ich, 9e-ich-mehr-als-gratis („11 von 5“). Test `testSlotSentenceMatchesTheLimit` gegen die echte Grenze, 8 Sprachen | |
| S3 | umgesetzt | `STORE.md` in 8 Sprachen, `docs/paketlotse/support.html`: Test nur beim Jahresabo. Die Hilfe gibt es nur auf Deutsch | **Inhaber:** `docs/EINRICHTUNG.md:68` nennt weiter allgemein 3 Tage; für Pakuno in App Store Connect 7 Tage und nur beim Jahresabo einrichten. Datei bewusst nicht geändert |
| S4 | umgesetzt | `Ledger.abholLeer`; Bild 3k: „Füge es hinzu und trage den Code ein.“ Test `testEmptyPickupPageSaysWhatTheButtonDoes`, 8 Sprachen | |
| S5 | umgesetzt | `Carriers.fieldText`, V`AddShipmentView.swift`; Bild 6f: Feld leer, „Keine Sendungsnummer gefunden.“, Warn-Gefühl, wird angesagt. Test `testLongTextWithoutANumberIsNotTaken`. Dazu: Nach einem solchen Antippen liest der Scanner von selbst weiter | Text bis 35 Zeichen ohne Nummer kommt weiter ins Feld (Vorgabe) |

## Design
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| D1 | umgesetzt | Ein Bauteil `AbholFrist` (V`Bausteine.swift`) auf Start, Abholen und Einzelansicht. Bilder 2b, 3, 4b, 12-start-abholung, 12-sendung-abholbereit: gleiches Band 24 bis 30. 13-klein-start-abholung: drei Listenzeilen ganz sichtbar, die vierte angeschnitten. Test `testDeadlineTapeRules` misst das Bauteil: Band bis 14 Tage, nur Satz bei mehr, nach Ablauf und in größter Schrift, ohne Tag nichts. `testDeadlineIsSpoken` | In 4b steht der Ort neben dem Dienst („DHL · Packstation 127“) statt unter dem Code, damit Code und Band wie auf „Abholen“ zusammenstehen. Die Farbe des Bands ist die vorhandene der App, nicht neu gemischt |
| D2 | umgesetzt | V`ShipmentDetailView.swift`. 4b: nichts unter „Abgeholt“, Code groß wie in 3. 4c: nur „Ist angekommen“, „In Zustellung seit gestern“. „Bei DHL ansehen“ als Zeile unter der Nummer. „Angaben ändern“: erster Punkt im Menü „…“ und zusätzlich Antippen von Code oder Band; VoiceOver sagt es dort als Hinweis an. Test `testOldDeliveryNamesItsDay`, 8 Sprachen; Bild 10-sendung-nochmal-fr | Auch bei Zugestelltem ist der Weg zum Dienst jetzt eine Zeile (4d) |
| D3 | umgesetzt | V`Bezahlseite.swift`. 11-bezahlseite, 11-bezahlseite-monat: beide Preise mit Zeitraum in einer Zeile, Kreis auf Höhe des Namens, Abbuchungstext ganz darunter, unten nur der Knopf, alles ohne Rollen | Nur auf dem großen iPhone fotografiert, nicht auf dem SE. „entspricht 0,83 €“ steht jetzt unter dem Preis |
| D4 | umgesetzt | V`ShipmentsView.swift`, `GleitBild` (V`Paket.swift`). 2g, 13-klein-start-heute-offen: jedes Paket einmal, „Bücher für Lena“ ganz zu sehen. „Bewegung reduzieren“: die Liste blendet über, VoiceOver bleibt auf dem Kopf | Bewegung nicht gesehen, kein Test dafür. Pfeil nach unten auch im zugeklappten Zustand ergänzt; in größter Schrift steht er nur aufgeklappt, unter dem Titel |

**Neue Bilder (13):** Start mit zwei Paketen (2j), Monatsabo (7b, größte Schrift), 4d, 6f, 9e, 10-sendung-nochmal-fr, 11-sendung-abholbereit, 11-start-heute-offen, 12-start-abholung, 12-sendung-abholbereit, 13-klein-sendung-abholbereit, 13-klein-start-heute-offen.

**Nach den Fotos behoben:** 20-stellige Nummer brach auf dem SE um · Pfeil in größter Schrift riss „Heute: 3 Pakete“ auseinander · „Liegt zur Abholung“ in größter Schrift rechtsbündig eingerückt · „Was gespeichert wird“: zweizeilige Sätze klebten an den Linien · „Bei … ansehen“ brach vor den Punkten um.

**Fotos in der Einblendung:** 13-klein-start ist jetzt klar. Im vollen Lauf traf es 13-klein-start-abholung (fast weiß). Der langsame Mac nimmt beim Start der App manchmal zu früh auf; das Bild wurde neu gemacht. In der App selbst dafür nichts geändert.

**Tests:** 8 neue, zusammen 88, keiner gelöscht oder geändert.

## Nicht geprüft
- Nichts auf einem echten iPhone: Gleiten und Überblenden, Bandabriss, VoiceOver angehört, Menü „…“, „Rückgängig“ nach S1, Kauf, Mitteilungen, Kamera.
- Kein Test drückt Tasten. App-Store-Fassung (Release) nicht gebaut. Kern-Tests nicht erneut gelaufen (Kern unverändert).
- Neue Texte in 7 Fremdsprachen von keinem Muttersprachler gelesen, Bilder davon nur französisch (4c) und polnisch (Start).
- Bilder: 87 der 94 zeigen den Stand `d5682d29f`, 7 den letzten. Danach geändert wurde nur die Ausrichtung mehrzeiliger Auswahlwerte bei sehr großer Schrift; diese Seiten sind neu aufgenommen.
- Offen beim Inhaber wie zuvor: Ja zum App-Symbol, Name und Anschrift auf den Webseiten, P3, P5.
