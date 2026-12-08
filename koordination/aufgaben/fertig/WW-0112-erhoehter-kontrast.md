# WW-0112 Wiederwert: „Erhöhter Kontrast“ für den Zweittext der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Messlatte-Lücke 27 (zweite Hälfte): Bei „Erhöhter Kontrast“ (Bedienungshilfen, `accessibilityContrast == .high`) bekommen Zweittext und Zweittext auf Tönung kräftigere Werte (≥ 7:1). Ränder bleiben (sie sind auch Flächen für Text). `quietText` folgt nach WW-0105 (gleiche Datei `Tone.swift`). |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; ohne Einstellung unverändert; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücke 27). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~03:42 UTC); Wiederwert-Strang |
| Ergebnis | PR 373 (https://github.com/nielspiter/Neue-App/pull/373), Zweig claude/konto1-ww-0112, Opus. Wegwerf-Lauf 47981343840 grün, 645 Tests (`WW0112HighContrastTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:42 UTC (aus der eigenen Messlatte-Prüfung).
