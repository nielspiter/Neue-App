# WW-0091 Wiederwert: Preise für mehrere Teile senken oder erhöhen, Vorschlag von selbst (Voller Umfang DE, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Stapel über „Mehr“ › „Preise anpassen“: alle nicht verkauften Teile mit eigenem Preis, Auswahl per Häkchen, Änderung um −15/−10/−5/+5/+10 % (freundlich gerundet, nie unter 1 €); Ladenhüter (≥ 14 Tage online, `Selling.staleSuggestion`) sind mit ihrem Vorschlag vorausgewählt. Bei Teilen, die schon online sind, Hinweis: Preis auch bei der Börse ändern (bis WW-0086 das übernimmt). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Nutzerdaten nur lokal. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Fahrplan To-do „Preise für mehrere senken oder erhöhen, Vorschlag von selbst“. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:20 UTC); Wiederwert-Strang |
| Ergebnis | PR 337 (https://github.com/nielspiter/Neue-App/pull/337), Zweig claude/konto1-ww-0091, Opus. Wegwerf-Lauf 47966158391 grün, 598 Tests, 0 Fehler; neu WW0091BulkPriceTests (6). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~23:20 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
