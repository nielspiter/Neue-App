# WW-0122 Wiederwert: Datenblatt/Doku an den Code; Abfang-Fälle eBay und 4 Fotos

| Feld | Inhalt |
| --- | --- |
| Ziel | `APP.md:148` 1 bis 4 Fotos, `APP.md:33`, `SOLL.md:142` F8; Abfang-Fall für `EbaySell` und für 4 Fotos aus dem Fotostapel (Lücke 6). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Nichts an DiscoveryView/ScanFlow/Warte-Ansicht (Kern-Sitzung `claude/konto1-ww-streaming`). |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0615.md` (Abschnitt 5b). |
| Klasse und Modell | S–M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~06:20 UTC); Wiederwert-Strang |
| Ergebnis | PR 387, Zweig claude/konto1-ww-0122, Opus. Wegwerf-Lauf 48001668705 grün, 697 Tests. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (Neubewertung 06:15 UTC, Auftrag Koordinator).
