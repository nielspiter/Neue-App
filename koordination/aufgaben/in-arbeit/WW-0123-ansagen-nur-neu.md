# WW-0123 Wiederwert: VoiceOver-Ansagen nur für neu entstehende Hinweise

| Feld | Inhalt |
| --- | --- |
| Ziel | Parameter `announces` an `QuietNoticeCard`, dauernde Karten still; Fortschritt der Tafel verzögert; Test (Lücke 7). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Nichts an DiscoveryView/ScanFlow/Warte-Ansicht (Kern-Sitzung `claude/konto1-ww-streaming`). |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0615.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~06:20 UTC); Wiederwert-Strang |
| Ergebnis | PR 389, Zweig claude/konto1-ww-0123, Opus. Wegwerf-Lauf 48003860183 grün, 722 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (Neubewertung 06:15 UTC, Auftrag Koordinator).
