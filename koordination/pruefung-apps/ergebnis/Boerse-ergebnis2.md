# Boerse (Belego): Ergebnis Lauf 2

- Zweig: `claude/boerse-leitbild`
- Commit: `39a1a21332ba045a67016f6228603cb1e17cd4b0`
- Prüflauf (Bauen und Tests): 51006082673, grün
- Fotolauf: 51050149228: 12 Fotos vom letzten Stand abgelegt, der zweite Teil wartet auf einen Mac. Alle 22 Fotos gibt es vom Stand davor (50987165768), Fotos auf Zweig `claude/pruef-boerse` unter `docs/screenshots/Boerse-*.jpg`

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 | offen | Belege echter Banken fehlen, alle Lesetests laufen mit Mustern | Inhaber: echte Abrechnungen beschaffen |
| P2 | umgesetzt | `Rechner.zeitlich` nach Kalendertag; Test `testSameDayPurchaseCountsBeforeSale`, `testSellingMoreThanHeldIsReported` | – |
| P4 | umgesetzt | Gebühren und Steuern werden umgerechnet, ohne Kurs bleibt das Feld leer und Speichern ist gesperrt; Tests `testForeignFee…`, `testForeignTaxWithoutRateStaysEmpty` | – |
| P8 | umgesetzt | Zusagen in `STORE.md` angepasst und je Zusage mit Stelle belegt | – |
| N1 | umgesetzt | `Sources/Eingang.swift`: Datei wird gelesen und sofort gelöscht; Test `testSharedFileIsDeletedAsSoonAsItArrives` | Teilen aus einer fremden App nur am iPhone prüfbar |
| N2 | umgesetzt | siehe P2 | – |
| N3 | umgesetzt | siehe P4, dazu Rückfrage bei vertauschtem Währungspaar | – |
| N4 | umgesetzt | `Verbuchung.aendere/benenne`; Test `testCorrectingNameAndTypeReachesThePosition` | – |
| N5 | umgesetzt | `STORE.md`, `VORSTELLUNG.md` | – |
| N6 | umgesetzt | erwartete Ausschüttungen jetzt auch netto; Test `testExpectedPayoutIsNetLikeReceivedOnes` | – |
| D1 | umgesetzt | Belegzeile als durchgehendes Zeichen, Tipp auf einen Betrag öffnet den Ausschnitt; Fotos 3b, 3c, 6 | – |
| D2 | umgesetzt | Fotos 1-begruessung, 1-fragebogen-land | – |
| D3 | umgesetzt | Foto 8-bezahlseite | Käufe nur im echten App Store prüfbar |
| D4 | umgesetzt | Foto 4-erfassen, 9-pl-erfassen | Kamera-Weg im Simulator nicht sichtbar |
| D5 | umgesetzt | Fotos 7-ich, 7-ich-franzoesisch, 9-pl-ich | – |
| D6 | umgesetzt | Foto 3-depot-dunkel | – |

Zusätzlich behoben nach den Fotos: Monatsbuchstaben liefen bei größter Schrift ineinander; „KESt 2026: 0,00 €“ heißt jetzt „Einbehaltene KESt“.

Nicht gesehen: Die Ertragszeilen bei größter Schrift stehen jetzt untereinander, liegen auf dem Foto aber unter dem Bildrand; nur der neue Monat darüber ist sichtbar.
