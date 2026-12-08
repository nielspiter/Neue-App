# WW-0107 Wiederwert: Datenblatt und Abfang-Test für die neue Oberfläche; EN-Paketgrößen

| Feld | Inhalt |
| --- | --- |
| Ziel | PLZ (lokal, nie gesendet) ins Datenblatt; SOLL.md/APP.md-Sätze an den Code; Abfang-Test zusätzlich mit eingeschalteter neuer Oberfläche; englische Paketgrößen übersetzt. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 24, 25, 28). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | Zweig claude/konto1-ww-0107 (Opus), Tests `WW0107DataSheetTests` (3) und Abfang-Test mit neuer Oberfläche; Wegwerf-Lauf läuft. Nicht gemacht: Datenschutzseite `docs/wiederwert/privacy.html` (liegt außerhalb `Apps/Wiederwert`, für den Wiederwert-Strang). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
