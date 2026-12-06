# WW-0026 Wiederwert: 30 Leitfaden-Fragen am Code nachprüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die 30 Fragen aus `docs/qualitaet/wiederwert-leitfaden-30-fragen.md` sind am Code der neuen Oberfläche beantwortet. |
| Abnahmekriterien | Tabelle Frage → Ja/Nein/nur am iPhone mit Datei/Zeile; was am Code klar ein Nein ist, als kleine Behebung im selben PR (oder Vorschlag für ein Folgepaket, wenn groß); was nur am iPhone geht, als Liste. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface.isOn`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab e6484fce; `docs/MESSLATTE.md`. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Opus-Helfer, Prüfung Opus); Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | – |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 12:31 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0026` von e4wcma e6484fce, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
