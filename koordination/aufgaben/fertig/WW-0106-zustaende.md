# WW-0106 Wiederwert: Zustände – Laden/Fehler beim Foto-Hinzufügen, Rückgängig bei Preisen, leerer Assistent, gesperrter Hauptknopf

| Feld | Inhalt |
| --- | --- |
| Ziel | Fotos hinzufügen zeigt Laden und Fehler; „Preise anpassen“ mit Bestätigungssatz und Rückgängig; Börsen-Assistent ohne Auswertung mit eigenem Hinweis; Hauptknopf der neuen Oberfläche mit Aussehen für gesperrt und Innenabstand. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 8, 16, 21, 22). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 351 (https://github.com/nielspiter/Neue-App/pull/351), Zweig claude/konto1-ww-0106, Opus. Wegwerf-Lauf 47979583298 grün, 633 Tests (`WW0106StatesTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
