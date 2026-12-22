# Boerse (Belego): Ergebnis
Zweig `claude/boerse-leitbild`, Prüf-Zweig `claude/pruef-boerse`. Pfade ab `Apps/Boerse/`. Tests: `Tests/WirkungTests.swift`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 echte Belege | offen | – | 20 geschwärzte Belege: Inhaber. Alle Lesetests nutzen erfundene Muster |
| P2 Bestand aus Buchungen | umgesetzt | `Verbuchung` in `Sources/Models.swift`, `BuchungKorrektur` in `PositionView.swift`; Tests Verkauf vor Kauf, Löschen, Korrigieren, Dublette | – |
| P3 Kosten ehrlich | umgesetzt | `Rechner.terFehlt`, `AuswertungView`, TER-Frage nach dem Beleg, Land nur für Aktien/Anleihen; Test `testMissingFundCostsAreCounted` | – |
| P4 Fremdwährung | umgesetzt | `DokumentLeser.umrechnung`, `quellensteuer` getrennt; Tests USD mit und ohne Kurs | – |
| P5 Datum, Art, Auszug | umgesetzt | `Entwurf.unsichereFelder`, `DokumentLeser.istAuszug` (Auszug wird abgelehnt); 2 Tests | Bestand aus einem Auszug übernehmen: nicht gebaut |
| P6 gemeinsam veranlagt | umgesetzt | `DepotEinstellung.freistellung(nachUmschalten:)`; Test | – |
| P7 Export, Beispiel | umgesetzt | `Rechner.csv`, `DemoDaten.entferne`; Tests | – |
| P8 Zusagen, Sperre | umgesetzt | Vorjahresmuster gebaut (`JahresSaeulen`), Teilen als „Öffnen mit“ (`project.yml`, `RootView.onOpenURL`), Depotauszug gestrichen; Sperre als eigenes Fenster (`SperrStand`), Test `testLockCoversEverythingInBackground` | Teilen aus einer anderen App nicht am Gerät geprüft |
| D1 Depot als Band | umgesetzt | `DepotBand` in `DepotView.swift`, Foto 3-depot | Antippen nicht fotografiert |
| D2 „Erträge“ | umgesetzt | Fotos 3 bis 7 | – |
| D3 Jahressäulen | umgesetzt | `JahresSaeulen`, Foto 5-ausschuettungen | – |
| D4 Startplan, Erfassen | umgesetzt | Fotos 2-startplan, 4-erfassen | leeres Depot hat den Knopf in der Karte, nicht unten |
| D5 Titel, Beträge | umgesetzt | `SeitenKopf`, Fotos 3, 5, 6, 7 | – |

Umgesetzt: 12 von 13, offen P1 (echte Belege).
Läufe: CI 50929199416 grün (c5931650e), CI 50960770748 grün (bd773082c, Endstand; erster Versuch bekam keinen Mac); Fotos 50936224816 grün.
Nach den Fotos geändert: Lesen von Beträgen mit schmalen Leerzeichen, Hinweis im Startplan bündig (gebaut und getestet, nicht neu fotografiert).
