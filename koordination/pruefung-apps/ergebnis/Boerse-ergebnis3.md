# Boerse (Belego): Ergebnis Lauf 3

- Zweig: `claude/boerse-leitbild`
- Commit: `cd5eecc5c693d4de8c05297042cfc5a686630bdd`
- Bau und Tests: Lauf 51156252312, grün, 61 Tests ohne Fehler
- Fotolauf: keine neuen Fotos: Lauf 51194942026 bekam zweimal keinen Mac (ein Neustart war erlaubt)
- Fotos (alter Stand): Zweig `claude/pruef-boerse`, `docs/screenshots/Boerse-*.jpg`
- **Aussehen ungeprüft:** „umgesetzt“ heißt bei den Design-Punkten (D…) geschrieben und gegengelesen, nicht auf Bildern gesehen. Die Fotos auf dem Prüf-Zweig stammen aus der Zeit vor Lauf 3.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 | offen | nur erfundene Muster | Inhaber: echte Belege |
| M1 | umgesetzt | `Rechner.zeitlich` je Wertpapier, `offeneReihenfolgen` fragt nach, `Verbuchung.ordne`; Tests `testSaleAndRepurchaseOnOneDay` (100 €, mit fremder Ausschüttung), `testAnswerToOrderQuestionCounts` | – |
| D1 | umgesetzt | `BelegBlatt.swift`: Höhe nach Inhalt, Beträge in einer Spalte, Stand einmal oben; Test `testCalculationSheetNamesTheDateOnce` | – |
| D2 | teilweise | `belegMarke()` überall gleich, Depotsumme in der Marke; das Blatt wächst aus der Marke (`markenZiel`) | Übergang nutzt den Zoom von iOS ab 18, nicht genau 0,35 s; ältere iPhones: gewöhnliches Blatt |
| D3 | umgesetzt | Band 16 pt, Striche 3 × 32 pt, fünf unterscheidbare Töne | – |
| D4 | umgesetzt | `MusterBeleg` mit vier echten Zeilen, Startplan mit drei Schritten ohne Bild, Steuerhinweis in „Ich“ | – |
| D5 | umgesetzt | `AusschuettungenView.kopf`, Betrag über der höchsten Säule, Stand am Ende | – |
| D6 | umgesetzt | `DepotZeile`, Erklärungen im Blatt | – |
