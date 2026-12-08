# WW-0124 Wiederwert: Fotos sortieren: Prüfen sichtbar, Ergebnis angesagt

| Feld | Inhalt |
| --- | --- |
| Ziel | Sichtbare Knöpfe „Passt so“/„Trennen“ bei unsicheren Gruppen; Ansage „x Artikel gefunden, y nicht geladen“ (Lücke 8). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Nichts an DiscoveryView/ScanFlow/Warte-Ansicht (Kern-Sitzung `claude/konto1-ww-streaming`). |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0615.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~06:22 UTC; gestapelt auf WW-0117); Wiederwert-Strang |
| Ergebnis | PR 386 (gestapelt auf 0121), Zweig claude/konto1-ww-0124, Opus. Wegwerf-Lauf 48001884805 grün, 706 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (Neubewertung 06:15 UTC, Auftrag Koordinator).
