# WW-0031 Wiederwert: Datenblatt gegen tatsächliche Übertragung prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Alles, was die neue Oberfläche zur Auswertung schickt (auch Korrektur- und Rückfrage-Text, Kategorie, Preisart), steht im Datenblatt, und nichts darüber hinaus wird gesendet. |
| Abnahmekriterien | Liste Feld → Code-Stelle → Datenblatt-Zeile im PR; Test in DataSheetTests ergänzt; Lücken melden statt still ändern. Datenschutz: Endprüfung Klasse X. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface.isOn`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 3405fb80; `docs/MESSLATTE.md`. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Opus, Endprüfung X durch eigenen Opus-Prüfer-Helfer, Prüfung Opus), seit 6.12. 13:31 UTC; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | – |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 13:22 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0031` von e4wcma 3405fb80, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
