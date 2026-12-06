# WW-0030 Wiederwert: STORE.md an die neue Oberfläche anpassen

| Feld | Inhalt |
| --- | --- |
| Ziel | Beschreibung, Untertitel, Stichworte und Bildtexte in STORE.md (DE und EN) passen zur neuen Oberfläche. |
| Abnahmekriterien | Ehrlich nach Messlatte 37/38 und A17, nichts versprechen, was die App nicht tut; Apple-Zeichengrenzen eingehalten (Zählung im PR); Preise nicht ändern. Nur Doku, `[skip ci]`, Bauen entfällt. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface.isOn`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert.  |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 3405fb80; `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, Prüfung Opus), seit 6.12. 13:31 UTC; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | – |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 13:22 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0030` von e4wcma 3405fb80, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
