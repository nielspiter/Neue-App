# WW-0032 Wiederwert: großer Stapel mit 500 Teilen

| Feld | Inhalt |
| --- | --- |
| Ziel | Stapel-Zeilen, Suche und Einnahmen bleiben mit 500 Teilen (Demo-Daten) ohne spürbare Wartezeit. |
| Abnahmekriterien | Test mit erzeugten Demo-Daten; teure Berechnungen in Ansichten finden und zwischenspeichern, nur in eigenen Dateien; Grenzen mit Abstand zur CI-Schwankung (Lehre 6.12., Gesamtgrenze getrennt). Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface.isOn`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 3405fb80; `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer), geprüft Zugang 2 (Opus) |
| Ergebnis | PR 190 (Kopf 3b6794fb), Lauf grün 270/270 (Zweig claude/zugang2-ww-0032-lauf, c7c05cfa, nur aktive_apps.txt geändert). Stapel mit 500 Teilen: Werte je Teil gemerkt, Zeilen erst beim Sichtbarwerden; Zeitgrenzen mit Faktor ≥5 Abstand. Kein Gerätetest. |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 13:22 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0032` von e4wcma 3405fb80, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
