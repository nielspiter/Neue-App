# Preiswacht (LimitBell): Ergebnis Runde 5

- Zweig `claude/preisalarme-leitbild` · Commit `e108dfa4e92d72dbe7e921e3c7a88a67f22c5703`
- Bau und Tests: Lauf 51252803901 (3. Anlauf, zweimal kein Mac), grün, 62 Tests, 0 Fehler. Unterschied zum App-Zweig nur `scripts/aktive_apps.txt`.
- Fotos: Teil 2 aus Lauf 51253022937 (Lauf rot, weil Teil 1 keinen Mac bekam), Teil 1 aus 51263435238 (grün, mehrere Anläufe). Beide vom selben Commit, `docs/screenshots/` auf `claude/pruef-preiswacht`.
- Nicht auf einem iPhone geprüft. Bewegungen (Schwingen, Tippen des iPhones) sind auf keinem Foto; Fotos zeigen den Endzustand.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O3 Betrag aus dem Bild | umgesetzt | `GoldLine.swift` `BoughtStairs.amountPlace`; Test `testClaimAmountStaysInThePicture` (Kauf bis Tag 14, jeder Preisfall, 4 Breiten); neues Foto 5b-gekauft-spaet (Preisfall Tag 1, heute Tag 10) | – |
| O4 Kaufpreis überschrieben | umgesetzt | `Watch.paidSuggestion`, `BoughtSheet`: nur bei Wechsel durch den Nutzer, Getipptes bleibt, andere Währung ohne Shop-Preis = leer; `WatchService.buy` nimmt nie den Preis der alten Währung; Sichern erst mit Preis. Test `testPaidSuggestionFollowsTheShop` | „Getipptes bleibt“ und „kein Wechsel beim Öffnen“ stehen im Formular und haben keinen eigenen Test; Blatt auf keinem Foto |
| D1 Linie schlägt an | umgesetzt | `StringGeometry`, `GoldString`, `HitStairs`; Test `testGoldStringKeepsItsDent`; Fotos 2d, 8-treffer-dunkel, 10-treffer. „Bewegung reduzieren“: sofort Endbild | Größte Schrift: „Zum Shop“ ist unten angeschnitten, rollt |
| D2 Hinzufügen | umgesetzt | gezeichnetes Preisschild, Foto 3-hinzufuegen | Der Vorschau-Satz ist von der Seite weg. Ohne eingerichtete Auswertung steht am Ergebnis „Das ist ein Beispiel. Ihr Foto wurde nicht ausgelesen.“, sonst wäre es Schein (auf keinem Foto) |
| D3 leere Wache | umgesetzt | Treppe trifft Gelb, „Heute“, „Ihr Preis“; Fotos 2c, 9-leer-pl | bis 320 statt 260 pt hoch, füllt die Seite besser |
| D4 Zeilen | umgesetzt | Abstand zuerst, Shop weg; Foto 2-wache: drei Zeilen ganz | Steckt Versand im Preis, steht „mit Versand“ dabei (Test `testRowPriceSaysWhenShippingIsIncluded`, kein Foto) |
| D5 Detail | umgesetzt | Zeitwahl am Diagramm, „noch …“ 20 pt, „Gerade geprüft“ einmal, wenn es für alle gilt (Test `testCheckedTimeIsSharedOnlyWhenEqual`); Fotos 4b, 8-detail-dunkel, 9-detail-pl, 10-detail | Foto **4-detail zeigt die Liste statt der Wache**, siehe unten |
| D6 Bezahlseite | umgesetzt | Prüfung zuerst, „entspricht 1,08 € im Monat“ aus dem Shop-Preis gerechnet (Test `testMonthlyAmountIsCalculated`); Foto 7 | Untertitel zwei statt eine Zeile, weil „Wann, bestimmt iOS“ stehen bleiben muss. Die dritte Zeile läuft weich unter den Knopf |
| Vorbereitete Nachbesserung | eingebaut | Preis im Formular in voller Größe, Foto 3b | – |

## Offen
- 4-detail: Die Foto-Automatik hat die Wache nicht geöffnet (dieselbe Seite ist auf 4b, dunkel, Polnisch und größter Schrift da). Vermutlich zu früh ausgelöst, nicht nachgewiesen.
- Braucht Inhaber: P2, P3. Nur am Gerät: echte Shops in zwei Währungen, Goldlinie mit offener Tastatur, VoiceOver, Schwingen und Tippen beim Treffer.
- „Leeres Bildschirmfoto“ kam in dieser Serie nicht vor.
