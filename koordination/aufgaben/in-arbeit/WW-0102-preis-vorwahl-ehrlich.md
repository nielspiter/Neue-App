# WW-0102 Wiederwert: vorgewählter Preis erst beim Weitergeben bestätigt; „Marktwert“ ehrlich benennen

| Feld | Inhalt |
| --- | --- |
| Ziel | Der in WW-0079 vorgewählte Preis gilt bis zu einer Handlung des Verkäufers (Weitergeben, Vorschau, eigene Wahl) nicht als bestätigt: am Teil gespeichert als Orientierung (bleibt im Stapel „Preis offen“, zählt nicht in Summen). Preis-Vorliebe „Marktwert“ heißt „Mitte der Orientierung“ (Nr. 38, Soll F3). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 1, 2). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 350 (https://github.com/nielspiter/Neue-App/pull/350), Zweig claude/konto1-ww-0102, Opus. Wegwerf-Lauf 47978663713 grün, 623 Tests (`WW0102PreselectOpenTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
