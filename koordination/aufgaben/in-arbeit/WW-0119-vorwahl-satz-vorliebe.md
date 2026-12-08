# WW-0119 Wiederwert: Satz „Vorgewählt: Mitte“ stimmt bei Preis-Vorliebe nicht

| Feld | Inhalt |
| --- | --- |
| Ziel | Drei Sätze je Vorliebe, Test für alle drei (Lücke 3, `ItemResultView.swift:1451`). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Nichts an DiscoveryView/ScanFlow/Warte-Ansicht (Kern-Sitzung `claude/konto1-ww-streaming`). |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0615.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~06:18 UTC); Wiederwert-Strang |
| Ergebnis | PR 384, Zweig claude/konto1-ww-0119 (auf WW-0118 gestapelt), Opus. Wegwerf-Lauf 48001273633 grün, 701 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (Neubewertung 06:15 UTC, Auftrag Koordinator).
