# WW-0154 Wiederwert: größte Schrift ohne Quetschen (A19)

| Feld | Inhalt |
| --- | --- |
| Ziel | Neuer Helfer `LargeTypeRow` und `largeTypeLineLimit`: Feld und Knopf untereinander bei Bedienhilfen-Größen (Titel, Maße, Einkaufspreis, eigener Preis, Kopierzeile, Preis mit „Ändern“, Freistellen-Zeile), Knopf-Texte ohne Zeilengrenze, Einnahmen-Ring stapelt und wird eine Ansage. |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; hinter `NewSurface.isOn` (Ansagen und Großschrift-Regeln über `Announce`/`LargeType`); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf grün vor dem PR; Meldung gebündelt, danach Fotolauf. |
| Eingaben | `claude/project-thread-e4wcma` @ 5988c179; Durchsicht (Befunde 2, 5, 6, 7, 10). |
| Klasse und Modell | S–M (Opus) |
| Abhängigkeiten | auf WW-0153 gestapelt |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | PR 474, Wegwerf-Lauf 48093358817 (Stapel 0154–0158) grün (08.12.); eingemischt als Teil von PR 478 (Sammel-PR, 08.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
