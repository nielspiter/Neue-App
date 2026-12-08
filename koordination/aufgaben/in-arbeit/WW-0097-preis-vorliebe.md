# WW-0097 Wiederwert: Preis-Vorliebe in der Einrichtung (etwas günstiger / Marktwert / etwas teurer)

| Feld | Inhalt |
| --- | --- |
| Ziel | Nachtrag WW-0079 (Niels' Video 03:34–04:17): In der Einrichtung „Börsen und Angaben“ eine Wahl „Preis: etwas günstiger / Marktwert / etwas teurer“ (−10 % / ±0 / +10 %, freundlich gerundet). Der vorgewählte Preis im Ergebnis (WW-0079) folgt ihr. Standard: Marktwert. Erst eine Wahl für alle Börsen; je Börse getrennt als späterer Ausbau. |
| Abnahmekriterien | Tests (fester Zeitpunkt, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Texte DE + EN; nur lokal; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | Zweig `claude/konto1-ww-0097` auf WW-0079 aufgebaut. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | WW-0079 (PR 317) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:55 UTC); Wiederwert-Strang |
| Ergebnis | PR 330 (https://github.com/nielspiter/Neue-App/pull/330), Zweig claude/konto1-ww-0097, Opus. Wegwerf-Lauf 47951075212 grün, 569 Tests, 0 Fehler; neu WW0097PricePreferenceTests (4). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~23:55 UTC (Folgepaket aus WW-0079).
