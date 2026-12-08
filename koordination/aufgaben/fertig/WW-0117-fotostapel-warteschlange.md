# WW-0117 Wiederwert: Fotostapel verliert Artikel bei Fehler oder Abbruch

| Feld | Inhalt |
| --- | --- |
| Ziel | Eintrag erst nach brauchbarem Ergebnis aus der Warteschlange nehmen, bei Abbruch an alter Stelle lassen; Warteschlange (verkleinerte Fotos) in den App-Daten halten, bis sie leer ist (Lücke 1, `RootView.swift:131-133`). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Nichts an DiscoveryView/ScanFlow/Warte-Ansicht (Kern-Sitzung `claude/konto1-ww-streaming`). |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0615.md` (Abschnitt 5b). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~06:17 UTC); Wiederwert-Strang |
| Ergebnis | PR 381, Zweig claude/konto1-ww-0117, Opus. Wegwerf-Lauf 48001102127 grün, 699 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (Neubewertung 06:15 UTC, Auftrag Koordinator).
