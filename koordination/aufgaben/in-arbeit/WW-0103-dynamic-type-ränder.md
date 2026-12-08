# WW-0103 Wiederwert: größte Schrift – Rand-Bildschirme scrollen, Segmente und Zeilen umbrechen

| Feld | Inhalt |
| --- | --- |
| Ziel | „nicht erkannt“ und „Grenze erreicht“ scrollen; Segment-Schalter (Preisart, Einrichtung, Zuschnitt u. a.) werden bei Bedienhilfen-Größen zu Menüs; Feld/Knopf bei Größe und Preis untereinander; Börsen-Assistent-Zeilen umbrechen, Beschreibung mit „Mehr zeigen“; Monatssäulen als Liste; Hauptfoto-Schild skaliert. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 3, 4, 5, 6, 7, 9, 17). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 377 (https://github.com/nielspiter/Neue-App/pull/377), Zweig claude/konto1-ww-0103, Opus. Wegwerf-Lauf 47997335461 grün, 685 Tests (`WW0103LargeTypeTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
