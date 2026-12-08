# WW-0168 Wiederwert: Häkchen-Tafel ab 2 Teilen und 2 Börsen

| Feld | Inhalt |
| --- | --- |
| Ziel | Masterplan Kaskade: „Bei mehreren Börsen einstellen“ erscheint ab zwei offenen Teilen und zwei gewählten Börsen, auch vor der Börsen-Einrichtung (vorher erst nach der Einrichtung, also nach WW-0163 erst ab dem dritten Weitergeben). `BoerseBoard.menuShown(eligibleCount:boersenCount:surfaceOn:)`. |
| Abnahmekriterien | Test `WW0168BoardThresholdTests`; nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Kern unverändert. |
| Eingaben | `Apps/Wiederwert/SOLL.md` Abschnitt 0 |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | WW-0167 (gestapelt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | Sammel-PR 521 (WW-0167/0168/0169), Wegwerf-Lauf 48188766168 grün (846 Tests); eingemischt (08.12., f0c1020d) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
