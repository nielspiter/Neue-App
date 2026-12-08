# WW-0104 Wiederwert: VoiceOver – Ansagen, Überschriften, Aktionen, Wörter an Symbolen

| Feld | Inhalt |
| --- | --- |
| Ziel | Ansagen für „kopiert“, Hinweise, „Preise übernommen“, Fortschritt; Stapel-Aktionen als VoiceOver-Aktionen; Abschnittstitel als Überschriften; Symbol-Knöpfe mit Wort; Schmuck-Symbole ausgeblendet; Hinweis am Menü „Mehr“ stimmt; Einnahmen-Kurve mit Zusammenfassung. |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Messlatte-Prüfung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08.md` (Abschnitt 5, Lücken 10, 11, 12, 18, 19, 20, 29). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12., zwischen 02:50 und 03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 378 (https://github.com/nielspiter/Neue-App/pull/378), Zweig claude/konto1-ww-0104 (gestapelt auf WW-0103), Opus. Wegwerf-Lauf 47997340401 grün, 690 Tests (`WW0104VoiceOverTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:20 UTC (Messlatte selbst angewandt, Auftrag Koordinator).
