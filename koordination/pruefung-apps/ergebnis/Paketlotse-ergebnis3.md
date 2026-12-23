# Paketlotse (Pakuno): Ergebnis Lauf 3

- Zweig: `claude/paket-leitbild`
- Commit: `0e7c1ffd0f9139584c13dee8eb9cf3c1f6e3a6af`
- Bau und Tests: Lauf 51154192547 ohne Ergebnis: zweimal keinen Mac bekommen
- Fotolauf: nicht gestartet (erst nach grünem Bau)
- Fotos (alter Stand): Zweig `claude/pruef-paketlotse`, `docs/screenshots/Paketlotse-*.jpg`
- **Nie übersetzt, nie getestet:** Für diesen Stand gibt es kein Bau- und kein Testergebnis. „umgesetzt“ heißt nur geschrieben und gegengelesen; die genannten Tests sind geschrieben, aber nie gelaufen. **Aussehen ungeprüft:** „umgesetzt“ heißt bei den Design-Punkten (D…) geschrieben und gegengelesen, nicht auf Bildern gesehen. Die Fotos auf dem Prüf-Zweig stammen aus der Zeit vor Lauf 3.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P3, P5 | offen | unverändert | Inhaber |
| P4, N4 | offen | Seiten der Dienste von hier gesperrt | die 12 Adressen am iPhone öffnen |
| M1 (N1) | umgesetzt | `Carriers.swift`: Kürzel nur zusammengeschrieben, 3S mit 9 Ziffern, Weltpost-Prüfziffer, Wort klebt nicht mehr an. Tests `testAddressLinesAreNeverTaken` (15 Zeilen), `testLabelWordsAreSeparatedFromTheNumber` (alle 12 Dienste); Regeln vorab in Python nachgerechnet | Amazon-Nummern „DE…“ müssen jetzt bestätigt werden, weil sie einer IBAN gleichen |
| M2 | umgesetzt | `Ledger.group`; Test `testNewDateBeatsOldOutForDelivery` | – |
| M3 | teilweise | Protokoll des alten Laufs: App lief, Ansicht blieb über 16 s leer. Einzige Besonderheit war das Sammel-Löschen beim Start; das ist entfernt, Speicher je Foto leer | Fotolauf muss es zeigen (2, 5b, 5d, 6b) |
| M4 | umgesetzt | `Ledger.resetSettings`; Test `testDeleteAllResetsSettings` | – |
| Design selbst geprüft | umgesetzt | Schrift auf Apples Textstile (vorher wirkten Obergrenzen nicht, daher Riesen-Zahl in der Leiste); leere Seiten als gestrichelter Abholschein; Stand als eine Zeile statt abgeschnittener Knopfreihe; Wochentage lesbar; Platzhalter mit genug Kontrast; Bezahlseite mit kleinem Abholschein | – |
