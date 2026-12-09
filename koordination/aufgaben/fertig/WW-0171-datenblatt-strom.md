# WW-0171 Wiederwert: Datenblatt-Prüfung für den Strom-Weg

| Feld | Inhalt |
| --- | --- |
| Ziel | Lücke Nr. 4 der Bewertung 23:38: Abfang-Test auch über `analyzeStreaming` (neue Oberfläche): gleiche Felder wie am Stück, nur `stream` kommt dazu und bleibt beim Vermittler; Datenblatt-Zeile so geschrieben, dass die Prüfung sie erkennt; nicht bei „Angebot prüfen“. |
| Abnahmekriterien | `DataSheetTests.testStreamPathSendsSameFieldsPlusStream` grün; nur `Apps/Wiederwert`; Kern unverändert. |
| Eingaben | Bewertung 23:38 Nr. 4 |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | WW-0170 (gestapelt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | Sammel-PR 528 (WW-0170/0171), Wegwerf-Lauf 48196914447 grün (853 Tests); eingemischt (09.12., 6d940d64) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.
