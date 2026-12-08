# WW-0108 Wiederwert: Vorschaubilder im Stapel einmal verkleinern und merken

| Feld | Inhalt |
| --- | --- |
| Ziel | ItemThumb entschlüsselt nicht mehr bei jedem Zeichnen; kleiner Zwischenspeicher nach Teil und Datenänderung; Leistungstest. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 23). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 353 (https://github.com/nielspiter/Neue-App/pull/353), Zweig claude/konto1-ww-0108, Opus. Wegwerf-Lauf 47979882848 grün, 633 Tests (`WW0108ThumbCacheTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
